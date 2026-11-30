class_name LevelLoader
extends RefCounted
## Builds a SimWorld from level data. Units are pixels, angles are degrees.
##
## The arena box is ringed by walls, except for the "exit": a gap in one side. Outside the
## gap is a small closed pocket that holds the goal, so nothing can be pushed out of the world.
## The exit offset slides the gap along its side: to the right on top/bottom, down on left/right.
## The arena's own angle is ignored (arenas are axis-aligned).

const WALL_THICKNESS := 20.0
const POCKET_DEPTH := 140.0
const FACES := {
	"top": {"normal": Vector2(0, -1), "along": Vector2(1, 0)},
	"bottom": {"normal": Vector2(0, 1), "along": Vector2(1, 0)},
	"left": {"normal": Vector2(-1, 0), "along": Vector2(0, 1)},
	"right": {"normal": Vector2(1, 0), "along": Vector2(0, 1)},
}


static func from_file(path: String) -> LevelLoadResult:
	if not FileAccess.file_exists(path):
		return LevelLoadResult.fail("File not found: " + path)
	return from_json(FileAccess.get_file_as_string(path))


static func from_json(text: String) -> LevelLoadResult:
	var json := JSON.new()
	if json.parse(text) != OK:
		return LevelLoadResult.fail("Invalid JSON: " + json.get_error_message())
	if typeof(json.data) != TYPE_DICTIONARY:
		return LevelLoadResult.fail("Level must be a JSON object")
	return from_dictionary(json.data)


static func from_dictionary(data: Dictionary) -> LevelLoadResult:
	var setting := str(data.get("setting", ""))
	if not LevelSettings.is_valid(setting):
		var known := ", ".join(LevelSettings.names())
		return LevelLoadResult.fail("'setting' must be one of: " + known)
	var arena := _box(data.get("arena"))
	if arena == null:
		return LevelLoadResult.fail("'arena' needs 'center' and 'half' as [x, y]")
	var problem := _exit_problem(data.get("exit"), arena)
	if problem != "":
		return LevelLoadResult.fail(problem)

	var world := SimWorld.new()
	_add_arena_walls(world, arena, data["exit"])
	_add_pocket(world, arena, data["exit"])
	problem = _add_extra_walls(world, data.get("walls", []))
	if problem == "":
		problem = _add_cars(world, data.get("cars", []))
	if problem == "" and world.primary == null:
		problem = 'One car needs "primary": true'
	if problem != "":
		return LevelLoadResult.fail(problem)
	return LevelLoadResult.ok(world, setting, str(data.get("name", "")))


## Returns a message when the exit description is unusable, or "" when it is fine.
static func _exit_problem(entry: Variant, arena: OrientedBox) -> String:
	if typeof(entry) != TYPE_DICTIONARY:
		return "'exit' needs 'side', 'offset' and 'width'"
	if not FACES.has(str(entry.get("side", ""))):
		return "'exit' side must be one of: top, bottom, left, right"
	var offset: Variant = entry.get("offset", 0.0)
	var width: Variant = entry.get("width")
	if not _is_number(offset) or not _is_number(width):
		return "'exit' offset and width must be numbers"
	if float(width) <= 0.0:
		return "'exit' width must be more than 0"
	var span := _half_extent(arena, FACES[entry["side"]]["along"])
	if absf(float(offset)) + float(width) / 2.0 >= span:
		return "'exit' does not fit on that side of the arena"
	return ""


static func _add_arena_walls(world: SimWorld, arena: OrientedBox, exit_data: Dictionary) -> void:
	var gap_middle := float(exit_data.get("offset", 0.0))
	var gap_half := float(exit_data["width"]) / 2.0
	for side in FACES:
		var normal: Vector2 = FACES[side]["normal"]
		var along: Vector2 = FACES[side]["along"]
		var base := arena.center + normal * (_half_extent(arena, normal) + WALL_THICKNESS / 2.0)
		# Walls reach past the arena corners so neighbouring walls overlap and leave no hole.
		var reach := _half_extent(arena, along) + WALL_THICKNESS
		if side != exit_data["side"]:
			_add_strip(world, base, along, reach * 2.0)
			continue
		var low := gap_middle - gap_half
		var high := gap_middle + gap_half
		_add_strip(world, base + along * (low - reach) / 2.0, along, low + reach)
		_add_strip(world, base + along * (high + reach) / 2.0, along, reach - high)


