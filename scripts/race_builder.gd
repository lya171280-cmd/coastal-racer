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
var flow = preload("res://scripts/race_flow.gd").new()

func _ready():
	_build_environment()
	_build_track()
	_build_player()
	_build_ai()
	_build_checkpoints()
	_build_camera()
	_build_touch_ui()
	add_child(flow)
	var audio = preload("res://scripts/audio_manager.gd").new()
	audio.name = "Audio"
	add_child(audio)
	flow.start_countdown()
	_countdown_ui()
	print("RACE_READY!")
	# screenshot evidence (fixed user://evidence path — Task 7)!
	await get_tree().create_timer(2.0).timeout
	_save_evidence_screenshot("user://evidence/racer_01_start.png")

func _save_evidence_screenshot(path: String) -> void:
	# Save a viewport evidence PNG. Headless/dummy rendering has no readable
	# viewport image: skip BEFORE get_image() (calling it there emits engine
	# ERRORs) with a loud warning. Directory is created first; save failures
	# are push_error, never silent.
	if DisplayServer.get_name() == "headless":
		push_warning("Evidence screenshot skipped: headless rendering has no viewport image ('%s')." % path)
		return
	var img = get_viewport().get_texture().get_image()
	if img == null:
		push_warning("Evidence screenshot skipped: viewport image unavailable ('%s')." % path)
		return
	var dir = path.get_base_dir()
	if DirAccess.make_dir_recursive_absolute(dir) != OK:
		push_error("Evidence screenshot: cannot create directory '%s'." % dir)
		return
	var err = img.save_png(path)
	if err != OK:
		push_error("Evidence screenshot save failed: '%s' -> %s (%s)." % [path, err, error_string(err)])
	else:
		print("SHOT_SAVE: ", path, " size: ", img.get_size())

