class_name StormCore
extends Area3D
## نواة عاصفة قابلة للجمع. تنبعث منها إشارة، والـ LevelRoot يفتح البوابة عند اكتمال العدد.

signal collected(core: StormCore)

## معرّف النواة (من CoreSpawn).
@export var core_id: StringName = &"core_1"

var _taken: bool = false
var _visual: Node3D
var _phase: float = 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	body_entered.connect(_on_body_entered)
	_visual = get_node_or_null("Visual") as Node3D
	_phase = randf() * TAU
	add_to_group("cores")


## يضبط نصف قطر الالتقاط حول النواة.
func set_pickup_radius(radius: float) -> void:
	var shape := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if shape != null and shape.shape is SphereShape3D:
		(shape.shape as SphereShape3D).radius = radius


func _process(delta: float) -> void:
	if _taken or _visual == null:
		return
	_phase += delta
	_visual.rotation.y += delta * 1.6
	_visual.position.y = sin(_phase * 2.0) * 0.18


func _on_body_entered(body: Node3D) -> void:
	if _taken or not (body is Player):
		return
	_taken = true
	AudioManager.play_sfx(&"core_pickup")
	collected.emit(self)
	queue_free()
