class_name StillAvatarProfile
extends RefCounted
# A small, data-only contract shared by the creator and local persistence.
const STYLES=["human","stick","robot","fox","rabbit","bear","cat","plant"]
const CATEGORIES=["people","simple","robots","creatures","garden"]
const NUMBERS={"body_width":[9,40],"arm_width":[6,16],"leg_width":[8,24],"head_scale":[.8,1.2]}
const ENUMS={"style":STYLES,"category":CATEGORIES,"expression":["focused","calm","curious","happy"],"hair_style":["bun","crop","bob","none"],"accessory":["none","glasses"],"head_shape":["round","visor"],"body_shape":["neutral","feminine","masculine"],"eye_style":["dots","oval","soft"],"mouth_style":["soft","smile","neutral"],"face_detail":["none","freckles","blush","brows"]}
static func valid(profile:Variant) -> bool:
	if not profile is Dictionary:return false
	for field in ["name","description"]:
		if not profile.get(field) is String or profile[field].strip_edges().is_empty() or profile[field].length()>(32 if field=="name" else 100):return false
		for forbidden in ["<",">","&",'"',"\n","\r"]:
			if forbidden in profile[field]:return false
	for field in ["style","category","expression"]:
		if not profile.has(field):return false
	for field in ENUMS:
		if profile.has(field) and not profile[field] in ENUMS[field]:return false
	var color_regex:=RegEx.new();color_regex.compile("^#[0-9a-fA-F]{6}$")
	for field in ["skin","hair","shirt","pants","accent","mat"]:
		if not profile.get(field) is String or not color_regex.search(profile[field]):return false
	for field in NUMBERS:
		if profile.has(field):
			var value:Variant=profile[field]
			if not (value is float or value is int) or not is_finite(float(value)) or value<NUMBERS[field][0] or value>NUMBERS[field][1]:return false
	if profile.has("personality"):
		if not profile.personality is Dictionary:return false
		var bounds:Dictionary={"breath_period":[3.5,8],"breath_amount":[0,.012],"blink_interval":[3,8],"wave_speed":[2,5],"greeting_seconds":[1.5,3.5]}
		for field in profile.personality:
			if not bounds.has(field):return false
			var value:Variant=profile.personality[field]
			if not (value is float or value is int) or not is_finite(float(value)) or value<bounds[field][0] or value>bounds[field][1]:return false
	return true

static func decode_custom(value:Variant) -> Dictionary:
	var result:Dictionary={}
	if not value is Dictionary:return result
	var id_regex:=RegEx.new();id_regex.compile("^custom_[a-z0-9_]{1,48}$")
	for id in value:
		if id is String and id_regex.search(id) and valid(value[id]):result[id]=value[id].duplicate(true)
	return result

static func body_preset(profile:Dictionary,shape:String) -> void:
	profile.body_shape=shape
	profile.body_width=32 if shape=="feminine" else (36 if shape=="masculine" else 30)
	profile.arm_width=10 if shape=="feminine" else (14 if shape=="masculine" else 12)
	profile.leg_width=20 if shape=="feminine" else (22 if shape=="masculine" else 18)
