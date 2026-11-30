extends SceneTree
class ProceduralRoom:
	extends Node
	const V169_PROCEDURAL_ROOMS_TEST=true
	var art_requests:=0
	func _v44_art_record(_cave: Dictionary) -> Dictionary:
		art_requests+=1
		return {}
func _initialize() -> void:
	var lighting:=preload("res://scripts/cave_lighting.gd").new()
	var game:=ProceduralRoom.new()
	var bytes:=PackedByteArray([0,255,0,255])
	var original:=bytes.duplicate()
	for complete in [false,true]:
		assert(not lighting._v138_reveal_room_art(game,{},bytes,Vector2i(2,2),complete))
	assert(game.art_requests==0 and bytes==original)
	lighting.free()
	game.free()
	print("PROCEDURAL_ROOM_FOG_OK legacy PNG silhouettes never enter procedural room masks; no discovery mutation")
	quit()
