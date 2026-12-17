extends SceneTree
const R = preload("res://native/routines.gd")
const Clock = preload("res://native/player_clock.gd")
var failures: Array[String] = []
var checks: int = 0
func expect(condition: bool, message: String) -> void:
	checks += 1
	if not condition: failures.append(message)
func _initialize() -> void:
	var library:Dictionary=R.load_library()
	var focuses:Array=[["full"],["hips"],["legs"],["shoulders"],["calm"],["hips","legs"],["hips","shoulders"],["hips","calm"],["legs","shoulders"],["legs","calm"],["shoulders","calm"]]
	for minutes in range(5,46):
		for focus in focuses:
			for gentle in [true,false]:
				for warmup in [false,true]:
					if warmup and minutes<8:continue
					var r:Dictionary=R.generate(library,{"minutes":minutes,"focus":focus,"gentle":gentle,"warmup":warmup,"seed":minutes*13})
					expect(R.duration(r)==minutes*60,"Budget %s %s"%[minutes,focus])
					var sides:Dictionary={}
					for s in r.steps:
						expect(library.poses.has(s.poseId),"Missing pose")
						expect(s.duration>0,"Nonpositive duration")
						if s.get("side","").is_empty():continue
						if not sides.has(s.poseId):sides[s.poseId]={"left":0,"right":0}
						sides[s.poseId][s.side]+=int(s.duration)
					for id in sides:expect(sides[id].left==sides[id].right,"Asymmetric "+id)
					expect(r.steps[0].poseId==("march" if warmup else "breathe"),"Opening movement")
					expect(r.steps[-1].poseId=="rest","Closing rest")
					if warmup:expect(r.steps[0].duration==300,"Warmup budget")
	for p in library.presets:
		var r:Dictionary=R.preset(library,p.id)
		expect(R.duration(r)==int(p.sourceEnd)-int(p.sourceStart),"Video timing mismatch: "+p.id)
		var time:int=int(p.sourceStart)
		for s in r.timeline:
			expect(int(s.sourceTime)==time,"Noncontiguous source timing")
			expect(library.poses.has(s.poseId),"Missing preset pose: "+s.poseId)
			time+=int(s.duration)
		for s in r.steps:
			var pose:Dictionary=library.poses[s.poseId]
			if pose.has("parts"):
				var total:int=0
				for part in pose.parts:total+=int(part.duration)
				expect(total==int(s.duration),"Internal cue timing mismatch: "+s.poseId)
	expect(library.presets.size()==10,"Ten source routines")
	for id in library.poses:
		var pose:Dictionary=library.poses[id]
		var arts:Array=[pose.art]
		arts.append_array(pose.get("frames",[]))
		for part in pose.get("parts",[]):arts.append(part.art)
		for art in arts:
			expect(ResourceLoader.exists("res://assets/poses/%s.svg"%art),"Missing art: "+art)
			expect(ResourceLoader.exists("res://assets/poses/%s_left.svg"%art),"Missing left art: "+art)
	var segments:Array=[{"poseId":"breathe","type":"hold","duration":10,"stepIndex":0},{"poseId":"cat","type":"move","duration":8,"stepIndex":1},{"poseId":"cat","type":"hold","duration":30,"stepIndex":1}]
	var c=Clock.new(segments)
	c.start(1000);c.tick(4000);expect(is_equal_approx(c.elapsed,3),"Elapsed monotonic time")
	c.pause(5000);c.tick(15000);expect(is_equal_approx(c.elapsed,4),"Paused time excluded")
	c.start(20000);c.tick(24000);c.tick(26000);expect(c.index==1 and is_equal_approx(c.elapsed,0),"Transition boundary")
	c.tick(33000);expect(not c.running and c.interrupted,"Pause on sleep/stall")
	c.previous(34000);expect(c.index==0 and c.elapsed==0,"Previous movement")
	c.next(35000);expect(c.segment().type=="move","Skip includes setup")
	c.next(36000);expect(c.complete and not c.running,"Completion")
	c.seek_step(0,37000);expect(not c.complete and c.index==0,"Replay reset")
	print("STILL TESTS: ",checks," checks; ",failures.size()," failures")
	for failure in failures:printerr(failure)
	quit(0 if failures.is_empty() else 1)
