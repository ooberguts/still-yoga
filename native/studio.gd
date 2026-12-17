extends Control

# The distant hills can stretch with the window. Draw the sun separately
# so its disk stays circular on narrow panels and in the wide player.
const LANDSCAPE=preload("res://assets/ui/studio.svg")

func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw() -> void:
	var sky:=StyleBoxFlat.new()
	sky.bg_color=Color("fae7cb")
	sky.set_corner_radius_all(roundi(minf(size.x/30.0,size.y/22.5)))
	draw_style_box(sky,Rect2(Vector2.ZERO,size))
	var center:=size*Vector2(.732,.255)
	var r:float=minf(.095*size.x,.13*size.y)
	draw_circle(center,r*1.27,Color("f7d6aa"),true,-1,true)
	draw_circle(center,r,Color("eeab6e"),true,-1,true)
	draw_texture_rect(LANDSCAPE,Rect2(Vector2.ZERO,size),false)
