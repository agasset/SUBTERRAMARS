extends RefCounted

# Atlas coordinates in a 320-unit cell, with the ground directly under the boots.
const SUIT = preload("res://assets/sprites/explorador_pixel_art_equipat.png")
const ARM = preload("res://assets/sprites/explorador_animacio_escaner.png")
const GEAR = preload("res://assets/ui/equip_pixel_art_detall.png")
const ORIGIN := Vector2(160,287)
const UNIT := 62.0 / 320.0
const STEP_WALK := 6.0
const STEP_RUN := 11.47

var phase := 0.0 # one turn for a left/right pair
var weight := 0.0
var sprint := 0.0
var distance := 0.0
var muzzle := Vector2.ZERO

func tick(delta: float, running: bool) -> void:
	var active := distance > 0.0001
	weight = move_toward(weight,1.0 if active else 0.0,delta*(8.0 if active else 6.0))
	sprint = move_toward(sprint,1.0 if running and active else 0.0,delta*4.5)
	distance = 0.0

func stride() -> float:
	return lerpf(STEP_WALK,STEP_RUN,sprint)

func advance(length: float) -> void:
	phase = fposmod(phase+PI*length/stride(),TAU)
	distance += length

# Rigid pieces cut from the existing suit, using the same joint locations
# for both sides. Texture coordinates remain independent of game zoom.
static func _piece(canvas: CanvasItem, atlas: Texture2D, cell: Vector2, points: PackedVector2Array, tint: Color) -> void:
	var uv := PackedVector2Array()
	for p in points: uv.append((cell+p/320.0)/Vector2(4,2))
	canvas.draw_polygon(points,PackedColorArray([tint]),uv,atlas)

static func _bone(start: Vector2, end: Vector2, origin: Vector2, length: float) -> Transform2D:
	var along := (end-start)/length
	var across := Vector2(along.y,-along.x).normalized()
	return Transform2D(across,along,start-across*origin.x-along*origin.y)

# Ground ankle in atlas coordinates, vertical travel, and swing phase.
func boot_support(rear: bool, near: bool, facing: Vector2) -> Vector4:
	return _support_at(phase,rear,near,facing)

func _support_at(angle: float, rear: bool, near: bool, facing: Vector2) -> Vector4:
	var t := fposmod(angle/PI+(0.0 if near else 1.0),2.0)
	var swing := maxf(0,t-1.0)
	var lift := sin(swing*PI)
	# Support travels backwards at floor speed; the free boot passes the
	# supporting knee, then straightens for heel contact.
	var reach := 0.5-t if t<1.0 else smoothstep(0.0,1.0,swing)-0.5
	var lane := (-1.0 if near else 1.0)*(-1.0 if rear else 1.0)
	var ankle := Vector2(158+lane*18,265 if near else 250)
	var step := Vector2(absf(facing.x),facing.y*0.35)*stride()/(0.28*UNIT)
	ankle += step*reach*weight*lerpf(0.86,0.56,sprint)
	return Vector4(ankle.x,ankle.y,lift*lerpf(17,26,sprint)*weight,swing)

func _sole_offset(support: Vector4, facing: Vector2) -> Vector2:
	var mirror := Vector2(-1.0 if facing.x < 0 else 1.0,1.0)
	return (Vector2(support.x+3.0,support.y+22.0)-ORIGIN)*mirror*UNIT

# Sample the instant of touchdown, even when a frame spans multiple steps.
func landing_offset(near: bool, facing: Vector2) -> Vector2:
	return _sole_offset(_support_at(0.0 if near else PI,facing.y < 0,near,facing),facing)

func _boot_pitch(swing: float) -> float:
	return (0.42*sin(swing*TAU)-0.18*sin(swing*PI))*weight

