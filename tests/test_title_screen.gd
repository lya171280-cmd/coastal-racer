extends GdUnitTestSuite
## Smoke test: the title scene builds its real menu UI in _ready()
## (scripts/title.gd builds labels/buttons procedurally).

func test_title_scene_builds_menu_ui() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/title_screen.tscn")
	await runner.simulate_frames(5)

	var title: Node = runner.scene()
	var button_texts: Array = []
	var label_texts: Array = []
	for child: Node in title.get_children():
		if child is Button:
			button_texts.append((child as Button).text)
		elif child is Label:
			label_texts.append((child as Label).text)

	assert_int(button_texts.size()).is_equal(3)
	assert_bool(button_texts.has("DRIVE!")).is_true()
	assert_bool(button_texts.has("GARAGE")).is_true()
	assert_bool(button_texts.has("QUIT")).is_true()
	assert_bool(label_texts.has("COASTAL RACER")).is_true()
	assert_bool(label_texts.has("Championship Edition")).is_true()
