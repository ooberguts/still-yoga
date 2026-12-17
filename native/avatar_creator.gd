class_name StillAvatarCreator
extends RefCounted
const Avatar=preload("res://native/avatar_view.gd")
const Profile=preload("res://native/avatar_profile.gd")
var host:Control
var draft:Dictionary
var editing_id:String=""
var preview:TextureRect
var name_edit:LineEdit
var error_label:Label
var sliders:Dictionary={}

func open(app:Control,id:String="",copy:bool=false) -> void:
	host=app;editing_id=id if id.begins_with("custom_") and not copy else ""
	draft=Avatar.load_characters().get(id,Avatar.characters.sage).duplicate(true)
	if editing_id.is_empty():draft.name="My avatar" if id.is_empty() else draft.name+" copy"
	if id.is_empty():draft.expression="focused"
	draft.description="Made by you."
	if not draft.has("body_shape"):
		draft.body_shape="neutral"
		draft.body_width=draft.get("body_width",11 if draft.style=="stick" else (32 if draft.style=="robot" else 36))
		draft.arm_width=draft.get("arm_width",9 if draft.style=="stick" else (13 if draft.style=="robot" else 12))
		draft.leg_width=draft.get("leg_width",10 if draft.style=="stick" else (18 if draft.style=="robot" else 21))
	var col:VBoxContainer=host._open_modal(980,450,"Create your avatar" if editing_id.is_empty() else "Edit your avatar")
	var layout:HBoxContainer=host._h(col,26)
	var preview_col:VBoxContainer=host._v(layout,10);preview_col.custom_minimum_size.x=260
	preview=host._art(host._panel(preview_col,host.SAGE,4),"stand","",250,"sage");preview.name="CreatorPreview";preview.custom_minimum_size.x=250
	preview.set_profile(draft)
	var poses:OptionButton=_option(preview_col,"Preview pose",["stand","sit","cat","lunge","fold"],"stand",func(value:String):preview.set_pose(value))
	poses.name="CreatorPose"
	host._paragraph(preview_col,"Your character uses every movement animation. Body presets are starting points; adjust them however you like.",13)
	var scroll:=ScrollContainer.new();scroll.custom_minimum_size=Vector2(420,430);scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL;scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layout.add_child(scroll)
	var form:VBoxContainer=host._v(scroll,14);form.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	host._label(form,"Name",14,host.INK)
	name_edit=LineEdit.new();name_edit.name="CreatorName";name_edit.text=draft.name;name_edit.max_length=32;name_edit.custom_minimum_size.y=44;form.add_child(name_edit)
	name_edit.text_changed.connect(func(value:String):draft.name=value)
	_option(form,"Character",Profile.STYLES,draft.style,func(value:String):
		draft.style=value;draft.category="people" if value=="human" else ("simple" if value=="stick" else ("robots" if value=="robot" else ("garden" if value=="plant" else "creatures")));_refresh()).name="CreatorStyle"
	host._rule(form);host._label(form,"Body & proportions",20,host.INK,true)
	_option(form,"Body preset",["neutral","feminine","masculine"],draft.get("body_shape","neutral"),func(value:String):
		Profile.body_preset(draft,value)
		for key in sliders:sliders[key].value=draft.get(key,1.0)
		_refresh()).name="CreatorBody"
	_slider(form,"Body width","body_width",9,40,1)
	_slider(form,"Arm width","arm_width",6,16,1)
	_slider(form,"Leg width","leg_width",8,24,1)
	_slider(form,"Head size","head_scale",.8,1.2,.02)
	host._rule(form);host._label(form,"Colors",20,host.INK,true)
	for field in ["skin","shirt","pants","hair","mat"]:_color(form,field)
	host._rule(form);host._label(form,"Face & hair",20,host.INK,true)
	for item in [["Hair","hair_style",["bun","crop","bob","none"],"bun"],["Eyes","eye_style",["dots","oval","soft"],"dots"],["Mouth","mouth_style",["soft","smile","neutral"],"soft"],["Face detail","face_detail",["none","freckles","blush","brows"],"none"],["Accessory","accessory",["none","glasses"],"none"],["Resting expression","expression",["focused","calm","curious","happy"],"focused"]]:
		var field:String=item[1]
		_option(form,item[0],item[2],draft.get(field,item[3]),func(value:String):draft[field]=value;_refresh()).name="Creator_"+field
	error_label=host._paragraph(form,"",13,host.CLAY);error_label.name="CreatorError";error_label.visible=false
	host._button(host.modal_footer,"Cancel",func():host._avatars()).name="CreatorCancel"
	var space:=Control.new();space.size_flags_horizontal=Control.SIZE_EXPAND_FILL;host.modal_footer.add_child(space)
	if not editing_id.is_empty():host._button(host.modal_footer,"Save as new",func():_save(true)).name="CreatorSaveCopy"
	host._button(host.modal_footer,"Save & use avatar",func():_save(false),true).name="CreatorSave"
	_refresh()

func _refresh() -> void:
	preview.set_profile(draft);preview.set_mood(draft.expression)

func _option(parent:Node,title:String,values:Array,current:String,changed:Callable) -> OptionButton:
	var row:HBoxContainer=host._h(parent,12);host._label(row,title,14,host.INK).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var option:=OptionButton.new();option.custom_minimum_size=Vector2(180,42);row.add_child(option)
	for value in values:option.add_item(str(value).capitalize())
	option.select(maxi(0,values.find(current)));option.item_selected.connect(func(index:int):changed.call(values[index]))
	return option

func _slider(parent:Node,title:String,key:String,low:float,high:float,step:float) -> void:
	var row:HBoxContainer=host._h(parent,12);host._label(row,title,14,host.INK).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var number:Label=host._label(row,"",13,host.MUTED)
	var slider:=HSlider.new();slider.name="Creator_"+key;slider.min_value=low;slider.max_value=high;slider.step=step;slider.value=float(draft.get(key,1));slider.custom_minimum_size=Vector2(200,25);parent.add_child(slider);sliders[key]=slider
	number.text="%.0f%%"%(slider.value*100) if key=="head_scale" else str(int(slider.value))
	slider.value_changed.connect(func(value:float):draft[key]=value;number.text="%.0f%%"%(value*100) if key=="head_scale" else str(int(value));_refresh())

func _color(parent:Node,key:String) -> void:
	var row:HBoxContainer=host._h(parent,12);host._label(row,key.capitalize(),14,host.INK).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var color:=ColorPickerButton.new();color.name="Creator_"+key;color.color=Color(draft[key]);color.edit_alpha=false;color.custom_minimum_size=Vector2(180,38);row.add_child(color)
	color.color_changed.connect(func(value:Color):
		draft[key]="#"+value.to_html(false)
		if key=="skin":draft.accent=draft.skin
		_refresh())

func _save(as_new:bool) -> void:
	draft.name=name_edit.text.strip_edges()
	if not Profile.valid(draft):error_label.text="Use a name with letters or numbers, without markup symbols.";error_label.visible=true;return
	host._commit_avatar(draft,editing_id if not as_new else "")
