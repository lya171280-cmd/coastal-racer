extends GdUnitTestSuite
## Unit tests for the real race-state machine in scripts/race_flow.gd:
## ordered checkpoints, lap counting, best-lap tracking, finish flag,
## and the pay-once reward economy. The flow node is never added to the
## tree, so _process() never runs and every assertion is deterministic.

const RACE_FLOW_SCRIPT: Script = preload("res://scripts/race_flow.gd")


func test_countdown_and_checkpoint_state_machine() -> void:
	var flow: Variant = auto_free(RACE_FLOW_SCRIPT.new())

	flow.start_countdown()
	assert_float(flow.countdown).is_equal(3.0)
	assert_bool(flow.racing).is_false()

	# Out-of-order checkpoint must be ignored (no skipping).
	assert_bool(flow.checkpoint_hit(1)).is_false()
	assert_int(flow.player_checkpoint).is_equal(0)
	assert_int(flow.player_lap).is_equal(0)

	# Full first lap in order; set the clock so the lap time is measurable.
	for i: int in range(8):
		if i == 7:
			flow.race_time = 25.0
		assert_bool(flow.checkpoint_hit(i)).is_false()
	assert_int(flow.player_lap).is_equal(1)
	assert_int(flow.player_checkpoint).is_equal(0)
	assert_float(flow.best_lap_time).is_equal(25.0)
	assert_bool(flow.finished).is_false()

	# Laps 2 and 3: only the final checkpoint of lap 3 finishes the race.
	for lap: int in range(2):
		for i: int in range(8):
			var done: bool = flow.checkpoint_hit(i)
			if lap == 1 and i == 7:
				assert_bool(done).is_true()
			else:
				assert_bool(done).is_false()
	assert_bool(flow.finished).is_true()
	assert_int(flow.player_lap).is_equal(3)


func test_reward_payout_once_only() -> void:
	var win_flow: Variant = auto_free(RACE_FLOW_SCRIPT.new())
	assert_int(win_flow.give_reward(1)).is_equal(500)
	# Second payout attempt must pay nothing (rewarded guard).
	assert_int(win_flow.give_reward(1)).is_equal(0)

	var second_flow: Variant = auto_free(RACE_FLOW_SCRIPT.new())
	assert_int(second_flow.give_reward(2)).is_equal(250)

	var third_flow: Variant = auto_free(RACE_FLOW_SCRIPT.new())
	assert_int(third_flow.give_reward(3)).is_equal(100)

	var last_flow: Variant = auto_free(RACE_FLOW_SCRIPT.new())
	assert_int(last_flow.give_reward(4)).is_equal(0)
