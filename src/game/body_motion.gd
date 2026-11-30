class_name BodyMotion
extends RefCounted
## Visual-only suspension. Tilts a car body from how hard the car is accelerating.
## pitch: positive means nose up. roll: positive means the top leans to the car's right.
## The body hangs on a spring, so it overshoots and settles instead of snapping.

const PITCH_GAIN := 0.006
const ROLL_GAIN := 0.003
const MAX_PITCH := 0.10
const MAX_ROLL := 0.10
const STIFFNESS := 120.0
const DAMPING := 9.0

var pitch := 0.0
var roll := 0.0
var _pitch_speed := 0.0
var _roll_speed := 0.0
var _last_velocity := Vector2.ZERO
var _has_last := false


## Call once per physics frame with the car's heading and velocity (simulation pixels).
func update(heading: float, velocity: Vector2, dt: float) -> void:
	if dt <= 0.0 or not _has_last:
		_last_velocity = velocity
		_has_last = true
		return
	var accel := (velocity - _last_velocity) / dt * WorldScale.METERS_PER_PIXEL
	_last_velocity = velocity

	var forward := Vector2.from_angle(heading)
	var right := Vector2(-forward.y, forward.x)
	var target_pitch := clampf(accel.dot(forward) * PITCH_GAIN, -MAX_PITCH, MAX_PITCH)
	var target_roll := clampf(-accel.dot(right) * ROLL_GAIN, -MAX_ROLL, MAX_ROLL)

	_pitch_speed += (STIFFNESS * (target_pitch - pitch) - DAMPING * _pitch_speed) * dt
	_roll_speed += (STIFFNESS * (target_roll - roll) - DAMPING * _roll_speed) * dt
	pitch += _pitch_speed * dt
	roll += _roll_speed * dt
