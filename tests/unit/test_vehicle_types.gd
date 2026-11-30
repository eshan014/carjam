extends GutTest


func test_every_listed_type_builds_with_its_own_name() -> void:
	for type_name in CarParams.type_names():
		var params := CarParams.by_name(type_name)
		assert_not_null(params, type_name)
		if params == null:
			continue
		assert_eq(params.type_name, type_name)


func test_unknown_type_gives_null() -> void:
	assert_null(CarParams.by_name("hovercraft"))


func test_every_type_has_sane_numbers() -> void:
	for type_name in CarParams.type_names():
		var p := CarParams.by_name(type_name)
		assert_gt(p.mass, 0.0, type_name)
		assert_gt(p.acceleration(), 0.0, type_name)
		assert_gt(p.braking(), 0.0, type_name)
		assert_gt(p.max_speed, 0.0, type_name)
		assert_gt(p.max_reverse_speed, 0.0, type_name)
		assert_gt(p.length, p.width, type_name)
		assert_gt(p.length, p.wheelbase, type_name)
		assert_gt(p.max_steer, 0.0, type_name)
		assert_lt(p.max_steer, 1.5, type_name)
		assert_gt(p.turning_radius(), 0.0, type_name)


func test_full_tank_lasts_at_least_eight_seconds_of_full_throttle() -> void:
	for type_name in CarParams.type_names():
		var p := CarParams.by_name(type_name)
		assert_gte(p.fuel_capacity / p.fuel_burn, 8.0, type_name)


func test_heavier_classes_have_more_mass() -> void:
	var order := ["bike", "compact", "van", "truck", "bus"]
	for index in range(order.size() - 1):
		var lighter := CarParams.by_name(order[index])
		var heavier := CarParams.by_name(order[index + 1])
		assert_lt(lighter.mass, heavier.mass, order[index])


func test_turning_circles_grow_with_size() -> void:
	var order := ["bike", "compact", "van", "truck", "bus"]
	for index in range(order.size() - 1):
		var tighter := CarParams.by_name(order[index])
		var wider := CarParams.by_name(order[index + 1])
		assert_lt(tighter.turning_radius(), wider.turning_radius(), order[index])


func test_catalog_entries_only_use_real_property_names() -> void:
	var blank := CarParams.new()
	for type_name in VehicleCatalog.names():
		for key in VehicleCatalog.DATA[type_name]:
			assert_not_null(blank.get(key), "%s: %s" % [type_name, key])


func test_every_setting_roster_lists_real_vehicles() -> void:
	for setting in LevelSettings.names():
		var roster := LevelSettings.roster(setting)
		assert_gt(roster.size(), 0, setting)
		for type_name in roster:
			assert_not_null(CarParams.by_name(type_name), "%s: %s" % [setting, type_name])


func test_every_vehicle_type_is_in_some_roster() -> void:
	for type_name in CarParams.type_names():
		var found := false
		for setting in LevelSettings.names():
			if LevelSettings.roster(setting).has(type_name):
				found = true
		assert_true(found, type_name)
