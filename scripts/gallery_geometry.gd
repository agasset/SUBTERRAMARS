class_name SubterraGalleryGeometry
extends RefCounted

# Separacio extra entre galeries per evitar que es toquin visualment.
const INTER_GALLERY_EXTRA_GAP := 24.0
## Geometria comuna per a galeries: cap dada de sala està fixada aquí.
## Cada portal defineix {position: Vector2, outward: Vector2, width: float}.
## Els punts de navegació, el dibuix i els clics comparteixen aquesta llista.

# Vector de l’astronauta quan surt del túnel cap a dins de la sala.
# La galeria es genera amb el vector oposat.
static func portal_from_room_exit(position: Vector2, exit_into_room: Vector2, width: float) -> Dictionary:
    # Font única de veritat: cap on camina el jugador sortint de la boca.
    var inside: Vector2 = exit_into_room.normalized()
    if inside.length_squared() < 0.01:
        inside = Vector2.DOWN
    return {"position": position, "exit_into_room": inside,
        "outward": -inside, "width": width}


static func portal(position: Vector2, outward: Vector2, width: float) -> Dictionary:
    return {"position": position, "outward": outward.normalized(), "width": width}

static func corridor_half_width(a: Dictionary, b: Dictionary) -> float:
    # Amplada de la galeria com a mínim igual a la boca més ampla.
    return maxf(float(a["width"]), float(b["width"])) * 0.5

static func build_path(a: Dictionary, b: Dictionary, steps: int = 40, mouth_straight: float = 70.0, overlap: float = 100.0) -> Array[Vector2]:
    var begin: Vector2 = a["position"]
    var finish: Vector2 = b["position"]
    var outward_a: Vector2 = a["outward"]
    outward_a = outward_a.normalized()
    var outward_b: Vector2 = b["outward"]
    var inward_b: Vector2 = -outward_b.normalized()
    var sep: float = begin.distance_to(finish)
    if sep < 1.0:
        var one_point: Array[Vector2] = [begin]
        return one_point

    # Trams rectes a tocar de les boques: el generador no altera les seves orientacions.
    var run: float = minf(mouth_straight, sep * 0.22)
    var first: Vector2 = begin + outward_a * run
    var last: Vector2 = finish - inward_b * run
    var middle_length: float = first.distance_to(last)
    var handle_len: float = minf(middle_length * 0.26, sep * 0.17)
    var cp1: Vector2 = first + outward_a * handle_len
    var cp2: Vector2 = last - inward_b * handle_len
    var points: Array[Vector2] = []
    points.append(begin - outward_a * overlap)
    points.append(begin)
    points.append(first)
    for i in range(1, maxi(4, steps)):
        var t: float = float(i) / float(maxi(4, steps))
        points.append(first.bezier_interpolate(cp1, cp2, last, t))
    points.append(last)
    points.append(finish)
    points.append(finish + inward_b * overlap)
    return points

static func exit_direction(portal_data: Dictionary) -> Vector2:
    # Sempre cap a DINS de la sala de destí, no tangent aproximada al dibuix.
    var outward: Vector2 = portal_data["outward"]
    return -outward.normalized()

static func distance_to_path(point: Vector2, path: Array[Vector2]) -> float:
    var best: float = INF
    for i in range(path.size() - 1):
        var near: Vector2 = Geometry2D.get_closest_point_to_segment(point, path[i], path[i + 1])
        best = minf(best, point.distance_to(near))
    return best


