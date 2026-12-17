extends Control
func _ready():
	var bg = ColorRect.new()
	bg.color = Color(0.05, 0.12, 0.25)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var title = Label.new()
	title.text = "COASTAL RACER"
	title.position = Vector2(400, 150)
	title.add_theme_font_size_override("font_size", 72)
	add_child(title)
	var sub = Label.new()
	sub.text = "Championship Edition"
	sub.position = Vector2(460, 250)
	sub.add_theme_font_size_override("font_size", 32)
	add_child(sub)
	_make_button("DRIVE!", Vector2(500, 380), func(): get_tree().change_scene_to_file("res://scenes/race.tscn"))
	_make_button("GARAGE", Vector2(500, 470), func(): get_tree().change_scene_to_file("res://scenes/garage.tscn"))
	_make_button("QUIT", Vector2(500, 560), func(): get_tree().quit())

func _make_button(text: String, pos: Vector2, action: Callable):
	var btn = Button.new()
	btn.text = text
	btn.position = pos
	btn.size = Vector2(280, 70)
	btn.add_theme_font_size_override("font_size", 36)
	btn.pressed.connect(action)
	add_child(btn)
