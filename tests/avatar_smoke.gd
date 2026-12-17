extends SceneTree
const Avatar=preload("res://native/avatar_view.gd")
var checks:int=0
func _initialize():call_deferred("run")
func run():
	for id in Avatar.load_characters():
		var view=Avatar.new();view.configure(id,"sit");root.add_child(view)
		for pose in Avatar.geometry:
			for side in ["","left"]:
				view.set_pose(pose,side)
				if view.texture==null or view.texture.get_width()!=800:printerr("Missing avatar pose ",id," ",pose);quit(1);return
				checks+=1
		for mood in ["focused","calm","happy"]:
			view.set_mood(mood)
			if view.texture==null:quit(1);return
		view.set_idle(true);view._process(.2);view.say_hello();view._process(.5)
		if view.texture==null:quit(1);return
		view.set_idle(false);view._process(3)
		if view.scale!=Vector2.ONE:printerr("Reduced motion must reset scale");quit(1);return
		view.queue_free();await process_frame
	print("STILL AVATARS: ",checks," character / pose / side combinations rendered")
	quit(0)
