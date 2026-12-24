extends RefCounted
## Read-only sprite measurements. No texture or logical position changes.
static var _image: Image
static var _texture_id := 0
static var _poses := {}

static func pose(texture: Texture2D, column: int, frame: int) -> Dictionary:
	var id := texture.get_instance_id()
	if not _poses.has(id): _poses[id] = {}
	var sheet: Dictionary = _poses[id]
	var key := Vector2i(column,frame)
	if sheet.has(key): return sheet[key]
	if _texture_id!=id:
		_texture_id=id
		_image=texture.get_image()
	var cell := Vector2i(texture.get_size()/Vector2(4,2))
	var origin := Vector2i(column*cell.x,frame*cell.y)
	var bottom := int(cell.y*0.90)
	for y in range(cell.y-1,int(cell.y*0.55),-1):
		var solid := 0
		for x in range(cell.x):
			if _image.get_pixel(origin.x+x,origin.y+y).a>=0.70: solid+=1
		if solid>=maxi(3,int(cell.x*0.01)):
			bottom=y
			break
	var left := cell.x
	var right := 0
	for y in range(maxi(0,bottom-8),bottom+1):
		for x in range(cell.x):
			if _image.get_pixel(origin.x+x,origin.y+y).a<0.70: continue
			left=mini(left,x)
			right=maxi(right,x)
	if left>right:
		left=int(cell.x*0.40)
		right=int(cell.x*0.60)
	var result := {"anchor":float(bottom+1)/cell.y,"toe_x":float(left+right+1)*0.5/cell.x-0.5,"toe_width":float(right-left+1)/cell.x}
	sheet[key]=result
	return result

static func shadow(canvas: CanvasItem, feet: Vector2, scale: float, pose_data: Dictionary, opacity: float) -> void:
	if not canvas.get_viewport_rect().grow(20.0*scale).has_point(feet): return
	var toe := feet+Vector2(float(pose_data.toe_x)*62.0*scale,-0.15*scale)
	# Broad, faint falloff plus a compact occlusion directly under the sole.
	for layer in range(2):
		var center := feet if layer==0 else toe
		var radius := Vector2(11.0,3.0)*scale if layer==0 else Vector2(maxf(2.8,float(pose_data.toe_width)*62.0*0.58),1.0)*scale
		var ink := Color(0.065,0.035,0.020,(0.18 if layer==0 else 0.38)*opacity)
		canvas.draw_mesh(preload("res://scripts/cave_visual_style.gd").contact_mesh(),null,Transform2D(Vector2(radius.x,0),Vector2(0,radius.y),center),ink)
