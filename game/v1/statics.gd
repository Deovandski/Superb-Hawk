extends RefCounted
## The static fields of Game1.cs that the managers used to talk to each other (2014 design: SpriteManager sets the
## collision flags, HUDManager reads them; BackgroundManager fills the background lists, SpriteManager reads them).

## Game1.rnd
var rnd := RandomNumberGenerator.new()

## Game1.backgroundUsed_0_List / backgroundUsed_800_List: which scenario each queued background is.
##   0 == Forest, 1 == Desert, 2 == City
var background_used_0_list: Array[int] = []
var background_used_800_list: Array[int] = []

var collision := false
var type_of_obstacle_collision := 0
var obstacle_out_of_bounds := false
var type_of_obstacle_out_of_bounds := 0
var wait_time_between_collision := 0
var end_game := false
## Game1.nextEnemySpawn (shown in the debug text)
var next_enemy_spawn := 0


## System.Random.Next(min, max): min included, max left out.
func next(min_value: int, max_value: int) -> int:
	return rnd.randi_range(min_value, max_value - 1)
