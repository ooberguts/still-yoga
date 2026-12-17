extends Control
const R = preload("res://native/routines.gd")
const Clock = preload("res://native/player_clock.gd")
const Avatar = preload("res://native/avatar_view.gd")
const AvatarProfile=preload("res://native/avatar_profile.gd")
const AvatarCreator=preload("res://native/avatar_creator.gd")
const Motion=preload("res://native/pose_motion.gd")
const GREEN=Color("245347")
const PAPER = Color("f8f6ef")
const INK = Color("1e3933")
const MUTED = Color("5e6f67")
const CLAY = Color("a44930")
const LINE = Color("dedfd6")
const SAGE = Color("e7ece2")
var library: Dictionary
var config: Dictionary = {"minutes":15,"focus":["full"],"gentle":true,"warmup":false,"seed":13}
var settings: Dictionary = {"volume":70,"sound":"Soft bell","countdown":true,"voice":false,"avatar":"sage","motion":true,"pose_motion":true}
var saved: Array = []
var history: Array = []
var screen: String = "practice"
var root_ui: Control
var content: VBoxContainer
var modal: PanelContainer
var modal_shade: ColorRect
var chosen: Dictionary = {}
var clock: RefCounted
var time_label: Label
var remaining_label: Label
var pause_label: Label
var play_button: Button
var phase_progress: ProgressBar
var art_control: TextureRect
var pose_label: Label
var audio: AudioStreamPlayer
var serif: SystemFont
var sans: SystemFont
var warning_key: String = ""
var internal_key: String = ""
var skipped: int = 0
var recorded: bool = false
var saved_scroll: float = 0.0
var library_tab: String = "mady"
var modal_footer: HBoxContainer
var builder_summary: Label
var builder_count: Label
var builder_art: TextureRect
var main_scroll: ScrollContainer
var reflow_pending: bool = false
var show_gentle: bool = false
var movement_query: String = ""
var avatar_category:String="all"
var avatar_scroll:int=0
var modal_scroll:ScrollContainer
var custom_avatars:Dictionary={}
var avatar_creator:RefCounted
var movement_kind:String=""
var return_to_preview:bool=false
var preview_scroll:int=0
var focus_view:bool=false
var segment_progress:ProgressBar
var cue_label:Label
var duration_presets:Array[Button]=[]
var state_path:String="user://still.json"

func _ready() -> void:
	_configure_window()
	library = R.load_library()
	serif = SystemFont.new()
	serif.font_names = PackedStringArray(["Georgia","Cambria","Times New Roman"])
	sans = SystemFont.new()
	sans.font_names = PackedStringArray(["Helvetica Neue","Segoe UI","Arial"])
	sans.font_weight=400
	var app_theme := Theme.new()
	app_theme.default_font = sans
	app_theme.default_font_size = 16
	app_theme.set_color("font_color","Label",INK)
	app_theme.set_color("font_color","Button",INK)
	app_theme.set_color("font_color","CheckBox",INK)
	for control in ["CheckBox","OptionButton"]:
		for state in ["font_color","font_hover_color","font_pressed_color","font_hover_pressed_color","font_focus_color"]:
			app_theme.set_color(state,control,INK)
	for state in ["normal","hover","pressed","focus"]:
		app_theme.set_stylebox(state,"OptionButton",_box(Color("fffefa"),5,LINE,10))
	app_theme.set_icon("arrow","OptionButton",load("res://assets/ui/arrow.svg"))
	app_theme.set_stylebox("normal","LineEdit",_box(Color("fffefa"),5,LINE,8))
	app_theme.set_stylebox("focus","LineEdit",_box(Color("fffefa"),5,CLAY,8))
	app_theme.set_color("font_color","LineEdit",INK)
	app_theme.set_color("font_placeholder_color","LineEdit",MUTED)
	var slider_track:=_box(LINE,3,Color.TRANSPARENT,0);slider_track.content_margin_top=3;slider_track.content_margin_bottom=3
	app_theme.set_stylebox("slider","HSlider",slider_track)
	app_theme.set_stylebox("grabber_area","HSlider",_box(Color("c5cfb5"),3,Color.TRANSPARENT,0))
	for state in ["grabber","grabber_highlight","grabber_disabled"]:
		app_theme.set_icon(state,"HSlider",load("res://assets/ui/knob.svg"))
	theme = app_theme
	audio = AudioStreamPlayer.new()
	add_child(audio)
	_load_state()
	DisplayServer.screen_set_keep_on(false)
	_render()
	resized.connect(_schedule_reflow)

func _configure_window() -> void:
	var window:=get_window()
	var scale:float=1.0
	if DisplayServer.get_name()!="headless":
		if OS.get_name()=="macOS":scale=maxf(1.0,DisplayServer.screen_get_max_scale())
		elif OS.get_name()=="Windows":scale=maxf(1.0,DisplayServer.screen_get_dpi()/96.0)
	window.content_scale_size=Vector2i.ZERO
	window.content_scale_factor=scale
	if DisplayServer.get_name()!="headless":
		var usable:Rect2i=DisplayServer.screen_get_usable_rect()
		window.min_size=Vector2i(Vector2(1000,720)*scale)
		window.size=Vector2i(Vector2(1240,850)*scale).min(usable.size-Vector2i(64,96))
		window.position=usable.position+(usable.size-window.size)/2

func _load_state() -> void:
	if not FileAccess.file_exists(state_path): return
	var data = JSON.parse_string(FileAccess.get_file_as_string(state_path))
	if data is not Dictionary: return
	custom_avatars=AvatarProfile.decode_custom(data.get("custom_avatars",{}));Avatar.install_custom(custom_avatars)
	if data.get("settings") is Dictionary:
		settings.merge(data.settings,true)
		settings.volume = clampi(int(settings.volume),0,100)
		if not Avatar.load_characters().has(settings.avatar):settings.avatar="sage"
	if data.get("saved") is Array: saved = data.saved
	if data.get("history") is Array: history = data.history

func _save_state() -> void:
	var file := FileAccess.open(state_path,FileAccess.WRITE)
	if file: file.store_string(JSON.stringify({"settings":settings,"saved":saved,"history":history,"custom_avatars":custom_avatars}))

func _box(color: Color, radius: int = 12, border: Color = Color.TRANSPARENT, margin: int = 22) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	s.set_border_width_all(1 if border.a > 0 else 0)
	s.border_color = border
	s.content_margin_left=margin;s.content_margin_right=margin;s.content_margin_top=margin;s.content_margin_bottom=margin
	return s

func _v(parent: Node, separation: int = 14) -> VBoxContainer:
	var b := VBoxContainer.new();b.add_theme_constant_override("separation",separation);parent.add_child(b);return b

func _h(parent: Node, separation: int = 16) -> HBoxContainer:
	var b := HBoxContainer.new();b.add_theme_constant_override("separation",separation);parent.add_child(b);return b

func _label(parent: Node, text: String, size: int = 16, color: Color = INK, fancy: bool = false) -> Label:
	var l := Label.new();l.text=text;l.add_theme_font_size_override("font_size",size);l.add_theme_color_override("font_color",color)
	if fancy: l.add_theme_font_override("font",serif)
	parent.add_child(l);return l

