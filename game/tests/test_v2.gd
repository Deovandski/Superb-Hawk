extends Node
## Headless check of v2 (run as a scene, so the Save autoload exists):
##   godot --headless --path game res://tests/test_v2.tscn
## Flies two flights on autopilot, frame by frame and faster than real time, and checks the main rules.

const WorldScript := preload("res://v2/world.gd")

var failures := 0


func check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL: ", what)


func _ready() -> void:
	Save.data = Save.defaults()  # never touches the saved file until a flight ends
	var font: Font = load("res://fonts/FiraSans-Regular.ttf")

	# 1. Ten minutes where nothing can hurt Hawk: the world keeps going and everything shows up.
	var w = WorldScript.new()
	w.title_font = font
	w.body_font = font
	w.autopilot = true
	w.test_invulnerable = true
	add_child(w)
	var biomes := {}
	var kinds := {}
	var boss_seen := false
	var most := 0
	for frame in 60 * 600:
		w._process(1.0 / 60.0)
		biomes[w.hawk_biome] = true
		for e in w.entities:
			kinds[e.kind] = true
		boss_seen = boss_seen or w.boss != null
		most = maxi(most, w.entities.size())
	var meters: int = int(w.distance / 10.0)
	check(meters > 3000, "Hawk flies more than 3,000 m in ten minutes (%d)" % meters)
	check(biomes.size() == 3, "all three scenarios appear (%s)" % [biomes.keys()])
	check(boss_seen, "the RC helicopter boss appears")
	check(most < 80, "things on screen stay few (most %d)" % most)
	for k in ["yellow_bird", "red_bird", "pole", "windmill", "building", "rc_heli", "power_grid", "fence", "drone", "hunter", "pro_hunter", "kid", "wind"]:
		check(kinds.has(k), "%s appears" % k)
	check(Save.tiers_done("distance") >= 3, "distance challenges are reached")
	check(w.eaten > 20, "the autopilot eats (%d)" % w.eaten)
	w.queue_free()

	# 2. The city sends more obstacles than the forest (#5): the same flight, once in each, nothing can hurt Hawk.
	var per_100m := {}
	for biome in ["forest", "city"]:
		var wb = WorldScript.new()
		wb.title_font = font
		wb.body_font = font
		wb.autopilot = true
		wb.test_invulnerable = true
		wb.test_biome = biome
		add_child(wb)
		wb.rng.seed = 313
		for frame in 60 * 240:
			wb._process(1.0 / 60.0)
		per_100m[biome] = wb.obstacles_spawned / (wb.distance / 1000.0)
		check(wb.hawk_biome == biome, "a %s-only test flight stays in the %s (%s)" % [biome, biome, wb.hawk_biome])
		wb.queue_free()
	check(per_100m.city > per_100m.forest * 1.15, "the city sends more obstacles per 100 m than the forest (%.2f vs %.2f)" % [per_100m.city, per_100m.forest])

	# 3. A flight with nobody holding: Hawk glides to the ground, gets hit and hungry, and the flight ends.
	var w2 = WorldScript.new()
	w2.title_font = font
	w2.body_font = font
	add_child(w2)
	var result := {}
	w2.finished.connect(func(r): result.merge(r))  # lambdas can't reassign a local, but can fill it
	for frame in 60 * 1200:
		w2._process(1.0 / 60.0)
		if not result.is_empty():
			break
	check(not result.is_empty(), "a flight ends")
	for key in ["score", "distance", "food", "eaten", "cause", "killer", "challenges", "kinds_hit"]:
		check(result.has(key), "the result has %s" % key)
	print("v2: ten minutes = %d m, biomes %s, %d kinds; obstacles per 100 m %s; the normal flight: %s" % [meters, biomes.keys(), kinds.size(), per_100m, result])
	print("v2 tests: ", "OK" if failures == 0 else "%d FAILED" % failures)
	get_tree().quit(1 if failures else 0)
