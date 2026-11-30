class_name OrbitRig
extends Node3D
## Camera that circles a target point.
## Right mouse drag orbits, wheel zooms, Q / E turn it.
## In follow mode the target glides after `subject` (the driven car). Angle and zoom are
## never touched by that, so they stay the same when you switch vehicles.

const FOV := 40.0
const MIN_PITCH := PI * 15.0 / 180.0
const MAX_PITCH := PI * 85.0 / 180.0
const KEY_TURN_SPEED := 1.6
const DRAG_SENSITIVITY := 0.006
const ZOOM_STEP := 1.1
const FOLLOW_SPEED := 6.0
const FOLLOW_ZOOM := 0.4

var yaw := 0.0
var pitch := PI * 55.0 / 180.0
var distance := 30.0
var target := Vector3.ZERO
var following := false
## The point to follow. The game sets it every frame to the driven car.
var subject := Vector3.ZERO
var _fit_distance := 30.0
var _level_center := Vector3.ZERO
var _camera: Camera3D


func _ready() -> void:
	_camera = Camera3D.new()
	_camera.fov = FOV
	_camera.near = 0.3
	_camera.far = 400.0
	add_child(_camera)
	_camera.make_current()
	_apply()


func _process(delta: float) -> void:
	var turn := (
		float(Input.is_physical_key_pressed(KEY_E)) - float(Input.is_physical_key_pressed(KEY_Q))
	)
	if turn != 0.0:
		yaw += turn * KEY_TURN_SPEED * delta
	var goal := goal_point(following, subject, _level_center)
	target = smooth_toward(target, goal, FOLLOW_SPEED, delta)
	_apply()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		yaw -= event.relative.x * DRAG_SENSITIVITY
		pitch = clampf(pitch + event.relative.y * DRAG_SENSITIVITY, MIN_PITCH, MAX_PITCH)
		_apply()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom(1.0 / ZOOM_STEP)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom(ZOOM_STEP)


## Points the camera at a new level and backs away until all of it fits.
## While following, it zooms in on `subject` instead.
func frame(center: Vector3, half_size: Vector2) -> void:
	_level_center = center
	var aspect := get_viewport().get_visible_rect().size.aspect()
	_fit_distance = fit_distance(half_size, FOV, aspect)
	distance = _fit_distance * (FOLLOW_ZOOM if following else 1.0)
	target = goal_point(following, subject, _level_center)
	_apply()


## Turns follow mode on or off. Following zooms in (never further out than you already are);
## turning it off returns to the whole-level zoom.
func set_following(value: bool) -> void:
	following = value
	if value:
		distance = minf(distance, _fit_distance * FOLLOW_ZOOM)
	else:
		distance = _fit_distance
	_apply()


## Where the camera sits relative to its target. Zero yaw looks along -Z, so +X is on the right.
static func camera_offset(yaw_angle: float, pitch_angle: float, radius: float) -> Vector3:
	var flat := cos(pitch_angle)
	return Vector3(flat * sin(yaw_angle), sin(pitch_angle), flat * cos(yaw_angle)) * radius


## Camera distance at which a level with this half-size fits the view, plus 15% margin.
static func fit_distance(half_size: Vector2, fov_degrees: float, aspect: float) -> float:
	var reach := tan(deg_to_rad(fov_degrees) / 2.0)
	return maxf(half_size.x / (reach * aspect), half_size.y / reach) * 1.15


## Moves `current` toward `goal`, covering a fixed fraction of the gap per second.
## Two short frames give the same result as one long frame.
static func smooth_toward(current: Vector3, goal: Vector3, speed: float, dt: float) -> Vector3:
	return current.lerp(goal, 1.0 - exp(-speed * dt))


## What the camera looks at: the driven car when following, otherwise the middle of the level.
static func goal_point(
	is_following: bool, subject_point: Vector3, level_center: Vector3
) -> Vector3:
	return subject_point if is_following else level_center


func _zoom(factor: float) -> void:
	distance = clampf(distance * factor, _fit_distance * 0.2, _fit_distance * 2.5)
	_apply()


func _apply() -> void:
	if _camera == null:
		return
	_camera.position = target + camera_offset(yaw, pitch, distance)
	_camera.look_at(target)
