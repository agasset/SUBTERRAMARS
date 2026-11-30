extends SceneTree
func _initialize() -> void:
	var left := PackedVector2Array([Vector2(0,-12),Vector2(30,-12),Vector2(60,-12)])
	var right := PackedVector2Array([Vector2(0,12),Vector2(30,12),Vector2(60,12)])
	var cover := preload("res://scripts/covered_gallery.gd").geometry(left,right,5.0,134050)
	cover["origin"]=Vector2(200,250)
	var game := {"current_level":1,"world":{"seed":134050,"cell_size":10.0,"grid_size":Vector2i(80,60)},"_campaign_visible_gallery_covers":[cover]}
	var before := hash(game)
	var padding: int=preload("res://scripts/cave_lighting.gd").MASK_PADDING
	var padded := Vector2i(80,60)+Vector2i.ONE*padding*2
	var bytes := PackedByteArray()
	bytes.resize(padded.x*padded.y)
	var lighting := preload("res://scripts/cave_lighting.gd").new()
	lighting._clear_campaign_gallery_cover_fog(game,bytes,padded)
	# Roof crest projects well above the floor strip. The unknown far route
	# and distant rooms must retain zero visibility in this presentation mask.
	var crest: Vector3 = cover.outer_rings[1][6]
	var projected: Vector2 = cover.origin+Vector2(crest.x,crest.z-crest.y*0.8216446921/0.57)
	var cell := Vector2i((projected/10.0).floor())+Vector2i.ONE*padding
	assert(bytes[cell.y*padded.x+cell.x]==255)
	assert(bytes[(25+padding)*padded.x+50+padding]==0)
	assert(bytes[(5+padding)*padded.x+5+padding]==0)
	assert(before==hash(game))
	lighting.free()
	print("GALLERY_COVER_MASK_OK: known roof crest visible, distant unknown route stays hidden, world data untouched")
	quit()
