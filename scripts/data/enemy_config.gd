class_name EnemyConfig
extends Resource
## إعدادات عدو واحد. النوع يحدد السلوك، وبقية الحقول تُستخدم حسب النوع.

enum Kind { SENTRY, WISP, WARDEN }
enum MoveMode { STATIC, ROTATE, PATROL }

## نوع العدو: مرصد (يرمي) / شبح (يطارد وينفجر) / حارس (يدفع).
@export var kind: Kind = Kind.SENTRY
## الاسم العربي الظاهر في التقارير والواجهة.
@export var display_name_ar: String = "المرصد"
## اللون المميز للعدو (تحذير وتلغراف).
@export var accent_color: Color = Color(1.0, 0.35, 0.3, 1.0)
## طريقة الحركة: ثابت أو يدور أو دورية على نقاط.
@export var move_mode: MoveMode = MoveMode.STATIC
## سرعة الحركة أو الدورية (م/ث).
@export_range(0.0, 20.0, 0.1) var move_speed: float = 2.0
## سرعة الدوران حول المحور العمودي (درجات/ث) عند MoveMode.ROTATE.
@export_range(0.0, 180.0, 1.0) var rotate_speed_deg: float = 30.0
## مدى الرؤية/الاكتشاف (م).
@export_range(1.0, 80.0, 0.5) var sight_range: float = 20.0

@export_group("الهجوم")
## زمن التلغراف المرئي والمسموع قبل الهجوم (ث). لا هجوم بدونه.
@export_range(0.0, 3.0, 0.05) var telegraph_time: float = 0.35
## زمن التهدئة بين الهجمات (ث).
@export_range(0.0, 15.0, 0.05) var attack_cooldown: float = 1.7
## مقدار الضرر عند الإصابة (0 = بلا ضرر).
@export_range(0, 3, 1) var damage: int = 1
## سرعة المقذوف للمرصد (م/ث).
@export_range(1.0, 40.0, 0.5) var projectile_speed: float = 14.0
## مدة حياة المقذوف (ث).
@export_range(0.5, 10.0, 0.1) var projectile_lifetime: float = 3.0
## نصف قطر انفجار الشبح عند اللمس (م).
@export_range(0.2, 6.0, 0.1) var explode_radius: float = 1.4
## زمن عودة الشبح بعد الانفجار (ث).
@export_range(0.5, 30.0, 0.5) var respawn_time: float = 8.0

@export_group("الحارس")
## مدى نافذة الدفع للحارس (م).
@export_range(1.0, 20.0, 0.5) var push_range: float = 7.0
## زاوية نافذة الدفع (درجات).
@export_range(10.0, 180.0, 1.0) var push_angle_deg: float = 60.0
## قوة دفع الحارس (م/ث، بلا ضرر).
@export_range(1.0, 40.0, 0.5) var push_force: float = 12.0
## ارتفاع نقطة الدفع فوق الحارس (م) لتوجيه اللاعب.
@export_range(0.0, 4.0, 0.1) var push_height: float = 1.0

@export_group("الأداء")
## أقصى مسافة يبدأ بعدها العدو بالعودة لموقعه (م).
@export_range(5.0, 120.0, 1.0) var leash_range: float = 45.0