func _paragraph(parent: Node, text: String, size: int = 15, color: Color = MUTED) -> Label:
	var l := _label(parent,text,size,color);l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	l.add_theme_constant_override("line_spacing",4);return l

func _eyebrow(parent: Node, text: String) -> Label:
	return _label(parent,text.to_upper(),12,MUTED)

func _button(parent: Node, text: String, action: Callable, primary: bool = false, selected: bool = false) -> Button:
	var b := Button.new();b.text=text;b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND;b.custom_minimum_size.y=44
	b.add_theme_font_size_override("font_size",14)
	var base:Color=CLAY if primary else (GREEN if selected else Color("fffefa"))
	b.add_theme_stylebox_override("normal",_box(base,7,Color.TRANSPARENT if primary else LINE,12))
	b.add_theme_stylebox_override("hover",_box(base.darkened(.035),7,CLAY if primary else Color("b2bea0"),12))
	b.add_theme_stylebox_override("pressed",_box(base.darkened(.08),7,Color("b2bea0"),12))
	b.add_theme_stylebox_override("disabled",_box(base,7,LINE,12))
	b.add_theme_stylebox_override("focus",_box(Color.TRANSPARENT,7,Color("c99b6b"),12))
	b.add_theme_color_override("font_color",Color.WHITE if primary or selected else INK)
	b.add_theme_color_override("font_hover_color",Color.WHITE if primary or selected else INK)
	b.add_theme_color_override("font_pressed_color",Color.WHITE if primary or selected else INK)
	b.add_theme_color_override("font_focus_color",Color.WHITE if primary or selected else INK)
	b.add_theme_color_override("font_disabled_color",Color.WHITE if selected else MUTED)
	b.pressed.connect(action);parent.add_child(b);return b

func _panel(parent: Node, color: Color = Color("fffefa"), margin: int = 24) -> PanelContainer:
	var p := PanelContainer.new();p.add_theme_stylebox_override("panel",_box(color,12,LINE,margin));parent.add_child(p);return p

func _spacer(parent: Node, height: int = 10) -> Control:
	var s := Control.new();s.custom_minimum_size.y=height;parent.add_child(s);return s

func _art(parent: Node, art: String, side: String = "", height: int = 240, character: String = "") -> TextureRect:
	var t:=Avatar.new();t.configure(settings.avatar if character.is_empty() else character,art,side)
	t.custom_minimum_size=Vector2(200,height);t.size_flags_horizontal=Control.SIZE_EXPAND_FILL;parent.add_child(t);return t

func _clear() -> void:
	if is_instance_valid(modal_shade): modal_shade.queue_free()
	modal = null;modal_shade=null
	if is_instance_valid(root_ui): remove_child(root_ui);root_ui.queue_free()
	root_ui=Control.new();root_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(root_ui)

func _margin(parent: Node, amount: int) -> MarginContainer:
	var m:=MarginContainer.new();parent.add_child(m)
	for edge in ["left","right","top","bottom"]:m.add_theme_constant_override("margin_"+edge,amount)
	return m

func _rule(parent: Node) -> void:
	var line:=HSeparator.new();var style:=StyleBoxLine.new();style.color=LINE;style.thickness=1
	line.add_theme_stylebox_override("separator",style);parent.add_child(line)

func _go(page: String) -> void:
	screen=page;saved_scroll=0;_render()

func _schedule_reflow() -> void:
	if reflow_pending:return
	reflow_pending=true;call_deferred("_reflow")

func _reflow() -> void:
	reflow_pending=false
	if not is_node_ready() or is_instance_valid(modal_shade):return
	if is_instance_valid(main_scroll) and screen!="player":saved_scroll=main_scroll.scroll_vertical
	_render()

func _nav(parent: Node, text: String, icon: String, action: Callable, selected: bool = false) -> void:
	var b:=_button(parent,text,action,false,selected);b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	b.icon=load("res://assets/ui/%s.svg"%icon);b.add_theme_constant_override("h_separation",12)
	b.add_theme_stylebox_override("normal",_box(GREEN if selected else Color.TRANSPARENT,8,Color.TRANSPARENT,12))

	if selected:
		for state in ["normal","hover","pressed","focus"]:
			b.add_theme_color_override("icon_"+state+"_color",Color(3,3,3))

# Keep scenic art behind the native controls, independent of the animation cache.
func _studio(parent:Control,height:int) -> PanelContainer:
	var stage:=PanelContainer.new()
	stage.name="Studio"
	stage.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	stage.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	stage.custom_minimum_size.y=height
	parent.add_child(stage)
	var landscape:=preload("res://native/studio.gd").new()
	stage.add_child(landscape)
	return stage

func _page_header(title: String, description: String) -> void:
	var header:=_v(content,10)
	_label(header,title,42,INK,true)
	_paragraph(header,description,16)

func _render() -> void:
	_clear()
	if screen == "player": _show_player();return
	var layout:=_h(root_ui,0);layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var side:=_panel(layout,Color("eeefe7"),18);side.custom_minimum_size.x=192
	var sidebar:=_v(side,8)
	var logo:=_h(sidebar,9)
	var mark:=TextureRect.new();mark.texture=preload("res://assets/ui/sun.svg")
	mark.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;mark.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mark.custom_minimum_size.x=39;logo.add_child(mark)
	_label(logo,"still.",40,INK,true)
	_spacer(sidebar,25)
	for item in [["practice","Practice","practice"],["library","Library","library"],["guide","Movements","movement"],["history","History","history"]]:
		var id:String=item[0];_nav(sidebar,item[1],item[2],func():_go(id),screen==id)
	var flex:=_spacer(sidebar);flex.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_nav(sidebar,"Your avatar","avatar",_avatars)
	_nav(sidebar,"Sound & cues","sound",_settings)
	_nav(sidebar,"About & sources","info",_sources)
	main_scroll=ScrollContainer.new();main_scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL;main_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;layout.add_child(main_scroll)
	var center:=CenterContainer.new();center.size_flags_horizontal=Control.SIZE_EXPAND_FILL;main_scroll.add_child(center)
	var margin:=_margin(center,28);margin.custom_minimum_size.x=minf(1168,get_viewport_rect().size.x-208-16)
	content=_v(margin,22);content.custom_minimum_size.x=0
	match screen:
		"practice": _practice()
		"library": _library()
		"guide": _guide()
		"history": _history()
	main_scroll.set_deferred("scroll_vertical",int(saved_scroll))

func _refresh_builder() -> void:
	var r:Dictionary=R.generate(library,config)
	builder_summary.text=r.title
	builder_count.text="%d min   ·   %d movements   ·   %s"%[int(config.minutes),r.steps.size(),"Gentle" if config.gentle else "Standard"]
	for choice in duration_presets:
		var active:bool=choice.get_meta("minutes")==int(config.minutes)
		choice.add_theme_stylebox_override("normal",_box(SAGE if active else Color("fffefa"),8,GREEN if active else LINE,6))
	var art:String="side"
	if "hips" in config.focus:art="butterfly"
	elif "legs" in config.focus:art="fold"
	elif "shoulders" in config.focus:art="seatedTwist"
	elif "calm" in config.focus:art="rest"
	builder_art.call("set_pose",art,"")

