extends "res://scripts/test_gallery_dynamic_v3580.gd"
# Adapter: original V35.80 renderer, no standalone laboratory UI.
func _ready() -> void:
	mesh = Node2D.new()
	add_child(mesh)
	diag = Node2D.new()
	add_child(diag)
	status = Label.new()
	status.hide()
	add_child(status)
	art_material = ShaderMaterial.new()
	art_material.shader = ART_SHADER
	art_quad = Polygon2D.new()
	art_quad.material = art_material
	mesh.add_child(art_quad)

func connect_points(a: Vector2, b: Vector2, w: float, h: float, visible_layers: Array[bool]) -> void:
	var delta: Vector2 = b-a
	position = (a+b)*0.5
	values = {"angle":fposmod(rad_to_deg(delta.angle()),360.0),"slope":0.0,"width":w,"length":maxf(delta.length(),1.0),"height":h}
	layers = visible_layers.duplicate()
	_rebuild()

# Parent laboratory receives all input.
func _input(_event: InputEvent) -> void:
	pass
func _unhandled_input(_event: InputEvent) -> void:
	pass
