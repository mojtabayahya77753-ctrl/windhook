class_name DashMeter
extends Control
## مؤشر الاندفاع أسفل الشاشة: يمتلئ عند الجهوزية.

## نسبة الجهوزية 0..1.
var ratio: float = 1.0
## هل الاندفاع جاهز؟
var dash_ready: bool = true

const BG := Color(0.1, 0.16, 0.22, 0.9)
const FILL := Color(0.36, 0.92, 1.0, 1.0)
const READY := Color(0.55, 1.0, 0.75, 1.0)


func set_state(value: bool, r: float) -> void:
	dash_ready = value
	ratio = clampf(r, 0.0, 1.0)
	queue_redraw()


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	draw_rect(rect, BG, true)
	var fill := Rect2(Vector2(2.0, 2.0), Vector2(maxf(0.0, (size.x - 4.0) * ratio), maxf(0.0, size.y - 4.0)))
	draw_rect(fill, READY if dash_ready else FILL, true)
	draw_rect(rect, Color(0.36, 0.92, 1.0, 0.7), false, 1.5)