func _practice() -> void:
	_page_header("Make time to move.","Choose your time and focus. Keep your music playing and let Still cue each movement.")
	var cols:=_h(content,24)
	var form_panel:=_panel(cols,Color("fffefa"),24);form_panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL;form_panel.size_flags_stretch_ratio=1.32
	var form:=_v(form_panel,17)
	var time_row:=_h(form,16);var time_text:=_v(time_row,4);time_text.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_label(time_text,"Duration",21,INK,true);_label(time_text,"5–45 minutes, including transitions",12,MUTED)
	var minutes:=SpinBox.new();minutes.name="Duration";minutes.min_value=8 if config.warmup else 5;minutes.max_value=45;minutes.step=1;minutes.value=config.minutes;minutes.suffix="min";minutes.custom_minimum_size=Vector2(112,44);time_row.add_child(minutes)
	var slider:=HSlider.new();slider.name="DurationSlider";slider.min_value=minutes.min_value;slider.max_value=45;slider.step=1;slider.value=config.minutes;slider.custom_minimum_size.y=23;form.add_child(slider)
	var quick:=_h(form,6)
	duration_presets.clear()
	for number in [10,15,20,30,45]:
		var n:int=number
		var choice:=_button(quick,"%d min"%n,func():minutes.value=n)
		choice.name="Minutes%d"%n;choice.set_meta("minutes",n)
		choice.custom_minimum_size.y=34;choice.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		choice.add_theme_font_size_override("font_size",13)
		for state in ["hover","pressed","disabled","focus"]:choice.add_theme_stylebox_override(state,_box(SAGE,8,GREEN,6))
		duration_presets.append(choice)
	_rule(form)
	var focus_section:=_v(form,12);var focus_heading:=_h(focus_section)
	_label(focus_heading,"Focus",21,INK,true).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_label(focus_heading,"Choose up to two",12,MUTED)
	var chips:=HFlowContainer.new();chips.add_theme_constant_override("h_separation",8);chips.add_theme_constant_override("v_separation",8);focus_section.add_child(chips)
	for f in library.focuses:
		var id:String=f.id
		var names:Dictionary={"full":"Full body","hips":"Hips","shoulders":"Neck & shoulders","legs":"Legs","calm":"Unwind"}
		_button(chips,names.get(id,f.name),func():_choose_focus(id),false,id in config.focus)
	_rule(form)
	var intensity:=_h(form,6);var level:=_v(intensity,4);level.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_label(level,"Movement range",18,INK,true);_paragraph(level,"Choose a comfortable range.",12)
	_button(intensity,"Gentle",func():config.gentle=true;_render(),false,config.gentle)
	var standard:=_button(intensity,"Standard",func():config.gentle=false;_render(),false,not config.gentle)
	standard.tooltip_text="Includes deeper stretches and more demanding positions."
	var warm_row:=_v(form,5)
	var warm:=CheckBox.new();warm.text="Add a 5-minute walking warm-up";warm.button_pressed=config.warmup;warm_row.add_child(warm)
	_paragraph(warm_row,"Included in your total time." if config.warmup else "Begin with warm muscles, or include the warm-up.",12)
	warm.toggled.connect(func(value:bool):
		config.warmup=value
		if value:config.minutes=maxi(8,int(config.minutes))
		_render())
	var summary_panel:=_panel(cols,Color("fffefa"),12);summary_panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL;summary_panel.size_flags_stretch_ratio=1.0;summary_panel.custom_minimum_size.x=306
	var card:=_v(summary_panel,4)
	var stage:=_studio(card,236);stage.size_flags_vertical=Control.SIZE_EXPAND_FILL
	builder_art=_art(stage,"side","",0);builder_art.custom_minimum_size.x=0
	builder_art.call("set_idle",settings.motion)
	var summary:=_v(_margin(card,12),12)
	_eyebrow(summary,"Your practice")
	builder_summary=_paragraph(summary,"",27,INK);builder_summary.add_theme_font_override("font",serif)
	builder_count=_paragraph(summary,"",14,MUTED)
	var preview:=_button(summary,"Preview practice   →",func():_preview(R.generate(library,config)),true)
	preview.name="PreviewPractice";preview.custom_minimum_size.y=50
	minutes.value_changed.connect(func(value:float):config.minutes=int(value);slider.set_value_no_signal(value);_refresh_builder())
	slider.value_changed.connect(func(value:float):config.minutes=int(value);minutes.set_value_no_signal(value);_refresh_builder())
	_refresh_builder()
	var familiar:=_h(content,16);var copy:=_v(familiar,5);copy.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_label(copy,"From your library",20,INK,true);_paragraph(copy,"Browse Mady Morrison routines and your saved practices.",14)
	_button(familiar,"Open library  →",func():_go("library"))

func _choose_focus(id: String) -> void:
	if id=="full":config.focus=["full"]
	else:
		config.focus.erase("full")
		if id in config.focus:config.focus.erase(id)
		else:
			if config.focus.size()>=2:config.focus.pop_front()
			config.focus.append(id)
		if config.focus.is_empty():config.focus=["full"]
	_render()

func _routine_card(parent: Node, r: Dictionary) -> void:
	var card:=_panel(parent,Color("fffefa"),20);card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var col:=_v(card,16);var row:=_h(col,16)
	var art_panel:=_panel(row,SAGE if r.get("color","")=="sage" else Color("eee5d8"),2)
	var art:=_art(art_panel,r.get("hero","side"),"",100);art.custom_minimum_size.x=114
	var copy:=_v(row,8);copy.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var title:=_paragraph(copy,r.title,22,INK);title.add_theme_font_override("font",serif);title.custom_minimum_size.y=72
	_label(copy,"%s  ·  %d movements"%[R.time_string(R.duration(r)),r.steps.size()],13,MUTED)
	_button(col,"Preview practice  →",func():_preview(r))

func _library() -> void:
	_page_header("Your practice library.","Familiar routines, ready whenever you are.")
	var tabs:=_h(content,8)
	for item in [["mady","Mady Morrison · 10"],["originals","Still originals"],["saved","Saved · %d"%saved.size()]]:
		var id:String=item[0]
		_button(tabs,item[1],func():library_tab=id;saved_scroll=0;_render(),false,library_tab==id)
	if library_tab=="saved":
		if saved.is_empty():
			var empty:=_v(_panel(content,Color("fffefa"),32),16)
			_label(empty,"A place for your favorites.",28,INK,true)
			_paragraph(empty,"Save a custom practice from its preview. It will be waiting here.")
			_button(empty,"Build a practice  →",func():_go("practice"),true)
		for item in saved:
			if not item.has("config"):continue
			var row:=_h(_panel(content,Color("fffefa"),22),16);var copy:=_v(row,6);copy.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			_paragraph(copy,item.name,23,INK).add_theme_font_override("font",serif)
			_label(copy,"%d minutes"%int(item.config.minutes),13,MUTED)
			_button(row,"Preview",func():var r:Dictionary=R.generate(library,item.config);r.title=item.name;_preview(r))
			_button(row,"Remove",func():saved.erase(item);_save_state();_render())
		return
	var grid:=GridContainer.new();grid.columns=2;grid.add_theme_constant_override("h_separation",20);grid.add_theme_constant_override("v_separation",20);content.add_child(grid)
	if library_tab=="mady":
		for p in library.presets:_routine_card(grid,R.preset(library,p.id))
		_paragraph(content,"Music-only stretching companions, ordered by popularity on October 23, 2026. Original Still diagrams and cue sounds. Source links and timing details are in each preview.",12)
	else:
		for item in [["A softer end to your workday",10,["shoulders"]],["A little space in your hips",15,["hips"]],["Leave the day on the mat",20,["calm"]]]:
			var r:Dictionary=R.generate(library,{"minutes":item[1],"focus":item[2],"gentle":true,"seed":13,"warmup":false});r.title=item[0];_routine_card(grid,r)

