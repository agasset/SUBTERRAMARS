extends RefCounted
# P06 calibration in original 1536x1024 image coordinates.
# Hidden ground boundaries are inferred, not recovered from depth data.
static func inner_base() -> PackedVector2Array:
	return PackedVector2Array([Vector2(1192, 710), Vector2(1132, 800), Vector2(1044, 868), Vector2(922, 908), Vector2(828, 950), Vector2(674, 920), Vector2(538, 898), Vector2(402, 858), Vector2(302, 710), Vector2(396, 632), Vector2(478, 572), Vector2(604, 526), Vector2(768, 520), Vector2(926, 534), Vector2(1038, 592), Vector2(1124, 660)])

static func outer_base() -> PackedVector2Array:
	return PackedVector2Array([Vector2(1342, 710), Vector2(1306, 826), Vector2(1198, 916), Vector2(1012, 980), Vector2(828, 1016), Vector2(652, 1004), Vector2(456, 1010), Vector2(250, 930), Vector2(152, 710), Vector2(182, 606), Vector2(260, 528), Vector2(450, 464), Vector2(768, 444), Vector2(1040, 470), Vector2(1206, 534), Vector2(1310, 626)])

static func inner_top() -> PackedVector2Array:
	return PackedVector2Array([Vector2(1248, 496), Vector2(1190, 676), Vector2(1080, 802), Vector2(940, 832), Vector2(828, 882), Vector2(674, 850), Vector2(538, 842), Vector2(402, 806), Vector2(242, 500), Vector2(308, 350), Vector2(398, 200), Vector2(554, 96), Vector2(768, 64), Vector2(982, 96), Vector2(1116, 200), Vector2(1214, 360)])

static func outer_top() -> PackedVector2Array:
	return PackedVector2Array([Vector2(1348, 440), Vector2(1336, 600), Vector2(1250, 774), Vector2(1082, 844), Vector2(828, 906), Vector2(652, 872), Vector2(456, 864), Vector2(290, 780), Vector2(158, 430), Vector2(224, 306), Vector2(318, 154), Vector2(514, 20), Vector2(768, 6), Vector2(1040, 28), Vector2(1208, 146), Vector2(1306, 300)])


# RGBA float stores ground x, ground y, relative height and local wall height.
# The roof is marked separately by a negative height, so cannot be perforated.
static func make_surface_map(ib: PackedVector2Array, ob: PackedVector2Array, it: PackedVector2Array, ot: PackedVector2Array) -> ImageTexture:
	var img := Image.create(1536,1024,false,Image.FORMAT_RGBAF)
	img.fill(Color(0,0,-1,0))
	var depth := PackedFloat32Array()
	depth.resize(1536*1024)
	depth.fill(-10000.0)
	for i in range(ib.size()):
		var j: int = (i+1)%ib.size()
		_face(img,depth,ib[i],ib[j],it[i],it[j])
		_face(img,depth,ob[i],ob[j],ot[i],ot[j])
	for i in range(ib.size()):
		var j: int = (i+1)%ib.size()
		# Roof faces participate in depth selection too.
		var a := Vector4(ib[i].x,ib[i].y,-1,1)
		var b := Vector4(ib[j].x,ib[j].y,-1,1)
		var c := Vector4(ob[i].x,ob[i].y,-1,1)
		var d := Vector4(ob[j].x,ob[j].y,-1,1)
		_tri(img,depth,it[i],it[j],ot[i],a,b,c)
		_tri(img,depth,it[j],ot[j],ot[i],b,d,c)
	return ImageTexture.create_from_image(img)

static func _face(img: Image, depth: PackedFloat32Array, a: Vector2,b: Vector2,c: Vector2,d: Vector2) -> void:
	var ha: float = maxf(1.0,a.y-c.y)
	var hb: float = maxf(1.0,b.y-d.y)
	var va := Vector4(a.x,a.y,0,ha)
	var vb := Vector4(b.x,b.y,0,hb)
	var vc := Vector4(a.x,a.y,1,ha)
	var vd := Vector4(b.x,b.y,1,hb)
	_tri(img,depth,a,b,c,va,vb,vc)
	_tri(img,depth,b,d,c,vb,vd,vc)

static func _tri(img: Image,depth: PackedFloat32Array,a: Vector2,b: Vector2,c: Vector2,va: Vector4,vb: Vector4,vc: Vector4) -> void:
	var det: float = (b-a).cross(c-a)
	if absf(det)<0.001:
		return
	var x0: int = maxi(0,floori(minf(a.x,minf(b.x,c.x))))
	var x1: int = mini(1535,ceili(maxf(a.x,maxf(b.x,c.x))))
	var y0: int = maxi(0,floori(minf(a.y,minf(b.y,c.y))))
	var y1: int = mini(1023,ceili(maxf(a.y,maxf(b.y,c.y))))
	for y in range(y0,y1+1):
		for x in range(x0,x1+1):
			var q := Vector2(float(x)+0.5,float(y)+0.5)-a
			var u: float = q.cross(c-a)/det
			var v: float = (b-a).cross(q)/det
			if u < -0.0001 or v < -0.0001 or u+v > 1.0001:
				continue
			var attr: Vector4 = va*(1.0-u-v)+vb*u+vc*v
			var idx: int = y*1536+x
			if attr.y >= depth[idx]:
				depth[idx] = attr.y
				img.set_pixel(x,y,Color(attr.x,attr.y,attr.z,attr.w))
