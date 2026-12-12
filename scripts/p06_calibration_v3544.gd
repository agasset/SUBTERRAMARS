extends RefCounted
# P06 calibration in original 1536x1024 image coordinates.
# Hidden ground boundaries are inferred, not recovered from depth data.
static func inner_base() -> PackedVector2Array:
	return PackedVector2Array([Vector2(1183.71386719, 739.71496582), Vector2(1186.63110352, 782.02996826), Vector2(1147.24780273, 862.28259277), Vector2(1016.69897461, 912.62298584), Vector2(854.06005859, 949.83099365), Vector2(799.03698730, 950.58758545), Vector2(744.54565430, 951.33685303), Vector2(641.82720947, 952.74926758), Vector2(398.96279907, 909.70465088), Vector2(375.25582886, 870.24609375), Vector2(353.05484009, 833.29412842), Vector2(352.95263672, 833.12402344), Vector2(351.01077271, 829.89190674), Vector2(312.17337036, 765.24981689), Vector2(314.62957764, 744.36523438), Vector2(316.54937744, 728.04174805), Vector2(396.00000000, 632.00000000), Vector2(478.00000000, 572.00000000), Vector2(555.92749023, 543.55029297), Vector2(604.00000000, 526.00000000), Vector2(646.83172607, 524.43298340), Vector2(679.38757324, 523.24194336), Vector2(768.00000000, 520.00000000), Vector2(848.40509033, 527.12451172), Vector2(926.00000000, 534.00000000), Vector2(1038.00000000, 592.00000000), Vector2(1134.11987305, 667.48748779)])

static func outer_base() -> PackedVector2Array:
	return PackedVector2Array([Vector2(1342.00000000, 710.00000000), Vector2(1311.34509277, 832.37023926), Vector2(1209.96936035, 949.83099365), Vector2(1024.72143555, 1013.30352783), Vector2(828.00000000, 1016.00000000), Vector2(776.89703369, 1016.24670410), Vector2(726.28784180, 1016.49096680), Vector2(630.88739014, 1016.95141602), Vector2(456.00000000, 1010.00000000), Vector2(425.79260254, 1002.66394043), Vector2(397.50418091, 995.79388428), Vector2(335.51177979, 984.12084961), Vector2(274.24868774, 958.58587646), Vector2(220.27876282, 903.86810303), Vector2(177.29573059, 794.12176514), Vector2(143.69995117, 708.34338379), Vector2(182.00000000, 606.00000000), Vector2(260.00000000, 528.00000000), Vector2(377.50967407, 488.41778564), Vector2(450.00000000, 464.00000000), Vector2(533.05181885, 458.77661133), Vector2(596.17840576, 454.80639648), Vector2(768.00000000, 444.00000000), Vector2(906.41894531, 457.23123169), Vector2(1040.00000000, 470.00000000), Vector2(1206.00000000, 534.00000000), Vector2(1310.00000000, 626.00000000)])

static func inner_top() -> PackedVector2Array:
	return PackedVector2Array([Vector2(1263.20996094, 511.35955811), Vector2(1201.94689941, 736.06707764), Vector2(1075.04467773, 820.69714355), Vector2(940.00000000, 832.00000000), Vector2(873.75170898, 887.08801270), Vector2(828.31420898, 889.28735352), Vector2(783.31573486, 891.46545410), Vector2(673.18798828, 854.98687744), Vector2(578.37609863, 838.93640137), Vector2(541.90997314, 847.69128418), Vector2(503.25588989, 859.36431885), Vector2(455.12063599, 827.99285889), Vector2(382.91769409, 795.89178467), Vector2(295.39898682, 751.38800049), Vector2(244.34643555, 612.04016113), Vector2(242.00000000, 500.00000000), Vector2(308.00000000, 350.00000000), Vector2(369.06057739, 172.10955811), Vector2(446.19274902, 121.12187195), Vector2(493.77468872, 89.66816711), Vector2(569.18957520, 62.72514343), Vector2(626.51135254, 42.24611282), Vector2(744.66168213, 34.95043182), Vector2(881.77429199, 39.32784653), Vector2(1007.94708252, 73.61763000), Vector2(1138.49572754, 164.81387329), Vector2(1235.49572754, 351.58374023)])

static func outer_top() -> PackedVector2Array:
	return PackedVector2Array([Vector2(1348.00000000, 440.00000000), Vector2(1336.00000000, 600.00000000), Vector2(1250.00000000, 774.00000000), Vector2(1104.21765137, 864.47131348), Vector2(932.09753418, 917.72998047), Vector2(813.21801758, 928.67346191), Vector2(716.94738770, 894.38372803), Vector2(610.46636963, 876.87396240), Vector2(470.43637085, 903.13848877), Vector2(410.65625000, 841.05493164), Vector2(368.19299316, 819.56750488), Vector2(367.99749756, 819.46856689), Vector2(308.52682495, 810.48315430), Vector2(228.30131531, 755.03588867), Vector2(170.68486023, 581.39825439), Vector2(158.00000000, 430.00000000), Vector2(224.00000000, 306.00000000), Vector2(289.56442261, 149.49288940), Vector2(346.45162964, 80.18376160), Vector2(425.94775391, 45.89397812), Vector2(536.80474854, 6.49720526), Vector2(674.64672852, 10.87461853), Vector2(770.18792725, 0.00000000), Vector2(913.13519287, 5.03805876), Vector2(1094.00708008, 32.03213882), Vector2(1231.11975098, 148.03373718), Vector2(1306.00000000, 300.00000000)])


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
