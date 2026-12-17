extends SceneTree
const Profile=preload("res://native/avatar_profile.gd")
const Avatar=preload("res://native/avatar_view.gd")
var checks:int=0
var test_path:String="user://creator-test-"+str(Time.get_ticks_usec())+".json"
func _initialize():call_deferred("run")
func check(ok:bool,message:String) -> bool:
	checks+=1
	if not ok:printerr(message);quit(1)
	return ok
func run():
	root.size=Vector2i(1240,720)
	var scene=load("res://native/main.tscn").instantiate();scene.state_path=test_path;root.add_child(scene);await process_frame
	for width in [1000,1240]:
		root.size=Vector2i(width,720);await process_frame;scene._open_avatar_creator();await process_frame;await process_frame
		var save=scene.find_child("CreatorSave",true,false)
		if not check(save.get_global_rect().end.y<=720 and scene.modal.get_global_rect().end.x<=width,"Creator fits short windows"):return
		if not check(scene.find_child("CreatorPreview",true,false).texture!=null,"Live preview is rendered"):return
		scene.find_child("CreatorCancel",true,false).pressed.emit();await process_frame
	if not check(scene.custom_avatars.is_empty(),"Cancel does not save a draft"):return
	scene._open_avatar_creator();await process_frame
	var editor=scene.avatar_creator
	var body=scene.find_child("CreatorBody",true,false);body.select(1);body.item_selected.emit(1)
	if not check(editor.draft.body_shape=="feminine" and editor.draft.body_width==32,"Body presets update proportions"):return
	scene.find_child("Creator_head_scale",true,false).value=1.2
	scene.find_child("Creator_body_width",true,false).value=39
	var color=scene.find_child("Creator_skin",true,false);color.color=Color("81583f");color.color_changed.emit(color.color)
	if not check(editor.draft.skin=="#81583f" and editor.draft.accent=="#81583f","Skin color includes exposed arms"):return
	for field in ["eye_style","mouth_style","face_detail","accessory"]:
		var option=scene.find_child("Creator_"+field,true,false);option.select(1);option.item_selected.emit(1)
	editor.name_edit.text="<bad>";scene.find_child("CreatorSave",true,false).pressed.emit()
	if not check(scene.custom_avatars.is_empty() and editor.error_label.visible,"Invalid names cannot enter SVG rendering"):return
	editor.name_edit.text="Test companion";scene.find_child("CreatorSave",true,false).pressed.emit();await process_frame
	var id:String=scene.settings.avatar
	if not check(id.begins_with("custom_") and scene.custom_avatars.size()==1,"Save installs and selects a custom avatar"):return
	if not check(Avatar.characters[id].name=="Test companion" and Avatar.characters[id].head_scale==1.2,"Saved custom appearance is installed"):return
	var stored:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(test_path))
	if not check(stored.custom_avatars[id].skin=="#81583f" and stored.settings.avatar==id,"Custom profiles persist locally"):return
	scene._open_avatar_creator(id);await process_frame
	scene.avatar_creator.name_edit.text="Renamed";scene.find_child("CreatorSave",true,false).pressed.emit();await process_frame
	if not check(scene.custom_avatars.size()==1 and scene.settings.avatar==id and scene.custom_avatars[id].name=="Renamed","Edit updates the existing stable ID"):return
	scene._open_avatar_creator(id);await process_frame
	scene.find_child("CreatorSaveCopy",true,false).pressed.emit();await process_frame
	if not check(scene.custom_avatars.size()==2 and scene.settings.avatar!=id,"Save as new preserves the original"):return
	scene._open_avatar_creator(id);await process_frame
	scene.avatar_creator.name_edit.text="Unsaved";scene.find_child("CreatorCancel",true,false).pressed.emit();await process_frame
	if not check(scene.custom_avatars[id].name=="Renamed","Editing uses an isolated draft"):return
	var template:Dictionary=scene.custom_avatars[id].duplicate(true)
	var view=Avatar.new();view.configure("sage","sit");root.add_child(view)
	for shape in ["neutral","feminine","masculine"]:
		Profile.body_preset(template,shape);template.head_scale=1.2;view.set_profile(template)
		for pose_id in scene.library.poses:
			for side in ["","left"]:
				var pose:Dictionary=scene.library.poses[pose_id]
				view.set_guidance(pose_id,"hold",2,30,pose.art,side,true)
				if not check(view.texture!=null,"Custom body works in every clip"):return
	view.queue_free()
	var bad:Dictionary=template.duplicate(true);bad.skin='<svg>'
	if not check(Profile.decode_custom({"custom_ok":template,"sage":template,"custom_bad":bad}).size()==1,"Local profile loading validates data and protects built-in IDs"):return
	scene.queue_free();await process_frame
	var reopened=load("res://native/main.tscn").instantiate();reopened.state_path=test_path;root.add_child(reopened);await process_frame
	if not check(reopened.custom_avatars.size()==2 and Avatar.characters[reopened.settings.avatar].name=="Renamed","Saved custom characters survive relaunch"):return
	reopened.queue_free();await process_frame;Avatar.install_custom({});DirAccess.remove_absolute(test_path)
	print("STILL CREATOR: ",checks," layout, edit, persistence, validation, and full-library body checks passed")
	quit(0)