func _guide() -> void:
	var query:String=movement_query
	_page_header("Movement guide","Study a pose, slow down a sequence or find a gentler variation.")
	var filters:=_h(content,8)
	for item in [["","All movements"],["hold","Holds"],["dynamic","Moving stretches"],["sequence","Sequences"]]:
		var kind:String=item[0]
		_button(filters,item[1],func():movement_kind=kind;_go("guide"),false,kind==movement_kind)
	var search:=LineEdit.new();search.name="MovementSearch";search.placeholder_text="Search movements or areas…";search.clear_button_enabled=true;search.text=query;search.custom_minimum_size.y=48;content.add_child(search)
	var empty:=_paragraph(content,"No movements found. Try another filter or search for an area, such as hips.");empty.name="MovementEmpty";empty.visible=false
	var grid:=GridContainer.new();grid.name="MovementGrid";grid.columns=3 if get_viewport_rect().size.x>=1180 else 2;grid.add_theme_constant_override("h_separation",18);grid.add_theme_constant_override("v_separation",18);content.add_child(grid)
	var fill:=func(text:String):
		for child in grid.get_children():grid.remove_child(child);child.queue_free()
		var count:int=0
		for id in library.poses:
			var p:Dictionary=library.poses[id]
			if movement_kind!="" and Motion.load_data().clips[id].kind!=movement_kind:continue
			if not text.strip_edges().is_empty() and not text.strip_edges().to_lower() in (p.name+" "+p.area).to_lower():continue
			count+=1
			var panel:=_panel(grid,Color("fffefa"),18);panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			var col:=_v(panel,12);col.custom_minimum_size.x=220
			var kind:String=Motion.load_data().clips[id].kind
			var tile:=_panel(col,Color("f6e9db") if kind=="hold" else SAGE,0)
			_art(tile,p.art,"",158)
			_label(col,p.area+"    /    "+{"hold":"Hold","dynamic":"Flow","sequence":"Sequence"}[kind],13,MUTED)
			var title:=_paragraph(col,p.name,22,INK);title.add_theme_font_override("font",serif);title.custom_minimum_size.y=60
			_button(col,"Study movement  →",func():_pose_details(id))
		empty.visible=count==0
	search.text_changed.connect(func(text:String):movement_query=text;fill.call(text));fill.call(query)
	_paragraph(content,"Diagrams simplify the movement. Follow the named side and learn unfamiliar poses with an instructor.",12)

func _history() -> void:
	_page_header("Time well spent.","A quiet record of the practices you’ve finished.")
	var total:float=0
	for h in history:total+=h.seconds
	var stats:=_h(content,20)
	for item in [[str(history.size()),"Practices finished"],[str(int(total/60)),"Minutes of movement"]]:
		var panel:=_panel(stats,Color("fffefa"),24);panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL;var col:=_v(panel,6)
		_label(col,item[0],38,INK,true);_label(col,item[1],14,MUTED)
	if history.is_empty():
		var empty:=_v(_panel(content,SAGE,32),16)
		_label(empty,"Your first practice starts here.",28,INK,true)
		_paragraph(empty,"Complete a session and it will appear in your history.")
		_button(empty,"Build a practice  →",func():_go("practice"),true)
	for i in range(history.size()-1,-1,-1):
		var h:Dictionary=history[i];var row:=_h(_panel(content,Color("fffefa"),22),20);var copy:=_v(row,6);copy.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		_paragraph(copy,h.title,23,INK).add_theme_font_override("font",serif)
		_label(copy,h.date,13,MUTED)
		_label(row,"%s active%s"%[R.time_string(h.seconds)," · moves skipped" if h.skipped>0 else ""],14,MUTED)

func _open_modal(width: int = 760, body_height: int = 470, title: String = "") -> VBoxContainer:
	_close_modal()
	modal_shade=ColorRect.new();modal_shade.color=Color(.12,.17,.14,.35);modal_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(modal_shade)
	modal_shade.mouse_filter=Control.MOUSE_FILTER_STOP
	var center:=CenterContainer.new();center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);modal_shade.add_child(center)
	var actual_width:int=mini(width,int(get_viewport_rect().size.x)-80)
	modal=_panel(center,PAPER,28);modal.custom_minimum_size.x=actual_width
	var outer:=_v(modal,20)
	var top:=_h(outer,16);var heading:=_paragraph(top,title,25,INK);heading.add_theme_font_override("font",serif)
	var close:=_button(top,"×",_dismiss_modal);close.custom_minimum_size=Vector2(40,40);close.tooltip_text="Close (Esc)"
	_rule(outer)
	var scroll:=ScrollContainer.new();modal_scroll=scroll;scroll.custom_minimum_size=Vector2(actual_width-56,mini(body_height,int(get_viewport_rect().size.y)-240));scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;outer.add_child(scroll)
	var inside:=_v(scroll,18);inside.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	modal_footer=_h(outer,12)
	return inside

func _dismiss_modal() -> void:
	if return_to_preview:
		_preview(chosen)
		modal_scroll.set_deferred("scroll_vertical",preview_scroll)
	else:_close_modal()

func _close_modal() -> void:
	return_to_preview=false
	if is_instance_valid(modal_shade):remove_child(modal_shade);modal_shade.queue_free()
	modal_shade=null;modal=null;modal_footer=null

func _link(parent: Node, text: String, url: String) -> void:
	var b:=_button(parent,text+"   ↗",func():OS.shell_open(url));b.alignment=HORIZONTAL_ALIGNMENT_LEFT

func _quiet_button(parent: Node, text: String, action: Callable) -> Button:
	var button:=_button(parent,text,action);button.custom_minimum_size.y=32;button.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	button.add_theme_stylebox_override("normal",_box(Color.TRANSPARENT,4,Color.TRANSPARENT,2))
	button.add_theme_stylebox_override("hover",_box(SAGE,4,Color.TRANSPARENT,2))
	button.add_theme_stylebox_override("pressed",_box(SAGE.darkened(.03),4,Color.TRANSPARENT,2))
	return button

