class_name StillAvatar
extends TextureRect
const Motion=preload("res://native/pose_motion.gd")
const Figure=preload("res://native/figure.gd")
const FPS:=24.0
var preview_rate:float=1.0
var breath_amount:float=-1.0
signal preview_progress(fraction:float)
signal phase_changed(text:String)
# Character identity and expression are independent of the shared pose geometry.
static var geometry:Dictionary={}
static var characters:Dictionary={}
static var texture_cache:Dictionary={}
var avatar_id:String="sage"
var art:String="sit"
var side:String=""
var mood:String="focused"
var idle:bool=false
var elapsed:float=0.0
var hello_until:float=-1.0
var last_key:String=""
var pose_id:String=""
var pose_mode:String=""
var pose_time:float=0.0
var pose_enabled:bool=true
var setup_duration:float=8
var preview_playing:bool=false
var motion_phase:String=""
var profile_override:Dictionary={}

func _profile() -> Dictionary:
	return profile_override if not profile_override.is_empty() else characters[avatar_id]

func set_profile(profile:Dictionary) -> void:
	profile_override=profile.duplicate(true);last_key="";_refresh()

static func install_custom(profiles:Dictionary) -> void:
	load_characters()
	for id in characters.keys():
		if str(id).begins_with("custom_"):characters.erase(id)
	characters.merge(profiles,true);texture_cache.clear()

static func load_characters() -> Dictionary:
	if characters.is_empty():characters=JSON.parse_string(FileAccess.get_file_as_string("res://content/avatars.json"))
	return characters

func configure(character:String,pose:String,pose_side:String="") -> void:
	load_characters()
	if geometry.is_empty():
		var authored:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://content/pose_geometry.json"))
		for name in authored:geometry[name]=Motion.load_data().shapes[name]
	avatar_id=character if characters.has(character) else "sage"
	art=pose;side=pose_side
	expand_mode=TextureRect.EXPAND_IGNORE_SIZE;stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_process(false);_refresh()

func _ready() -> void:
	gui_input.connect(func(event:InputEvent):
		if idle and event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:say_hello())

func set_pose(pose:String,pose_side:String="") -> void:
	if art==pose and side==pose_side:return
	art=pose;side=pose_side;_refresh()

func set_mood(value:String) -> void:
	if mood==value:return
	mood=value;_refresh()

func set_idle(enabled:bool) -> void:
	idle=enabled
	mouse_filter=Control.MOUSE_FILTER_STOP if idle else Control.MOUSE_FILTER_IGNORE
	tooltip_text="Click to say hello" if idle else ""
	set_process(idle or elapsed<hello_until)
	if not idle:scale=Vector2.ONE
	_refresh()

func say_hello() -> void:
	hello_until=elapsed+float(_profile().get("personality",{}).get("greeting_seconds",2.4));set_process(true);_refresh()

func set_preview(id:String,playing:bool=true) -> void:
	pose_id=id;pose_mode="preview";pose_time=0;idle=false;preview_playing=playing;pose_enabled=playing
	motion_phase="" if playing else "Still diagram";last_key=""
	set_process(playing);_refresh()

func toggle_preview() -> bool:
	preview_playing=not preview_playing;pose_enabled=true;set_process(preview_playing)
	if not preview_playing:
		motion_phase="Paused";phase_changed.emit(motion_phase)
	else:last_key="";_refresh()
	return preview_playing

func scrub_preview(fraction:float) -> void:
	if pose_mode!="preview":return
	preview_playing=false
	pose_enabled=true
	set_process(false)
	pose_time=clampf(fraction,0.0,1.0)*(Motion.period(pose_id,"preview")-.001)
	last_key=""
	_refresh()

func replay_preview() -> void:
	pose_time=0;preview_playing=true;pose_enabled=true;last_key="";set_process(true);_refresh()

