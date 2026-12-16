extends Control
var race_position := 1
var reward := 0
var lap_time := 0.0

func _ready():
	var bg = ColorRect.new()
	bg.color = Color(0.05, 0.1, 0.05) if race_position == 1 else Color(0.1, 0.05, 0.05)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var title = Label.new()
	title.text = "🏆 VICTORY!" if race_position == 1 else "RACE FINISHED"
	title.position = Vector2(440, 120)
	title.add_theme_font_size_override("font_size", 64)
	add_child(title)
	var info = Label.new()
	info.text = "POSITION: %d/4\nREWARD: %d CR\nBEST LAP: %.1fs" % [race_position, reward, lap_time]
	info.position = Vector2(480, 260)
	info.add_theme_font_size_override("font_size", 36)
	add_child(info)
	if race_position == 1:
		var unlock = Label.new()
		unlock.text = "NEXT EVENT UNLOCKED!"
		unlock.position = Vector2(480, 420)
		unlock.add_theme_font_size_override("font_size", 32)
		add_child(unlock)
	_btn("RACE AGAIN", Vector2(300, 540), func():
		get_tree().change_scene_to_file("res://scenes/race.tscn"))
	_btn("GARAGE", Vector2(640, 540), func():
		get_tree().change_scene_to_file("res://scenes/garage.tscn"))
	_btn("MAIN MENU", Vector2(980, 540), func():
		get_tree().change_scene_to_file("res://scenes/title_screen.tscn"))
	print("RESULTS_READY!")

func _btn(text: String, pos: Vector2, action: Callable):
	var b = Button.new()
	b.text = text
	b.position = pos
	b.size = Vector2(260, 70)
	b.add_theme_font_size_override("font_size", 30)
	b.pressed.connect(action)
	add_child(b)
