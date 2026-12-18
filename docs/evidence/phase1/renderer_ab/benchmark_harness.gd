extends SceneTree
# Task 8 renderer A/B benchmark harness — EVIDENCE SCRIPT, not game code.
# Run (from project root):
#   godot --headless --path . --script res://docs/evidence/phase1/renderer_ab/benchmark_harness.gd -- --label <name> --out <abs_results.txt> [--shot <abs_png>]
# Windowed (Xvfb example):
#   xvfb-run -a -s "-screen 0 640x360x24" godot --audio-driver Dummy --resolution 640x360 --path . --script res://docs/evidence/phase1/renderer_ab/benchmark_harness.gd -- --label <name> --out <abs_results.txt> --shot <abs_png>
# Method: seed RNG, instantiate the unmodified race scene once, discard a
# wall-clock warmup window, then collect per-frame interval samples for a
# fixed measure window. Identical scene/settings for every renderer config;
# only rendering/renderer/rendering_method differs between runs.
# Optional: --warmup-sec <float> --measure-sec <float> (defaults 10 / 20).

var warmup_sec := 10.0
var measure_sec := 20.0
var label := "unlabeled"
var out_path := ""
var shot_path := ""
var shot_at_sec := 6.0  # seconds into the measure window

var race: Node = null
var t0_us := 0
var last_us := 0
var samples_ms: Array = []
var prim_samples: Array = []
var obj_samples: Array = []
var draw_samples: Array = []
var staticmem_max := 0.0
var shot_done := false
var setup_done := false


func _init() -> void:
	var args = OS.get_cmdline_user_args()
	var i := 0
	while i < args.size():
		if args[i] == "--label" and i + 1 < args.size():
			label = args[i + 1]
			i += 1
		elif args[i] == "--out" and i + 1 < args.size():
			out_path = args[i + 1]
			i += 1
		elif args[i] == "--shot" and i + 1 < args.size():
			shot_path = args[i + 1]
			i += 1
		elif args[i] == "--warmup-sec" and i + 1 < args.size():
			warmup_sec = float(args[i + 1])
			i += 1
		elif args[i] == "--measure-sec" and i + 1 < args.size():
			measure_sec = float(args[i + 1])
			i += 1
		i += 1
	seed(20261218)

func _setup() -> void:
	# Deferred to first _process: get_root() is null during SceneTree._init
	# in --script mode (verified empirically in Task 8 smoke test).
	# --script mode may not auto-instantiate autoloads; add any missing ones
	# in project.godot order so the race scene _ready finds them (identical
	# to a normal project run).
	for autoload in [["GraphicsManager", "res://scripts/graphics_manager.gd"], ["GameState", "res://scripts/game_state.gd"]]:
		if get_root().get_node_or_null(autoload[0]) == null:
			var node = load(autoload[1]).new()
			node.name = autoload[0]
			get_root().add_child(node)
	var ps = load("res://scenes/race.tscn")
	race = ps.instantiate()
	get_root().add_child(race)
	# Scripts query get_tree().current_scene (e.g. audio_manager looks up
	# "Player"); in --script mode it starts null, so adopt the race scene.
	current_scene = race
	t0_us = Time.get_ticks_usec()
	last_us = t0_us
	print("BENCH_START label=", label,
		" method=", ProjectSettings.get_setting("rendering/renderer/rendering_method"),
		" driver_setting=", ProjectSettings.get_setting("rendering/renderer/rendering_driver", "(default)"),
		" display=", DisplayServer.get_name(),
		" adapter=", OS.get_video_adapter_driver_info(),
		" cpu=", OS.get_processor_name())