func _preview(r: Dictionary) -> void:
	chosen=r
	var col:=_open_modal(780,460,r.title)
	var meta:=_h(col,16)
	_label(meta,R.time_string(R.duration(r))+" total",22,CLAY,true)
	_label(meta,"%d movements  ·  %s"%[r.steps.size(),"Source-timed transitions" if r.kind=="mady" else "8s transitions"],14,MUTED)
	_paragraph(col,"Mady Morrison companion · Original diagrams and cues" if r.kind=="mady" else "An original practice, balanced on both sides.",14)
	if r.kind=="mady":
		_paragraph(col,"Exercise order, hold lengths and transition gaps follow the source. Our diagrams simplify each movement.",13)
	else:
		_paragraph(col,"Includes a 5-minute walking warm-up." if r.config.get("warmup",false) else "Begin with warm muscles. Take an easy walk before stretching.",13)
	_rule(col)
	var rows:=_v(col,0)
	for i in r.steps.size():
		var step:Dictionary=r.steps[i]
		var row:=_h(_margin(rows,4),14)
		var index:=_label(row,"%02d"%[i+1],13,MUTED);index.custom_minimum_size.x=24
		var diagram:=_art(row,library.poses[step.poseId].art,step.get("side",""),62)
		diagram.custom_minimum_size.x=88;diagram.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
		_paragraph(row,R.step_name(library,step),16,INK)
		_label(row,"%ds"%int(step.duration),14,MUTED)
		var study:=_quiet_button(row,"View pose  →",func():
			preview_scroll=modal_scroll.scroll_vertical
			_pose_details(step.poseId,step.get("side",""),true))
		study.name="Study%d"%i
		if i<r.steps.size()-1:_rule(rows)
	if r.kind=="mady":
		_link(col,"Original video · %s–%s"%[R.time_string(r.sourceStart),R.time_string(r.sourceEnd)],"https://www.youtube.com/watch?v=%s&t=%d"%[r.video,r.sourceStart])
	else:
		_button(col,"Try another variation",func():var cfg:Dictionary=r.config.duplicate(true);cfg.seed=int(cfg.get("seed",13))+37;_preview(R.generate(library,cfg)))
	if r.kind=="generated":
		var already_saved:bool=false
		for item in saved:
			if item.name==r.title and item.config==r.config:already_saved=true
		var save_button:=_button(modal_footer,"Saved to library" if already_saved else "Save practice",_save_practice)
		save_button.disabled=already_saved
	var space:=Control.new();space.size_flags_horizontal=Control.SIZE_EXPAND_FILL;modal_footer.add_child(space)
	var begin:=_button(modal_footer,"Start practice  →",_begin,true);begin.name="StartPractice";begin.custom_minimum_size.x=210
	begin.grab_focus()

func _pose_details(id:String,side:String="",from_preview:bool=false) -> void:
	var p:Dictionary=library.poses[id]
	var col:=_open_modal(960,425,p.name+("  ·  "+side.capitalize() if side!="" else ""))
	return_to_preview=from_preview
	var row:=_h(col,26)
	var demo:=_v(row,12);demo.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	demo.size_flags_stretch_ratio=1.35
	var view:=_art(_studio(demo,295),p.art,side,0);view.name="PoseDemo"
	view.call("set_preview",id,settings.pose_motion)
	var seek:=HSlider.new();seek.name="PoseSeek";seek.max_value=1.0;seek.step=.001
	seek.custom_minimum_size.y=24;seek.tooltip_text="Drag to pause and study a position";demo.add_child(seek)
	var phase:=_paragraph(demo,view.get("motion_phase"),16,GREEN)
	phase.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	view.connect("phase_changed",func(text:String):phase.text=text)
	view.connect("preview_progress",func(fraction:float):seek.set_value_no_signal(fraction))
	var details:=_v(row,12);details.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_eyebrow(details,p.area)
	_movement_details(details,p)
	for source in library.sources:
		if source.id==p.source:_quiet_button(details,"Technique reference   ↗",func():OS.shell_open(source.url))
	if from_preview:_button(modal_footer,"← Back to practice",_dismiss_modal).name="BackToPreview"
	else:_label(modal_footer,"Drag the slider to study a position." if Motion.data.clips[id].get("setup","")!="reference" or Motion.data.clips[id].kind!="hold" else "The small circle is a breathing cue.",14,MUTED)
	_spacer(modal_footer,0).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var slow:=_button(modal_footer,"½ speed",func():pass)
	slow.name="HalfSpeed"
	slow.pressed.connect(func():
		var normal:bool=view.get("preview_rate")==1.0
		view.set("preview_rate",.5 if normal else 1.0)
		slow.text="Normal speed" if normal else "½ speed")
	var play:=_button(modal_footer,"Pause animation" if settings.pose_motion else "Play animation",func():pass,true)
	play.name="PosePreviewPlay";play.custom_minimum_size.x=154
	play.pressed.connect(func():play.text="Pause animation" if view.call("toggle_preview") else "Play animation")
	seek.value_changed.connect(func(value:float):
		view.call("scrub_preview",value)
		play.text="Play animation")
	var replay:=_button(modal_footer,"Replay",func():
		seek.set_value_no_signal(0)
		view.call("replay_preview")
		play.text="Pause animation")
	replay.name="PosePreviewReplay"

func _movement_details(parent: Node, p: Dictionary, include_easier: bool = true) -> void:
	if p.has("viewNote"):_paragraph(parent,p.viewNote,13,CLAY)
	_paragraph(parent,p.entry,16,INK)
	for i in p.cues.size():_paragraph(parent,"%d.  %s"%[i+1,p.cues[i]],14)
	if include_easier:
		_label(parent,"Gentler option",15,INK);_paragraph(parent,p.easier,14)

func _save_practice() -> void:
	var r:Dictionary=chosen.duplicate(true);var col:=_open_modal(560,145,"Save your practice")
	_label(col,"Practice name",14,INK)
	var edit:=LineEdit.new();edit.text=r.title;edit.max_length=80;edit.custom_minimum_size.y=46;col.add_child(edit)
	var error:=_paragraph(col,"Enter a name to save this practice.",13,CLAY);error.visible=false
	var save_action:=func():
		if edit.text.strip_edges().is_empty():error.visible=true;return
		r.title=edit.text.strip_edges();saved.append({"name":r.title,"config":r.config.duplicate(true)});_save_state();_preview(r)
	_button(modal_footer,"Back",func():_preview(r))
	var space:=Control.new();space.size_flags_horizontal=Control.SIZE_EXPAND_FILL;modal_footer.add_child(space)
	_button(modal_footer,"Save to library",save_action,true)
	edit.text_submitted.connect(func(_text:String):save_action.call())
	edit.grab_focus();edit.select_all()