func set_guidance(id:String,phase:String,seconds:float,duration:float,pose:String,pose_side:String,enabled:bool=true) -> void:
	pose_id=id;pose_mode=phase;pose_time=seconds;setup_duration=duration;art=pose;side=pose_side;pose_enabled=enabled;idle=false;set_process(false);_refresh()

func _process(delta:float) -> void:
	elapsed+=delta
	if pose_mode=="preview" and preview_playing:
		pose_time+=delta*preview_rate
		preview_progress.emit(fposmod(pose_time,Motion.period(pose_id,"preview"))/Motion.period(pose_id,"preview"))
	if idle:
		pivot_offset=size*Vector2(.5,.87)
		var personality:Dictionary=_profile().get("personality",{})
		var breath:float=sin(elapsed*TAU/float(personality.get("breath_period",4.8)))
		var amount:float=float(personality.get("breath_amount",.009))
		scale=Vector2(1.0+breath*amount*.33,1.0+breath*amount)
	elif elapsed>=hello_until and not preview_playing:set_process(false)
	_refresh()

func _refresh() -> void:
	var hello:bool=elapsed<hello_until
	var profile:Dictionary=_profile()
	var interval:float=float(profile.get("personality",{}).get("blink_interval",4.6))
	var blink:bool=idle and fmod(elapsed,interval)>interval-.17
	var expression:String="happy" if hello else (profile.expression if idle and mood=="focused" else mood)
	var wave:int=int(elapsed*float(profile.get("personality",{}).get("wave_speed",4)))%2 if hello else -1
	var animated:bool=not pose_id.is_empty() and pose_enabled and not pose_mode.is_empty() and not hello
	var frame:int=int(fposmod(pose_time,Motion.period(pose_id,pose_mode))*FPS) if animated else -1
	var second_half:bool=animated and pose_mode=="hold" and Motion.data.clips[pose_id].has("half_switch") and pose_time>=setup_duration*.5
	# Setup demonstrations are one-way and must stay at the target after settling.
	if animated and pose_mode=="move":frame=mini(int(pose_time*FPS),int(setup_duration*FPS))
	var key:String="%s:%s:%s:%s:%s:%s:%s:%s:%s:%s"%[avatar_id,art,side,expression,blink,wave,pose_id if animated else "",pose_mode if animated else "",frame,setup_duration if animated and pose_mode=="move" else 0]
	key+=":"+str(second_half)
	if animated and pose_mode=="hold" and Motion.data.clips[pose_id].has("half_switch"):
		key+=":"+str(setup_duration)+":"+str(int(clampf(pose_time-setup_duration*.5,0,1)*FPS))
	if animated and pose_mode=="hold" and Motion.data.clips[pose_id].kind=="sequence":key+=":sequence:"+str(int(pose_time*FPS))
	if not profile_override.is_empty():key+=":"+str(hash(profile_override))
	if key==last_key:return
	last_key=key
	var shape:Dictionary=geometry.get("sit" if hello else art,geometry.sit)
	var breath:float=-1
	var draw_side:String=side
	if animated:
		var sampled:Dictionary=Motion.sample(pose_id,floor(pose_time*FPS)/FPS,pose_mode,art,setup_duration)
		shape=Motion.svg_shape(sampled.shape);breath=sampled.breath
		# Source parts already contain their intended upper-body side and stable base.
		if pose_mode=="hold" and Motion.data.clips[pose_id].kind=="sequence":draw_side=""
		if sampled.phase!=motion_phase:motion_phase=sampled.phase;phase_changed.emit(motion_phase)
	# Draw the breath marker separately. A stationary hold should reuse a
	# single rasterized illustration for its entire duration.
	breath_amount=breath if animated and Motion.data.clips[pose_id].kind=="hold" and pose_mode!="move" else -1.0
	queue_redraw()
	if animated and Motion.data.clips[pose_id].kind=="hold":
		if pose_mode=="hold" or Motion.data.clips[pose_id].setup=="reference":
			key="still:%s:%s:%s:%s:%s"%[avatar_id,art,side,expression,hash(profile_override)]
	if not texture_cache.has(key):
		var svg:String=_svg(shape,profile,draw_side,expression,blink,wave,breath)
		var image:=Image.new()
		var result:Error=image.load_svg_from_string(svg)
		if result!=OK:push_error("Avatar SVG failed: "+key);return
		if texture_cache.size()>=56:texture_cache.erase(texture_cache.keys()[0])
		texture_cache[key]=ImageTexture.create_from_image(image)
	texture=texture_cache[key]

