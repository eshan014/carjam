class_name OrbitRig
extends Node3D
## Camera that circles a target point.
## Right mouse drag orbits, wheel zooms, Q / E turn it.

const FOV := 40.0
const MIN_PITCH := PI * 15.0 / 180.0
const MAX_PITCH := PI * 85.0 / 180.0
const KEY_TURN_SPEED := 1.6
const DRAG_SENSITIVITY := 0.006
const ZOOM_STEP := 1.1

var yaw := 0.0
var pitch := PI * 55.0 / 180.0
var distance := 30.0
var target := Vector3.ZERO
var _fit_distance := 30.0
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


## Points the camera at the middle of a level and backs away until all of it fits.
func frame(center: Vector3, half_size: Vector2) -> void:
	target = center
	var aspect := get_viewport().get_visible_rect().size.aspect()
	_fit_distance = fit_distance(half_size, FOV, aspect)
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


func _zoom(factor: float) -> void:
	distance = clampf(distance * factor, _fit_distance * 0.2, _fit_distance * 2.5)
	_apply()


func _apply() -> void:
	if _camera == null:
		return
	_camera.position = target + camera_offset(yaw, pitch, distance)
	_camera.look_at(target)
