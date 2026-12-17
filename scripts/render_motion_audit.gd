extends SceneTree
const Avatar=preload("res://native/avatar_view.gd")
const Motion=preload("res://native/pose_motion.gd")
func _initialize():call_deferred("run")
func run():
	DirAccess.make_dir_recursive_absolute("res://.runtime/motion-audit/frames")
	var view=Avatar.new();view.configure("sage","sit");root.add_child(view)
	for id in Motion.load_data().clips:
		for frame in range(5):
			var sampled:Dictionary=Motion.sample(id,Motion.period(id,"preview")*frame/5.0,"preview")
			var svg:String=Avatar._svg(Motion.svg_shape(sampled.shape),Avatar.characters.sage,"","focused",false,-1)
			var image:=Image.new();var result:Error=image.load_svg_from_string(svg)
			if result!=OK:push_error("Audit render failed: "+id);quit(1);return
			image.save_png("res://.runtime/motion-audit/frames/%s-%d.png"%[id,frame])
	view.queue_free();await process_frame;print("Rendered all motion audit frames");quit()