func _settings() -> void:
	if clock and clock.running:_pause()
	var col:=_open_modal(640,470,"Sound & cues")
	_paragraph(col,"Keep your music playing in your usual app. Test a cue to find a comfortable volume.",15)
	var volume_row:=_h(col);_label(volume_row,"Cue volume",17,INK).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var volume_label:=_label(volume_row,"%d%%"%settings.volume,15,MUTED)
	var volume:=HSlider.new();volume.min_value=0;volume.max_value=100;volume.step=1;volume.value=settings.volume;volume.custom_minimum_size.y=28;col.add_child(volume)
	volume.value_changed.connect(func(value:float):settings.volume=int(value);volume_label.text="%d%%"%value;_save_state())
	var tone_row:=_h(col);_label(tone_row,"Cue sound",17,INK).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var options:=OptionButton.new();options.custom_minimum_size=Vector2(210,44);tone_row.add_child(options)
	for option in ["Soft bell","Clear beep","Warm tone"]:options.add_item(option)
	options.select(["Soft bell","Clear beep","Warm tone"].find(settings.sound));options.item_selected.connect(func(index:int):settings.sound=options.get_item_text(index);_save_state())
	_rule(col)
	var countdown:=CheckBox.new();countdown.text="Beep for the last three seconds";countdown.button_pressed=settings.countdown;col.add_child(countdown);countdown.toggled.connect(func(value:bool):settings.countdown=value;_save_state())
	var voice:=CheckBox.new();voice.text="Speak the next movement";voice.button_pressed=settings.voice;col.add_child(voice)
	voice.toggled.connect(func(value:bool):settings.voice=value;_save_state())
	_paragraph(col,"Spoken cues use an installed English voice. Visual cues and beeps work without one.",13)
	_rule(col)
	_paragraph(col,"Low double tone: get into position
Higher chime: begin the hold
Rising tones: practice complete",14)
	_label(modal_footer,"Changes save automatically",12,MUTED).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_button(modal_footer,"Test cues",_test_sound,true)

func _choose_avatar(id: String) -> void:
	if is_instance_valid(modal_scroll):avatar_scroll=modal_scroll.scroll_vertical
	settings.avatar=id;_save_state();_render();_avatars()

func _avatars() -> void:
	if clock and clock.running:_pause()
	var col:=_open_modal(900,470,"Choose your avatar")
	_paragraph(col,"%d companions. The same pose guidance. Choose a look and a personality that feel like you."%Avatar.load_characters().size(),15)
	var filters:=HFlowContainer.new();filters.add_theme_constant_override("h_separation",6);filters.add_theme_constant_override("v_separation",6);col.add_child(filters)
	for category in ["all","mine","people","simple","robots","creatures","garden"]:
		var category_id:String=category
		_button(filters,category.capitalize(),func():avatar_category=category_id;avatar_scroll=0;_avatars(),false,category==avatar_category)
	_button(filters,"+ Create avatar",func():_open_avatar_creator(),true).name="CreateAvatar"
	var cards:=GridContainer.new();cards.name="AvatarGrid";cards.columns=3;cards.add_theme_constant_override("h_separation",16);cards.add_theme_constant_override("v_separation",16);col.add_child(cards)
	var selected_view:TextureRect
	for id in Avatar.load_characters():
		var profile:Dictionary=Avatar.characters[id]
		if avatar_category=="mine" and not str(id).begins_with("custom_"):continue
		if avatar_category not in ["all","mine"] and profile.category!=avatar_category:continue
		var panel:=_panel(cards,SAGE if settings.avatar==id else Color("fffefa"),16);panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var card:=_v(panel,10)
		var view:=_art(card,"sit","",110,id);view.custom_minimum_size.x=160
		if settings.avatar==id:selected_view=view;view.call("set_idle",settings.motion)
		_label(card,profile.name,25,INK,true)
		var description:=_paragraph(card,profile.description,14);description.custom_minimum_size.y=42
		var character_id:String=id
		var choose:=_button(card,"Selected" if settings.avatar==id else "Choose "+profile.name,func():_choose_avatar(character_id),false,settings.avatar==id);choose.disabled=settings.avatar==id
		_quiet_button(card,"Edit character" if str(id).begins_with("custom_") else "Customize a copy",func():_open_avatar_creator(character_id))
	if cards.get_child_count()==0:_paragraph(col,"Your saved characters will appear here. Create your first avatar to get started.",14)
	modal_scroll.set_deferred("scroll_vertical",avatar_scroll)
	var selected_name:String=Avatar.characters[settings.avatar].name
	_label(modal_footer,selected_name,18,INK,true).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var motion:=CheckBox.new();motion.name="IdleMotion";motion.text="Idle motion";motion.button_pressed=settings.motion;modal_footer.add_child(motion)
	motion.toggled.connect(func(value:bool):
		settings.motion=value;_save_state()
		if is_instance_valid(selected_view):selected_view.call("set_idle",value)
		if is_instance_valid(builder_art) and builder_art.is_inside_tree():builder_art.call("set_idle",value))
	var pose_motion:=CheckBox.new();pose_motion.name="PoseMotion";pose_motion.text="Pose animation";pose_motion.button_pressed=settings.pose_motion;modal_footer.add_child(pose_motion)
	pose_motion.tooltip_text="Animate pose demonstrations and practice guidance. Turn off to study still diagrams."
	pose_motion.toggled.connect(func(value:bool):settings.pose_motion=value;_save_state())
	var relax:=_quiet_button(modal_footer,"Relax",func():selected_view.call("set_mood","calm"));relax.disabled=not is_instance_valid(selected_view)
	var hello:=_button(modal_footer,"Say hello",func():selected_view.call("say_hello"),true);hello.disabled=not is_instance_valid(selected_view)

func _open_avatar_creator(id:String="") -> void:
	avatar_creator=AvatarCreator.new();avatar_creator.open(self,id)

func _commit_avatar(profile:Dictionary,existing_id:String="") -> String:
	if not AvatarProfile.valid(profile):return ""
	var id:String=existing_id
	if not custom_avatars.has(id):
		id="custom_"+str(Time.get_ticks_usec())+"_"+str(randi_range(1000,9999))
	custom_avatars[id]=profile.duplicate(true);Avatar.install_custom(custom_avatars)
	settings.avatar=id;avatar_category="mine";avatar_scroll=0;_save_state();_render();_avatars()
	return id

func _sources() -> void:
	var col:=_open_modal(780,490,"About & sources")
	_paragraph(col,"The routine builder uses fixed, sourced movement blocks. Your focus selects the blocks and your available time sets their number and duration. Both sides stay together, with 30–60 second holds and explicit transitions. Longer sessions repeat blocks in rounds.",13)
	_paragraph(col,"These specific combinations have not been professionally reviewed or clinically validated. Still does not assess injuries or prescribe treatment.",12)
	for source in library.sources:_link(col,source.title,source.url);_paragraph(col,source.note,12)
	_eyebrow(col,"ABOUT THE MADY PRESETS")
	_paragraph(col,"An independent sequence companion with original movement diagrams and cue sounds. Source video exercise order, holds and rests are transcribed; intros and outros are omitted. No video, music or Mady branding is bundled. Popularity was checked on October 23, 2026, for music-only stretching videos.",12)
	_link(col,"Mady Morrison · Popular videos","https://www.youtube.com/@madymorrison/videos?view=0&sort=p")
	_paragraph(col,"Use a comfortable range and stop for pain. If you have an injury, condition, or are pregnant, get guidance on movements that suit you. Learn unfamiliar poses with a qualified instructor.",12)
	_paragraph(col,"Everything stays on this device. No accounts, analytics, microphone access or background network requests. Source links open in your browser.",11)
	_link(col,"Built with Godot Engine · MIT license","https://godotengine.org/license/")

func _test_sound() -> void:
	_cue("move")
	get_tree().create_timer(.8).timeout.connect(func():
		if is_inside_tree(): _cue("hold"))

func _cue(kind: String) -> void:
	audio.volume_db=linear_to_db(pow(float(settings.volume)/100.0,2.0)) if settings.volume>0 else -80.0
	audio.pitch_scale=.67 if settings.sound=="Warm tone" else (1.25 if settings.sound=="Clear beep" else 1.0)
	audio.stream=load("res://assets/audio/%s.wav"%kind);audio.play()

func _speak(segment: Dictionary) -> void:
	if not settings.voice:return
	var voices:PackedStringArray=DisplayServer.tts_get_voices_for_language("en")
	if voices.is_empty():return
	var text:String=R.step_name(library,segment)
	if segment.type=="move":text="Next, "+text+". "+library.poses[segment.poseId].entry
	DisplayServer.tts_speak(text,voices[0],int(settings.volume),1.0,.95,0,true)

func _begin() -> void:
	_close_modal();clock=Clock.new(chosen.timeline);clock.start(Time.get_ticks_msec());screen="player";warning_key="";skipped=0;recorded=false;show_gentle=false;focus_view=false;internal_key=""
	DisplayServer.screen_set_keep_on(true);_cue(clock.segment().type);_speak(clock.segment());_render()

func _toggle_focus() -> void:
	focus_view=not focus_view
	_render()

func _show_player() -> void:
	if clock.complete:_complete_screen();return
	var outer:=_v(root_ui,0);outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var header:=_h(_margin(outer,14),12)
	_button(header,"← End practice",_leave)
	var title:=_paragraph(header,chosen.title,15,INK);title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;title.max_lines_visible=2;title.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	var large:=_button(header,"Show instructions" if focus_view else "Large pose",_toggle_focus,false,focus_view)
	large.name="LargePose";large.tooltip_text="Toggle the large pose view (L)"
	_button(header,"Sound & cues",_settings)
	var fullscreen:=_button(header,"Fullscreen",_fullscreen);fullscreen.tooltip_text="Toggle fullscreen (F)"
	_rule(outer)
	var scroll:=ScrollContainer.new();scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;outer.add_child(scroll)
	var margin:=_margin(scroll,20);margin.size_flags_horizontal=Control.SIZE_EXPAND_FILL;margin.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var body:=_h(margin,32);body.size_flags_horizontal=Control.SIZE_EXPAND_FILL;body.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var segment:Dictionary=clock.segment();var p:Dictionary=library.poses[segment.poseId]
	var initial_art:String=p.art;var initial_side:String=segment.get("side","");var initial_name:String=p.name
	if p.has("parts") and segment.type=="hold":
		var at:float=0
		for part in p.parts:
			initial_art=part.art;initial_side=part.get("side","");initial_name=part.name
			at+=float(part.duration)
			if clock.elapsed<at:break
	var compact:bool=get_viewport_rect().size.y<800
	var visual:=_v(body,14);visual.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	visual.size_flags_stretch_ratio=2.35 if focus_view else 1.17
	visual.custom_minimum_size.x=410
	var stage:=_studio(visual,315 if compact else 368)
	stage.size_flags_vertical=Control.SIZE_EXPAND_FILL
	art_control=_art(stage,initial_art,initial_side,0);art_control.custom_minimum_size.x=0
	art_control.call("set_guidance",segment.poseId,segment.type,clock.elapsed,segment.duration,initial_art,initial_side,settings.pose_motion)
	cue_label=_paragraph(visual,"",21 if focus_view else 18,GREEN)
	cue_label.name="MotionCue"
	cue_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var info_margin:=_margin(body,6);info_margin.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	if focus_view:info_margin.custom_minimum_size.x=310
	var info:=_v(info_margin,9 if compact else 14)
	_spacer(info,0).size_flags_vertical=Control.SIZE_EXPAND_FILL
	var side:String=segment.get("side","")
	_eyebrow(info,"Movement %02d of %d"%[int(segment.stepIndex)+1,chosen.steps.size()])
	pose_label=_paragraph(info,initial_name,38 if focus_view or not compact else 31,INK)
	pose_label.add_theme_font_override("font",serif)
	if not side.is_empty():
		var side_label:=_label(info,side.capitalize()+" side",23,GREEN)
		side_label.name="PracticeSide"
	time_label=_label(info,"",102 if focus_view else (70 if compact else 90),CLAY)
	segment_progress=ProgressBar.new();segment_progress.name="MovementProgress";segment_progress.show_percentage=false
	segment_progress.custom_minimum_size.y=7;segment_progress.max_value=segment.duration
	segment_progress.add_theme_stylebox_override("background",_box(LINE,4,Color.TRANSPARENT,0))
	segment_progress.add_theme_stylebox_override("fill",_box(GREEN,4,Color.TRANSPARENT,0))
	info.add_child(segment_progress)
	pause_label=_paragraph(info,"",18,CLAY)
	if not focus_view:
		if segment.type=="move":
			_paragraph(info,p.entry,18,INK)
			_paragraph(info,"The higher chime marks the start of the movement.",15)
		else:
			_movement_details(info,p,false)
		var actions:=_h(info,20)
		var easier:=_quiet_button(actions,"− Hide gentler option" if show_gentle else "+ Gentler option",func():show_gentle=not show_gentle;_render())
		easier.name="Easier"
		if segment.has("sourceTime"):
			var link:=_quiet_button(actions,"Original video  ↗",func():
				if clock.running:_pause()
				OS.shell_open("https://www.youtube.com/watch?v=%s&t=%d"%[chosen.video,segment.sourceTime]))
			link.add_theme_font_size_override("font_size",13)
		if show_gentle:_paragraph(info,p.easier,16,GREEN)
	_spacer(info,0).size_flags_vertical=Control.SIZE_EXPAND_FILL
	phase_progress=ProgressBar.new();phase_progress.show_percentage=false;phase_progress.custom_minimum_size.y=3;phase_progress.max_value=R.duration(chosen);outer.add_child(phase_progress)
	phase_progress.add_theme_stylebox_override("background",_box(LINE,0,Color.TRANSPARENT,0));phase_progress.add_theme_stylebox_override("fill",_box(CLAY,0,Color.TRANSPARENT,0))
	var footer:=_h(_margin(outer,12),18)
	var next_row:=_h(footer,8);next_row.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var preview_index:int=int(segment.stepIndex)+1
	if preview_index<chosen.steps.size():
		var preview_step:Dictionary=chosen.steps[preview_index]
		var thumb:=_panel(next_row,SAGE,0)
		var tiny_art:=_art(thumb,library.poses[preview_step.poseId].art,preview_step.get("side",""),74)
		tiny_art.custom_minimum_size.x=106
		tiny_art.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	var next:=_v(next_row,4);next.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_eyebrow(next,"Up next")
	_paragraph(next,R.step_name(library,chosen.steps[preview_index]) if preview_index<chosen.steps.size() else "Finish & rest",17,INK)
	var controls_center:=CenterContainer.new();controls_center.size_flags_horizontal=Control.SIZE_EXPAND_FILL;footer.add_child(controls_center)
	var controls:=_h(controls_center,10)
	var previous:=_button(controls,"Previous",_previous);previous.tooltip_text="Previous movement (←)"
	play_button=_button(controls,"Pause",_toggle_pause,true);play_button.custom_minimum_size.x=120;play_button.tooltip_text="Pause or resume (Space)"
	var next_button:=_button(controls,"Next",_next);next_button.tooltip_text="Next movement (→)"
	var remaining:=_v(footer,4);remaining.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var caption:=_label(remaining,"Practice remaining",12,MUTED);caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	remaining_label=_label(remaining,"",28,INK);remaining_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	var hints:=_label(outer,"Space  pause / resume     ·     ← →  change movement     ·     L  large pose     ·     F  fullscreen",12,MUTED);hints.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;hints.custom_minimum_size.y=28
	_update_player()

func _update_player() -> void:
	if screen!="player" or not clock or clock.complete or not is_instance_valid(time_label):return
	time_label.text=R.time_string(clock.remaining())
	remaining_label.text=R.time_string(clock.total_remaining())
	play_button.text="Pause" if clock.running else "Resume"
	art_control.call("set_mood","focused" if clock.running else "calm")
	var segment:Dictionary=clock.segment()
	var clip:Dictionary=Motion.load_data().clips[segment.poseId]
	var preparing:bool=segment.type=="move"
	var phase:String="Get ready" if preparing else ("Move gently" if clip.kind=="dynamic" else "Breathe & hold")
	segment_progress.value=clock.remaining()
	if clock.running:
		pause_label.text=phase
		if preparing:cue_label.text=art_control.get("motion_phase") if settings.pose_motion else "Settle into position"
		elif clip.kind=="hold":cue_label.text="Breathe at your own pace"
		elif settings.pose_motion:cue_label.text=art_control.get("motion_phase")
		elif focus_view:cue_label.text="Move within a comfortable range"
		else:cue_label.text="Follow the written cues"
		if not preparing and clock.remaining()<=3:
			pause_label.text="Next movement in %d…"%ceili(clock.remaining()) if segment.stepIndex+1<chosen.steps.size() else "Finishing in %d…"%ceili(clock.remaining())
	else:
		pause_label.text="Paused after an interruption" if clock.interrupted else "Paused"
		cue_label.text="Resume when you’re ready"
	phase_progress.value=R.duration(chosen)-clock.total_remaining()

func _pause() -> void:
	clock.pause(Time.get_ticks_msec());DisplayServer.screen_set_keep_on(false);DisplayServer.tts_stop();_update_player()

func _toggle_pause() -> void:
	if not clock or clock.complete:return
	if clock.running:_pause()
	else:clock.start(Time.get_ticks_msec());DisplayServer.screen_set_keep_on(true);_update_player()

func _next() -> void:
	if not clock:return
	skipped+=1;clock.next(Time.get_ticks_msec());warning_key=""
	if clock.complete:_finish()
	else:
		if clock.running:_cue(clock.segment().type);_speak(clock.segment())
		_render()

func _previous() -> void:
	if not clock:return
	clock.previous(Time.get_ticks_msec());warning_key=""
	if clock.running:_cue(clock.segment().type);_speak(clock.segment())
	_render()

func _leave() -> void:
	_pause();var col:=_open_modal(550,100,"End this practice?");_paragraph(col,"Your session is paused. End it to return to the practice builder, or stay and continue.")
	_button(modal_footer,"Stay in practice",_close_modal)
	var space:=Control.new();space.size_flags_horizontal=Control.SIZE_EXPAND_FILL;modal_footer.add_child(space)
	_button(modal_footer,"End practice",_home,true)

func _home() -> void:
	if clock:clock.running=false
	clock=null;DisplayServer.screen_set_keep_on(false);DisplayServer.tts_stop();screen="practice";saved_scroll=0;_render()

func _fullscreen() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)

