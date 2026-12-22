extends Control
## Read-only specimen comparison; no world, discovery or profile writes.
const Library=preload("res://scripts/organism_library.gd")
const Pixel=preload("res://scripts/organism_pixel_art.gd")
const Objects=preload("res://scripts/biome_object_library.gd")
var _picker: OptionButton
var _tabs: TabBar
var _page_label: Label
var _previous: Button
var _next: Button
var section:=1
var page:=0
const PAGE_SIZE:=24
var object_entries: Array[Dictionary]=[]
var _object_textures: Dictionary={}
var _selected:=-1
var biome:=4:
	set(value):
		biome=value
		if is_instance_valid(_picker): _picker.select(Library.BIOMES.find(value))
		_refresh_objects()
var animal:=true:
	set(value):
		animal=value
		section=1 if animal else 2
		if is_instance_valid(_tabs): _tabs.current_tab=section
var clock:=0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	var row:=HBoxContainer.new()
	row.position=Vector2(18,12)
	add_child(row)
	var picker:=OptionButton.new()
	_picker=picker
	var names=["Oxidades","Cristal·lines","Glacials","Jardins","Tèrmiques","Abissals","Llindar","Nucli"]
	for index in range(Library.BIOMES.size()): picker.add_item(names[index],Library.BIOMES[index])
	picker.select(Library.BIOMES.find(biome))
	picker.item_selected.connect(func(index: int): biome=picker.get_item_id(index); queue_redraw())
	row.add_child(picker)
	var tabs:=TabBar.new()
	tabs.custom_minimum_size=Vector2(340,38)
	_tabs=tabs
	for title in ["Objectes","Fauna · 50","Flora · 50"]: tabs.add_tab(title)
	tabs.current_tab=section
	tabs.tab_changed.connect(set_section)
	row.add_child(tabs)
	_previous=Button.new()
	_previous.text="‹"
	_previous.pressed.connect(func(): change_page(-1))
	row.add_child(_previous)
	_page_label=Label.new()
	row.add_child(_page_label)
	_next=Button.new()
	_next.text="›"
	_next.pressed.connect(func(): change_page(1))
	row.add_child(_next)
	var close:=Button.new()
	close.text="Tanca el catàleg"
	close.pressed.connect(queue_free)
	row.add_child(close)
	_refresh_objects()

func set_section(value: int) -> void:
	section=value
	if value!=0: animal=value==1
	if is_instance_valid(_tabs) and _tabs.current_tab!=value: _tabs.current_tab=value
	_selected=-1
	_prepare_page()
	queue_redraw()

func _refresh_objects() -> void:
	object_entries=Objects.entries(biome)
	page=0
	_selected=-1
	if is_inside_tree(): _prepare_page()
	queue_redraw()

func change_page(delta: int) -> void:
	page=clampi(page+delta,0,maxi(0,ceili(float(object_entries.size())/PAGE_SIZE)-1))
	_selected=-1
	_prepare_page()
	queue_redraw()

func _prepare_page() -> void:
	_object_textures.clear()
	if is_instance_valid(_page_label):
		_page_label.text="%d / %d" % [page+1,maxi(1,ceili(float(object_entries.size())/PAGE_SIZE))] if section==0 else "50 mostres"
		_previous.disabled=section!=0 or page==0
		_next.disabled=section!=0 or (page+1)*PAGE_SIZE>=object_entries.size()
	if section!=0: return
	for index in range(page*PAGE_SIZE,mini((page+1)*PAGE_SIZE,object_entries.size())):
		if not bool(object_entries[index].get("present",false)): continue
		var texture:=load(object_entries[index].path) as Texture2D
		if texture==null: continue
		var image:=texture.get_image()
		var bounds:=image.get_used_rect()
		if bounds.has_area():
			var atlas:=AtlasTexture.new()
			atlas.atlas=texture
			atlas.region=Rect2(bounds)
			_object_textures[index]=atlas
		else: _object_textures[index]=texture