func _draw() -> void:
	if breath_amount<0.0 or size.x<220:return
	var center:=Vector2(35,35)
	var r:=lerpf(7,15,breath_amount)
	draw_circle(center,21,Color("fffaf0bd"),true,-1,true)
	draw_circle(center,r,Color("39736138"),true,-1,true)
	draw_arc(center,r,0,TAU,48,Color("326557"),1.6,true)
	draw_circle(center,3.0,Color("326557"),true,-1,true)

static func _stroke(path:String,color:String,width:float) -> String:
	return '<path d="%s" fill="none" stroke="%s" stroke-width="%s" stroke-linecap="round" stroke-linejoin="round"/>'%[path,color,width]

static func _svg(shape:Dictionary,profile:Dictionary,pose_side:String,expression:String,blink:bool,wave:int,breath:float=-1) -> String:
	var style:String=profile.style
	var figure:=Figure.body(shape,profile,wave)
	var x:float=shape.head[0];var y:float=shape.head[1]
	var scale_factor:float=profile.get("head_scale",1.0)
	if style!="human":scale_factor*=.88
	figure+='<g transform="translate(%s %s) rotate(%s) scale(%s)">'%[x,y,shape.get("head_angle",0),scale_factor]
	var closed:bool=blink or expression in ["calm","rest","happy"] or profile.get("eye_style","")=="soft" or float(shape.get("face_pitch",0))>.3
	if style=="human":
		figure+=Figure.human(profile,shape.get("face_yaw",0),shape.get("face_pitch",0),closed,expression=="happy",shape.get("top_view",false))
	else:figure+=_companion(shape,profile,expression,closed)
	figure+="</g>"
	if pose_side=="left":figure='<g transform="translate(400 0) scale(-1 1)">'+figure+'</g>'
	var mat:String=Figure.mat(profile) if not shape.get("top_view",false) else '<rect x="117" y="39" width="166" height="222" rx="8" fill="%s" opacity=".45"/>'%profile.mat
	return '<svg xmlns="http://www.w3.org/2000/svg" width="800" height="560" viewBox="0 0 400 280">'+mat+figure+'</svg>'

static func _companion(shape:Dictionary,profile:Dictionary,expression:String,closed:bool) -> String:
	var style:String=profile.style
	var x:float=0.0;var y:float=0.0
	var figure:String=_head(profile,x,y)
	figure+='<g opacity="%s">'%[0 if shape.get("top_view",false) else 1]
	x+=float(shape.get("face_yaw",0))*3
	y+=float(shape.get("face_pitch",0))*4
	var face_color:String=profile.skin if style=="robot" and profile.get("head_shape","")=="visor" else profile.hair
	for offset in [-6,6]:
		if closed:figure+=_stroke("M%s %s Q%s %s %s %s"%[x+offset-2,y+1,x+offset,y+(3 if expression!="happy" else -1),x+offset+2,y+1],face_color,1.5)
		else:figure+='<ellipse cx="%s" cy="%s" rx="1.6" ry="%s" fill="%s"/>'%[x+offset,y+1,2.6 if profile.get("eye_style","")=="oval" else 1.6,face_color]
	var mouth:String=profile.get("mouth_style","soft")
	figure+=_stroke("M%s %s Q%s %s %s %s"%[x-3,y+8,x,y+(8 if mouth=="neutral" else (13 if mouth=="smile" or expression=="happy" else 10)),x+3,y+8],face_color,1.4)
	var detail:String=profile.get("face_detail","none")
	for sign in [-1,1]:
		if detail=="blush":figure+='<ellipse cx="%s" cy="%s" rx="4" ry="2" fill="#c57d79" opacity=".5"/>'%[x+sign*11,y+7]
		elif detail=="freckles":
			for offset in [7,10,13]:figure+='<circle cx="%s" cy="%s" r=".7" fill="%s" opacity=".65"/>'%[x+sign*offset,y+6+(offset%2),face_color]
		elif detail=="brows":figure+=_stroke("M%s %sL%s %s"%[x+sign*3,y-5,x+sign*9,y-6],face_color,1.5)
	if profile.get("accessory","")=="glasses":
		for offset in [-6,6]:figure+='<circle cx="%s" cy="%s" r="5" fill="none" stroke="%s" stroke-width="1.4"/>'%[x+offset,y+1,profile.hair]
		figure+=_stroke("M%s %sL%s %s"%[x-1,y+1,x+1,y+1],profile.hair,1.2)
	return figure+"</g>"

