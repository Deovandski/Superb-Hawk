extends RefCounted
## Port of Managers/Sprites/Sprite.cs, AutomatedSprite.cs and UserControlledSprite.cs (Superb Hawk v0.9, 2014).
## Same numbers, same order of operations. Everything moves once per game tick (60 ms in the original).


class Sprite:
	extends RefCounted
	var texture: Texture2D
	var frame_size: Vector2i
	var current_frame := Vector2i.ZERO
	var sheet_size: Vector2i
	var collision_offset: int
	var time_since_last_frame := 0
	var milliseconds_per_frame := 100
	var sprite_speed := Vector2.ZERO
	var sprite_position := Vector2.ZERO
	var obstacle_type := 0
	## Where it was one tick ago, only so the drawing can glide between ticks (not part of the original).
	var previous_position := Vector2.ZERO

	func _init(tex: Texture2D, frame: Vector2i, offset: int, sheet: Vector2i, ms_per_frame: int, type: int) -> void:
		texture = tex
		frame_size = frame
		collision_offset = offset
		sheet_size = sheet
		milliseconds_per_frame = ms_per_frame
		obstacle_type = type

	## Sprite.IsOutOfbounds
	func is_out_of_bounds() -> bool:
		return sprite_position.x < -150

	## Sprite.Update: steps the sprite sheet animation.
	func update(elapsed_ms: int) -> void:
		time_since_last_frame += elapsed_ms
		if time_since_last_frame > milliseconds_per_frame:
			time_since_last_frame = 0
			current_frame.x += 1
			if current_frame.x >= sheet_size.x:
				current_frame.x = 0
				current_frame.y += 1
				if current_frame.y >= sheet_size.y:
					current_frame.y = 0

	## Sprite.collisionRect
	func collision_rect() -> Rect2i:
		return Rect2i(int(sprite_position.x) + collision_offset, int(sprite_position.y) + collision_offset,
			frame_size.x - collision_offset * 2, frame_size.y - collision_offset * 2)

	func source_rect() -> Rect2:
		return Rect2(current_frame.x * frame_size.x, current_frame.y * frame_size.y, frame_size.x, frame_size.y)


## AutomatedSprite: obstacles and food, flying in a straight line.
class AutomatedSprite:
	extends Sprite

	func _init(tex: Texture2D, frame: Vector2i, offset: int, sheet: Vector2i, ms_per_frame: int, type: int) -> void:
		super(tex, frame, offset, sheet, ms_per_frame, type)

	func update(elapsed_ms: int) -> void:
		sprite_position += sprite_speed
		super(elapsed_ms)


## UserControlledSprite: Superb Hawk. Hold the mouse (or a finger) to climb, let go to glide down.
class UserControlledSprite:
	extends Sprite
	var gravity := 1
	var wing_lift := 2
	var time_since_last_wing_flap := 0
	## The button state from the previous tick: the original read it before storing the new one.
	var mouse_pressed := false

	func _init(tex: Texture2D) -> void:
		super(tex, Vector2i(100, 100), 10, Vector2i(3, 3), 100, 0)
		sprite_speed = Vector2(6, 6)

	## UserControlledSprite.direction (a getter that also changes gravity and wing lift).
	func direction() -> Vector2:
		var input_direction := Vector2.ZERO
		if mouse_pressed:
			input_direction.y -= wing_lift
			if wing_lift < 10:
				wing_lift += 1
			gravity = 1
		else:
			input_direction.y += gravity
			time_since_last_wing_flap += 1
			wing_lift = 0
			if gravity < 10:
				gravity += 1
				wing_lift = 2
		return input_direction

	func update_player(elapsed_ms: int, pressed_now: bool, client_height: int) -> void:
		sprite_position += direction()
		mouse_pressed = pressed_now
		if sprite_position.y < 0:
			sprite_position.y = 0
		if sprite_position.y > client_height - frame_size.y:
			sprite_position.y = client_height - frame_size.y
		update(elapsed_ms)
