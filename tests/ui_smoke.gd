extends SceneTree
const R=preload("res://native/routines.gd")
const Clock=preload("res://native/player_clock.gd")
var rendered:int=0
func check(condition:bool,message:String="Native UI assertion failed") -> bool:
	if not condition:printerr(message);quit(1)
	return condition
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	root.size=Vector2i(1360,920)
	var scene=load("res://native/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	for width in [1000,1240,1600]:
		root.size=Vector2i(width,720);await process_frame;await process_frame
		scene._go("practice");await process_frame;await process_frame
		var preview=scene.find_child("PreviewPractice",true,false)
		if not check(preview.get_global_rect().end.y<=720,"Primary action remains visible"):return
		if not check(preview.get_global_rect().end.x<=width,"Builder fits the window"):return
		scene._preview(R.preset(scene.library,"mady-full30"));await process_frame;await process_frame
		var start=scene.find_child("StartPractice",true,false)
		if not check(start.get_global_rect().end.y<=720,"Long previews keep Start visible"):return
		scene._close_modal()
		scene._avatars();await process_frame;await process_frame
		if not check(scene.modal.get_global_rect().end.y<=720,"Avatar chooser fits short windows"):return
		var motion=scene.find_child("IdleMotion",true,false)
		if not check(scene.modal_footer.get_global_rect().encloses(motion.get_global_rect()),"Motion option stays visible"):return
		scene._close_modal();rendered+=2
	root.size=Vector2i(1360,920);await process_frame;await process_frame
	scene._go("guide");await process_frame;await process_frame
	var grid=scene.find_child("MovementGrid",true,false)
	var search=scene.find_child("MovementSearch",true,false)
	if not check(grid.get_child_count()==scene.library.poses.size(),"Empty search shows all movements"):return
	search.text="no-matching-movement";search.text_changed.emit(search.text);await process_frame
	if not check(grid.get_child_count()==0 and scene.find_child("MovementEmpty",true,false).visible):return
	search.text="";search.text_changed.emit(search.text);await process_frame
	if not check(grid.get_child_count()==scene.library.poses.size(),"Clearing search restores movements"):return
	for tab in ["mady","originals","saved"]:
		scene.library_tab=tab;scene._go("library");await process_frame;rendered+=1
	for page in ["practice","library","guide","history"]:
		scene.screen=page;scene._render();await process_frame;rendered+=1
	scene._preview(R.generate(scene.library,scene.config));await process_frame
	scene._settings();await process_frame
	scene._sources();await process_frame
	scene._avatars();await process_frame
	scene._close_modal()
	scene.settings.pose_motion=true
	for id in scene.library.poses:
		scene._pose_details(id);await process_frame;await process_frame
		var demo=scene.find_child("PoseDemo",true,false)
		if not check(demo.pose_id==id and demo.preview_playing,"Pose demo is connected"):return
		scene.find_child("PosePreviewPlay",true,false).pressed.emit()
		if not check(not demo.preview_playing,"Pause button stops the demonstration"):return
		scene.find_child("PosePreviewReplay",true,false).pressed.emit()
		if not check(demo.preview_playing and demo.pose_time==0,"Replay button resets the demonstration"):return
		scene._close_modal();rendered+=1
	for preset in scene.library.presets:
		scene.chosen=R.preset(scene.library,preset.id)
		scene.clock=Clock.new(scene.chosen.timeline)
		scene.screen="player"
		for index in scene.clock.timeline.size():
			scene.clock.index=index;scene.clock.elapsed=0
			scene._render();await process_frame;await process_frame;rendered+=1
			if not check(is_instance_valid(scene.time_label)):return
			if not check(scene.time_label.text==R.time_string(scene.clock.remaining())):return
			if not check(scene.pose_label.size.x>400,"Player guidance must use the available width"):return
			var segment:Dictionary=scene.clock.segment()
			var pose:Dictionary=scene.library.poses[segment.poseId]
			if segment.type=="hold" and pose.has("parts"):
				var at:float=0
				for part in pose.parts:
					scene.clock.elapsed=at+.1
					scene.clock.start(Time.get_ticks_msec())
					scene._process(0)
					scene.clock.pause(Time.get_ticks_msec())
					if not check(scene.pose_label.text==part.name):return
					scene._render();await process_frame
					if not check(scene.pose_label.text==part.name and scene.art_control.art==part.art,"Paused redraw preserves the current subdivision"):return
					at+=float(part.duration)
	scene.clock=null
	scene.audio.stop()
	scene.audio.stream=null
	await create_timer(.25).timeout
	scene.queue_free()
	await process_frame
	print("STILL UI SMOKE: ",rendered," native screens and phases rendered")
	quit(0)
