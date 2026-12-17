extends Control
@onready var game = get_node("/root/GameState")
var selected := 0

func _ready():
	_build_ui()
	print("GARAGE_READY!")

func _build_ui():
	var bg = ColorRect.new()
	bg.color = Color(0.08, 0.1, 0.16)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var title = Label.new()
	title.text = "GARAGE"
	title.position = Vector2(540, 30)
	title.add_theme_font_size_override("font_size", 56)
	add_child(title)
	var credits = Label.new()
	credits.name = "Credits"
	credits.position = Vector2(950, 50)
	credits.add_theme_font_size_override("font_size", 32)
	credits.text = "CREDITS: " + str(game.credits)
	add_child(credits)
	# car cards!
	for i in range(4):
		_make_car_card(i, Vector2(60 + i * 310, 140))
	# buttons!
	_btn("BACK", Vector2(60, 640), func(): get_tree().change_scene_to_file("res://scenes/title_screen.tscn"))
	_btn("SELECT + DRIVE", Vector2(400, 640), func():
		if selected in game.owned_cars:
			game.current_car = selected
			game.save_game()
			get_tree().change_scene_to_file("res://scenes/race.tscn"))

func _make_car_card(i: int, pos: Vector2):
	var panel = PanelContainer.new()
	panel.position = pos
	panel.size = Vector2(290, 440)
	panel.modulate = Color(0.2, 0.2, 0.25) if i != selected else Color(0.25, 0.35, 0.5)
	add_child(panel)
	var vbox = VBoxContainer.new()
	panel.add_child(vbox)
	var name = Label.new()
	name.text = game.car_names[i]
	name.add_theme_font_size_override("font_size", 26)
	vbox.add_child(name)
	var owned = i in game.owned_cars
	var stats = ["SPEED: " + str(60 + i * 12), "ACCEL: " + str(50 + i * 10), "GRIP: " + str(55 + i * 8), "NITRO: " + str(5 + i * 2)]
	for s in stats:
		var l = Label.new()
		l.text = s
		l.add_theme_font_size_override("font_size", 18)
		vbox.add_child(l)
	if owned:
		var l = Label.new()
		l.text = "✅ OWNED"
		l.add_theme_font_size_override("font_size", 22)
		vbox.add_child(l)
		var up = Button.new()
		up.text = "UPGRADE ENGINE (500)"
		up.pressed.connect(func():
			if game.credits >= 500:
				game.credits -= 500
				game.upgrades.engine = game.upgrades.engine + 1
				game.save_game()
				_refresh())
		vbox.add_child(up)
	else:
		var buy = Button.new()
		buy.text = "BUY: " + str(game.car_prices[i]) + " CR"
		buy.disabled = game.credits < game.car_prices[i]
		buy.pressed.connect(func():
			if game.credits >= game.car_prices[i]:
				game.credits -= game.car_prices[i]
				game.owned_cars.append(i)
				game.save_game()
				_refresh())
		vbox.add_child(buy)
	var sel = Button.new()
	sel.text = "SELECT"
	sel.pressed.connect(func():
		selected = i
		_refresh())
	vbox.add_child(sel)

func _btn(text: String, pos: Vector2, action: Callable):
	var b = Button.new()
	b.text = text
	b.position = pos
	b.size = Vector2(280, 60)
	b.add_theme_font_size_override("font_size", 28)
	b.pressed.connect(action)
	add_child(b)

func _refresh():
	for c in get_children():
		if c is PanelContainer or (c is Button and c.text in ["SELECT + DRIVE"]):
			c.queue_free()
	_build_ui()