func _finish() -> void:
	DisplayServer.screen_set_keep_on(false);DisplayServer.tts_stop()
	if not recorded:
		recorded=true;history.append({"title":chosen.title,"date":Time.get_date_string_from_system(),"seconds":int(clock.active_seconds),"skipped":skipped})
		if history.size()>200:history.pop_front()
		_save_state();_cue("done")
	_render()

func _complete_screen() -> void:
	var center:=CenterContainer.new();center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);root_ui.add_child(center)
	var col:=_v(center,24);col.custom_minimum_size.x=620
	var avatar:=_art(col,"sit","",180);avatar.call("set_mood","happy");avatar.call("set_idle",settings.motion)
	_label(col,"Practice complete.",48,INK,true)
	_paragraph(col,"Take a breath before the next thing.",18)
	_label(col,"%s active time%s"%[R.time_string(clock.active_seconds)," · some movements skipped" if skipped>0 else ""],15,MUTED)
	var actions:=_h(col,12);_button(actions,"Back to practice",_home,true);_button(actions,"Practice again",_begin)

func _process(_delta: float) -> void:
	if screen!="player" or not clock or not clock.running:return
	var result:String=clock.tick(Time.get_ticks_msec())
	if result=="complete":_finish();return
	if result=="changed":warning_key="";_cue(clock.segment().type);_speak(clock.segment());_render();return
	if result=="interrupted":DisplayServer.screen_set_keep_on(false);DisplayServer.tts_stop()
	if settings.countdown and clock.segment().type=="hold" and clock.remaining()<=3 and clock.remaining()>0:
		var key:String="%d:%d"%[clock.index,int(ceil(clock.remaining()))]
		if warning_key!=key:warning_key=key;_cue("countdown")
	var segment:Dictionary=clock.segment();var pose:Dictionary=library.poses[segment.poseId]
	if is_instance_valid(art_control):
		var art:String=pose.art;var side:String=segment.get("side","")
		if pose.has("parts") and segment.type=="hold":
			var at:float=0.0
			var part_index:int=0
			for i in pose.parts.size():
				at+=float(pose.parts[i].duration)
				part_index=i
				if clock.elapsed<at:break
			var part:Dictionary=pose.parts[part_index]
			art=part.art;side=part.get("side","");pose_label.text=part.name
			var key:String="%d:%d"%[clock.index,part_index]
			if key!=internal_key:
				internal_key=key
				if part_index>0:
					_cue("hold")
					if settings.voice:
						var voices:PackedStringArray=DisplayServer.tts_get_voices_for_language("en")
						if not voices.is_empty():DisplayServer.tts_speak(part.name,voices[0],int(settings.volume),1.0,.95,0,true)
		art_control.call("set_guidance",segment.poseId,segment.type,clock.elapsed,segment.duration,art,side,settings.pose_motion)
	_update_player()

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:return
	if is_instance_valid(modal_shade):
		if event.keycode==KEY_ESCAPE:_dismiss_modal()
		return
	if screen!="player" or not clock or clock.complete:return
	match event.keycode:
		KEY_SPACE:_toggle_pause();get_viewport().set_input_as_handled()
		KEY_RIGHT:_next();get_viewport().set_input_as_handled()
		KEY_LEFT:_previous();get_viewport().set_input_as_handled()
		KEY_F:_fullscreen();get_viewport().set_input_as_handled()
		KEY_L:_toggle_focus();get_viewport().set_input_as_handled()
		KEY_ESCAPE:
			if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN:_fullscreen()
			else:_leave()
			get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_PAUSED and clock and clock.running:_pause()