func _build_environment():
	# sky + light!
	var sky = Sky.new()
	# HDRI sky (recovered Poly Haven kloofendal 1k replacement — docs/ASSET_LEDGER.md #9)!
	var hdri = load("res://assets/sky/sky.hdr")
	if hdri == null:
		push_error("Missing sky resource 'res://assets/sky/sky.hdr' — procedural sky fallback used. See docs/ASSET_LEDGER.md #9.")
	else:
		var sky_pan = PanoramaSkyMaterial.new()
		# Godot 4.8 property is 'panorama' (the old 'sky_panorama' name caused the
		# "Invalid assignment ... 'sky_panorama'" SCRIPT ERROR for any texture type).
		# The imported CompressedTexture2D is accepted directly (verified Task 7).
		sky_pan.panorama = hdri
		sky.sky_material = sky_pan
	if sky.sky_material == null:
		var sky_mat = ProceduralSkyMaterial.new()
		sky_mat.sky_top_color = Color(0.35, 0.55, 0.85)
		sky_mat.sky_horizon_color = Color(0.75, 0.82, 0.92)
		sky.sky_material = sky_mat
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.fog_enabled = true
	env.fog_light_color = Color(0.7, 0.8, 0.9)
	env.fog_density = 0.001
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.1
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.05
	env.adjustment_saturation = 1.1
	var we = WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -30, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.light_color = Color(1, 0.96, 0.88)
	sun.directional_shadow_max_distance = 150.0
	add_child(sun)
	# graphics manager wiring!
	var gfx = get_node("/root/GraphicsManager")
	gfx.env_node = we
	gfx.sun_node = sun
	gfx.apply_quality(gfx.preset)
	# SEA (coastal!)!
	var sea = MeshInstance3D.new()
	var sea_mesh = PlaneMesh.new()
	sea_mesh.size = Vector2(800, 800)
	sea.mesh = sea_mesh
	var sea_mat = StandardMaterial3D.new()
	sea_mat.albedo_color = Color(0.1, 0.35, 0.55)
	sea_mat.metallic = 0.3
	sea_mat.roughness = 0.1
	sea.material_override = sea_mat
	sea.position = Vector3(0, -2, 0)
	add_child(sea)
	# MOUNTAINS (ring around track!)!
	var mtn_mat = StandardMaterial3D.new()
	mtn_mat.albedo_color = Color(0.5, 0.45, 0.38)
	mtn_mat.roughness = 0.9
	var rock_tex = load("res://assets/textures/rock_color.jpg")
	if rock_tex:
		mtn_mat.albedo_texture = rock_tex
		mtn_mat.uv1_triplanar = true
		mtn_mat.uv1_scale = Vector3(0.05, 0.05, 0.05)
	else:
		push_error("Missing mountain texture 'res://assets/textures/rock_color.jpg' — flat-color fallback material used.")
	for i in range(16):
		var a = i * TAU / 16
		var m = MeshInstance3D.new()
		var cone = CylinderMesh.new()
		cone.top_radius = 5 + randf() * 15
		cone.bottom_radius = 40 + randf() * 30
		cone.height = 30 + randf() * 50
		m.mesh = cone
		m.material_override = mtn_mat
		m.position = Vector3(cos(a) * 260, 10, sin(a) * 260)
		add_child(m)
	# COASTAL BUILDINGS (Poly Haven apartments facade!)!
	var bld = load("res://assets/buildings/modular_urban_apartments_facade.gltf")
	if bld:
		for i in range(6):
			var a = -0.6 + i * 0.35
			var r = 195 + (i % 2) * 18
			var house = bld.instantiate()
			house.position = Vector3(cos(a) * r, 0, sin(a) * r)
			house.rotation.y = a + PI / 2
			house.scale = Vector3.ONE * (2.2 + (i % 3) * 0.5)
			add_child(house)
	else:
		push_error("Missing buildings resource 'res://assets/buildings/modular_urban_apartments_facade.gltf' — buildings skipped.")
	# ELECTRICITY POLES along road!
	var poles = load("res://assets/buildings/modular_electricity_poles.gltf")
	if poles:
		for i in range(10):
			var a = i * TAU / 10 + 0.15
			var r = 138
			var pole = poles.instantiate()
			pole.position = Vector3(cos(a) * r, 0, sin(a) * r)
			pole.rotation.y = a
			pole.scale = Vector3.ONE * 1.6
			add_child(pole)
	else:
		push_error("Missing poles resource 'res://assets/buildings/modular_electricity_poles.gltf' — poles skipped.")
	# BEACH SAND ZONE (PBR!)!
	var sand_mat = StandardMaterial3D.new()
	sand_mat.albedo_color = Color(0.86, 0.78, 0.62)
	sand_mat.roughness = 0.95
	var sand_tex = load("res://assets/textures/sand_color.jpg")
	if sand_tex:
		sand_mat.albedo_texture = sand_tex
		sand_mat.uv1_triplanar = true
		sand_mat.uv1_scale = Vector3(0.15, 0.15, 0.15)
	else:
		push_error("Missing sand texture 'res://assets/textures/sand_color.jpg' — flat-color fallback material used. (Recovered replacement: docs/ASSET_LEDGER.md #10.)")
	var sand_nrm = load("res://assets/textures/sand_normal.jpg")
	if sand_nrm:
		sand_mat.normal_enabled = true
		sand_mat.normal_texture = sand_nrm
	else:
		push_error("Missing sand normal map 'res://assets/textures/sand_normal.jpg' — sand without normal detail. (Recovered replacement: docs/ASSET_LEDGER.md #10.)")
	var beach = MeshInstance3D.new()
	var bm = PlaneMesh.new()
	bm.size = Vector2(120, 260)
	beach.mesh = bm
	beach.material_override = sand_mat
	beach.position = Vector3(-110, -0.4, 0)
	beach.rotation.z = 0.04
	add_child(beach)
	# REAL TREES (Poly Haven island_tree!)!
	var real_tree = load("res://assets/vegetation/island_tree_01.gltf")
	if real_tree:
		for i in range(14):
			var a = i * TAU / 14 + 0.3
			var r = 150 + randf() * 50
			var tree = real_tree.instantiate()
			tree.position = Vector3(cos(a) * r, 0, sin(a) * r)
			tree.rotation.y = randf() * TAU
			tree.scale = Vector3.ONE * (1.2 + randf() * 1.5)
			add_child(tree)
	else:
		push_error("Missing tree resource 'res://assets/vegetation/island_tree_01.gltf' — real trees skipped (primitive roadside trees still built).")
	# TREES along road!
	var tree_trunk = StandardMaterial3D.new()
	tree_trunk.albedo_color = Color(0.4, 0.28, 0.15)
	var tree_leaf = StandardMaterial3D.new()
	tree_leaf.albedo_color = Color(0.15, 0.45, 0.18)
	for i in range(40):
		var a = i * TAU / 40
		var r = 155 + randf() * 30
		var trunk = MeshInstance3D.new()
		var tm = CylinderMesh.new()
		tm.top_radius = 0.3
		tm.bottom_radius = 0.5
		tm.height = 4
		trunk.mesh = tm
		trunk.material_override = tree_trunk
		trunk.position = Vector3(cos(a) * r, 2, sin(a) * r)
		add_child(trunk)
		var leaf = MeshInstance3D.new()
		var lm = SphereMesh.new()
		lm.radius = 2.5
		lm.height = 5
		leaf.mesh = lm
		leaf.material_override = tree_leaf
		leaf.position = trunk.position + Vector3(0, 4.5, 0)
		add_child(leaf)
	# ROAD MARKINGS (center line!)!
	var line_mat = StandardMaterial3D.new()
	line_mat.albedo_color = Color(0.95, 0.95, 0.9)
	for i in range(48):
		var a = i * TAU / 48
		var r = 120 + 30 * sin(a * 2)
		var mark = MeshInstance3D.new()
		var mm = BoxMesh.new()
		mm.size = Vector3(0.4, 0.05, 3)
		mark.mesh = mm
		mark.material_override = line_mat
		mark.position = Vector3(cos(a) * r, 0.8, sin(a) * r)
		mark.look_at_from_position(mark.position, Vector3(cos(a + 0.15) * r, 0.8, sin(a + 0.15) * r), Vector3.UP)
		add_child(mark)
	# REAL TERRAIN (heightmap!)!
	var wg = preload("res://scripts/world_geometry.gd").new()
	var terrain = wg.build_terrain()
	add_child(terrain)
	# OCEAN (animated!)!
	var waves = wg.build_waves()
	waves.name = "Ocean"
	add_child(waves)
	# REAL PBR ROCKS (Poly Haven CC0!)!
	var boulder = load("res://assets/vegetation/boulder_01_final.glb")
	var coast_rock = load("res://assets/vegetation/coast_rocks_01_final.glb")
	if boulder == null:
		push_error("Missing rock resource 'res://assets/vegetation/boulder_01_final.glb' — those rocks will be skipped.")
	if coast_rock == null:
		push_error("Missing rock resource 'res://assets/vegetation/coast_rocks_01_final.glb' — those rocks will be skipped.")
	for i in range(20):
		var a = i * TAU / 20 + 0.13
		var r = 175 + randf() * 60
		var src = boulder if i % 2 == 0 else coast_rock
		if src:
			var rock = src.instantiate()
			rock.position = Vector3(cos(a) * r, 1, sin(a) * r)
			rock.rotation.y = randf() * TAU
			rock.scale = Vector3.ONE * (2.0 + randf() * 3.5)
			add_child(rock)
	# coastal rocks near sea!
	if coast_rock:
		for i in range(10):
			var rock = coast_rock.instantiate()
			rock.position = Vector3(-150 - randf() * 30, -1, -60 + i * 14)
			rock.rotation.y = randf() * TAU
			rock.scale = Vector3.ONE * (1.5 + randf() * 2.5)
			add_child(rock)
	# GUARDRAILS!
	var rail_pts = []
	for i in range(24):
		var a = i * TAU / 24
		var r = 120 + 30 * sin(a * 2)
		rail_pts.append(Vector3(cos(a) * r, 0.5, sin(a) * r))
	for rail in wg.build_guardrail(rail_pts):
		add_child(rail)
	wg.free()  # builder shell only; its meshes are parented above (orphan-leak fix)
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
	# REAL PBR ASPHALT!
	var road_tex = load("res://assets/textures/road_color.jpg")
	if road_tex:
		road_mat.albedo_texture = road_tex
		road_mat.uv1_triplanar = true
		road_mat.uv1_scale = Vector3(0.1, 0.1, 0.1)
	else:
		push_error("Missing asphalt texture 'res://assets/textures/road_color.jpg' — flat-color fallback material used.")
	var road_nrm = load("res://assets/textures/road_normal.jpg")
	if road_nrm:
		road_mat.normal_enabled = true
		road_mat.normal_texture = road_nrm
		road_mat.normal_scale = 1.2
	else:
		push_error("Missing asphalt normal map 'res://assets/textures/road_normal.jpg' — road without normal detail.")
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
	var gs = get_node("/root/GameState")
	var car_file = "res://assets/cars/" + gs.car_files[gs.current_car]
	var glb = load(car_file)
	if glb:
		var model = glb.instantiate()
		model.scale = Vector3(1.2, 1.2, 1.2)
		model.position = Vector3(0, 0.6, 0)
		player.add_child(model)
	else:
		push_error("Missing car model '%s' — player will drive without a visible model." % car_file)
	# apply upgrades!
	player.engine_force_max = 280 + gs.upgrades.engine * 40
	player.nitro_boost = 1.6 + gs.upgrades.nitro * 0.15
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
	if body == player and flow.racing and not flow.finished:
		if flow.checkpoint_hit(idx):
			_finish_race()
		lap = flow.player_lap
		checkpoint_idx = flow.player_checkpoint
		print("CHECKPOINT: ", idx, " LAP: ", flow.player_lap)

