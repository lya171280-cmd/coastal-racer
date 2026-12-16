extends Node3D
# Builds the coastal mountain race track + all systems!
@onready var game = get_node("/root/GameState")

var player: VehicleBody3D
var ai_cars: Array = []
var checkpoints: Array = []
var lap := 0
var checkpoint_idx := 0
var race_started := false
var race_time := 0.0
var positions := []

func _ready():
	_build_environment()
	_build_track()
	_build_player()
	_build_ai()
	_build_checkpoints()
	_build_camera()
	_build_touch_ui()
	print("RACE_READY!")
	# screenshot evidence!
	await get_tree().create_timer(2.0).timeout
	var img = get_viewport().get_texture().get_image()
	var err = img.save_png("/home/user/shots/racer_01_start.png")
	print("SHOT_SAVE: ", err, " size: ", img.get_size())

func _build_environment():
	# sky + light!
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.35, 0.55, 0.85)
	sky_mat.sky_horizon_color = Color(0.75, 0.82, 0.92)
	var sky = Sky.new()
	sky.sky_material = sky_mat
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.fog_enabled = true
	env.fog_light_color = Color(0.7, 0.8, 0.9)
	env.fog_density = 0.001
	var we = WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -30, 0)
	sun.light_energy = 1.3
	sun.shadow_enabled = true
	add_child(sun)
	# ground (coastal plain!)!
	var ground = StaticBody3D.new()
	var gm = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(600, 1, 600)
	gm.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.45, 0.55, 0.35)
	gm.material_override = mat
	ground.add_child(gm)
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(600, 1, 600)
	col.shape = shape
	ground.add_child(col)
	add_child(ground)

func _build_track():
	# oval mountain road (curved!)!
	var road_mat = StandardMaterial3D.new()
	road_mat.albedo_color = Color(0.22, 0.22, 0.24)
	road_mat.roughness = 0.7
	var curb_mat = StandardMaterial3D.new()
	curb_mat.albedo_color = Color(0.85, 0.85, 0.85)
	# build road segments along an oval path!
	var points = []
	for i in range(48):
		var a = i * TAU / 48
		var r = 120 + 30 * sin(a * 2)
		points.append(Vector3(cos(a) * r, 0.5, sin(a) * r))
	for i in range(points.size()):
		var p1 = points[i]
		var p2 = points[(i + 1) % points.size()]
		var seg = StaticBody3D.new()
		var mesh = MeshInstance3D.new()
		var box = BoxMesh.new()
		var len = p1.distance_to(p2)
		box.size = Vector3(14, 0.5, len + 1)
		mesh.mesh = box
		mesh.material_override = road_mat
		seg.add_child(mesh)
		seg.position = (p1 + p2) / 2
		seg.look_at_from_position(seg.position, p2, Vector3.UP)
		var col = CollisionShape3D.new()
		var shape = BoxShape3D.new()
		shape.size = Vector3(14, 0.5, len + 1)
		col.shape = shape
		seg.add_child(col)
		add_child(seg)

func _build_player():
	player = preload("res://scripts/vehicle_controller.gd").new()
	player.name = "Player"
	# body mesh (from GLB!)!
	var glb = load("res://assets/cars/car_01_pickup.glb")
	if glb:
		var model = glb.instantiate()
		model.scale = Vector3(1.2, 1.2, 1.2)
		model.position = Vector3(0, 0.6, 0)
		player.add_child(model)
	# collision!
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(2.0, 1.2, 4.4)
	col.shape = shape
	col.position = Vector3(0, 0.8, 0)
	player.add_child(col)
	# wheels!
	for pos in [Vector3(-1, 0.42, 1.4), Vector3(1, 0.42, 1.4), Vector3(-1, 0.42, -1.4), Vector3(1, 0.42, -1.4)]:
		var w = VehicleWheel3D.new()
		w.position = pos
		w.use_as_traction = pos.z < 0
		w.use_as_steering = pos.z > 0
		player.add_child(w)
	player.position = Vector3(120, 2, 0)
	add_child(player)

func _build_ai():
	for i in range(3):
		var ai = preload("res://scripts/ai_racer.gd").new()
		ai.name = "AI_" + str(i)
		ai.track_points = _get_track_points()
		var col = CollisionShape3D.new()
		var shape = BoxShape3D.new()
		shape.size = Vector3(2, 1.2, 4.4)
		col.shape = shape
		col.position = Vector3(0, 0.8, 0)
		ai.add_child(col)
		ai.position = Vector3(116 + i * 4, 2, -6 + i * 2)
		add_child(ai)
		ai_cars.append(ai)

func _get_track_points() -> Array:
	var points = []
	for i in range(48):
		var a = i * TAU / 48
		var r = 120 + 30 * sin(a * 2)
		points.append(Vector3(cos(a) * r, 1, sin(a) * r))
	return points

func _build_checkpoints():
	for i in range(8):
		var a = i * TAU / 8
		var r = 120 + 30 * sin(a * 2)
		var cp = Area3D.new()
		var col = CollisionShape3D.new()
		var shape = BoxShape3D.new()
		shape.size = Vector3(20, 5, 2)
		col.shape = shape
		cp.add_child(col)
		cp.position = Vector3(cos(a) * r, 2, sin(a) * r)
		cp.look_at_from_position(cp.position, Vector3(cos(a + 0.2) * r, 2, sin(a + 0.2) * r), Vector3.UP)
		cp.body_entered.connect(_on_checkpoint.bind(i))
		add_child(cp)
		checkpoints.append(cp)

func _on_checkpoint(body, idx):
	if body == player and idx == checkpoint_idx:
		checkpoint_idx = (checkpoint_idx + 1) % 8
		if checkpoint_idx == 0:
			lap += 1
			print("LAP_COMPLETE: ", lap)

func _build_camera():
	var cam = Camera3D.new()
	cam.name = "ChaseCam"
	cam.position = player.position + Vector3(0, 6, 12)
	cam.look_at(player.position, Vector3.UP)
	cam.current = true
	add_child(cam)

func _build_touch_ui():
	# HUD built in hud.gd attached via scene!
	pass

func _process(delta):
	# chase camera!
	var cam = get_node_or_null("ChaseCam")
	if cam and player:
		var target_pos = player.position + player.global_transform.basis.z * 12 + Vector3(0, 6, 0)
		cam.position = cam.position.lerp(target_pos, 0.08)
		cam.look_at(player.position + Vector3(0, 1.5, 0), Vector3.UP)
	if race_started:
		race_time += delta
		# update positions!
		_update_positions()

func _update_positions():
	var all = [{"n": "You", "d": _player_progress()}]
	for ai in ai_cars:
		all.append({"n": ai.name, "d": ai.progress})
	all.sort_custom(func(a, b): return a.d > b.d)
	positions = all

func _player_progress() -> float:
	return lap * 1000 + checkpoint_idx * 125 + player.position.distance_to(checkpoints[checkpoint_idx].position)
