extends SceneTree
# Importació dels fulls originals des de tmp/b723, fora del joc.
const NAMES := {13:"geotermiques",16:"biologiques",19:"llindar",20:"nucli"}
const GROUP := {"a":"fauna_a","b":"fauna_b","p":"predators"}
const DIR := "res://assets/sprites/"

func edges(im: Image, count: int, horizontal: bool) -> Array:
	var axis := im.get_width() if horizontal else im.get_height()
	var ink := PackedInt32Array()
	ink.resize(axis)
	var data := im.get_data()
	var w := im.get_width()
	for y in im.get_height():
		for x in w:
			var a := data[4*(y*w+x)+3]
			if a >= 110: ink[x if horizontal else y] += a
	var bounds := [0]
	var pitch := float(axis)/count
	for i in range(1,count):
		var mid := roundi(pitch*i)
		var best := mid
		for p in range(mid-int(pitch*0.32), mid+int(pitch*0.32)):
			if ink[p]+absi(p-mid)*7 < ink[best]+absi(best-mid)*7: best=p
		bounds.append(best)
		if ink[best]>255*5: print("contact ", i," ",best," ",ink[best]/255)
	bounds.append(axis)
	return bounds

func pack(cells:Array, cols:int, path:String):
	var size := Vector2i.ZERO
	for cell in cells: size=size.max(cell.get_size())
	size+=Vector2i(12,12)
	var out := Image.create_empty(cols*size.x,cells.size()/cols*size.y,false,Image.FORMAT_RGBA8)
	for i in cells.size():
		var dest: Vector2i = Vector2i(i%cols,i/cols)*size+(size-cells[i].get_size())/2
		out.blit_rect(cells[i],Rect2i(Vector2i.ZERO,cells[i].get_size()),dest)
	assert(out.save_png(DIR+path+".png")==OK)

func _initialize():
	for n in NAMES:
		for k in ["f","a","b","p"]:
			var key: String = str(n)+k
			if OS.get_cmdline_user_args().size() and key not in OS.get_cmdline_user_args(): continue
			print(key)
			var path: String = "res://tmp/b723/"+key
			if FileAccess.file_exists(path+"v2.png"): path+="v2"
			var src := Image.load_from_file(path+".png")
			src.convert(Image.FORMAT_RGBA8)
			var ys := edges(src,4 if k=="f" else 10,false)
			var cells := []
			var still := []
			for row in range(ys.size()-1):
				var strip := src.get_region(Rect2i(0,ys[row],src.get_width(),ys[row+1]-ys[row]))
				var xs := edges(strip,5 if k=="f" else 4,true)
				for col in range(xs.size()-1):
					var cell := strip.get_region(Rect2i(xs[col],0,xs[col+1]-xs[col],strip.get_height()))
					cells.append(cell)
					if col==0: still.append(cell)
			var stem: String = "organismes_"+NAMES[n]+"_"
			if k=="f":
				pack(cells.slice(0,10),5,stem+"flora_a")
				pack(cells.slice(10),5,stem+"flora_b")
			else:
				pack(still,5,stem+GROUP[k])
				pack(cells,4,"fauna_"+NAMES[n]+"_marxa_"+GROUP[k])
	quit()
