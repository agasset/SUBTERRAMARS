extends RefCounted

# Display capitals based on the angular SUBTERRA: MARS wordmark.
# Coordinates in a 16-unit cap height. Each path is a solid contour,
# with a slash separating the internal cut-outs.
const GLYPHS := {
	"A": "0,16 7,0 11,0 18,16 14,16 12.5,12 6,12 7.5,9 11,9 9,4 3.8,16",
	"B": "0,0 12,0 15,3 15,6 13,8 15,10 15,13 12,16 1,16 1,5 4.5,5 4.5,6.6 10.5,6.6 11.6,5.5 11.6,4.2 10.5,3.2 3,3.2 / 4.5,9.5 10.5,9.5 11.6,10.6 11.6,11.8 10.5,12.9 4.5,12.9",
	"C": "3,0 15,0 12,3.3 4.8,3.3 3.5,4.6 3.5,11.5 4.8,12.8 15,12.8 12,16 3,16 0,13 0,3",
	"D": "0,0 12,0 16,4 16,12 12,16 1,16 1,4.5 4.5,4.5 4.5,12.8 10.4,12.8 12.5,10.7 12.5,5.3 10.4,3.2 3,3.2",
	"E": "3,0 15,0 12,3.2 4.7,3.2 3.5,4.4 3.5,6.4 13.5,6.4 11,9.5 3.5,9.5 3.5,11.6 4.7,12.8 15,12.8 12,16 3,16 0,13 0,3",
	"F": "3,0 15,0 12,3.2 4.8,3.2 3.5,4.5 3.5,7 13,7 10,10.2 3.5,10.2 3.5,16 0,16 0,3",
	"G": "3,0 16,0 13,3.2 4.7,3.2 3.5,4.4 3.5,11.6 4.7,12.8 11,12.8 12.4,11.4 12.4,9.7 7,9.7 9.4,6.6 16,6.6 16,13 13,16 3,16 0,13 0,3",
	"H": "0,0 3.5,0 3.5,6.4 11.5,6.4 11.5,0 15,0 15,16 11.5,16 11.5,9.6 3.5,9.6 3.5,16 0,16",
	"I": "0,0 4,0 4,16 0,16",
	"J": "8,0 12,0 12,13 9,16 0,16 0,12.8 7,12.8 8,11.8",
	"K": "0,0 3.5,0 3.5,6.5 6,6.5 11.5,0 16,0 9,8 16,16 11.4,16 6,9.6 3.5,9.6 3.5,16 0,16",
	"L": "0,0 3.5,0 3.5,12.8 14,12.8 11,16 0,16",
	"M": "0,0 5,0 10,7 15,0 20,0 20,16 16.4,16 16.4,5.2 10,13 3.6,5.2 3.6,14 0,17",
	"N": "0,0 3.8,0 12.5,10.5 12.5,0 16,0 16,16 12.2,16 3.5,5.5 3.5,16 0,16",
	"O": "3,0 13,0 16,3 16,13 13,16 3,16 0,13 0,3 / 4.8,3.2 11.2,3.2 12.5,4.5 12.5,11.5 11.2,12.8 4.8,12.8 3.5,11.5 3.5,4.5",
	"P": "0,0 12,0 15,3 15,7.5 12,10.5 4.5,10.5 4.5,16 1,16 1,4.4 4.5,4.4 4.5,7.3 10.6,7.3 11.6,6.3 11.6,4.2 10.6,3.2 3,3.2",
	"Q": "3,0 13,0 16,3 16,12 14.5,13.5 17,16.5 12.5,16.5 12,16 3,16 0,13 0,3 / 4.8,3.2 11.2,3.2 12.5,4.5 12.5,11.0 11,9.5 7,9.5 9.7,12.8 4.8,12.8 3.5,11.5 3.5,4.5",
	"R": "0,0 13,0 16,3 16,7 13,10 11.3,10 17,16 12,16 6.7,10 4.5,10 4.5,16 1,16 1,4.3 4.5,4.3 4.5,7 11.4,7 12.5,5.9 12.5,4.3 11.4,3.2 2,3.2",
	"S": "3,0 17,0 14,3.2 5,3.2 3.8,4.4 3.8,5.4 5,6.5 13.5,6.5 16.5,9.5 16.5,13 13.5,16 0,16 3.2,12.8 11.9,12.8 13,11.7 13,10.6 11.9,9.5 3,9.5 0,6.5 0,3",
	"T": "0,0 17,0 14.4,3.2 10.3,3.2 10.3,16 6.7,16 6.7,3.2 2,3.2",
	"U": "0,2 3.5,0 3.5,11.5 4.8,12.8 11.2,12.8 12.5,11.5 12.5,0 16,0 16,13 13,16 3,16 0,13",
	"V": "0,0 4,0 9,11.5 14,0 18,0 11,16 7,16",
	"W": "0,0 4,0 6,10 10,4 14,10 16,0 20,0 16,16 13,16 10,11 7,16 4,16",
	"X": "0,0 4.5,0 8.5,5.4 12.5,0 17,0 10.8,8 17,16 12.5,16 8.5,10.6 4.5,16 0,16 6.2,8",
	"Y": "0,0 4.5,0 8.5,6 12.5,0 17,0 10.3,9.5 10.3,16 6.7,16 6.7,9.5",
	"Z": "0,0 16,0 16,3 5.5,12.8 16,12.8 13,16 0,16 0,13 10.5,3.2 2,3.2",
	"·": "0,6 3,6 3,10 0,10",
	"’": "0,0 4,0 2,5 0,5",
	"-": "0,6 8,6 8,9 0,9",
	"↶": "0,8 7,1 7,5 13,5 17,9 17,15 13.5,15 13.5,10.5 11.5,8.5 7,8.5 7,14",
	"✓": "0,8 2.5,5.5 6,9 14,1 16.5,3.5 6,14",
	"‹": "0,8 7,1 10,1 4,8 10,15 7,15",
	"›": "10,8 3,1 0,1 6,8 0,15 3,15",
	"0": "3,0 11,0 14,3 14,13 11,16 3,16 0,13 0,3 / 4.5,3 9.5,3 10.5,4 10.5,12 9.5,13 4.5,13 3.5,12 3.5,4",
	"1": "1,4 6,0 10,0 10,16 6,16 6,4 1,7",
	"2": "0,0 11,0 14,3 14,7 11,10 4,10 3.5,10.5 3.5,13 14,13 14,16 0,16 0,9.5 2.5,7 9.5,7 10.5,6 10.5,4 9.5,3 2,3",
	"3": "0,0 11,0 14,3 14,6 12,8 14,10 14,13 11,16 0,16 2,13 9.5,13 10.5,12 10.5,10.5 9.5,9.5 4,9.5 4,6.5 9.5,6.5 10.5,5.5 10.5,4 9.5,3 2,3",
	"4": "0,0 3.5,0 3.5,8 9,8 9,2 12.5,2 12.5,8 15,8 15,11 12.5,11 12.5,16 9,16 9,11 0,11",
	"5": "0,0 14,0 12,3 3.5,3 3.5,6.5 11,6.5 14,9.5 14,13 11,16 0,16 2,13 9.5,13 10.5,12 10.5,10.5 9.5,9.5 0,9.5",
	"6": "3,0 14,0 12,3 4.5,3 3.5,4 3.5,6.5 11,6.5 14,9.5 14,13 11,16 3,16 0,13 0,3 / 3.5,9.5 9.5,9.5 10.5,10.5 10.5,12 9.5,13 4.5,13 3.5,12",
	"7": "0,0 14,0 14,3 7,16 3,16 10,3 0,3",
	"8": "3,0 11,0 14,3 14,6 12,8 14,10 14,13 11,16 3,16 0,13 0,10 2,8 0,6 0,3 / 4,3 10,3 10.5,3.5 10.5,6 10,6.5 4,6.5 3.5,6 3.5,3.5 / 4,9.5 10,9.5 10.5,10 10.5,12.5 10,13 4,13 3.5,12.5 3.5,10",
	"9": "3,0 11,0 14,3 14,13 11,16 0,16 2,13 9.5,13 10.5,12 10.5,9.5 3,9.5 0,6.5 0,3 / 4.5,3 9.5,3 10.5,4 10.5,6.5 4.5,6.5 3.5,5.5 3.5,4",
	"+": "0,6.5 5,6.5 5,1.5 8,1.5 8,6.5 13,6.5 13,9.5 8,9.5 8,14.5 5,14.5 5,9.5 0,9.5",
	"/": "0,17 8,0 11,0 3,17",
	".": "0,12.5 3.5,12.5 3.5,16 0,16",
	",": "0,12 4,12 2,17 0,17",
	"→": "0,6.5 10,6.5 6,2 10,2 16,8 10,14 6,14 10,9.5 0,9.5",
	"↑": "0,7 6.5,0 13,7 9,7 8,6 8,16 5,16 5,6 4,7",
	"↓": "0,9 4,9 5,10 5,0 8,0 8,10 9,9 13,9 6.5,16",
	"Ⅱ": "0,0 4,0 4,16 0,16 | 8,0 12,0 12,16 8,16",
	"★": "9,0 11.5,5 18,6 13.5,10 14.5,16 9,13 3.5,16 4.5,10 0,6 6.5,5",
	"☆": "9,0 11.5,5 18,6 13.5,10 14.5,16 9,13 3.5,16 4.5,10 0,6 6.5,5 / 9,4 10.5,7 14,7 11,10 12,13 9,11 6,13 7,10 4,7 7.5,7",
	"○": "4,1 10,1 14,5 14,11 10,15 4,15 0,11 0,5 / 5,3 9,3 12,6 12,10 9,13 5,13 2,10 2,6",
	"●": "3,2 9,2 12,5 12,11 9,14 3,14 0,11 0,5",
	"◎": "4,1 10,1 14,5 14,11 10,15 4,15 0,11 0,5 / 5,3 9,3 12,6 12,10 9,13 5,13 2,10 2,6 | 5,6 9,6 9,10 5,10",
	"⚠": "8,0 10,0 18,16 0,16 / 7.5,5 10.5,5 10,10 8,10 / 8,12 10,12 10,14 8,14",
	"✚": "0,5 5,5 5,0 11,0 11,5 16,5 16,11 11,11 11,16 5,16 5,11 0,11",
	"▧": "0,0 16,0 16,16 0,16 / 2,2 14,2 14,14 2,14 | 2,2 5,2 14,11 14,14 11,14 2,5",
	"└": "0,0 2,0 2,8 10,8 10,10 0,10",
	"─": "0,8 10,8 10,10 0,10",
	"₂": "0,8 7,8 9,10 9,12 7,14 2.5,14 2.5,15 9,15 9,17 0,17 0,13 1,12 6.5,12 6.5,10 0,10",
	"%": "0,16 11,0 14,0 3,16 | 0,0 6,0 6,6 0,6 / 2,2 4,2 4,4 2,4 | 8,10 14,10 14,16 8,16 / 10,12 12,12 12,14 10,14",
	":": "0,3 3,3 3,6 0,6 | 0,11 3,11 3,14 0,14",
	"!": "0,0 4,0 3.5,10 0.5,10 | 0,12.5 4,12.5 4,16 0,16",
	"?": "0,0 10,0 13,3 13,7 10,10 7.5,10 7.5,11 4,11 4,7 9,7 9,3 0,3 | 4,13 7.5,13 7.5,16 4,16",
	" ": ""
}