func _countdown_ui():
	var lbl = Label.new()
	lbl.name = "Countdown"
	lbl.position = Vector2(580, 300)
	lbl.add_theme_font_size_override("font_size", 96)
	# Parent ONCE under HUD (CanvasLayer in race.tscn); fall back to self only
	# if HUD is absent. (Old code added to Race first, then HUD.add_child(lbl)
	# failed: "Can't add child 'Countdown' to 'HUD', already has a parent 'Race'".)
	var hud_layer = get_node_or_null("HUD")
	if hud_layer:
		hud_layer.add_child(lbl)
	else:
		push_warning("HUD node not found in race scene — Countdown label parented to Race root instead.")
		add_child(lbl)
	# countdown timer!
	var t = 3
	while t > 0:
		if not is_instance_valid(lbl):
			return
		lbl.text = str(t)
		await get_tree().create_timer(1.0).timeout
		t -= 1
	if not is_instance_valid(lbl):
		return
	lbl.text = "GO!"
	flow.racing = true
	await get_tree().create_timer(1.0).timeout
	if is_instance_valid(lbl):
		lbl.queue_free()

func _finish_race():
	var pos = flow.player_pos
	var reward = flow.give_reward(pos)
	get_node("/root/GameState").credits += reward
	get_node("/root/GameState").save_game()
	# go to results!
	var results = preload("res://scenes/results.tscn").instantiate()
	results.race_position = pos
	results.reward = reward
	results.lap_time = flow.best_lap_time
	get_tree().root.add_child(results)
	get_tree().current_scene.queue_free()

