class_name WorldView3D
extends Node3D
## Draws a SimWorld in 3D. Read-only: it never changes the simulation.
## Each car body sits in a "tilt" node that BodyMotion rocks: nose up when accelerating,
## nose down when braking, leaning out in turns, bouncing after impacts.

const WALL_HEIGHT := 1.2
const RIDE_HEIGHT := 0.12
const GROUND_MARGIN := 60.0
const PLATE_MARGIN := 0.6
const PRIMARY_COLOR := Color.STEEL_BLUE
const WALL_COLOR := Color.DIM_GRAY
const GOAL_COLOR := Color(0.2, 0.9, 0.3, 0.45)
const OTHER_COLORS: Array[Color] = [
	Color.SEA_GREEN,
	Color.INDIAN_RED,
	Color.DARK_ORANGE,
	Color.MEDIUM_PURPLE,
	Color.TEAL,
	Color.SADDLE_BROWN,
]

var _world: SimWorld = null
var _car_nodes: Array[Node3D] = []
var _tilts: Array[Node3D] = []
var _plates: Array[MeshInstance3D] = []
var _motions: Array[BodyMotion] = []


## Throws away the old scene and builds the 3D copy of a world.
func show_world(world: SimWorld, ground_color: Color) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_car_nodes.clear()
	_tilts.clear()
	_plates.clear()
	_motions.clear()
	_world = world
	if world == null:
		return
	_add_environment(ground_color)
	_add_ground(world.bounds(), ground_color)
	for wall in world.walls:
		_add_wall(wall)
	_add_goal(world.goal)
	for index in range(world.cars.size()):
		_add_car(world.cars[index], index)
	sync_state(null, 0.0)


## Moves every car node to match the simulation and rocks its body.
## `driven` gets a white plate under it.
func sync_state(driven: SimCar, dt: float) -> void:
	if _world == null:
		return
	for index in range(_world.cars.size()):
		var car := _world.cars[index]
		var node := _car_nodes[index]
		node.position = WorldScale.to_3d(car.state.position)
		node.rotation.y = WorldScale.yaw(car.state.heading)
		_plates[index].visible = car == driven

		var motion := _motions[index]
		motion.update(car.state.heading, car.velocity(), dt)
		_tilts[index].rotation = Vector3(motion.roll, 0.0, motion.pitch)


func _add_environment(ground_color: Color) -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = ground_color.darkened(0.5)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.85, 0.9, 1.0)
	environment.ambient_light_energy = 0.55
	var holder := WorldEnvironment.new()
	holder.environment = environment
	add_child(holder)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55.0, -35.0, 0.0)
	sun.shadow_enabled = true
	add_child(sun)


func _add_ground(bounds: Rect2, color: Color) -> void:
	var size := bounds.size * WorldScale.METERS_PER_PIXEL + Vector2.ONE * GROUND_MARGIN * 2.0
	var ground := _make_box(Vector3(size.x, 0.1, size.y), color)
	ground.position = WorldScale.to_3d(bounds.get_center(), -0.05)
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ground)


func _add_wall(wall: OrientedBox) -> void:
	var size := wall.half_size * 2.0 * WorldScale.METERS_PER_PIXEL
	var instance := _make_box(Vector3(size.x, WALL_HEIGHT, size.y), WALL_COLOR)
	instance.position = WorldScale.to_3d(wall.center, WALL_HEIGHT / 2.0)
	instance.rotation.y = WorldScale.yaw(wall.angle)
	add_child(instance)


func _add_goal(goal: OrientedBox) -> void:
	if goal == null:
		return
	var size := goal.half_size * 2.0 * WorldScale.METERS_PER_PIXEL
	var instance := _make_box(Vector3(size.x, 0.06, size.y), GOAL_COLOR, true)
	instance.position = WorldScale.to_3d(goal.center, 0.03)
	instance.rotation.y = WorldScale.yaw(goal.angle)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


func _add_car(car: SimCar, index: int) -> void:
	var length := WorldScale.meters(car.params.length)
	var width := WorldScale.meters(car.params.width)
	var height := maxf(0.7, width * 0.7)
	var color := OTHER_COLORS[index % OTHER_COLORS.size()]
	if car == _world.primary:
		color = PRIMARY_COLOR

	var node := Node3D.new()

	# Everything that rocks goes inside the tilt node, which sits at ride height.
	var tilt := Node3D.new()
	tilt.position.y = RIDE_HEIGHT
	node.add_child(tilt)

	var body := _make_box(Vector3(length, height, width), color)
	body.position.y = height / 2.0
	tilt.add_child(body)

	# The gold strip marks the front. The model's local +X is the way the car faces.
	var nose := _make_box(Vector3(0.12, height * 0.3, width * 0.9), Color.GOLD)
	nose.position = Vector3(length / 2.0, height * 0.35, 0.0)
	tilt.add_child(nose)

	# The plate and label stay level, outside the tilt.
	var plate := _make_box(Vector3(length + PLATE_MARGIN, 0.04, width + PLATE_MARGIN), Color.WHITE)
	plate.position.y = 0.02
	plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plate.visible = false
	node.add_child(plate)

	var label := Label3D.new()
	label.text = "%d  %s" % [index + 1, car.params.type_name]
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.font_size = 48
	label.pixel_size = 0.01
	label.outline_size = 12
	label.position.y = height + RIDE_HEIGHT + 0.8
	node.add_child(label)

	add_child(node)
	_car_nodes.append(node)
	_tilts.append(tilt)
	_plates.append(plate)
	_motions.append(BodyMotion.new())


func _make_box(size: Vector3, color: Color, transparent: bool = false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	if transparent:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material = material
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	return instance
