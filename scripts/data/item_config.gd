class_name ItemConfig
extends Resource
## إعدادات أداة قابلة للالتقاط. النوع يحدد التأثير.

enum Kind { SHIELD_CELL, TIME_SHARD, WIND_CELL }

## نوع الأداة: خلية درع / شظية وقت / خلية ريح.
@export var kind: Kind = Kind.SHIELD_CELL
## الاسم العربي الظاهر على الشاشة.
@export var display_name_ar: String = "خلية الدرع"
## وصف عربي يظهر في الواجهة والتلميح.
@export_multiline var description_ar: String = "تمتص إصابة واحدة."
## لون الأداة المميز.
@export var accent_color: Color = Color(0.4, 0.9, 1.0, 1.0)
## رمز نصي قصير يظهر داخل الأيقونة.
@export var icon_text: String = "◆"
## هل تختفي نهائيًا بعد الالتقاط (مثل شظية الوقت).
@export var permanent: bool = false
## زمن عودة الأداة بعد الالتقاط (ث)، يُهمل إن كانت دائمة.
@export_range(1.0, 120.0, 0.5) var respawn_time: float = 25.0

@export_group("التأثير")
## أقصى عدد خلايا درع يمكن حملها.
@export_range(0, 5, 1) var max_shields: int = 2
## ثوانٍ تُضاف لوقت العاصفة (شظية الوقت).
@export_range(0.0, 60.0, 0.5) var time_bonus: float = 8.0
## مدة مضاعف سرعة الريح (ث).
@export_range(0.0, 20.0, 0.1) var wind_boost_time: float = 3.0
## مضاعف السرعة عند التقاط خلية الريح.
@export_range(1.0, 2.0, 0.01) var wind_speed_multiplier: float = 1.15
## نصف قطر الالتقاط (م).
@export_range(0.5, 5.0, 0.1) var pickup_radius: float = 1.5

@export_group("العرض")
## سرعة دوران الأداة حول نفسها (درجات/ث).
@export_range(0.0, 360.0, 1.0) var spin_speed: float = 90.0
## ارتفاع طفو الأداة فوق موضعها (م).
@export_range(0.0, 2.0, 0.05) var float_height: float = 0.25