func draw_boot_shadows(canvas: CanvasItem, feet: Vector2, scale: float, facing: Vector2, opacity: float) -> void:
	var fan := preload("res://scripts/cave_visual_style.gd").contact_mesh()
	var mirror := -1.0 if facing.x < 0 else 1.0
	for near in [false,true]:
		var support := boot_support(facing.y < 0,near,facing)
		var center := feet+_sole_offset(support,facing)*scale
		var pitch := _boot_pitch(support.w)
		# Project the rotated sole onto the floor, keeping the penumbra below the raised boot.
		center.x -= mirror * sin(pitch) * 22.0 * UNIT * scale
		var air := smoothstep(0.0,20.0,support.z)
		var radius := Vector2(10.0+2.0*air,3.8+1.6*air)*scale
		var ink := Color(0.054,0.029,0.023,lerpf(0.46,0.08,air)*opacity)
		canvas.draw_mesh(fan,null,Transform2D(Vector2.RIGHT*radius.x,Vector2.DOWN*radius.y,center),ink)
		# The heel and toe leave the ground at different times during a stride.
		for end: float in [-1.0,1.0]:
			var height := support.z - end*16.0*sin(pitch)
			var contact := 1.0-smoothstep(0.0,9.0,height)
			if contact <= 0.0: continue
			var sole := center + Vector2(mirror*end*2.7,0.18)*scale
			var axes := Transform2D(Vector2.RIGHT*5.2*scale,Vector2.DOWN*1.95*scale,sole)
			canvas.draw_mesh(fan,null,axes,Color(0.027,0.014,0.011,0.74*contact*opacity))

func _leg(canvas: CanvasItem, base: Transform2D, rear: bool, near: bool, facing: Vector2, bob: Vector2, tint: Color) -> void:
	var support := boot_support(rear,near,facing)
	var swing := support.w
	var lift := sin(swing*PI)
	var lane := (-1.0 if near else 1.0)*(-1.0 if rear else 1.0)
	var hip := Vector2(160+lane*15,187)+bob
	var ankle := Vector2(support.x,support.y-support.z)
	var axis := ankle-hip
	var knee := hip+axis*0.53
	var bend := sqrt(maxf(0,44.0*44.0-axis.length_squared()*0.25))
	knee += Vector2(axis.y,-axis.x).normalized()*minf(24,bend)*weight*(0.2+0.8*lift)
	var ink := tint if near else tint*Color(0.61,0.63,0.69)
	canvas.draw_set_transform_matrix(base)
	canvas.draw_line(hip,knee,Color("14111c")*ink,39)
	canvas.draw_line(knee,ankle,Color("14111c")*ink,39)
	canvas.draw_circle(knee,20,Color("14111c")*ink)
	canvas.draw_circle(ankle,17,Color("14111c")*ink)
	# Overlap the cuff, shin and knee so the suit stays closed at full flexion.
	var foot := Transform2D(_boot_pitch(swing),ankle)
	foot.origin -= foot.basis_xform(Vector2(143,265))
	canvas.draw_set_transform_matrix(base*foot)
	_piece(canvas,ARM,Vector2(0,1),[Vector2(128,255),Vector2(156,255),Vector2(161,262),Vector2(174,270),Vector2(176,290),Vector2(115,290),Vector2(115,263)],ink)
	canvas.draw_set_transform_matrix(base*_bone(knee,ankle,Vector2(144,230),35))
	_piece(canvas,ARM,Vector2(0,1),[Vector2(129,225),Vector2(157,225),Vector2(162,238),Vector2(159,258),Vector2(153,263),Vector2(131,263),Vector2(124,256),Vector2(125,238)],ink)
	canvas.draw_set_transform_matrix(base*_bone(hip,knee,Vector2(148,188),42))
	_piece(canvas,ARM,Vector2(0,1),[Vector2(140,173),Vector2(169,177),Vector2(169,212),Vector2(163,232),Vector2(151,236),Vector2(127,232),Vector2(128,210),Vector2(140,204)],ink)

