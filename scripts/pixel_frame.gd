extends StyleBox

@export var bg_color := Color.WHITE:
	set(value):
		bg_color = value
		emit_changed()
@export var border_color := Color.WHITE:
	set(value):
		border_color = value
		emit_changed()
@export var border_width_top := 0
@export var draw_center := true
@export var menu_header := false
enum ButtonSkin { NONE, TERMINAL, MECHANICAL, COPPER, INDUSTRIAL }
@export var key_style := ButtonSkin.NONE
@export var key_state := ""
var travel := 0.0:
	set(value):
		travel = value
		emit_changed()
@export var cut := 6
@export var expand_margin_top := 0
@export var expand_margin_bottom := 0
@export var expand_margin_left := 0
@export var expand_margin_right := 0
@export var shadow_size := 0
@export var shadow_color := Color.TRANSPARENT

func set_border_width_all(value: int) -> void:
	border_width_top = value
	emit_changed()

func _get_style_margin(_side: Side) -> float:
	return float(border_width_top)

func _get_draw_rect(rect: Rect2) -> Rect2:
	return rect.grow_individual(expand_margin_left,expand_margin_top,expand_margin_right,expand_margin_bottom)

func _draw(item: RID, rect: Rect2) -> void:
	var bounds := _get_draw_rect(rect)
	if shadow_size > 0:
		paint(item,bounds.grow(shadow_size),shadow_color,Color.TRANSPARENT,0,cut)
	if key_style != ButtonSkin.NONE and draw_center and bounds.size.x >= 20 and bounds.size.y >= 12:
		_draw_key(item,bounds)
		return
	paint(item,bounds,bg_color if draw_center else Color.TRANSPARENT,border_color,border_width_top,cut)

	if menu_header:
		var origin := bounds.position.round()
		RenderingServer.canvas_item_add_rect(item,Rect2(origin+Vector2(5,33),Vector2(bounds.size.x-10,1)),Color("345966"))
		if bounds.size.x >= 410:
			for i in 3:
				for step in 4:
					RenderingServer.canvas_item_add_rect(item,Rect2(origin+Vector2(18+i*11-step*2,12+step*3),Vector2(7,3)),Color("ffa65e"))

func _draw_key(item: RID, rect: Rect2) -> void:
	var r := Rect2(rect.position.round(),rect.size.round())
	var hot := key_state == "hover"
	var down := key_state in ["pressed","hover_pressed"]
	var depth := 1.0 if down else travel
	var compact := r.size.y < 30 or r.size.x < 76
	var corner := 4 if compact else 8
	if key_state == "disabled":
		paint(item,r,bg_color,border_color,1,corner)
		return
	if key_style == ButtonSkin.TERMINAL:
		r.position.y += roundf(depth)
		paint(item,r,bg_color,border_color,1,corner)
		var length := minf(18,floorf(r.size.x*0.17))
		var led := Color("aaffff") if hot or down else Color("58c6d1")
		RenderingServer.canvas_item_add_rect(item,Rect2(r.position+Vector2(corner,0),Vector2(length,2)),led)
		RenderingServer.canvas_item_add_rect(item,Rect2(r.end-Vector2(corner+length,2),Vector2(length,2)),led)
		return
	if key_style == ButtonSkin.INDUSTRIAL:
		paint(item,r,Color("281910"),border_color,2,corner)
		paint(item,r.grow(-3),bg_color,Color("67412a"),1,corner-2)
		var ink := Color("58321c") if hot else Color("ffa253")
		var y := r.get_center().y + roundf(depth*2)
		for i in 3:
			for j in 4:
				RenderingServer.canvas_item_add_rect(item,Rect2(r.position.x+13+i*5-j*2,y-6+j*3,3,3),ink)
		for j in 4:
			for sign_y in [-1,1]:
				RenderingServer.canvas_item_add_rect(item,Rect2(r.end.x-17+j*2,y-1+sign_y*(6-j*2),3,3),ink)
		return
	var copper := key_style == ButtonSkin.COPPER
	var lip := 2 if compact else 4
	var face := r
	face.position.y += roundf(depth*lip)
	face.size.y -= lip
	paint(item,r,Color("0a141e"),Color("354654"),1,corner)
	paint(item,face,Color("805037") if copper else Color("3c5664"),border_color,1,corner)
	paint(item,face.grow(-2),bg_color,Color("08151d"),1,corner-2)
	var shine := Color("ffd099") if copper else Color("b0c5cc")
	RenderingServer.canvas_item_add_rect(item,Rect2(face.position+Vector2(corner,0),Vector2(face.size.x-2*corner,1)),shine.darkened(0.35*depth))
	if not compact:
		for x in [face.position.x+5,face.end.x-9]:
			RenderingServer.canvas_item_add_rect(item,Rect2(x,face.get_center().y-2,4,4),Color("07141c"))
			RenderingServer.canvas_item_add_rect(item,Rect2(x+1,face.get_center().y-1,2,1),shine)

static func paint(item: RID, bounds: Rect2, fill: Color, edge: Color, width := 1, corner := 6) -> void:
	if bounds.size.x < 3 or bounds.size.y < 3 or (fill.a == 0 and (width == 0 or edge.a == 0)):
		return
	var shape := outline(bounds.grow(-1) if width > 0 else bounds,corner)
	if fill.a > 0:
		RenderingServer.canvas_item_add_polygon(item,shape,PackedColorArray([fill]))
	if width > 0 and edge.a > 0:
		shape.append(shape[0])
		RenderingServer.canvas_item_add_polyline(item,shape,PackedColorArray([edge]),float(width),false)

static func outline(area: Rect2, corner: float) -> PackedVector2Array:
	var a := area.position.round()
	var b := area.end.round()
	var c := floorf(minf(corner, minf(area.size.x, area.size.y) * 0.25) / 2) * 2
	# Two-pixel steps give the cut corners a crisp sprite-like silhouette.
	var result := PackedVector2Array([Vector2(a.x + c, a.y), Vector2(b.x - c, a.y)])
	for i in range(0, int(c), 2):
		result.append(Vector2(b.x - c + i + 2, a.y + i))
		result.append(Vector2(b.x - c + i + 2, a.y + i + 2))
	result.append(Vector2(b.x, b.y - c))
	for i in range(0, int(c), 2):
		result.append(Vector2(b.x - i, b.y - c + i + 2))
		result.append(Vector2(b.x - i - 2, b.y - c + i + 2))
	result.append(Vector2(a.x + c, b.y))
	for i in range(0, int(c), 2):
		result.append(Vector2(a.x + c - i - 2, b.y - i))
		result.append(Vector2(a.x + c - i - 2, b.y - i - 2))
	result.append(Vector2(a.x, a.y + c))
	for i in range(0, int(c), 2):
		result.append(Vector2(a.x + i, a.y + c - i - 2))
		result.append(Vector2(a.x + i + 2, a.y + c - i - 2))
	return result
