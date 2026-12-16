extends Node
# ADAPTIVE GRAPHICS QUALITY SYSTEM (4 presets!)!
signal quality_changed(preset: String)

var preset := "HIGH"
var env_node: WorldEnvironment
var sun_node: DirectionalLight3D

func _ready():
	load_settings()

func apply_quality(name: String):
	preset = name
	var vp = get_viewport()
	match name:
		"ULTRA":
			vp.msaa_3d = Viewport.MSAA_4X
			RenderingServer.directional_shadow_atlas_set_size(4096, true)
			if env_node:
				env_node.environment.ssao_enabled = true
				env_node.environment.glow_enabled = true
				env_node.environment.fog_density = 0.0008
			if sun_node:
				sun_node.directional_shadow_max_distance = 250.0
				sun_node.light_angular_distance = 0.5
		"HIGH":
			vp.msaa_3d = Viewport.MSAA_2X
			RenderingServer.directional_shadow_atlas_set_size(2048, true)
			if env_node:
				env_node.environment.ssao_enabled = true
				env_node.environment.glow_enabled = true
				env_node.environment.fog_density = 0.001
			if sun_node:
				sun_node.directional_shadow_max_distance = 150.0
		"MEDIUM":
			vp.msaa_3d = Viewport.MSAA_DISABLED
			RenderingServer.directional_shadow_atlas_set_size(1024, true)
			if env_node:
				env_node.environment.ssao_enabled = false
				env_node.environment.glow_enabled = true
				env_node.environment.fog_density = 0.0015
			if sun_node:
				sun_node.directional_shadow_max_distance = 80.0
		"LOW":
			vp.msaa_3d = Viewport.MSAA_DISABLED
			RenderingServer.directional_shadow_atlas_set_size(512, true)
			if env_node:
				env_node.environment.ssao_enabled = false
				env_node.environment.glow_enabled = false
				env_node.environment.fog_density = 0.003
			if sun_node:
				sun_node.directional_shadow_max_distance = 40.0
				sun_node.shadow_enabled = false
	save_settings()
	quality_changed.emit(name)
	print("QUALITY_APPLIED: ", name)

func save_settings():
	var cfg = ConfigFile.new()
	cfg.set_value("graphics", "preset", preset)
	cfg.save("user://graphics.cfg")

func load_settings():
	var cfg = ConfigFile.new()
	if cfg.load("user://graphics.cfg") == OK:
		preset = cfg.get_value("graphics", "preset", "HIGH")

func auto_detect() -> String:
	# device capability heuristic!
	var name = OS.get_name()
	var mem = OS.get_static_memory_usage()
	if name == "Android":
		return "MEDIUM"
	return "HIGH"
