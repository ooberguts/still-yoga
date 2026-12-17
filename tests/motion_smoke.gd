extends SceneTree
const Motion=preload("res://native/pose_motion.gd")
const Avatar=preload("res://native/avatar_view.gd")
var checks:int=0
func _initialize():call_deferred("run")
func fail(message:String):printerr(message);quit(1)
func run():
	var library:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://content/library.json"))
	var clips:Dictionary=Motion.load_data().clips
	if clips.size()!=library.poses.size():fail("Every pose needs exactly one clip");return
	for id in library.poses:
		if not clips.has(id):fail("Missing motion: "+id);return
		for phase in range(17):
			var result:Dictionary=Motion.sample(id,float(clips[id].duration)*phase/16.0)
			var paths:Array=[result.shape.torso];paths.append_array(result.shape.arms);paths.append_array(result.shape.legs)
			for path in paths:
				if path.size()!=24:fail("Inconsistent path sampling");return
				for point in path:
					if not is_finite(point[0]) or not is_finite(point[1]) or point[0]<0 or point[0]>400 or point[1]<0 or point[1]>280:fail("Motion outside canvas: "+id);return
			checks+=1
	# Cross every appearance with every clip, both sides, at three meaningful times.
	for character in Avatar.load_characters():
		var view=Avatar.new();view.configure(character,"sit");root.add_child(view)
		for id in library.poses:
			for side in ["","left"]:
				for at in [0.0,.3,.65]:
					view.set_guidance(id,"hold",float(clips[id].duration)*at,30,library.poses[id].art,side,true)
					if view.texture==null:fail("Motion texture missing");return
					checks+=1
		view.set_preview("cat",true);view._process(.6)
		var before:float=view.pose_time;view.toggle_preview()
		if view.preview_playing or view.is_processing():fail("Preview pause must freeze motion");return
		if view.motion_phase!="Paused":fail("Paused preview must report its state");return
		if view.pose_time!=before:fail("Pause changed animation time");return
		view.replay_preview()
		if view.pose_time!=0 or not view.preview_playing:fail("Replay must reset and play");return
		view.set_guidance("cat","hold",2.5,30,"cat","",true);var image=view.texture
		view.set_guidance("cat","hold",2.5,30,"cat","",true)
		if view.texture!=image:fail("Paused guidance must remain deterministic");return
		view.set_guidance("cat","hold",3.5,30,"cat","",false)
		if view.pose_enabled:fail("Still diagram preference ignored");return
		view.queue_free();await process_frame
	print("STILL MOTION: ",checks," clip samples and character / pose / side frames; pause and replay passed")
	quit(0)