func _process(delta: float) -> void:
	clock+=delta
	if section!=0: queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("09151c"))
	var font:=preload("res://scripts/interface_theme.gd").body_font()
	if section==0:
		_draw_objects(font)
		return
	draw_string(font,Vector2(20,78),"50 %s combinables · bioma %d · mateixa recepta, parts i pigment adaptats" % ["faunes" if animal else "flores",biome],HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("a9dbe0"))
	var cell:=Vector2(maxf(90.0,(size.x-32)/10.0),maxf(110.0,(size.y-100)/5.0))
	for index in range(50):
		var origin:=Vector2(16,96)+Vector2(index%10,index/10)*cell
		draw_style_box(_cell_style(),Rect2(origin+Vector2(2,2),cell-Vector2(4,4)))
		var id:=Library.specimen(animal,index,biome)
		var scale:=minf(cell.x/74.0,(cell.y-34)/60.0)
		var base:=origin+Vector2(cell.x*0.5,cell.y*0.65)
		if animal: Pixel.draw_animal(self,base,scale,Pixel.animal_recipe(id),Vector2(1,1),clock,true,[])
		else: Pixel.draw_plant(self,base,scale,Pixel.plant_recipe(id),clock,index)
		draw_string(font,origin+Vector2(7,cell.y-23),"%02d %s" % [index+1,(Library.ANIMAL_PLANS if animal else Library.PLANT_PLANS)[index/5]],HORIZONTAL_ALIGNMENT_LEFT,cell.x-12,12,Color("d5e5df"))
		draw_string(font,origin+Vector2(7,cell.y-7),Library.ADAPTATIONS[index%5],HORIZONTAL_ALIGNMENT_LEFT,cell.x-12,11,Color("83a9ac"))

func _object_cell() -> Vector2:
	return Vector2((size.x-32)/6.0,(size.y-110)/4.0)

func _draw_objects(font: Font) -> void:
	draw_string(font,Vector2(20,76),"%d objectes i recursos · bioma %d · agrupats per categoria · clic per ampliar" % [object_entries.size(),biome],HORIZONTAL_ALIGNMENT_LEFT,size.x-40,18,Color("a9dbe0"))
	var cell:=_object_cell()
	for slot in range(PAGE_SIZE):
		var index:=page*PAGE_SIZE+slot
		if index>=object_entries.size(): break
		var entry: Dictionary=object_entries[index]
		var origin:=Vector2(16,96)+Vector2(slot%6,slot/6)*cell
		draw_style_box(_cell_style(),Rect2(origin+Vector2(2,2),cell-Vector2(4,4)))
		if _object_textures.has(index): _draw_fitted(_object_textures[index],Rect2(origin+Vector2(8,8),cell-Vector2(16,66)))
		draw_string(font,origin+Vector2(8,cell.y-40),entry.name,HORIZONTAL_ALIGNMENT_LEFT,cell.x-16,13,Color("d5e5df"))
		draw_string(font,origin+Vector2(8,cell.y-24),entry.category,HORIZONTAL_ALIGNMENT_LEFT,cell.x-16,12,Color("99c9c8"))
	if _selected>=0 and _object_textures.has(_selected):
		draw_rect(Rect2(Vector2.ZERO,size),Color(0.01,0.02,0.03,0.94))
		_draw_fitted(_object_textures[_selected],Rect2(Vector2(80,85),size-Vector2(160,190)))
		var entry: Dictionary=object_entries[_selected]
		draw_string(font,Vector2(36,size.y-65),entry.name+" · "+entry.pack,HORIZONTAL_ALIGNMENT_LEFT,size.x-72,21,Color("d5e5df"))
		draw_string(font,Vector2(36,size.y-40),entry.path,HORIZONTAL_ALIGNMENT_LEFT,size.x-72,13,Color("99c9c8"))
		draw_string(font,Vector2(36,size.y-18),"Clic per tornar a la graella",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("99c9c8"))

func _draw_fitted(texture: Texture2D,rect: Rect2) -> void:
	var dimensions:=texture.get_size()
	var ratio:=minf(rect.size.x/dimensions.x,rect.size.y/dimensions.y)
	var extent:=dimensions*ratio
	draw_texture_rect(texture,Rect2((rect.get_center()-extent*0.5).round(),extent),false)

func _gui_input(event: InputEvent) -> void:
	if section!=0: return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN: change_page(1)
		elif event.button_index==MOUSE_BUTTON_WHEEL_UP: change_page(-1)
		elif event.button_index==MOUSE_BUTTON_LEFT:
			if _selected>=0: _selected=-1
			elif event.position.y>=96:
				var cell:=_object_cell()
				var local: Vector2=event.position-Vector2(16,96)
				var column:=floori(local.x/cell.x)
				var row:=floori(local.y/cell.y)
				var index:=page*PAGE_SIZE+row*6+column
				if column>=0 and column<6 and row>=0 and row<4 and index<object_entries.size(): _selected=index
		queue_redraw()
		accept_event()

var _style: StyleBox
func _cell_style() -> StyleBox:
	if _style==null:
		_style=preload("res://scripts/interface_theme.gd").flat(Color("0a1a22"),Color("386371"))
	return _style
