extends SceneTree
func _initialize():
 var image=Image.load_from_file("res://assets/sprites/environment_hd/oxidized/crack_atlas_isometric_02_10.png")
 print("SIZE ",image.get_size())
 for index in range(9):
  var x=(index%3)*image.get_width()/3
  var y=(index/3)*image.get_height()/3
  var cell=image.get_region(Rect2i(x,y,image.get_width()/3,image.get_height()/3))
  var target="res://assets/sprites/environment_hd/oxidized/crack_%02d.png" % (index+2)
  print(target," ",cell.save_png(target)," ",cell.get_used_rect())
 quit()
