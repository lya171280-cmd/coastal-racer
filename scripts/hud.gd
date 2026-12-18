extends CanvasLayer
var steer := 0.0
var accel := 0.0
var brake := 0.0
var handbrake := false
var nitro := false
@onready var game = get_node("/root/GameState")

func _ready():
	_build_ui()

func _build_ui():
	# speed label!
	var speed_label = Label.new()
	speed_label.name = "Speed"
	speed_label.position = Vector2(560, 30)
	speed_label.add_theme_font_size_override("font_size", 42)
	speed_label.text = "0 km/h"
	add_child(speed_label)
	# lap + position!
	var info = Label.new()
	info.name = "Info"
	info.position = Vector2(30, 30)
	info.add_theme_font_size_override("font_size", 28)
	info.text = "LAP 1/3 | POS 1/4"
	add_child(info)
	# nitro bar!
	var nitro_bg = ColorRect.new()
	nitro_bg.color = Color(0, 0, 0, 0.5)
	nitro_bg.position = Vector2(500, 660)
	nitro_bg.size = Vector2(280, 30)
	add_child(nitro_bg)
	var nitro_bar = ColorRect.new()
	nitro_bar.name = "NitroBar"
	nitro_bar.color = Color(0.2, 0.7, 1.0)
	nitro_bar.position = Vector2(502, 662)
	nitro_bar.size = Vector2(276, 26)
	add_child(nitro_bar)
	# condition bar!
	var cond_bg = ColorRect.new()
	cond_bg.color = Color(0, 0, 0, 0.5)
	cond_bg.position = Vector2(500, 620)
	cond_bg.size = Vector2(280, 30)
	add_child(cond_bg)
	var cond_bar = ColorRect.new()
	cond_bar.name = "CondBar"
	cond_bar.color = Color(0.2, 0.9, 0.3)
	cond_bar.position = Vector2(502, 622)
	cond_bar.size = Vector2(276, 26)
	add_child(cond_bar)
	# TOUCH BUTTONS (landscape!)!
	_add_touch_button("SteerL", Vector2(40, 520), Vector2(140, 140), "◀", func(): steer = -1.0, func(): steer = 0)
	_add_touch_button("SteerR", Vector2(210, 520), Vector2(140, 140), "▶", func(): steer = 1.0, func(): steer = 0)
	_add_touch_button("Accel", Vector2(1100, 480), Vector2(140, 180), "GAS", func(): accel = 1.0, func(): accel = 0)
	_add_touch_button("Brake", Vector2(930, 520), Vector2(140, 140), "BRK", func(): brake = 1.0, func(): brake = 0)
	_add_touch_button("Handbrake", Vector2(930, 350), Vector2(120, 100), "HB", func(): handbrake = true, func(): handbrake = false)
	_add_touch_button("Nitro", Vector2(1100, 320), Vector2(140, 120), "N2O", func(): nitro = true, func(): nitro = false)
	# pause!
	_add_touch_button("Pause", Vector2(1200, 20), Vector2(60, 60), "II", func(): get_tree().paused = true, func(): pass)

func _add_touch_button(name: String, pos: Vector2, size: Vector2, text: String, press: Callable, release: Callable):
	var btn = TouchScreenButton.new()
	btn.name = name
	btn.position = pos
	var img = Image.create(int(size.x), int(size.y), false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0.25))
	btn.texture_normal = ImageTexture.create_from_image(img)
	btn.visibility_mode = TouchScreenButton.VISIBILITY_TOUCHSCREEN_ONLY
	add_child(btn)
	var lbl = Label.new()
	lbl.text = text
	lbl.position = pos + size / 2 - Vector2(20, 15)
	lbl.add_theme_font_size_override("font_size", 32)
	add_child(lbl)
	btn.pressed.connect(press)
	btn.released.connect(release)

func _process(_delta):
	var scene = get_tree().current_scene
	var player = scene.get_node_or_null("Player") if scene != null else null
	if player:
		player.apply_touch(steer, accel, brake, handbrake, nitro)
		get_node("Speed").text = str(int(player.speed_kmh)) + " km/h"
		get_node("NitroBar").size.x = 276 * player.nitro_amount / 100
		get_node("CondBar").size.x = 276 * player.condition / 100
