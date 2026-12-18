extends GdUnitTestSuite
## Smoke test: autoloads exist at boot and GameState's built-in data tables
## are internally consistent. game_state.gd has no _ready(), so these
## defaults hold at every boot regardless of any saved file on disk.

func test_autoloads_initialized_with_consistent_game_data() -> void:
	var game_state: Node = get_node_or_null("/root/GameState")
	assert_object(game_state).is_not_null()

	var graphics: Node = get_node_or_null("/root/GraphicsManager")
	assert_object(graphics).is_not_null()

	# GameState defaults (scripts/game_state.gd).
	assert_int(game_state.get("credits")).is_equal(2000)
	assert_int(game_state.get("current_car")).is_equal(0)
	var owned: Array = game_state.get("owned_cars")
	assert_array(owned).contains_exactly([0])

	# Car catalogue tables must stay aligned (index i = same car everywhere).
	var car_files: Array = game_state.get("car_files")
	var car_names: Array = game_state.get("car_names")
	var car_prices: Array = game_state.get("car_prices")
	assert_int(car_files.size()).is_equal(car_names.size())
	assert_int(car_names.size()).is_equal(car_prices.size())
	assert_int(car_names.size()).is_equal(4)

	# Upgrade tracks exist for every supported upgrade.
	var upgrades: Dictionary = game_state.get("upgrades")
	assert_bool(
		upgrades.has("engine") and upgrades.has("tires")
		and upgrades.has("nitro") and upgrades.has("armor")
	).is_true()

	# GraphicsManager's active preset is always one of the four presets.
	var preset: String = graphics.get("preset")
	assert_bool(["ULTRA", "HIGH", "MEDIUM", "LOW"].has(preset)).is_true()
