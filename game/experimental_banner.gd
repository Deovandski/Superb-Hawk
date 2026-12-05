extends RefCounted
## The "Experimental stuff!" warning on both main menus (#7, as in Deovandski/gassy-donkey#16). Deo's words, one source
## for v1 and v2 (the README box repeats them: change both). A port extra in v1, which is otherwise the 2014 game.
##
## Draws on any CanvasItem, so v1 (which draws everything in _draw) and v2 (Controls) use the same code:
##   ExperimentalBanner.draw(self, Rect2(110, 98, 580, 46))
## It is only a picture: it takes no clicks, so it never gets in the way of the buttons around it.

const TITLE := "Experimental stuff!"
const LINE := "Deo is archiving his game dev learning in public: humble, failure-driven, and kept for good."

## The game's own colours: v2's yellow buttons (e8df4e, edge 8a8420) on the dark of its menus' panels.
const FILL := Color(0.07, 0.08, 0.11, 0.84)
const EDGE := Color("e8df4e")
const TITLE_COLOR := Color("ffe066")
const TEXT_COLOR := Color("fff9db")

static var _bold: FontFile
static var _body: FontFile


static func _fonts() -> void:
	if _bold:
		return
	# Fira Sans has no ⚠, so DejaVu Sans Mono fills it in (a browser has no system fonts to fall back on).
	var symbols: Font = load("res://fonts/DejaVuSansMono-Bold.ttf")
	_bold = load("res://fonts/FiraSans-Bold.ttf").duplicate()
	_bold.fallbacks = [symbols]
	_body = load("res://fonts/FiraSans-Regular.ttf")


## Draws the banner inside rect: a dark box with a yellow edge and a yellow stripe on the left, "⚠ Experimental
## stuff!" on the first line and Deo's line under it, both centred. The text shrinks to fit a narrow rect.
static func draw(ci: CanvasItem, rect: Rect2) -> void:
	_fonts()
	var box := StyleBoxFlat.new()
	box.bg_color = FILL
	box.border_color = EDGE
	box.set_border_width_all(2)
	box.border_width_left = 8
	box.set_corner_radius_all(10)
	box.draw(ci.get_canvas_item(), rect)
	var inner := rect.grow_individual(-16, -4, -10, -4)
	var title := "⚠ " + TITLE
	var title_size := 17
	var line_size := 13
	while line_size > 9 and _body.get_string_size(LINE, HORIZONTAL_ALIGNMENT_LEFT, -1, line_size).x > inner.size.x:
		line_size -= 1
	var title_h := _bold.get_height(title_size)
	var line_h := _body.get_height(line_size)
	var top := inner.position.y + (inner.size.y - title_h - line_h) / 2.0
	ci.draw_string(_bold, Vector2(inner.position.x, top + _bold.get_ascent(title_size)), title,
		HORIZONTAL_ALIGNMENT_CENTER, inner.size.x, title_size, TITLE_COLOR)
	ci.draw_string(_body, Vector2(inner.position.x, top + title_h + _body.get_ascent(line_size)), LINE,
		HORIZONTAL_ALIGNMENT_CENTER, inner.size.x, line_size, TEXT_COLOR)