## A closed box outside the gap. The goal fills it, so the exit leads somewhere finite.
static func _add_pocket(world: SimWorld, arena: OrientedBox, exit_data: Dictionary) -> void:
	var normal: Vector2 = FACES[exit_data["side"]]["normal"]
	var along: Vector2 = FACES[exit_data["side"]]["along"]
	var width := float(exit_data["width"])
	var mouth := (
		arena.center
		+ normal * (_half_extent(arena, normal) + WALL_THICKNESS)
		+ along * float(exit_data.get("offset", 0.0))
	)
	var goal_size := Vector2(width, POCKET_DEPTH)
	if normal.x != 0.0:
		goal_size = Vector2(POCKET_DEPTH, width)
	world.goal = OrientedBox.make(mouth + normal * POCKET_DEPTH / 2.0, 0.0, goal_size / 2.0)

	var wall_length := POCKET_DEPTH + WALL_THICKNESS
	var side_shift := width / 2.0 + WALL_THICKNESS / 2.0
	var wall_middle := mouth + normal * wall_length / 2.0
	_add_strip(world, wall_middle + along * side_shift, normal, wall_length)
	_add_strip(world, wall_middle - along * side_shift, normal, wall_length)
	var cap_middle := mouth + normal * (POCKET_DEPTH + WALL_THICKNESS / 2.0)
	_add_strip(world, cap_middle, along, width + WALL_THICKNESS * 2.0)


## Adds a wall strip centered at `at`. Its length runs along `direction` (an axis direction).
static func _add_strip(world: SimWorld, at: Vector2, direction: Vector2, length: float) -> void:
	if length <= 0.0:
		return
	var half := Vector2(length, WALL_THICKNESS) / 2.0
	if direction.x == 0.0:
		half = Vector2(WALL_THICKNESS, length) / 2.0
	world.add_wall(OrientedBox.make(at, 0.0, half))


## Half the arena's size along an axis-aligned direction.
static func _half_extent(arena: OrientedBox, axis: Vector2) -> float:
	return arena.half_size.x if axis.x != 0.0 else arena.half_size.y


static func _add_extra_walls(world: SimWorld, entries: Variant) -> String:
	if typeof(entries) != TYPE_ARRAY:
		return "'walls' must be a list"
	for index in range(entries.size()):
		var wall := _box(entries[index])
		if wall == null:
			return "Wall %d needs 'center' and 'half' as [x, y]" % index
		world.add_wall(wall)
	return ""


static func _add_cars(world: SimWorld, entries: Variant) -> String:
	if typeof(entries) != TYPE_ARRAY:
		return "'cars' must be a list"
	for index in range(entries.size()):
		var problem := _add_car(world, entries[index], index)
		if problem != "":
			return problem
	return ""


static func _add_car(world: SimWorld, entry: Variant, index: int) -> String:
	if typeof(entry) != TYPE_DICTIONARY:
		return "Car %d must be an object" % index
	var params := CarParams.by_name(str(entry.get("type", "")))
	if params == null:
		var known := ", ".join(CarParams.type_names())
		return "Car %d has unknown type (use one of: %s)" % [index, known]
	var start: Variant = _vec(entry.get("position"))
	if start == null:
		return "Car %d needs 'position' as [x, y]" % index
	var degrees: Variant = entry.get("heading", 0.0)
	if not _is_number(degrees):
		return "Car %d 'heading' must be a number (degrees)" % index
	var fuel: Variant = entry.get("fuel", params.fuel_capacity)
	if not _is_number(fuel) or float(fuel) < 0.0:
		return "Car %d 'fuel' must be a number, 0 or more" % index

	var car := SimCar.make(start, deg_to_rad(float(degrees)), params)
	car.state.fuel = float(fuel)
	world.add_car(car)
	if entry.get("primary", false) == true:
		if world.primary != null:
			return "Only one car can be primary"
		world.primary = car
	return ""


## Returns null when the entry is not a valid box description.
static func _box(entry: Variant) -> OrientedBox:
	if typeof(entry) != TYPE_DICTIONARY:
		return null
	var center: Variant = _vec(entry.get("center"))
	var half: Variant = _vec(entry.get("half"))
	if center == null or half == null:
		return null
	var degrees: Variant = entry.get("angle", 0.0)
	if not _is_number(degrees):
		return null
	return OrientedBox.make(center, deg_to_rad(float(degrees)), half)


## Returns null unless the value is a list of exactly two numbers.
static func _vec(value: Variant) -> Variant:
	if typeof(value) != TYPE_ARRAY or value.size() != 2:
		return null
	if not _is_number(value[0]) or not _is_number(value[1]):
		return null
	return Vector2(float(value[0]), float(value[1]))


static func _is_number(value: Variant) -> bool:
	return typeof(value) == TYPE_FLOAT or typeof(value) == TYPE_INT
