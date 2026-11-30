extends GutTest

const DT := 1.0 / 60.0

var _motion: BodyMotion


func before_each() -> void:
	_motion = BodyMotion.new()


## Feeds `frames` frames in which the velocity changes by `change` every frame.
func _drive(heading: float, start: Vector2, change: Vector2, frames: int) -> void:
	var velocity := start
	for _i in range(frames):
		_motion.update(heading, velocity, DT)
		velocity += change


func test_constant_velocity_stays_level() -> void:
	_drive(0.0, Vector2(100, 0), Vector2.ZERO, 60)
	assert_almost_eq(_motion.pitch, 0.0, 0.0001)
	assert_almost_eq(_motion.roll, 0.0, 0.0001)


func test_first_frame_does_not_jump() -> void:
	_motion.update(0.0, Vector2(500, 0), DT)
	assert_eq(_motion.pitch, 0.0)
	assert_eq(_motion.roll, 0.0)


func test_accelerating_raises_the_nose() -> void:
	_drive(0.0, Vector2(100, 0), Vector2(3, 0), 30)
	assert_gt(_motion.pitch, 0.0)


func test_braking_dips_the_nose() -> void:
	_drive(0.0, Vector2(200, 0), Vector2(-3, 0), 30)
	assert_lt(_motion.pitch, 0.0)


func test_right_turn_leans_the_body_left() -> void:
	# Heading 0 faces right on the screen, so "down" on the screen is the car's right side.
	_drive(0.0, Vector2(100, 0), Vector2(0, 3), 30)
	assert_lt(_motion.roll, 0.0)


func test_left_turn_leans_the_body_right() -> void:
	_drive(0.0, Vector2(100, 0), Vector2(0, -3), 30)
	assert_gt(_motion.roll, 0.0)


func test_tilt_follows_the_car_heading() -> void:
	_drive(PI / 2.0, Vector2(0, 100), Vector2(0, 3), 30)
	assert_gt(_motion.pitch, 0.0)
	assert_almost_eq(_motion.roll, 0.0, 0.001)


func test_tilt_is_limited() -> void:
	_drive(0.0, Vector2.ZERO, Vector2(1000, 0), 10)
	assert_lte(absf(_motion.pitch), BodyMotion.MAX_PITCH * 1.5)


func test_body_settles_back_level() -> void:
	var velocity := Vector2(100, 0)
	for _i in range(30):
		_motion.update(0.0, velocity, DT)
		velocity += Vector2(3, 0)
	assert_gt(_motion.pitch, 0.02)
	for _i in range(180):
		_motion.update(0.0, velocity, DT)
	assert_almost_eq(_motion.pitch, 0.0, 0.001)


func test_body_overshoots_then_settles_on_the_target() -> void:
	var velocity := Vector2(100, 0)
	var highest := 0.0
	for _i in range(120):
		_motion.update(0.0, velocity, DT)
		velocity += Vector2(3, 0)
		highest = maxf(highest, _motion.pitch)
	# Constant 9 m/s^2 gives a target of 9 * PITCH_GAIN = 0.054 radians.
	assert_gt(highest, 0.054 * 1.1)
	assert_almost_eq(_motion.pitch, 0.054, 0.002)
