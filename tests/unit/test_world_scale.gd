extends GutTest


func test_pixels_become_meters_on_the_ground_plane() -> void:
	var point := WorldScale.to_3d(Vector2(100.0, 40.0))
	assert_almost_eq(point.x, 5.0, 0.0001)
	assert_almost_eq(point.y, 0.0, 0.0001)
	assert_almost_eq(point.z, 2.0, 0.0001)


func test_height_is_added_unscaled() -> void:
	assert_almost_eq(WorldScale.to_3d(Vector2(10.0, 10.0), 1.5).y, 1.5, 0.0001)


func test_round_trip_returns_the_same_point() -> void:
	var original := Vector2(123.0, -45.0)
	var back := WorldScale.from_3d(WorldScale.to_3d(original, 2.0))
	assert_almost_eq(back.x, original.x, 0.001)
	assert_almost_eq(back.y, original.y, 0.001)


func test_lengths_convert_to_meters() -> void:
	assert_almost_eq(WorldScale.meters(90.0), 4.5, 0.0001)


func test_yaw_turns_the_models_forward_axis_toward_the_heading() -> void:
	for degrees in [0.0, 30.0, 90.0, 135.0, -60.0, 180.0]:
		var heading := deg_to_rad(degrees)
		var forward := Basis(Vector3.UP, WorldScale.yaw(heading)) * Vector3.RIGHT
		var expected := WorldScale.to_3d(Vector2.from_angle(heading)).normalized()
		assert_almost_eq(forward.x, expected.x, 0.0001, "x at %s degrees" % degrees)
		assert_almost_eq(forward.z, expected.z, 0.0001, "z at %s degrees" % degrees)