# Planificador reutilitzable: una galeria es valida abans de dibuixar-la.
# Coses que bloquegen la ruta: siluetes reals de les sales i altres galeries,
# sempre amb marge per a L'AMPLADA del túnel (no nomes la linia central).
# Retorna [] quan no es pot trobar un cami segur.
static func build_path_avoiding(a: Dictionary, b: Dictionary,
        rooms: Array[Dictionary], occupied: Array[Dictionary],
        cell: float = 24.0, clearance: float = 14.0,
        mouth_run: float = 155.0, overlap: float = 118.0) -> Array[Vector2]:
    var begin: Vector2 = a["position"]
    var finish: Vector2 = b["position"]
    if begin.distance_to(finish) < 1.0:
        return []
    var outward_a: Vector2 = a["outward"]
    var outward_b: Vector2 = b["outward"]
    var front: Vector2 = begin + outward_a * mouth_run
    var back: Vector2 = finish + outward_b * mouth_run
    var half: float = corridor_half_width(a, b)
    var radius: float = half + clearance

    # V164: primer provem una UNICA corba amb trams rectes a les boques.
    # Mateixa ruta per al dibuix, les collisions i la navegacio.
    # No dibuixem cap corba si el corredor complet envaeix obstacles.
    for handle_factor in [0.30, 0.18, 0.44]:
        var simple: Array[Vector2] = _v164_single_curve(
            begin, finish, outward_a, outward_b, mouth_run, overlap, handle_factor)
        if _v164_curve_safe(simple, radius, a, b, rooms, occupied, cell):
            return simple

    # Els obstacles i les boques defineixen el limit del mapa de cerca.
    var low: Vector2 = begin.min(finish) - Vector2.ONE * 380.0
    var high: Vector2 = begin.max(finish) + Vector2.ONE * 380.0
    for region in rooms:
        if bool(region.get("v122", false)):
            continue # En el joc normal: limita la cerca als dos portals.
        var center: Vector2 = region["center"]
        var image: Image = region["image"]
        var size: Vector2 = image.get_size() * float(region["scale"])
        low = low.min(center - size * 0.5 - Vector2.ONE * 260.0)
        high = high.max(center + size * 0.5 + Vector2.ONE * 260.0)

    var low_id := Vector2i(floori(low.x / cell), floori(low.y / cell))
    var high_id := Vector2i(ceili(high.x / cell), ceili(high.y / cell))
    var nav := AStarGrid2D.new()
    nav.region = Rect2i(low_id, high_id - low_id + Vector2i.ONE)
    nav.cell_size = Vector2.ONE * cell
    nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
    nav.update()
    var from_id := Vector2i(roundi(front.x / cell), roundi(front.y / cell))
    var to_id := Vector2i(roundi(back.x / cell), roundi(back.y / cell))

    for y in range(low_id.y, high_id.y + 1):
        for x in range(low_id.x, high_id.x + 1):
            var id := Vector2i(x, y)
            var p := Vector2(x * cell, y * cell)
            if _blocked_at(p, radius, a, b, rooms, occupied):
                nav.set_point_solid(id, true)

    # Els punts de partida estan als extrems protegits dels portals.
    # Sense poder sortir d'un portal no s'ha de crear una ruta falsa.
    if nav.is_point_solid(from_id) or nav.is_point_solid(to_id):
        return []
    # Els trams d'entrada tambe han de respectar els altres tunels.
    if not _clear_segment(begin, front, radius, a, b, rooms, occupied, cell * 0.42):
        return []
    if not _clear_segment(back, finish, radius, a, b, rooms, occupied, cell * 0.42):
        return []
    var walked: PackedVector2Array = nav.get_point_path(from_id, to_id)
    if walked.size() < 2:
        return []

    var raw: Array[Vector2] = [front]
    for p in walked:
        var point: Vector2 = p
        if raw[raw.size() - 1].distance_to(point) > 0.5:
            raw.append(point)
    if raw[raw.size() - 1].distance_to(back) > 0.5:
        raw.append(back)

    # Eliminem els girs de quadrícula quan la recta continua sent segura.
    var route: Array[Vector2] = [raw[0]]
    var index: int = 0
    while index < raw.size() - 1:
        var far: int = raw.size() - 1
        while far > index + 1:
            if _clear_segment(raw[index], raw[far], radius, a, b, rooms, occupied, cell * 0.42):
                break
            far -= 1
        if far == index:
            return []
        route.append(raw[far])
        index = far

    # A la sortida i entrada, la tangent coincideix amb l'orientacio
    # autentica de les boques. Les altres galeries no comparteixen cami.
    var path: Array[Vector2] = [begin - outward_a * overlap, begin, front]
    for i in range(1, route.size() - 1):
        path.append(route[i])
    path.append(back)
    path.append(finish)
    path.append(finish - outward_b * overlap)
    # Validem tota la franja de la ruta exterior abans d'acceptar-la.
    for i in range(1, path.size() - 2):
        if not _clear_segment(path[i], path[i + 1], radius,
                a, b, rooms, occupied, cell * 0.42):
            return []
    # Canvi V106: arrodonim els vertices del planificador mantenint el
    # marge de seguretat respecte de les coves i altres galeries.
    return _smooth_obstacle_safe(path, radius, a, b, rooms, occupied, cell)


