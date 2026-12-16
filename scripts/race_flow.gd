extends Node
# Manages countdown → race → results!
signal race_finished(position: int)

var countdown := 3.0
var racing := false
var finished := false
var player_lap := 0
var player_checkpoint := 0
var player_pos := 1
var total_laps := 3
var checkpoints_per_lap := 8
var race_time := 0.0
var best_lap_time := 0.0
var current_lap_start := 0.0
var rewarded := false

func start_countdown():
	countdown = 3.0
	racing = false

func _process(delta):
	if racing and not finished:
		race_time += delta

func checkpoint_hit(idx: int) -> bool:
	# must be the NEXT checkpoint (no skipping!)!
	if idx == player_checkpoint:
		player_checkpoint += 1
		if player_checkpoint >= checkpoints_per_lap:
			player_checkpoint = 0
			player_lap += 1
			var lap_time = race_time - current_lap_start
			current_lap_start = race_time
			if best_lap_time == 0 or lap_time < best_lap_time:
				best_lap_time = lap_time
			if player_lap >= total_laps:
				finished = true
				return true
	return false

func give_reward(position: int) -> int:
	if rewarded:
		return 0
	rewarded = true
	if position == 1:
		return 500
	elif position == 2:
		return 250
	elif position == 3:
		return 100
	return 0
