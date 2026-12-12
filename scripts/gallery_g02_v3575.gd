extends Node2D
# G02 prototype: original P06 rock fragments, independent left/right walls.
const LEFT = preload("res://assets/biomes/oxidized/galleries/G02_vertical_left.png")
const RIGHT = preload("res://assets/biomes/oxidized/galleries/G02_vertical_right.png")
var left_wall := Node2D.new()
var right_wall := Node2D.new()

func _ready() -> void:
	add_child(left_wall)
	add_child(right_wall)

func configure(start: Vector2, finish: Vector2, width_px: float, left_on: bool, right_on: bool) -> void:
	var a: Vector2 = start
	var b: Vector2 = finish
	if a.y > b.y:
		a = finish
		b = start
	var delta: Vector2 = b-a
	if absf(delta.y)<1.0:
		hide()
		return
	show()
	var normal: Vector2 = Vector2(delta.y,-delta.x).normalized()
	_build_wall(left_wall, LEFT, a-normal*width_px*0.5, b-normal*width_px*0.5, true)
	_build_wall(right_wall, RIGHT, a+normal*width_px*0.5, b+normal*width_px*0.5, false)
	left_wall.visible=left_on
	right_wall.visible=right_on

func _build_wall(layer: Node2D, tex: Texture2D, a: Vector2, b: Vector2, left: bool) -> void:
	for child in layer.get_children():
		layer.remove_child(child)
		child.queue_free()
	var length: float = a.distance_to(b)
	var step: float = 300.0
	var count: int = maxi(1,ceili(length/step))
	for i in range(count):
		var distance: float = float(i)*step
		var point: Vector2 = a.lerp(b,clampf(distance/length,0.0,1.0))
		var available: float = minf(float(tex.get_height()),length-distance)
		if available<=0.0:
			continue
		var sprite := Sprite2D.new()
		sprite.texture=tex
		sprite.centered=false
		sprite.region_enabled=true
		sprite.region_rect=Rect2(0,0,float(tex.get_width()),available)
		sprite.position=point+Vector2(-float(tex.get_width())+12.0 if left else -12.0,0)
		layer.add_child(sprite)