func _process(_delta: float) -> bool:
	if not setup_done:
		setup_done = true
		_setup()
		return false
	var now = Time.get_ticks_usec()
	var frame_ms = float(now - last_us) / 1000.0
	last_us = now
	var elapsed = float(now - t0_us) / 1000000.0
	if elapsed < warmup_sec:
		return false
	samples_ms.append(frame_ms)
	prim_samples.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	obj_samples.append(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
	draw_samples.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	staticmem_max = maxf(staticmem_max, Performance.get_monitor(Performance.MEMORY_STATIC))
	var measure_elapsed = elapsed - warmup_sec
	if not shot_done and shot_path != "" and measure_elapsed >= shot_at_sec:
		shot_done = true
		var img = get_root().get_texture().get_image()
		if img != null:
			var serr = img.save_png(shot_path)
			print("BENCH_SHOT path=", shot_path, " err=", serr, " size=", img.get_size())
		else:
			print("BENCH_SHOT skipped: null viewport image")
	if measure_elapsed >= measure_sec:
		_finish()
		return true
	return false


func _stats(values: Array) -> Dictionary:
	if values.is_empty():
		return {"n": 0, "median": -1.0, "p95": -1.0, "mean": -1.0, "var": -1.0, "std": -1.0, "min": -1.0, "max": -1.0}
	var sorted = values.duplicate()
	sorted.sort()
	var n = sorted.size()
	var sum := 0.0
	for v in sorted:
		sum += float(v)
	var mean = sum / float(n)
	var var_sum := 0.0
	for v in sorted:
		var_sum += (float(v) - mean) * (float(v) - mean)
	var variance = var_sum / float(n)
	return {
		"n": n,
		"median": float(sorted[n / 2]) if n % 2 == 1 else (float(sorted[n / 2 - 1]) + float(sorted[n / 2])) / 2.0,
		"p95": float(sorted[maxi(0, int(ceil(0.95 * float(n))) - 1)]),
		"mean": mean,
		"var": variance,
		"std": sqrt(variance),
		"min": float(sorted[0]),
		"max": float(sorted[n - 1]),
	}


func _finish() -> void:
	var s = _stats(samples_ms)
	var prim = _stats(prim_samples)
	var obj = _stats(obj_samples)
	var over25 := 0
	var over50 := 0
	for v in samples_ms:
		if float(v) > 25.0:
			over25 += 1
		if float(v) > 50.0:
			over50 += 1
	var lines: Array = []
	lines.append("label=" + label)
	lines.append("method=" + str(ProjectSettings.get_setting("rendering/renderer/rendering_method")))
	lines.append("rendering_driver_setting=" + str(ProjectSettings.get_setting("rendering/renderer/rendering_driver", "(default)")))
	lines.append("display_server=" + DisplayServer.get_name())
	lines.append("video_adapter=" + str(OS.get_video_adapter_driver_info()))
	lines.append("cpu=" + OS.get_processor_name())
	lines.append("os=" + OS.get_name() + " " + OS.get_version())
	lines.append("window_size=" + str(get_root().get_window().size))
	lines.append("warmup_sec=" + str(warmup_sec) + " measure_sec=" + str(measure_sec))
	lines.append("frames=" + str(s["n"]))
	lines.append("frame_ms_median=" + str(s["median"]))
	lines.append("frame_ms_p95=" + str(s["p95"]))
	lines.append("frame_ms_mean=" + str(s["mean"]))
	lines.append("frame_ms_var=" + str(s["var"]))
	lines.append("frame_ms_std=" + str(s["std"]))
	lines.append("frame_ms_min=" + str(s["min"]))
	lines.append("frame_ms_max=" + str(s["max"]))
	lines.append("fps_from_median=" + str(1000.0 / maxf(float(s["median"]), 0.001)))
	lines.append("frames_over_25ms=" + str(over25))
	lines.append("frames_over_50ms=" + str(over50))
	lines.append("primitives_median=" + str(prim["median"]) + " max=" + str(prim["max"]))
	lines.append("objects_median=" + str(obj["median"]) + " max=" + str(obj["max"]))
	var draw = _stats(draw_samples)
	lines.append("draw_calls_median=" + str(draw["median"]) + " max=" + str(draw["max"]))
	lines.append("static_mem_max_bytes=" + str(int(staticmem_max)))
	lines.append("screenshot=" + ("saved" if shot_done and shot_path != "" else "none"))
	var text = "\n".join(lines) + "\n"
	print("BENCH_RESULT_BEGIN\n" + text + "BENCH_RESULT_END")
	if out_path != "":
		var f = FileAccess.open(out_path, FileAccess.WRITE)
		if f:
			f.store_string(text)
			f.close()
			print("BENCH_OUT_WRITTEN ", out_path)
		else:
			push_error("Benchmark harness cannot write out file: " + out_path)
