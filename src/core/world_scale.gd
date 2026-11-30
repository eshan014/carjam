class_name WorldScale
extends RefCounted
## The one place where simulation pixels become 3D meters.
## Simulation (x, y) maps to 3D (x, 0, y). A heading angle maps to a rotation around the
## vertical axis, with the model's local +X pointing the way the car faces.

const METERS_PER_PIXEL := 0.05


static func to_3d(point: Vector2, height: float = 0.0) -> Vector3:
	return Vector3(point.x, 0.0, point.y) * METERS_PER_PIXEL + Vector3(0.0, height, 0.0)


static func from_3d(point: Vector3) -> Vector2:
	return Vector2(point.x, point.z) / METERS_PER_PIXEL


static func meters(pixels: float) -> float:
	return pixels * METERS_PER_PIXEL


## Rotation around the vertical axis for a simulation heading.
static func yaw(heading: float) -> float:
	return -heading