static func _head(profile:Dictionary,x:float,y:float) -> String:
	var style:String=profile.style
	var result:String=""
	if style=="rabbit":
		for offset in [-10,10]:
			result+='<ellipse cx="%s" cy="%s" rx="6" ry="17" fill="%s" stroke="%s" stroke-width="1.2"/>'%[x+offset,y-27,profile.skin,profile.hair]
			result+='<ellipse cx="%s" cy="%s" rx="2" ry="11" fill="#dbb9ad"/>'%[x+offset,y-29]
	elif style in ["fox","cat"]:
		result+='<path d="M%s %sL%s %sL%s %sM%s %sL%s %sL%s %s" fill="%s" stroke="%s" stroke-width="1.3"/>'%[x-18,y-8,x-18,y-30,x-4,y-15,x+4,y-15,x+18,y-30,x+18,y-8,profile.skin,profile.hair]
	elif style=="bear":
		for offset in [-16,16]:result+='<circle cx="%s" cy="%s" r="8" fill="%s" stroke="%s" stroke-width="1.2"/>'%[x+offset,y-16,profile.skin,profile.hair]
	elif style=="plant":
		for offset in [-12,0,12]:
			result+='<path d="M%s %sQ%s %s %s %sQ%s %s %s %s" fill="%s"/>'%[x,y-11,x+offset-16,y-34,x+offset,y-43,x+offset+15,y-30,x,y-11,profile.hair]
	if style=="robot":
		result+='<rect x="%s" y="%s" width="39" height="34" rx="%s" fill="%s" stroke="%s" stroke-width="2"/>'%[x-19.5,y-17,16 if profile.get("head_shape","")=="visor" else 10,profile.skin,profile.hair]
		if profile.get("head_shape","")=="visor":result+='<rect x="%s" y="%s" width="30" height="19" rx="8" fill="%s"/>'%[x-15,y-6,profile.hair]
		result+=_stroke("M%s %sL%s %s"%[x,y-17,x,y-25],profile.hair,2)
		result+='<circle cx="%s" cy="%s" r="3" fill="%s"/>'%[x,y-27,profile.shirt]
		return result
	result+='<circle cx="%s" cy="%s" r="%s" fill="%s" stroke="%s" stroke-width="%s"/>'%[x,y,20 if style=="bear" else 18,profile.skin,profile.hair,2 if style=="stick" else 0]
	if style in ["fox","bear","cat","rabbit"]:
		result+='<ellipse cx="%s" cy="%s" rx="12" ry="8" fill="#f0e4d4"/>'%[x,y+8]
		result+='<path d="M%s %sL%s %sL%s %sZ" fill="%s"/>'%[x-2,y+3,x+2,y+3,x,y+6,profile.hair]
		if style=="cat":
			for sign in [-1,1]:
				result+=_stroke("M%s %sL%s %sM%s %sL%s %s"%[x+sign*9,y+7,x+sign*23,y+3,x+sign*10,y+10,x+sign*23,y+13],profile.hair,1)
	return result
