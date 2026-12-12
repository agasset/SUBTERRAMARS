extends Node2D
const ENDPOINT = preload("res://scripts/p06_gallery_endpoint_v3558.gd")
const G01 = preload("res://assets/biomes/oxidized/galleries/G01_horizontal_open.png")
var gallery: Node2D
var a
var b
var bounds: Rect2

func setup(tex: Texture2D, mask: Texture2D, floor_tex: Texture2D, profile: ImageTexture, calibrated: Array[PackedVector2Array]) -> void:
	gallery=Node2D.new()
	add_child(gallery)
	for layer_name in ["back","floor","front"]:
		var layer := Sprite2D.new()
		layer.texture=load("res://assets/biomes/oxidized/galleries/G01_horizontal_"+layer_name+".png") as Texture2D
		layer.centered=false
		gallery.add_child(layer)
	gallery.scale=Vector2.ONE*2.0
	a=ENDPOINT.new()
	b=ENDPOINT.new()
	add_child(a)
	add_child(b)
	a.setup(tex,mask,floor_tex,profile,calibrated)
	b.setup(tex,mask,floor_tex,profile,calibrated)
	configure(false)

func configure(diagnostic: bool) -> void:
	a.configure(0.0,150.0,180.0,diagnostic)
	b.configure(180.0,150.0,180.0,diagnostic)
	var left: Vector2=a.threshold
	var right: Vector2=b.threshold
	gallery.position=Vector2(left.x-180.0,left.y-558.0)
	b.position=Vector2(gallery.position.x+float(G01.get_width())*2.0-180.0-right.x,left.y-right.y)
	var module_size: Vector2=G01.get_size()*2.0
	a.set_module_art(G01,gallery.position-a.position,module_size)
	b.set_module_art(G01,gallery.position-b.position,module_size)
	bounds=Rect2(Vector2.ZERO,Vector2(1536,1024)).merge(Rect2(b.position,Vector2(1536,1024)))
