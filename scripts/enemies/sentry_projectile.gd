class_name SentryProjectile
extends Area3D
## مقذوف المرصد: يطير بسرعة ثابتة ويسبب ضررًا واحدًا عند لمس اللاعب.

var velocity: Vector3 = Vector3.ZERO
var damage: int = 1
var lifetime: float = 3.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


## يضبط اتجاه وسرعة المقذوف.
func setup(direction: Vector3, speed: float, dmg: int, life: float) -> void:
	velocity = direction.normalized() * maxf(0.1, speed)
	damage = dmg
	lifetime = maxf(0.1, life)


func _physics_process(delta: float) -> void:
	global_position += velocity * delta
	lifetime -= delta
	rotate_y(delta * 9.0)
	if lifetime <= 0.0:
		queue_free()
		return
	if not GrappleMath.is_finite_vec(global_position):
		queue_free()


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		var p := body as Player
		p.take_damage(damage, global_position)
		queue_free()
