extends GutTest


func _level(exit_data: Dictionary) -> Dictionary:
	return {
		"name": "Test",
		"setting": "construction",
		"arena": {"center": [0, 0], "half": [400, 200]},
		"exit": exit_data,
		"walls": [],
		"cars": [{"type": "compact", "position": [0, 0], "heading": 0, "primary": true}],
	}


func _exit(side: String, offset: float, width: float) -> Dictionary:
	return {"side": side, "offset": offset, "width": width}


func _is_solid(world: SimWorld, point: Vector2) -> bool:
	for wall in world.walls:
		if wall.contains_point(point):
			return true
	return false


func test_exit_leaves_a_gap_in_the_wall() -> void:
	var world := LevelLoader.from_dictionary(_level(_exit("right", 0.0, 120.0))).world
	assert_false(_is_solid(world, Vector2(410, 0)))
	assert_false(_is_solid(world, Vector2(410, 55)))
	assert_true(_is_solid(world, Vector2(410, 100)))
	assert_true(_is_solid(world, Vector2(410, -100)))


func test_closed_sides_are_solid_to_the_corners() -> void:
	var world := LevelLoader.from_dictionary(_level(_exit("right", 0.0, 120.0))).world
	assert_true(_is_solid(world, Vector2(0, -210)))
	assert_true(_is_solid(world, Vector2(-415, -215)))
	assert_true(_is_solid(world, Vector2(0, 210)))
	assert_true(_is_solid(world, Vector2(-410, 0)))
	assert_true(_is_solid(world, Vector2(410, 215)))
	assert_true(_is_solid(world, Vector2(410, -215)))


func test_goal_sits_outside_the_gap() -> void:
	var goal := LevelLoader.from_dictionary(_level(_exit("right", 0.0, 120.0))).world.goal
	assert_almost_eq(goal.center.x, 490.0, 0.001)
	assert_almost_eq(goal.center.y, 0.0, 0.001)
	assert_eq(goal.half_size, Vector2(70, 60))


func test_pocket_around_the_goal_is_closed() -> void:
	var world := LevelLoader.from_dictionary(_level(_exit("right", 0.0, 120.0))).world
	assert_false(_is_solid(world, Vector2(490, 0)))
	assert_true(_is_solid(world, Vector2(500, 70)))
	assert_true(_is_solid(world, Vector2(500, -70)))
	assert_true(_is_solid(world, Vector2(570, 0)))


func test_offset_moves_the_gap_and_the_goal() -> void:
	var world := LevelLoader.from_dictionary(_level(_exit("right", 100.0, 120.0))).world
	assert_false(_is_solid(world, Vector2(410, 100)))
	assert_true(_is_solid(world, Vector2(410, -100)))
	assert_true(_is_solid(world, Vector2(410, 190)))
	assert_almost_eq(world.goal.center.y, 100.0, 0.001)


func test_goal_is_outside_the_wall_on_the_exit_side() -> void:
	var expected := {
		"top": Vector2(0, -1),
		"bottom": Vector2(0, 1),
		"left": Vector2(-1, 0),
		"right": Vector2(1, 0),
	}
	for side in expected:
		var result := LevelLoader.from_dictionary(_level(_exit(side, 0.0, 120.0)))
		assert_eq(result.error, "", side)
		var outward: float = result.world.goal.center.dot(expected[side])
		var wall_distance := 400.0 if side == "left" or side == "right" else 200.0
		assert_gt(outward, wall_distance, side)


func test_missing_exit_is_an_error() -> void:
	var data := _level(_exit("right", 0.0, 120.0))
	data.erase("exit")
	var result := LevelLoader.from_dictionary(data)
	assert_null(result.world)
	assert_string_contains(result.error, "exit")


func test_unknown_exit_side_is_an_error() -> void:
	var result := LevelLoader.from_dictionary(_level(_exit("middle", 0.0, 120.0)))
	assert_null(result.world)
	assert_string_contains(result.error, "side")


func test_exit_that_does_not_fit_is_an_error() -> void:
	var result := LevelLoader.from_dictionary(_level(_exit("right", 150.0, 120.0)))
	assert_null(result.world)
	assert_string_contains(result.error, "fit")


func test_exit_width_must_be_positive() -> void:
	var result := LevelLoader.from_dictionary(_level(_exit("right", 0.0, 0.0)))
	assert_null(result.world)
	assert_string_contains(result.error, "width")


func test_setting_is_required_and_checked() -> void:
	var data := _level(_exit("right", 0.0, 120.0))
	data.erase("setting")
	assert_string_contains(LevelLoader.from_dictionary(data).error, "setting")
	data["setting"] = "moon"
	assert_string_contains(LevelLoader.from_dictionary(data).error, "setting")


func test_setting_and_name_are_passed_through() -> void:
	var result := LevelLoader.from_dictionary(_level(_exit("right", 0.0, 120.0)))
	assert_eq(result.setting, "construction")
	assert_eq(result.level_name, "Test")


func test_primary_car_can_drive_out_through_the_exit() -> void:
	var world := LevelLoader.from_dictionary(_level(_exit("right", 0.0, 120.0))).world
	world.primary.input = CarInput.make(1.0, 0.0)
	for _i in range(600):
		world.step(1.0 / 60.0)
		if world.is_won():
			break
	assert_true(world.is_won())


func test_closed_side_stops_the_car() -> void:
	var data := _level(_exit("right", 0.0, 120.0))
	data["cars"][0]["heading"] = -90
	var world := LevelLoader.from_dictionary(data).world
	world.primary.input = CarInput.make(1.0, 0.0)
	for _i in range(600):
		world.step(1.0 / 60.0)
	assert_gt(world.primary.state.position.y, -200.0)
	assert_false(world.is_won())


func test_level_bounds_include_the_goal_pocket() -> void:
	var world := LevelLoader.from_dictionary(_level(_exit("right", 0.0, 120.0))).world
	var bounds := world.bounds()
	assert_almost_eq(bounds.position.x, -420.0, 0.001)
	assert_almost_eq(bounds.position.y, -220.0, 0.001)
	assert_almost_eq(bounds.end.x, 580.0, 0.001)
	assert_almost_eq(bounds.end.y, 220.0, 0.001)
