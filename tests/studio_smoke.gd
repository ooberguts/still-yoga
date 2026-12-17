extends SceneTree
const Motion=preload("res://native/pose_motion.gd")
const R=preload("res://native/routines.gd")
const Clock=preload("res://native/player_clock.gd")
var checks:int=0
var failed:bool=false

func _initialize() -> void:
	call_deferred("run")

func expect(ok:bool,message:String) -> void:
	checks+=1
	if not ok:
		failed=true
		printerr(message)

func run() -> void:
	var library:Dictionary=R.load_library()
	for id in Motion.load_data().clips:
		var clip:Dictionary=Motion.data.clips[id]
		for i in range(49):
			var pose:Dictionary=Motion.sample(id,Motion.period(id,"preview")*i/48).shape
			for arm in pose.arms:
				var hand:=Vector2(arm[23][0],arm[23][1])
				expect(Rect2(5,5,390,246).has_point(hand),"Hand out of frame or below mat in "+id)
			if id=="thoracic":
				var tip:Array=pose.arms[1][23]
				expect(Vector2(tip[0]-pose.head[0],tip[1]-pose.head[1]).length()<22,"Thoracic hand lost contact")
		if clip.get("setup","")=="approach":
			var art:String=library.poses[id].art
			var end:Dictionary=Motion.sample(id,8,"move",art,8).shape
			var target:Dictionary=Motion.sample(id,0,"hold",art,30).shape
			for field in ["head","legs","torso","arms"]:
				expect(end[field]==target[field],id+" setup must reach its hold at the chime · "+field)
	var scene=load("res://native/main.tscn").instantiate()
	scene.state_path="res://.runtime/studio-test.json"
	root.size=Vector2i(1000,720)
	root.add_child(scene)
	await process_frame
	scene.find_child("Minutes20",true,false).pressed.emit()
	expect(scene.config.minutes==20 and scene.find_child("DurationSlider",true,false).value==20,"Preset and slider disagree")
	scene._preview(R.preset(scene.library,"mady-full30"))
	await process_frame
	await process_frame
	scene.modal_scroll.scroll_vertical=150
	var scroll:int=scene.modal_scroll.scroll_vertical
	var routine:Dictionary=scene.chosen
	var paired:int=-1
	for i in routine.steps.size():
		if routine.steps[i].side=="left":paired=i;break
	expect(paired>=0,"Expected a left-side step")
	scene.find_child("Study%d"%paired,true,false).pressed.emit()
	await process_frame
	await process_frame
	var demo=scene.find_child("PoseDemo",true,false)
	expect(demo.side=="left" and demo.pose_id==routine.steps[paired].poseId,"Preview opens the wrong side or pose")
	expect(scene.modal.get_global_rect().end.x<=1000 and scene.modal.get_global_rect().end.y<=720,"Movement panel exceeds the minimum window")
	scene.find_child("HalfSpeed",true,false).pressed.emit()
	demo.replay_preview()
	demo._process(1.0)
	expect(is_equal_approx(demo.pose_time,.5),"Slow motion should use half speed")
	scene.find_child("PoseSeek",true,false).value=.7
	expect(not demo.preview_playing and not demo.is_processing(),"Scrubbing must stop automatic playback")
	expect(absf(demo.pose_time-Motion.period(demo.pose_id,"preview")*.7)<.01,"Scrubber did not seek to the selected frame")
	scene.find_child("BackToPreview",true,false).pressed.emit()
	await process_frame
	await process_frame
	expect(scene.modal_scroll.scroll_vertical==scroll and scene.chosen==routine,"Back lost the preview position or routine")
	scene._close_modal()
	scene.screen="player"
	scene.clock=Clock.new(routine.timeline)
	scene.clock.elapsed=1
	scene._render()
	await process_frame
	scene.find_child("LargePose",true,false).pressed.emit()
	await process_frame
	await process_frame
	expect(scene.focus_view and scene.clock.elapsed==1 and not scene.clock.running,"Changing view should preserve a paused session")
	expect(scene.segment_progress.value==scene.clock.remaining(),"Countdown bar lost the clock")
	expect(scene.time_label.get_global_rect().end.x<=1000,"Large timer is cut off")
	scene._toggle_focus()
	expect(not scene.focus_view and scene.find_child("Easier",true,false)!=null,"Return to instructions")
	scene.clock=null
	scene.queue_free()
	await process_frame
	print("STILL STUDIO: ",checks," joint, framing, preview and player checks")
	quit(1 if failed else 0)