# V164: dues boques, dos trams rectes i una sola Bezier cubica.
# Els controls tenen tangents coincidents amb les normals exteriors.
static func _v164_single_curve(begin: Vector2, finish: Vector2,
        outward_a: Vector2, outward_b: Vector2, mouth_run: float,
        overlap: float, handle_factor: float) -> Array[Vector2]:
    var distance: float = begin.distance_to(finish)
    var straight: float = minf(mouth_run, distance * 0.18)
    var front: Vector2 = begin + outward_a * straight
    var back: Vector2 = finish + outward_b * straight
    var span: float = front.distance_to(back)
    var handle: float = clampf(span * handle_factor, 20.0, 175.0)
    var control_a: Vector2 = front + outward_a * handle
    var control_b: Vector2 = back + outward_b * handle
    var route: Array[Vector2] = [begin - outward_a * overlap, begin, front]
    var steps: int = maxi(20, ceili(span / 9.0))
    for index in range(1, steps):
        var t: float = float(index) / float(steps)
        route.append(front.bezier_interpolate(control_a, control_b, back, t))
    route.append(back)
    route.append(finish)
    route.append(finish - outward_b * overlap)
    return route


# Prohibim plegaments, interseccions i girs que facin solapar els laterals.
# Aquest test no substitueix la comprobacio de distancia real a les sales.
static func _v164_curve_safe(path: Array[Vector2], radius: float,
        a: Dictionary, b: Dictionary, rooms: Array[Dictionary],
        occupied: Array[Dictionary], cell: float) -> bool:
    if path.size() < 6:
        return false
    var headings: Array[Vector2] = []
    for index in range(1, path.size() - 2):
        var start: Vector2 = path[index]
        var finish: Vector2 = path[index + 1]
        if not _clear_segment(start, finish, radius, a, b, rooms, occupied, cell * 0.4):
            return false
        var delta: Vector2 = finish - start
        if delta.length() <= 0.001:
            return false
        var direction: Vector2 = delta.normalized()
        if not headings.is_empty() and direction.dot(headings[-1]) < 0.94:
            return false
        headings.append(direction)
    # No permetem que trams no adjacents s'acostin menys que l'amplada.
    # Evita la forma en V estrangulada quan la ruta es doblega sobre si mateixa.
    var min_gap: float = radius * 1.85
    var traveled: Array[float] = [0.0]
    for i in range(1, path.size()):
        traveled.append(traveled[-1] + path[i - 1].distance_to(path[i]))
    for i in range(2, path.size() - 3):
        for j in range(i + 4, path.size() - 2):
            if traveled[j] - traveled[i] < radius * 3.5:
                continue
            if path[i].distance_to(path[j]) < min_gap:
                return false
    return true


static func _smooth_obstacle_safe(points: Array[Vector2], radius: float,
        a: Dictionary, b: Dictionary, rooms: Array[Dictionary],
        occupied: Array[Dictionary], cell: float) -> Array[Vector2]:
    if points.size() < 5:
        return points
    # Conservem les boques i els trams inicials/finals rectes.
    var result: Array[Vector2] = [points[0], points[1]]
    var last_point: Vector2 = points[1]
    for i in range(2, points.size() - 2):
        var prev: Vector2 = points[i - 1]
        var pivot: Vector2 = points[i]
        var following: Vector2 = points[i + 1]
        var before_len: float = pivot.distance_to(prev)
        var after_len: float = following.distance_to(pivot)
        if before_len <= 0.1 or after_len <= 0.1:
            result.append(pivot)
            last_point = pivot
            continue
        var incoming: Vector2 = (pivot - prev) / before_len
        var outgoing: Vector2 = (following - pivot) / after_len
        if incoming.dot(outgoing) > 0.993:
            result.append(pivot)
            last_point = pivot
            continue
        # Es reserven prou metres abans/despres de cada cantonada.
        var max_cut: float = minf(minf(before_len, after_len) * 0.43, 110.0)
        var rounded: bool = false
        for factor in [1.0, 0.65, 0.38, 0.20]:
            var cut: float = max_cut * float(factor)
            if cut < 5.0:
                continue
            var entrance: Vector2 = pivot - incoming * cut
            var exit_point: Vector2 = pivot + outgoing * cut
            if not _clear_segment(last_point, entrance, radius,
                    a, b, rooms, occupied, cell * 0.35):
                continue
            var arc: Array[Vector2] = [entrance]
            var safe: bool = true
            var previous: Vector2 = entrance
            # Bezier quadratica: tangent coincident amb els dos trams.
            for j in range(1, 13):
                var t: float = float(j) / 12.0
                var u: float = 1.0 - t
                var point: Vector2 = entrance * (u * u) + pivot * (2.0 * u * t) + exit_point * (t * t)
                if not _clear_segment(previous, point, radius,
                        a, b, rooms, occupied, cell * 0.35):
                    safe = false
                    break
                arc.append(point)
                previous = point
            if safe:
                result.append_array(arc)
                last_point = exit_point
                rounded = true
                break
        if not rounded:
            # Si no cap l'arc, mantenim el vertex original, mai creuem.
            result.append(pivot)
            last_point = pivot
    result.append(points[points.size() - 2])
    result.append(points[points.size() - 1])
    # Verificacio sobre la geometria final, NO nomes sobre el cami A*.
    for i in range(1, result.size() - 2):
        if not _clear_segment(result[i], result[i + 1], radius,
                a, b, rooms, occupied, cell * 0.35):
            return points
    return result


