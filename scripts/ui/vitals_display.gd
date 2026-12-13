class_name VitalsDisplay
extends Control
## يرسم القلوب (دوائر حمراء) والدروع (معينات سماوية) بلا خطوط أيقونات.

## عدد القلوب الحالية.
var hearts: int = 3
## أقصى عدد قلوب.
var max_hearts: int = 3
## عدد الدروع الحالية.
var shields: int = 0
## أقصى عدد دروع.
var max_shields: int = 2

const HEART_COLOR := Color(1.0, 0.32, 0.38)
const HEART_EMPTY := Color(0.3, 0.16, 0.2, 0.9)
const SHIELD_COLOR := Color(0.42, 0.9, 1.0)
const SHIELD_EMPTY := Color(0.16, 0.26, 0.32, 0.9)

const HEART_SIZE := 16.0
const GAP := 6.0


func set_values(h: int, mh: int, s: int, ms: int) -> void:
	hearts = h
	max_hearts = maxi(1, mh)
	shields = s
	max_shields = maxi(0, ms)
	queue_redraw()


func _draw() -> void:
	var total_width := max_hearts * HEART_SIZE + (max_hearts - 1) * GAP
	var x := size.x - total_width
	var y := 8.0
	for i in max_hearts:
		_draw_heart(Vector2(x + i * (HEART_SIZE + GAP), y), HEART_SIZE * 0.5, HEART_COLOR if i < hearts else HEART_EMPTY)
	var sx := size.x - (max_shields * 14.0 + maxi(0, max_shields - 1) * GAP)
	var sy := y + HEART_SIZE + 8.0
	for i in max_shields:
		_draw_diamond(Vector2(sx + i * (14.0 + GAP) + 7.0, sy + 6.0), 6.0, SHIELD_COLOR if i < shields else SHIELD_EMPTY)


func _draw_heart(center: Vector2, r: float, color: Color) -> void:
	draw_circle(center + Vector2(-r * 0.45, -r * 0.2), r * 0.55, color)
	draw_circle(center + Vector2(r * 0.45, -r * 0.2), r * 0.55, color)
	var points := PackedVector2Array([
		center + Vector2(-r * 0.95, 0.0),
		center + Vector2(r * 0.95, 0.0),
		center + Vector2(0.0, r * 1.05),
	])
	draw_colored_polygon(points, color)


func _draw_diamond(center: Vector2, r: float, color: Color) -> void:
	var points := PackedVector2Array([
		center + Vector2(0.0, -r),
		center + Vector2(r, 0.0),
		center + Vector2(0.0, r),
		center + Vector2(-r, 0.0),
	])
	draw_colored_polygon(points, color)
