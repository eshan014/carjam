class_name CarParams
extends RefCounted
## Fixed numbers that describe one type of vehicle. The defaults describe the "compact";
## every type is listed in VehicleCatalog.
## Forces are in mass * px/s^2, so acceleration = force / mass.
## engine_force is the "power" number: more power or less mass means faster acceleration.

var type_name: String = "compact"
var mass: float = 1000.0
var engine_force: float = 200000.0
var brake_force: float = 400000.0
var friction_force: float = 150000.0
var park_brake_force: float = 100000.0
var lateral_grip: float = 120.0
var spin_grip: float = 6.0
var wheelbase: float = 60.0
var length: float = 90.0
var width: float = 45.0
var max_steer: float = 0.6
var steer_rate: float = 3.0
var max_speed: float = 250.0
var max_reverse_speed: float = 100.0
var fuel_capacity: float = 100.0
var fuel_burn: float = 5.0


static func type_names() -> PackedStringArray:
	return VehicleCatalog.names()


## Returns null for an unknown type name.
static func by_name(wanted: String) -> CarParams:
	return VehicleCatalog.by_name(wanted)


static func compact() -> CarParams:
	return by_name("compact")


static func truck() -> CarParams:
	return by_name("truck")


func acceleration() -> float:
	return engine_force / mass


func braking() -> float:
	return brake_force / mass


func coast_drag() -> float:
	return friction_force / mass


func parking_drag() -> float:
	return park_brake_force / mass


## How hard it is to spin the car around its center.
func inertia() -> float:
	return mass * (length * length + width * width) / 12.0


## Approximate tightest circle the vehicle can drive.
func turning_radius() -> float:
	return wheelbase / tan(max_steer)