func _build_camera():
	var cam = Camera3D.new()
	cam.name = "ChaseCam"
	add_child(cam)
	cam.position = player.position + Vector3(0, 6, 12)
	_look_at_safely(cam, player.position)
	cam.current = true

func _look_at_safely(node: Node3D, target: Vector3) -> void:
	# look_at() requires the node inside the tree; look_at_from_position()
	# works regardless. Still guard null nodes and coincident targets
	# (orientation undefined) with a loud warning instead of an engine ERROR.
	if node == null:
		push_warning("look_at skipped: node is null.")
		return
	var from = node.global_position if node.is_inside_tree() else node.position
	if from.distance_to(target) < 0.01:
		push_warning("look_at skipped: node position and target coincide at %s (no valid orientation)." % from)
		return
	node.look_at_from_position(from, target, Vector3.UP)

func _build_touch_ui():
	# HUD built in hud.gd attached via scene!
	pass

func _process(delta):
	# animate ocean waves!
	var ocean = get_node_or_null("Ocean")
	if ocean:
		ocean.position.y = -1.5 + sin(Time.get_ticks_msec() * 0.001) * 0.4
	# chase camera!
	var cam = get_node_or_null("ChaseCam")
	if cam and player:
		var target_pos = player.position + player.global_transform.basis.z * 12 + Vector3(0, 6, 0)
		cam.position = cam.position.lerp(target_pos, 0.08)
		_look_at_safely(cam, player.position + Vector3(0, 1.5, 0))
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
