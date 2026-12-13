class_name Reticle
extends Control
## شاشة تصويب: دائرة تتوهج سماويًا عند وجود هدف صالح للخطّاف.

## هل يوجد هدف صالح؟
var has_target: bool = false
## هل الخطّاف مشغول الآن؟
var attached: bool = false

const COLOR_IDLE := Color(0.85, 0.92, 1.0, 0.75)
const COLOR_TARGET := Color(0.36, 0.92, 1.0, 1.0)
const COLOR_ATTACHED := Color(1.0, 0.78, 0.25, 1.0)

var _pulse: float = 0.0


func set_target(value: bool) -> void:
	has_target = value
	queue_redraw()


func set_attached(value: bool) -> void:
	attached = value
	queue_redraw()


func _process(delta: float) -> void:
	_pulse += delta
	if has_target or attached:
		queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var color := COLOR_IDLE
	if attached:
		color = COLOR_ATTACHED
	elif has_target:
		color = COLOR_TARGET
	var radius := 7.0
	if has_target:
		radius += sin(_pulse * 8.0) * 1.2
	draw_arc(center, radius, 0.0, TAU, 32, color, 2.0, true)
	draw_circle(center, 1.8, color)
	if has_target:
		for i in 4:
			var angle := TAU * float(i) / 4.0 + PI * 0.25
			var from := center + Vector2(cos(angle), sin(angle)) * (radius + 4.0)
			var to := center + Vector2(cos(angle), sin(angle)) * (radius + 9.0)
			draw_line(from, to, color, 2.0, true)
