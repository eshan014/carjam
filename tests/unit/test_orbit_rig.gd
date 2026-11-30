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


func test_smoothing_moves_part_of_the_way() -> void:
	var next := OrbitRig.smooth_toward(Vector3.ZERO, Vector3(10, 0, 0), 6.0, 1.0 / 60.0)
	assert_gt(next.x, 0.0)
	assert_lt(next.x, 10.0)


func test_smoothing_reaches_the_goal_over_time() -> void:
	var point := Vector3.ZERO
	for _i in range(300):
		point = OrbitRig.smooth_toward(point, Vector3(10, 0, 0), 6.0, 1.0 / 60.0)
	assert_almost_eq(point.x, 10.0, 0.001)


func test_smoothing_does_not_depend_on_frame_rate() -> void:
	var goal := Vector3(10, 0, 4)
	var one_long := OrbitRig.smooth_toward(Vector3.ZERO, goal, 6.0, 1.0 / 30.0)
	var two_short := OrbitRig.smooth_toward(Vector3.ZERO, goal, 6.0, 1.0 / 60.0)
	two_short = OrbitRig.smooth_toward(two_short, goal, 6.0, 1.0 / 60.0)
	assert_almost_eq(one_long.x, two_short.x, 0.0001)
	assert_almost_eq(one_long.z, two_short.z, 0.0001)


func test_zero_time_means_no_movement() -> void:
	var start := Vector3(1, 2, 3)
	assert_eq(OrbitRig.smooth_toward(start, Vector3(9, 9, 9), 6.0, 0.0), start)


func test_goal_is_the_car_when_following() -> void:
	var goal := OrbitRig.goal_point(true, Vector3(5, 0, 5), Vector3(1, 0, 1))
	assert_eq(goal, Vector3(5, 0, 5))


func test_goal_is_the_level_center_when_not_following() -> void:
	var goal := OrbitRig.goal_point(false, Vector3(5, 0, 5), Vector3(1, 0, 1))
	assert_eq(goal, Vector3(1, 0, 1))


func test_following_zooms_in_and_unfollowing_zooms_back_out() -> void:
	var rig: OrbitRig = autofree(OrbitRig.new())
	var wide := rig.distance
	rig.set_following(true)
	assert_true(rig.following)
	assert_almost_eq(rig.distance, wide * OrbitRig.FOLLOW_ZOOM, 0.001)
	rig.set_following(false)
	assert_false(rig.following)
	assert_almost_eq(rig.distance, wide, 0.001)


func test_following_keeps_a_closer_zoom() -> void:
	var rig: OrbitRig = autofree(OrbitRig.new())
	rig.distance = 3.0
	rig.set_following(true)
	assert_eq(rig.distance, 3.0)