const SCALE := 3
const BASE := 24 * SCALE

static func _font(body: Font) -> FontFile:
	var font := FontFile.new()
	font.fixed_size = BASE
	font.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_ENABLED
	font.allow_system_fallback = false
	font.fallbacks = [body]
	font.set_cache_ascent(0,BASE,20*SCALE)
	font.set_cache_descent(0,BASE,4*SCALE)
	return font

# Share the title atlas with a narrower cut for compact controls.
static func build(body: Font) -> Array[FontFile]:
	var fonts: Array[FontFile] = [_font(body), _font(body), _font(body), _font(body)]
	var key := Vector2i(BASE,0)
	var letters := "".join(GLYPHS.keys()) + "ÀÈÉÍÏÒÓÚÜÇÁÑ"
	var atlas := Image.create(10*BASE,ceili(letters.length()/10.0)*BASE,false,Image.FORMAT_RGBA8)
	var bridges: Array[Rect2i] = []
	for index in letters.length():
		var letter := letters[index]
		var accent := "ÀÈÉÍÏÒÓÚÜÇÁÑ".find(letter)
		var plain := "AEEIIOOUUCAN"[accent] if accent >= 0 else letter
		var origin := Vector2i(index%10,index/10)*BASE + Vector2i(2,5)*SCALE
		var width := 0.0
		# Each solid contour may have transparent counters after it.
		for solid in String(GLYPHS[plain]).split(" | ",false):
			var ink := Color.WHITE
			for contour in solid.split(" / ",false):
				var points := PackedVector2Array()
				for pair in contour.split(" "):
					var xy := pair.split_floats(",")
					width = maxf(width,xy[0])
					points.append(Vector2(xy[0],xy[1])*SCALE)
				for y in range(17*SCALE):
					for x in range(ceili(width*SCALE)):
						if Geometry2D.is_point_in_polygon(Vector2(x+0.5,y+0.5),points):
							atlas.set_pixelv(origin+Vector2i(x,y),ink)
				ink = Color.TRANSPARENT
		if accent >= 0:
			var center := origin + Vector2i(roundi(width*SCALE/2.0),0)
			if letter=="Ç":
				atlas.fill_rect(Rect2i(center+Vector2i(-5,48),Vector2i(9,8)),Color.WHITE)
			elif letter == "Ñ":
				for dx in 20:
					var dy := -10 + roundi(2.0 * sin(TAU * dx / 20.0))
					atlas.fill_rect(Rect2i(center + Vector2i(dx - 10, dy), Vector2i(1, 5)), Color.WHITE)
			elif letter in "ÏÜ":
				for dx in [-9,2]:
					atlas.fill_rect(Rect2i(center+Vector2i(dx,-12),Vector2i(7,8)),Color.WHITE)
			else:
				for y in 9:
					var dx := (y-4) * (1 if letter in "ÀÈÒ" else -1)
					atlas.fill_rect(Rect2i(center+Vector2i(dx-5,y-13),Vector2i(10,1)),Color.WHITE)
		# Close the decorative breaks in the small cut only.
		if plain in "BDPR":
			bridges.append(Rect2i(origin+Vector2i(1,2)*SCALE,Vector2i(3,4)*SCALE))
		if plain == "A":
			bridges.append(Rect2i(origin+Vector2i(5,9)*SCALE,Vector2i(4,3)*SCALE))
		if letter in "0123456789": width = 14.0
		for i in fonts.size():
			var font := fonts[i]
			var stretch: float = [1.0,0.77,0.71,0.69][i]
			var height := 1.14 if i == 3 else 1.0
			var tracking := 3.5 if i == 3 else 2.0
			for glyph in [letter.unicode_at(0),letter.to_lower().unicode_at(0)]:
				font.set_glyph_advance(0,BASE,glyph,Vector2((9 if letter==" " else width+tracking)*SCALE*stretch,0))
				font.set_glyph_offset(0,key,glyph,Vector2(-2*stretch,-21-13*(height-1))*SCALE)
				font.set_glyph_size(0,key,glyph,Vector2(BASE*stretch,BASE*height))
				font.set_glyph_uv_rect(0,key,glyph,Rect2(origin-Vector2i(2,5)*SCALE,Vector2(BASE,BASE)))
				font.set_glyph_texture_idx(0,key,glyph,0)
	for font in fonts.slice(0,3):
		font.set_texture_image(0,key,0,atlas)
	var small := atlas.duplicate() as Image
	for bridge in bridges:
		small.fill_rect(bridge,Color.WHITE)
	fonts[3].set_texture_image(0,key,0,small)
	return fonts
