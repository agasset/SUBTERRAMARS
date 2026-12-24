extends SceneTree
const Harness = preload("res://scripts/organism_preview.gd")
class Probe extends Harness.PreviewGame:
	var sample:=false
	var sizes:=[]
	func _draw():
		super._draw()
		if not sample:return
		for i in 5:
			_draw_object_sand(unit_position+Vector2(i*7,0),18.0)
		sizes.append(_object_sand_cache.size())
func _initialize():
	run.call_deferred()
func run():
	var g:=Probe.new()
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g._p81_enabled=false
	assert(await g._new_world(731905))
	g.ui_root.hide()
	g._object_sand_cache.clear()
	for i in 509:g._object_sand_cache[str(i)]=null
	g.sample=true
	for i in 2:
		g.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
	print("SAND ",g.sizes)
	var ok:bool=g.sizes[0]==514 and g.sizes[1]==5
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	g.queue_free()
	await process_frame
	await process_frame
	quit(0 if ok else 1)