static func _clear_segment(a_pos: Vector2, b_pos: Vector2, radius: float,
        a: Dictionary, b: Dictionary, rooms: Array[Dictionary],
        occupied: Array[Dictionary], step: float) -> bool:
    var n: int = maxi(1, ceili(a_pos.distance_to(b_pos) / step))
    for i in range(n + 1):
        var p: Vector2 = a_pos.lerp(b_pos, float(i) / float(n))
        if _blocked_at(p, radius, a, b, rooms, occupied):
            return false
    return true


static func _blocked_at(p: Vector2, radius: float,
        a: Dictionary, b: Dictionary, rooms: Array[Dictionary],
        occupied: Array[Dictionary]) -> bool:
    var samples: Array[Vector2] = [
        Vector2.ZERO,
        Vector2(radius, 0), Vector2(-radius, 0),
        Vector2(0, radius), Vector2(0, -radius),
        Vector2(radius * 0.707, radius * 0.707),
        Vector2(-radius * 0.707, radius * 0.707),
        Vector2(radius * 0.707, -radius * 0.707),
        Vector2(-radius * 0.707, -radius * 0.707)
    ]
    # Les sales son obstacles per la seva silueta real, no un rectangle.
    # La petita zona d'empalmament de la boca es permet expressament.
    for room in rooms:
        var room_id: int = int(room["room_index"])
        var center: Vector2 = room["center"]
        var image: Image = room["image"]
        var center_uv: Vector2 = room["image_center"]
        var image_scale: float = float(room["scale"])
        var mirrored: bool = bool(room["mirror_x"])
        var bound: Vector2 = Vector2(image.get_width(), image.get_height()/maxf(0.01,float(room.get("iso_ratio",1.0)))) * image_scale * 0.5
        if absf(p.x-center.x) > bound.x+radius or absf(p.y-center.y) > bound.y+radius:
            continue
        for offset in samples:
            var sample: Vector2 = p + offset
            var allowed: bool = false
            if room_id == int(a.get("room_index", -1)):
                var delta_a: Vector2 = sample - a["position"]
                var allow_a: float = float(a.get("portal_allow", 245.0))
                allowed = p.distance_to(a["position"]) <= radius + 26.0 or (delta_a.length() <= allow_a and delta_a.dot(a["outward"]) >= -50.0)
            if room_id == int(b.get("room_index", -1)):
                var delta_b: Vector2 = sample - b["position"]
                var allow_b: float = float(b.get("portal_allow", 245.0))
                allowed = allowed or p.distance_to(b["position"]) <= radius + 26.0 or (delta_b.length() <= allow_b and delta_b.dot(b["outward"]) >= -50.0)
            if allowed:
                continue
            var uv: Vector2 = (sample - center) / image_scale
            uv.y *= float(room.get("iso_ratio", 1.0))
            if mirrored:
                uv.x = -uv.x
            uv += center_uv
            var ix: int = roundi(uv.x)
            var iy: int = roundi(uv.y)
            if ix >= 0 and iy >= 0 and ix < image.get_width() and iy < image.get_height():
                if image.get_pixel(ix, iy).a > 0.45:
                    return true
    # Les galeries existents ocupen tota la seva amplada mes marge.
    for previous in occupied:
        var old: Array[Vector2] = previous["path"]
        var required: float = radius + float(previous["half_width"]) + INTER_GALLERY_EXTRA_GAP
        for i in range(1, old.size() - 2):
            var seg_a: Vector2 = old[i]
            var seg_b: Vector2 = old[i + 1]
            if p.x < minf(seg_a.x, seg_b.x) - required or p.x > maxf(seg_a.x, seg_b.x) + required:
                continue
            if p.y < minf(seg_a.y, seg_b.y) - required or p.y > maxf(seg_a.y, seg_b.y) + required:
                continue
            if p.distance_to(Geometry2D.get_closest_point_to_segment(p, seg_a, seg_b)) < required:
                return true
    return false
