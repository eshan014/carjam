class_name LevelSettings
extends RefCounted
## The places a level can happen in, and the vehicles that suit each place.
## A roster is advice for level designers and the future level generator, not a rule:
## the loader accepts any vehicle in any setting.

const ROSTERS := {
	"construction": ["pickup", "dump_truck", "cement_mixer", "excavator", "tractor", "truck"],
	"parking_lot": ["compact", "hatchback", "sedan", "suv", "minivan", "sports", "bike", "van"],
	"traffic_jam": ["taxi", "delivery_van", "bus", "truck", "van", "sedan", "bike"],
}


static func names() -> PackedStringArray:
	return PackedStringArray(ROSTERS.keys())


static func is_valid(setting: String) -> bool:
	return ROSTERS.has(setting)


static func roster(setting: String) -> PackedStringArray:
	if not ROSTERS.has(setting):
		return PackedStringArray()
	return PackedStringArray(ROSTERS[setting])
