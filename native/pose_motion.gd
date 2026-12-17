class_name StillPoseMotion
extends RefCounted
# Authored clip data, sampled independently of character appearance and session timing.
static var data:Dictionary={}
static func load_data() -> Dictionary:
	if data.is_empty():data=JSON.parse_string(FileAccess.get_file_as_string("res://content/pose_motion.json"))
	return data

static func _mirror(shape:Dictionary) -> Dictionary:
	var result:Dictionary=shape.duplicate(true)
	result.head[0]=400-float(result.head[0])
	result.head_angle=-float(result.get("head_angle",0));result.face_yaw=-float(result.get("face_yaw",0))
	for line in [result.torso,result.arms[0],result.arms[1],result.legs[0],result.legs[1]]:
		for point in line:point[0]=400-float(point[0])
	return result

static func _mirror_upper(shape:Dictionary) -> Dictionary:
	var result:Dictionary=_mirror(shape)
	result.legs=shape.legs.duplicate(true);result.arms.reverse()
	return result

static func _key_shape(key:Dictionary) -> Dictionary:
	var shape:Dictionary=data.shapes[key.shape]
	return _mirror(shape) if key.get("side","")=="left" else shape

static func _points(a:Array,b:Array,t:float) -> Array:
	var result:Array=[]
	for i in a.size():result.append([lerpf(float(a[i][0]),float(b[i][0]),t),lerpf(float(a[i][1]),float(b[i][1]),t)])
	return result

# In a wide sweep, blending screen coordinates pulls the hand through the
# shoulder. Interpolate direction and projected length for each free segment.
# Anchored hands stay on the authored path, including the wrist and fingers.
static func _arm(a:Array,b:Array,t:float) -> Array:
	var points:=_points(a,b,t)
	if a[23]==b[23] or (a[23][1]>=225 and b[23][1]>=225) or t<=0 or t>=1:return points
	var start:=Vector2(points[0][0],points[0][1])
	var from:int=0
	for to in [10,20,23]:
		var u:=Vector2(a[to][0]-a[from][0],a[to][1]-a[from][1])
		var v:=Vector2(b[to][0]-b[from][0],b[to][1]-b[from][1])
		var direction:float=lerp_angle(u.angle(),v.angle(),t)
		var bone:=Vector2.from_angle(direction)*lerpf(u.length(),v.length(),t)
		for i in range(from+1,to+1):
			var p:=start+bone*float(i-from)/float(to-from)
			points[i]=[p.x,p.y]
		start+=bone
		from=to
	return points

static func _at_head(shape:Dictionary,i:int) -> bool:
	var tip:Array=shape.arms[i][23]
	return Vector2(tip[0]-shape.head[0],tip[1]-shape.head[1]).length()<22

static func blend(a:Dictionary,b:Dictionary,t:float) -> Dictionary:
	var result:Dictionary=a.duplicate()
	result.head=_points([a.head],[b.head],t)[0]
	for field in ["head_angle","face_yaw","face_pitch"]:
		result[field]=lerpf(a.get(field,0),b.get(field,0),t)
	for field in ["front_arms","top_view","profile","behind"]:
		result[field]=a.get(field,false) or b.get(field,false)
	result.torso=_points(a.torso,b.torso,t)
	result.legs=[_points(a.legs[0],b.legs[0],t),_points(a.legs[1],b.legs[1],t)]
	result.arms=[]
	for i in 2:
		# A hand on the head travels with it. The elbow is foreshortened
		# as it rotates towards the viewer in thoracic rotation.
		var attached:bool=_at_head(a,i) and _at_head(b,i)
		result.arms.append(_points(a.arms[i],b.arms[i],t) if attached else _arm(a.arms[i],b.arms[i],t))
	return result

static func svg_shape(shape:Dictionary) -> Dictionary:
	# The illustrator consumes the same sampled landmarks as the motion tests.
	return shape

static func period(id:String,mode:String) -> float:
	load_data()
	if not data.clips.has(id):return 6
	var clip:Dictionary=data.clips[id]
	return float(clip.duration)*(2 if mode=="preview" and clip.has("half_switch") else 1) if mode=="preview" or clip.kind=="dynamic" else 6.0

static func sample(id:String,seconds:float,mode:String="preview",art_override:String="",setup_duration:float=8) -> Dictionary:
	load_data()
	var clip:Dictionary=data.clips[id]
	var keys:Array=clip.keyframes
	var t:float=fposmod(seconds,float(clip.duration))/float(clip.duration)
	var other_half:bool=seconds>=setup_duration*.5 if mode=="hold" else fposmod(seconds,float(clip.duration)*2)>=float(clip.duration)
	if clip.get("half_switch","")=="reverse" and other_half:
		t=fposmod(setup_duration-seconds,float(clip.duration))/float(clip.duration) if mode=="hold" else 1.0-t
	var target:String=art_override if not art_override.is_empty() else keys[1].shape
	var shape:Dictionary
	var phase:String=""
	if mode=="move":
		var progress:float=clampf(seconds/maxf(1.0,setup_duration*.8),0,1)
		if clip.get("setup","")=="reference":
			shape=_key_shape(keys[0]) if clip.kind=="dynamic" else data.shapes[target]
			phase="Settle into position"
		else:
			shape=blend(_key_shape(keys[0]),data.shapes[target],smoothstep(0,1,progress))
			phase="Move gently" if progress<1 else "Ready to hold"
	elif mode=="hold" and clip.kind=="sequence":
		var start:float=0;var index:int=0
		for i in clip.practice_parts.size():
			index=i
			if seconds<start+float(clip.practice_parts[i].duration):break
			if i<clip.practice_parts.size()-1:start+=float(clip.practice_parts[i].duration)
		var part:Dictionary=clip.practice_parts[index]
		shape=data.shapes[part.shape];phase=part.cue
		var age:float=seconds-start
		if index>0 and age<1.0:
			var previous:Dictionary=data.shapes[clip.practice_parts[index-1].shape]
			var center:Dictionary=data.shapes[clip.center]
			shape=blend(previous,center,smoothstep(0,1,age*2)) if age<.5 else blend(center,shape,smoothstep(0,1,(age-.5)*2))
			phase="Change gently through center"
	elif mode=="hold" and clip.kind!="dynamic":
		shape=data.shapes[target];phase="Hold & breathe"
	else:
		var a:Dictionary=keys[0];var b:Dictionary=keys[-1]
		for i in range(keys.size()-1):
			if t>=float(keys[i].at) and t<=float(keys[i+1].at):a=keys[i];b=keys[i+1];break
		var mix:float=clampf((t-float(a.at))/maxf(.0001,float(b.at)-float(a.at)),0,1)
		shape=blend(_key_shape(a),_key_shape(b),mix if clip.get("continuous",false) else smoothstep(0,1,mix))
		phase=a.get("cue","Move gently") if mix<.5 else b.get("cue","Move gently")
		if clip.get("half_switch","")=="side" and other_half:
			var mirrored:Dictionary=_mirror_upper(shape)
			var age:float=seconds-setup_duration*.5 if mode=="hold" else fposmod(seconds,float(clip.duration)*2)-float(clip.duration)
			var amount:float=smoothstep(0,1,clampf(age,0,1))
			if mode=="preview":amount*=smoothstep(0,1,clampf(float(clip.duration)-age,0,1))
			shape=blend(shape,mirrored,amount);phase="Other side · "+phase
		if clip.get("half_switch","")=="reverse" and other_half:phase="Reverse direction · "+phase
	var breath:float=(sin(seconds*TAU/period(id,mode))+1)*.5
	return {"shape":shape,"phase":phase,"breath":breath}
