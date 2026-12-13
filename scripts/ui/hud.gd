class_name HUD
extends CanvasLayer
## واجهة اللعب: الوقت والنوى أعلى اليسار، القلوب/الدرع أعلى اليمين، الاندفاع أسفل، وشاشة تصويب.

@onready var time_label: Label = $Root/TopLeft/TimeLabel
@onready var cores_label: Label = $Root/TopLeft/CoresLabel
@onready var vitals: VitalsDisplay = $Root/TopRight/Vitals
@onready var reticle: Reticle = $Root/Reticle
@onready var dash_meter: DashMeter = $Root/DashBar
@onready var message_label: Label = $Root/Message
@onready var flash_rect: ColorRect = $Root/Flash

var player: Player
var _max_hearts: int = 3
var _max_shields: int = 2
var _time_text: String = "1:50"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	message_label.modulate.a = 0.0
	flash_rect.color.a = 0.0


## يربط الواجهة باللاعب (قلوب، اندفاع، تصويب).
func bind(target: Player) -> void:
	player = target
	if player == null:
		return
	_max_hearts = player.config.max_hearts if player.config != null else 3
	_max_shields = player.config.max_shields if player.config != null else 2
	player.health_changed.connect(_on_health_changed)
	player.dash_changed.connect(_on_dash_changed)
	player.grapple.target_changed.connect(_on_target_changed)
	_on_health_changed(player.hearts, player.shields)
	_on_dash_changed(true, 1.0)


func _on_health_changed(hearts: int, shields: int) -> void:
	vitals.set_values(hearts, _max_hearts, shields, _max_shields)


func _on_dash_changed(ready: bool, ratio: float) -> void:
	dash_meter.set_state(ready, ratio)


func _on_target_changed(valid: bool) -> void:
	reticle.set_target(valid)
	if player != null:
		reticle.set_attached(player.grapple.is_attached())


## يحدّث ساعة العاصفة والزمن المنقضي.
func set_clock(time_left: float, elapsed: float, total: float) -> void:
	var left := maxf(0.0, time_left)
	var txt := _format_time(left) + "  /  " + _format_time(total)
	_time_text = txt
	time_label.text = "وقت العاصفة: " + txt
	if left <= 15.0:
		time_label.modulate = Color(1.0, 0.45, 0.4)
	else:
		time_label.modulate = Color(0.9, 0.95, 1.0)
	# نبضة خفيفة عند كل ثانية في آخر 10 ثوانٍ.
	var pulse := 1.0
	if left <= 10.0:
		pulse = 1.0 + 0.06 * absf(sin(elapsed * PI))
	time_label.scale = Vector2.ONE * pulse


## يحدّث عدّاد النوى.
func set_cores(collected: int, required: int) -> void:
	cores_label.text = "النوى: %d / %d" % [collected, required]
	cores_label.modulate = Color(1.0, 0.85, 0.4) if collected >= required else Color(0.95, 0.93, 0.85)


## يحدّث القلوب والدروع.
func set_health(hearts: int, shields: int) -> void:
	vitals.set_values(hearts, _max_hearts, shields, _max_shields)


## رسالة قصيرة أعلى الشاشة.
func show_message(text: String) -> void:
	message_label.text = text
	var tw := create_tween()
	tw.tween_property(message_label, "modulate:a", 1.0, 0.12)


func clear_message() -> void:
	var tw := create_tween()
	tw.tween_property(message_label, "modulate:a", 0.0, 0.35)


## وميض أحمر عند السقوط أو الإصابة.
func flash() -> void:
	flash_rect.color = Color(1.0, 0.25, 0.2, 0.35)
	var tw := create_tween()
	tw.tween_property(flash_rect, "color:a", 0.0, 0.45)


func _format_time(seconds: float) -> String:
	var total := int(ceil(seconds))
	var m := total / 60
	var s := total % 60
	return "%d:%02d" % [m, s]
