extends GdUnitTestSuite
## Smoke test: the race scene builds its real world in _ready()
## (scripts/race_builder.gd + scripts/hud.gd): player vehicle, 8 track
## checkpoints, HUD with countdown/info labels, and the race-flow node
## reset to a 3-second countdown.

func test_race_scene_builds_track_player_and_hud() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/race.tscn")
	# 25 frames x 100ms = 2.5s simulated: the 2s evidence-screenshot timer
	# fires (headless guard only warns) while the scene is alive, and the
	# Countdown label still exists (it is freed ~1s after GO at ~4s).
	await runner.simulate_frames(25, 100)

	var race: Node = runner.scene()

	var hud: Node = race.get_node_or_null("HUD")
	assert_object(hud).is_not_null()
	assert_object(hud.get_node_or_null("Countdown")).is_not_null()
	assert_object(hud.get_node_or_null("Info")).is_not_null()

	var player: Node = race.get_node_or_null("Player")
	assert_object(player).is_not_null()
	assert_bool(player is VehicleBody3D).is_true()

	var checkpoints: Array = race.get("checkpoints")
	assert_array(checkpoints).has_size(8)

	# race_builder adds its race_flow node in _ready after start_countdown().
	var flow: Node = null
	for child: Node in race.get_children():
		var script: Script = child.get_script() as Script
		if script != null and script.resource_path == "res://scripts/race_flow.gd":
			flow = child
	assert_object(flow).is_not_null()
	assert_float(flow.get("countdown")).is_equal(3.0)
