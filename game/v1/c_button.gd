extends RefCounted
## Port of cButton.cs: a menu button that pulses while the pointer is over it.
## Note from the original: `isClicked` stays true while the pointer stays on the button, and only clears once it
## leaves. Kept as it was.

var texture: Texture2D
var position := Vector2.ZERO
var rectangle := Rect2i()
## The colour's alpha byte (0..255). The original drew with premultiplied alpha, so a lower alpha makes the button
## glow brighter rather than fade; game1.gd draws it that way.
var alpha := 255
var size: Vector2i
var down := false
var is_clicked := false


## cButton(texture, graphics, width, height): size = viewport / (width, height), in whole pixels.
func _init(tex: Texture2D, viewport: Vector2i, width_div: int, height_div: int) -> void:
	texture = tex
	size = Vector2i(viewport.x / width_div, viewport.y / height_div)


func set_position(p: Vector2) -> void:
	position = p


func update(mouse: Vector2i, left_pressed: bool) -> void:
	rectangle = Rect2i(int(position.x), int(position.y), size.x, size.y)
	var mouse_rect := Rect2i(mouse.x, mouse.y, 1, 1)
	if mouse_rect.intersects(rectangle):
		if alpha == 255:
			down = false
		if alpha == 0:
			down = true
		if down:
			alpha = (alpha + 3) & 255
		else:
			alpha = (alpha - 3) & 255
		if left_pressed:
			is_clicked = true
	elif alpha < 255:
		alpha += 3
		is_clicked = false
