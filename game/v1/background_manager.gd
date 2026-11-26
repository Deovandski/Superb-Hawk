extends RefCounted
## Port of Managers/BackgroundManager.cs and Background/Backgrounds.cs, the "multiple background algorithm" by
## Deovandski. Two lists of 800-pixel backgrounds take turns scrolling left; when one leaves the screen the next one in
## its list jumps in behind the other list's background. A scenario (forest, desert, city) repeats 2, 4 or 6 times,
## then the next scenario is picked at random from the two others.
## The original kept one object per scenario and list, and put that same object in a list several times; this port
## keeps that (Scrolling is a reference), because the behaviour depends on it.

const Statics := preload("res://v1/statics.gd")


class Scrolling:
	extends RefCounted
	var texture: Texture2D
	var x := 0
	var background_type := 0
	var previous_x := 0  ## for drawing between ticks only

	func _init(tex: Texture2D, start_x: int, type: int) -> void:
		texture = tex
		x = start_x
		previous_x = start_x
		background_type = type

	func update() -> void:
		x -= 5


var g: Statics
var forest_0: Scrolling
var desert_0: Scrolling
var city_0: Scrolling
var forest_800: Scrolling
var desert_800: Scrolling
var city_800: Scrolling

var is_forest_used := true
var is_desert_used := false
var is_city_used := false
var deleted_0 := false
var deleted_800 := false
var upcoming_background := 0
var replicator_counter := 0
var counter_limit := 0

var list_0: Array[Scrolling] = []
var list_800: Array[Scrolling] = []

var random_replicator_limit: Array[int] = [2, 4, 6]
var upcoming_from_forest: Array[int] = [1, 2]
var upcoming_from_desert: Array[int] = [0, 2]
var upcoming_from_city: Array[int] = [0, 1]


func _init(statics: Statics) -> void:
	g = statics
	var tex := load("res://original/Backgrounds/FlorestBackground - V2.png") as Texture2D
	forest_0 = Scrolling.new(tex, 0, 0)
	forest_800 = Scrolling.new(tex, 800, 0)
	tex = load("res://original/Backgrounds/DesertBackground - V2.png") as Texture2D
	desert_0 = Scrolling.new(tex, 0, 1)
	desert_800 = Scrolling.new(tex, 800, 1)
	tex = load("res://original/Backgrounds/CityBackground - V2.png") as Texture2D
	city_0 = Scrolling.new(tex, 0, 2)
	city_800 = Scrolling.new(tex, 800, 2)
	for i in 3:
		list_0.append(forest_0)
		list_800.append(forest_800)
		g.background_used_0_list.append(0)
		g.background_used_800_list.append(0)


func update(_dist_traveled: int) -> void:
	for s in [forest_0, desert_0, city_0, forest_800, desert_800, city_800]:
		s.previous_x = s.x
	background_randomizer()
	if list_0[0].x + list_0[0].texture.get_width() == 0:
		deleted_0 = true
		list_0.remove_at(0)
		g.background_used_0_list.remove_at(0)
		list_0[0].x = list_800[0].x + list_800[0].texture.get_width()
		list_0[0].previous_x = list_0[0].x
	if list_800[0].x + list_800[0].texture.get_width() == 0:
		deleted_800 = true
		list_800.remove_at(0)
		g.background_used_800_list.remove_at(0)
		list_800[0].x = list_0[0].x + list_0[0].texture.get_width()
		list_800[0].previous_x = list_800[0].x
	list_0[0].update()
	list_800[0].update()


## The two backgrounds on screen, for drawing.
func visible() -> Array[Scrolling]:
	return [list_0[0], list_800[0]]


func background_randomizer() -> void:
	if replicator_counter == 0:
		counter_limit = random_replicator_limit[g.next(0, random_replicator_limit.size())]
		if g.background_used_0_list[0] == 0 or g.background_used_800_list[0] == 0:
			upcoming_background = upcoming_from_forest[g.next(0, upcoming_from_forest.size())]
		if g.background_used_0_list[0] == 1 or g.background_used_800_list[0] == 1:
			upcoming_background = upcoming_from_desert[g.next(0, upcoming_from_desert.size())]
		if g.background_used_0_list[0] == 2 or g.background_used_800_list[0] == 2:
			upcoming_background = upcoming_from_city[g.next(0, upcoming_from_city.size())]
	if deleted_0:
		if is_forest_used and replicator_counter <= counter_limit:
			list_0.append(forest_0)
			g.background_used_0_list.append(0)
			replicator_counter += 1
		if is_desert_used and replicator_counter <= counter_limit:
			list_0.append(desert_0)
			g.background_used_0_list.append(1)
			replicator_counter += 1
		if is_city_used and replicator_counter <= counter_limit:
			list_0.append(city_0)
			g.background_used_0_list.append(2)
			replicator_counter += 1
		deleted_0 = false
	if deleted_800:
		if is_forest_used and replicator_counter <= counter_limit:
			list_800.append(forest_800)
			g.background_used_800_list.append(0)
			replicator_counter += 1
		if is_desert_used and replicator_counter <= counter_limit:
			list_800.append(desert_800)
			g.background_used_800_list.append(1)
			replicator_counter += 1
		if is_city_used and replicator_counter <= counter_limit:
			list_800.append(city_800)
			g.background_used_800_list.append(2)
			replicator_counter += 1
		deleted_800 = false
	if replicator_counter == counter_limit:
		prepare_upcoming_background()


func prepare_upcoming_background() -> void:
	is_forest_used = false
	is_desert_used = false
	is_city_used = false
	replicator_counter = 0
	if upcoming_background == 0:
		is_forest_used = true
		upcoming_background = -1
	if upcoming_background == 1:
		is_desert_used = true
		upcoming_background = -1
	if upcoming_background == 2:
		is_city_used = true
		upcoming_background = -1
