extends GutTest


func test_offset_has_the_requested_distance() -> void:
	assert_almost_eq(OrbitRig.camera_offset(0.7, 0.9, 12.0).length(), 12.0, 0.001)


func test_zero_angles_put_the_camera_on_plus_z() -> void:
	var offset := OrbitRig.camera_offset(0.0, 0.0, 10.0)
	assert_almost_eq(offset.x, 0.0, 0.001)
	assert_almost_eq(offset.y, 0.0, 0.001)
	assert_almost_eq(offset.z, 10.0, 0.001)


func test_quarter_turn_moves_the_camera_to_plus_x() -> void:
	var offset := OrbitRig.camera_offset(PI / 2.0, 0.0, 10.0)
	assert_almost_eq(offset.x, 10.0, 0.001)
	assert_almost_eq(offset.z, 0.0, 0.001)


func test_straight_up_pitch_puts_the_camera_overhead() -> void:
	var offset := OrbitRig.camera_offset(0.0, PI / 2.0, 10.0)
	assert_almost_eq(offset.x, 0.0, 0.001)
	assert_almost_eq(offset.y, 10.0, 0.001)
	assert_almost_eq(offset.z, 0.0, 0.001)


func test_fit_distance_uses_the_tighter_axis() -> void:
	assert_almost_eq(OrbitRig.fit_distance(Vector2(10, 5), 90.0, 1.0), 11.5, 0.001)
	assert_almost_eq(OrbitRig.fit_distance(Vector2(10, 5), 90.0, 2.0), 5.75, 0.001)


func test_bigger_levels_need_more_distance() -> void:
	var small := OrbitRig.fit_distance(Vector2(10, 5), 40.0, 1.78)
	var big := OrbitRig.fit_distance(Vector2(20, 10), 40.0, 1.78)
	assert_gt(big, small)
