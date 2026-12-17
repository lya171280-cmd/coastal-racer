extends Control
@onready var gm = get_node("/root/GraphicsManager")

func _ready():
	var bg = ColorRect.new()
	bg.color = Color(0.08, 0.1, 0.16)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var title = Label.new()
	title.text = "GRAPHICS SETTINGS"
	title.position = Vector2(420, 80)
	title.add_theme_font_size_override("font_size", 52)
	add_child(title)
	var y = 220
	for p in ["ULTRA", "HIGH", "MEDIUM", "LOW"]:
		var b = Button.new()
		b.text = p + (" ✓" if gm.preset == p else "")
		b.position = Vector2(480, y)
		b.size = Vector2(320, 70)
		b.add_theme_font_size_override("font_size", 34)
		b.pressed.connect(func():
			gm.apply_quality(p)
			get_tree().reload_current_scene())
		add_child(b)
		y += 90
	var auto = Button.new()
	auto.text = "AUTO DETECT"
	auto.position = Vector2(480, y + 20)
	auto.size = Vector2(320, 70)
	auto.pressed.connect(func():
		gm.apply_quality(gm.auto_detect())
		get_tree().reload_current_scene())
	add_child(auto)
	var back = Button.new()
	back.text = "BACK"
	back.position = Vector2(480, y + 120)
	back.size = Vector2(320, 70)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/title_screen.tscn"))
	add_child(back)
	print("GFX_SETTINGS_READY!")
