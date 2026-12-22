extends RefCounted

const Memory := preload("res://scripts/mission_memory.gd")
# Mouth centre, half width and slope in source pixels. The two aliens use
# their original 1254 px canvas, the crew use 512 px portrait tiles.
const MOUTHS := [
	Vector4(218,247,34,-0.06),Vector4(313,255,32,0.10),Vector4(301,260,32,0.09),
	Vector4(332,265,32,0.19),Vector4(282,243,33,0.07),Vector4(310,265,29,0.10),
	Vector4(463,699,48,-0.06),Vector4(641,618,46,-0.16)]
const SLOPES := [[-0.18,-0.10],[0.15,0.17],[0.11,0.13],[0.18,0.22],
	[0.09,0.19],[0.19,0.12],[0.86,-0.53],[0.22,-0.61]]
const LIDS := [["99553c","c57c52"],["d58254","94452f"],["db9157","a9643b"],
	["9d4929","703323"],["c57948","8c4a2d"],["de8858","ae573e"],
	["517464","477569"],["7eaa7a","528977"]]
const ALIEN_EYES := [
	[Vector4(357,542,44,36),Vector4(612,525,93,43)],
	[Vector4(459,476,116,71),Vector4(751,448,67,62)]]

static func blink(id: int, time: float) -> float:
	var period := 3.62 + fmod(id*0.71,1.57)
	var t := fmod(time+id*1.93,period)
	if id>=6: t *= 0.63
	return smoothstep(0.0,0.096,t)-smoothstep(0.13,0.283,t)

# Approximate vowel shapes until recordings are available. Punctuation
# holds the neutral pose longer than spaces. Keep the shot edges silent.
static func speech(line: String, t: float) -> Vector2:
	if t<0.72 or t>9.15: return Vector2.ZERO
	var duration := minf(8.42,0.099*line.length())
	if t>=0.72+duration: return Vector2.ZERO
	var units := float(line.length())
	for mark in [".",",","?","!","…"]: units += line.count(mark)*3
	var cursor := (t-0.72)*units/duration
	var pose := Vector2.ZERO
	for c in line:
		if cursor < -1.0: break
		var amount := 0.0
		if c in "aàAÀ": amount = 1.0
		elif c in "eèéEÈÉoòóOÒÓ": amount = 0.76
		elif c in "iíïIÍuúüUÚ": amount = 0.48
		elif c in "lrstnçLRSNT": amount = 0.23
		var opening := amount*(1.0-smoothstep(0.05,1.52,absf(cursor-0.5)))
		if opening>pose.x: pose = Vector2(opening,0.67 if c in "oòóOÒÓuúüUÚ" else 1.0)
		cursor -= 4.0 if c in ".,?!…" else 1.0
	return pose

static func animate(canvas: Control, frame: Rect2, id: int, time: float, pose: Vector2) -> void:
	var scale := frame.size.x/(1254.0 if id>=6 else 512.0)
	var shut := blink(id,time)
	var eyes: Array = Memory.EYES[id] if id<6 else ALIEN_EYES[id-6]
	for side in 2:
		var eye: Vector4 = eyes[side]
		var center := frame.position+Vector2(eye.x,eye.y)*scale
		var radius := Vector2(eye.z,eye.w)*scale
		var slope: float = SLOPES[id][side]
		if shut>0.055:
			_lid(canvas,center,radius,slope,Color(LIDS[id][side]),shut)
		elif id>=6:
			var shine := center+radius*Vector2(-0.2,-0.22)
			canvas.draw_circle(shine,maxf(1,scale*5),Color(1,0.94,0.72,0.45+0.35*sin(time*2.7)))
	if pose.x>0.04:
		var mouth: Vector4 = MOUTHS[id]
		_speak(canvas,frame.position+Vector2(mouth.x,mouth.y)*scale,mouth.z*scale,mouth.w,pose,id==6)

static func _lid(canvas: Control, center: Vector2, r: Vector2, slope: float, skin: Color, shut: float) -> void:
	var rim := PackedVector2Array()
	var upper := PackedVector2Array()
	var lower := PackedVector2Array()
	var base := PackedVector2Array()
	var colors := PackedColorArray()
	for j in 25:
		var x := j/12.0-1.0
		var point := center+Vector2(x*r.x,x*r.x*slope)
		var gap := r.y*pow(maxf(0,1.0-x*x),0.84)
		var a := point-Vector2.DOWN*gap*1.16
		var b := point+Vector2.DOWN*gap*1.23
		var join := point+Vector2.DOWN*gap*0.52
		upper.append(a.lerp(join,shut))
		lower.append(b.lerp(join,shut))
		base.append(b)
		rim.append(a)
		colors.append(skin.darkened(0.35*x*x))
	var previous := rim
	var shadow := [0.58,0.28,0.04,0.0,0.14,0.46]
	for k in range(1,6):
		var row := PackedVector2Array()
		for j in 25: row.append(rim[j].lerp(upper[j],k/5.0))
		for j in 24:
			var c := colors[j]
			var top := c.darkened(shadow[k-1])
			var bottom := c.darkened(shadow[k])
			_strip(canvas,previous,row,j,top,bottom)
		previous = row
	for j in 24:
		_strip(canvas,lower,base,j,colors[j].darkened(0.34),colors[j].darkened(0.12))
	canvas.draw_polyline(upper,Color("22171e"),maxf(1.3,r.y*0.31))

# The rows share their endpoints at both corners of the eye.
static func _strip(canvas: Control, a: PackedVector2Array, b: PackedVector2Array, j: int, top: Color, bottom: Color) -> void:
	if j==0:
		canvas.draw_primitive(PackedVector2Array([a[0],a[1],b[1]]),PackedColorArray([top,top,bottom]),PackedVector2Array())
	elif j==a.size()-2:
		canvas.draw_primitive(PackedVector2Array([a[j],a[j+1],b[j]]),PackedColorArray([top,top,bottom]),PackedVector2Array())
	else:
		canvas.draw_primitive(PackedVector2Array([a[j],a[j+1],b[j+1],b[j]]),PackedColorArray([top,top,bottom,bottom]),PackedVector2Array())

static func _speak(canvas: Control, center: Vector2, width: float, slope: float, pose: Vector2, alien: bool) -> void:
	var height := width*pose.x*0.43
	var upper := PackedVector2Array()
	var lower := PackedVector2Array()
	for j in 13:
		var x := j/6.0-1.0
		var p := center+Vector2(1,slope)*width*x*pose.y
		var curve := 1.0-x*x
		upper.append(p-Vector2.DOWN*height*curve*0.22)
		lower.append(p+Vector2.DOWN*height*curve)
	lower.reverse()
	canvas.draw_colored_polygon(upper+lower,Color("210f18"))
	if height>1.3:
		canvas.draw_polyline(upper.slice(3,10),Color("e0b397") if not alien else Color("98af89"),height*0.23)
		canvas.draw_polyline(lower.slice(3,10),Color("a64b45"),height*0.32)
