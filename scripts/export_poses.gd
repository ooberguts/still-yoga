extends SceneTree
const Avatar=preload("res://native/avatar_view.gd")

func _initialize() -> void:
	var view:=Avatar.new()
	view.configure("sage","sit")
	for art in Avatar.geometry:
		for side in ["","left"]:
			var file:=FileAccess.open("res://assets/poses/"+art+("_left" if side=="left" else "")+".svg",FileAccess.WRITE)
			if file==null:
				push_error("Could not write "+art)
				view.free()
				quit(1)
				return
			file.store_string(Avatar._svg(Avatar.geometry[art],Avatar.characters.sage,side,"focused",false,-1))
	view.free()
	print("Exported ",Avatar.geometry.size()*2," native illustrations")
	quit()