func torso_offset(rear: bool, recoil: float, breath: float) -> Vector2:
	var rise := sin(phase)*sin(phase)*lerpf(5,9,sprint)
	var sway := sin(phase)*2.6*(-1.0 if rear else 1.0)
	return Vector2((sway+3*sprint)*weight-7*recoil,(3-rise)*weight+recoil*2-sin(breath)*2.5*(1-weight))

func draw(canvas: CanvasItem, feet: Vector2, scale: float, facing: Vector2, tint: Color, breath: float, shot: float, target: Vector2) -> void:
	var rear := facing.y<0
	var sign_x := 1.0 if facing.x>=0 else -1.0
	var base := Transform2D(Vector2(sign_x,0)*UNIT*scale,Vector2.DOWN*UNIT*scale,feet)
	base.origin -= base.basis_xform(ORIGIN)
	var firing := shot>=0
	var recoil := kick(shot)
	var bob := torso_offset(rear,recoil,breath)
	_leg(canvas,base,rear,false,facing,bob,tint)
	_leg(canvas,base,rear,true,facing,bob,tint)
	var body := base.translated_local(bob)
	canvas.draw_set_transform_matrix(body)
	var cell := Vector2(3 if rear else 0,1 if firing else 0)
	if firing:
		var cut := 250.0 if rear else 226.0
		_piece(canvas,ARM,cell,[Vector2(20,10),Vector2(cut,10),Vector2(cut,109),Vector2(cut-9,121),Vector2(238,127),Vector2(238,171),Vector2(198,180),Vector2(191,196),Vector2(129,201),Vector2(104,217),Vector2(20,217)],tint)
		_gun(canvas,body,target,rear,shot,tint)
	elif rear:
		_piece(canvas,SUIT,cell,[Vector2(40,15),Vector2(290,15),Vector2(290,189),Vector2(200,190),Vector2(190,224),Vector2(175,225),Vector2(158,201),Vector2(129,204),Vector2(99,191),Vector2(40,191)],tint)
	else:
		_piece(canvas,SUIT,cell,[Vector2(40,15),Vector2(290,15),Vector2(290,180),Vector2(199,180),Vector2(174,190),Vector2(168,211),Vector2(155,215),Vector2(146,229),Vector2(131,226),Vector2(108,210),Vector2(40,210)],tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)

static func kick(elapsed: float) -> float:
	if elapsed<0: return 0
	return smoothstep(0.08,0.115,elapsed)*(1.0-smoothstep(0.115,0.28,elapsed))

func _gun(canvas: CanvasItem, body: Transform2D, target: Vector2, rear: bool, elapsed: float, tint: Color) -> void:
	var wrist := Vector2(246,134) if rear else Vector2(239,135)
	var aim := body.affine_inverse()*target-wrist
	var angle := clampf(atan2(aim.y+16,maxf(12,aim.x)),-1.05,1.05)
	var ready := smoothstep(0,0.085,elapsed)*(1.0-smoothstep(0.28,0.42,elapsed))
	angle = lerpf(0.68,angle,ready)-0.14*kick(elapsed)
	var barrel := body*Transform2D(angle,wrist)
	# The inventory projector points left. Rotate its bore onto the sight line.
	var local := Transform2D(0.245,Vector2.ZERO).scaled_local(Vector2(-0.36,0.36))
	local.origin = -local.basis_xform(Vector2(235,195))
	var gun := barrel*local
	canvas.draw_set_transform_matrix(gun)
	var size := GEAR.get_size()/4.0
	canvas.draw_texture_rect_region(GEAR,Rect2(Vector2.ZERO,Vector2(320,320)),Rect2(Vector2(size.x*2,0),size),tint)
	muzzle = gun*Vector2(47,148)
	canvas.draw_set_transform_matrix(body)
	var x := 240 if rear else 232
	_piece(canvas,ARM,Vector2(3 if rear else 0,1),[Vector2(x-8,127),Vector2(x+18,125),Vector2(x+18,142),Vector2(x+5,150),Vector2(x-8,148)],tint)
