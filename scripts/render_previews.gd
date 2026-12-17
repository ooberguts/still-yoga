extends SceneTree
const Avatar=preload("res://native/avatar_view.gd")
const Motion=preload("res://native/pose_motion.gd")
func _initialize():call_deferred("run")
func save_svg(svg:String,path:String) -> void:
	var image:=Image.new()
	if image.load_svg_from_string(svg)!=OK:push_error("Preview SVG failed");quit(1);return
	if image.save_png(path)!=OK:push_error("Preview PNG failed");quit(1)
func run():
	DirAccess.make_dir_recursive_absolute("res://.runtime/avatar-previews")
	var view=Avatar.new();view.configure("sage","sit");root.add_child(view)
	for id in Avatar.characters:
		var profile:Dictionary=Avatar.characters[id]
		save_svg(Avatar._svg(Avatar.geometry.sit,profile,"",profile.expression,false,-1),"res://.runtime/avatar-previews/"+id+".png")
	var ids:Array=["sage","moss","clover"]
	for frame in range(96):
		var sampled:Dictionary=Motion.sample("cat",frame/12.0,"preview")
		var shape:Dictionary=Motion.svg_shape(sampled.shape)
		var svg:String='<svg xmlns="http://www.w3.org/2000/svg" width="960" height="240" viewBox="0 0 960 240"><rect width="960" height="240" fill="#f6f5f0"/>'
		for i in ids.size():
			var drawing:String=Avatar._svg(shape,Avatar.characters[ids[i]],"","focused",false,-1,sampled.breath)
			var body:String=drawing.substr(drawing.find(">")+1).trim_suffix("</svg>")
			svg+='<g transform="translate(%s -50)">'%[i*320-55]+body+'</g>'
		save_svg(svg+'</svg>',"res://.runtime/avatar-previews/motion-%03d.png"%frame)
	view.queue_free();await process_frame
	print("Rendered avatar portraits and 96 motion preview frames.");quit(0)
