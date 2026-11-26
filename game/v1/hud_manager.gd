extends RefCounted
## Port of Managers/HUDManager.cs (it started life as UserInputCounter.cs): score, stamina bar, and the debug text.
## Scoring, as in v0.9:
##   hit an obstacle: -20 and one stamina bar      eat food: +20 (green bird +15)
##   an obstacle leaves the screen: +10            food leaves the screen uneaten: -20
## Stamina only goes down in v0.9 (eating doesn't refill it yet). At 0 the game ends.

const Statics := preload("res://v1/statics.gd")

var g: Statics
var pixels_counter := 0
var stamina_limit := 5
var stamina_level := 0
var collision_true := false
var score := 0

var stamina_depleted: Texture2D
## stamina_bars[level] is the picture for that many bars left (for the current stamina_limit).
var stamina_bars := {}


func _init(statics: Statics) -> void:
	g = statics
	stamina_depleted = load("res://original/HUD/Stamina Bar/Stamina_Depleted.png")
	# The original could set up 2, 3, 4 or 5 bars; v0.9 shipped with 5.
	for level in range(1, stamina_limit + 1):
		stamina_bars[level] = load("res://original/HUD/Stamina Bar/%d/Stamina_%d_%d.png" % [stamina_limit, stamina_limit, level])
	stamina_level = stamina_limit


func current_pixels_traveled() -> int:
	return pixels_counter


func update() -> void:
	pixels_counter += 1
	if g.wait_time_between_collision > 0:
		g.wait_time_between_collision -= 1
	if g.collision:
		var t := g.type_of_obstacle_collision
		if t >= 0 and t <= 18:
			collision_true = true
			score -= 20
		elif t == 20:
			score += 15
		elif t == 19 or t == 21 or t == 22:
			score += 20
		g.collision = false
		g.type_of_obstacle_collision = -1
	if collision_true:
		stamina_level -= 1
		collision_true = false
	if g.obstacle_out_of_bounds:
		var t := g.type_of_obstacle_out_of_bounds
		if t >= 0 and t <= 18:
			score += 10
		elif t >= 19 and t <= 22:
			score -= 20
		g.obstacle_out_of_bounds = false
		g.type_of_obstacle_out_of_bounds = -1


## The part of HUDManager.Draw that changes the game: an empty stamina bar ends it.
func check_end_game() -> void:
	if stamina_level == 0:
		g.end_game = true


func stamina_texture() -> Texture2D:
	if stamina_level == 0:
		return stamina_depleted
	return stamina_bars.get(stamina_level)


func debug_lines() -> Array[String]:
	var l0 := " | "
	for e in g.background_used_0_list:
		l0 += "%d | " % e
	var l8 := " | "
	for e in g.background_used_800_list:
		l8 += "%d | " % e
	return ["Next Enemy Spawn: %d" % g.next_enemy_spawn, "BackgroundList_0: " + l0, "BackgroundList_1: " + l8]
