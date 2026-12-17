extends SceneTree
const Motion=preload("res://native/pose_motion.gd")
const Avatar=preload("res://native/avatar_view.gd")
var checks:int=0
func _initialize():call_deferred("run")
func require(ok:bool,message:String) -> bool:
	checks+=1
	if not ok:printerr(message);quit(1)
	return ok
func shape(id:String,t:float,mode:String="preview",duration:float=40) -> Dictionary:
	return Motion.sample(id,t,mode,"",duration).shape
func near(a:Array,b:Array) -> bool:
	return absf(float(a[0])-float(b[0]))<.05 and absf(float(a[1])-float(b[1]))<.05
func close_shapes(a:Dictionary,b:Dictionary,tolerance:float) -> bool:
	var paths:Array=[a.torso,a.arms[0],a.arms[1],a.legs[0],a.legs[1],[a.head]]
	var other:Array=[b.torso,b.arms[0],b.arms[1],b.legs[0],b.legs[1],[b.head]]
	for line in paths.size():
		for point in paths[line].size():
			if Vector2(paths[line][point][0],paths[line][point][1]).distance_to(Vector2(other[line][point][0],other[line][point][1]))>tolerance:return false
	return true
func run():
	var clips:Dictionary=Motion.load_data().clips
	# These seated exercises move above the hips, never exchange or collapse the legs.
	for id in ["dynamicSide","cat","seatedCat","claspDynamic","spineCircle","massage","wrist","angel","thoracic","heartTwist","twistDynamic","wristSeated","halfNeck","neckSequence","neckSequenceLong","seatedTwistBoth","sideBoth","squatTwist","crossFold"]:
		var base:Dictionary=shape(id,0)
		for frame in range(49):
			var sampled:Dictionary=shape(id,Motion.period(id,"preview")*frame/48.0)
			if not require(sampled.legs==base.legs,"Lower-body support changed: "+id):return
	# Grounded hands/feet retain their own path endpoints across each dynamic cycle.
	for item in [["cat",[0,1],[]],["wrist",[0,1],[]],["thoracic",[0],[]],["childRoll",[0,1],[0,1]],["lungeCircle",[0],[0,1]],["hipRotation",[0,1],[0,1]],["bridge",[],[0,1]],["camelShake",[0,1],[]],["dog",[0,1],[0,1]],["dogWaves",[0,1],[0,1]],["sideWave",[0,1],[0,1]]]:
		var base:Dictionary=shape(item[0],0)
		for frame in range(49):
			var sampled:Dictionary=shape(item[0],float(clips[item[0]].duration)*frame/48.0)
			for index in item[1]:
				if not require(near(base.arms[index][-1],sampled.arms[index][-1]),"Supporting hand slides: "+item[0]):return
			for index in item[2]:
				if not require(near(base.legs[index][-1],sampled.legs[index][-1]),"Supporting foot slides: "+item[0]):return
	# Head movement does not hunch or twist the torso in a neck-only exercise.
	for id in ["halfNeck","claspDynamic"]:
		var base:Dictionary=shape(id,0)
		for at in [0.0,2.0,4.0,6.0,8.0]:
			if not require(shape(id,at).torso==base.torso,"Neck movement should keep the seated spine still"):return
	if not require(shape("halfNeck",0).head_angle>0 and shape("halfNeck",6).head_angle<0,"Neck half-circle needs actual opposing head tilt"):return
	var open:Dictionary=shape("angel",0);var closed:Dictionary=shape("angel",4)
	if not require(absf(closed.arms[0][-1][0]-closed.arms[1][-1][0])<absf(open.arms[0][-1][0]-open.arms[1][-1][0]),"Angel wings should close toward center, not lift overhead"):return
	if not require(closed.front_arms and Motion.data.shapes.eagle.front_arms,"Crossed arms must stay visible in front of the torso"):return
	if not require(shape("twistDynamic",0).arms[0][-1][1]<80 and shape("twistDynamic",3).arms[0][-1][1]>190,"Dynamic twist must lower hands after the upward reach"):return
	if not require(near(shape("bridge",0).head,shape("bridge",4).head) and near(shape("bridge",0).torso[0],shape("bridge",4).torso[0]),"Bridge keeps head and shoulder support stable"):return
	# Practice holds stay steady, including aliases and source subdivisions.
	for id in clips:
		var period:float=Motion.period(id,"preview")
		if not require(close_shapes(shape(id,period-.001),shape(id,.001),1),"Preview loop jumps: "+id):return
		if clips[id].kind=="hold":
			if not require(shape(id,0,"hold")==shape(id,4,"hold"),"Held stretch should not repeatedly deepen: "+id):return
		if clips[id].kind=="sequence":
			var boundary:float=0
			var base:Dictionary=shape(id,0,"hold")
			for i in clips[id].practice_parts.size():
				var part:Dictionary=clips[id].practice_parts[i]
				if not require(shape(id,boundary+1.1,"hold")==Motion.data.shapes[part.shape],"Timed part must reach its exact named target: "+id):return
				if i>0:
					if not require(close_shapes(shape(id,boundary-.001,"hold"),shape(id,boundary+.001,"hold"),1),"Timed part should not snap: "+id):return
					for at in [0.0,.25,.5,.75,1.1]:
						if not require(shape(id,boundary+at,"hold").legs==base.legs,"Timed source side change must keep the base stable"):return
				boundary+=float(part.duration)
	# Side/direction changes follow half the actual segment, not a short looping clock.
	for id in ["massage","spineCircle"]:
		if not require(close_shapes(shape(id,19.999,"hold"),shape(id,20.001,"hold"),1),"Mid-session change should not snap: "+id):return
		var early:Dictionary=Motion.sample(id,1,"hold","",40)
		var late:Dictionary=Motion.sample(id,25,"hold","",40)
		if not require(not ("Other side" in early.phase or "Reverse direction" in early.phase),"Premature half-session change"):return
		if not require("Other side" in late.phase or "Reverse direction" in late.phase,"Missing half-session change"):return
	var view=Avatar.new();view.configure("sage","massage");root.add_child(view)
	view.set_guidance("massage","hold",1,40,"massage","",true)
	view.set_guidance("massage","hold",25,40,"massage","",true)
	if not require(view.motion_phase.begins_with("Other side"),"Renderer must retain absolute segment time across repeated frames"):return
	view.set_guidance("massage","hold",20.25,40,"massage","",true);var changing=view.texture
	view.set_guidance("massage","hold",24.25,40,"massage","",true)
	if not require(changing!=view.texture,"Cached frames must not repeat the hand-change transition every cycle"):return
	view.set_guidance("neckSequence","hold",16.5,45,"neck","left",true)
	var expected:Dictionary=Motion.sample("neckSequence",16.5,"hold","neck",45)
	var image:=Image.new();image.load_svg_from_string(Avatar._svg(Motion.svg_shape(expected.shape),Avatar.characters.sage,"","focused",false,-1,expected.breath))
	if not require(image.get_data()==view.texture.get_image().get_data(),"A timed left-side part must not be mirrored twice by the renderer"):return
	view.queue_free();await process_frame
	print("STILL MOTION SEMANTICS: ",checks," support, side, phase, and movement checks passed")
	quit()
