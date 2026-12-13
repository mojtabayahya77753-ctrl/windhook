class_name PlayerConfig
extends Resource
## كل أرقام اللاعب في ملف واحد. عدّل أي قيمة من الـ Inspector ثم شغّل اللعبة.

@export_group("الجري")
## سرعة الجري القصوى على الأرض (م/ث).
@export_range(0.1, 40.0, 0.1) var run_speed: float = 7.2
## تسارع الوصول لسرعة الجري على الأرض (م/ث²).
@export_range(0.1, 80.0, 0.1) var ground_accel: float = 26.0
## تباطؤ التوقف على الأرض (م/ث²).
@export_range(0.1, 80.0, 0.1) var ground_decel: float = 30.0
## قوة التحكم الأفقي في الهواء (م/ث²).
@export_range(0.0, 40.0, 0.1) var air_control: float = 10.0

@export_group("القفز والجاذبية")
## سرعة القفز لحظة الإقلاع (م/ث).
@export_range(0.1, 20.0, 0.1) var jump_velocity: float = 6.8
## مضاعف الجاذبية فوق 9.8 م/ث².
@export_range(0.1, 4.0, 0.05) var gravity_multiplier: float = 1.25
## مهلة السماح بالقفز بعد مغادرة الحافة (ث).
@export_range(0.0, 0.5, 0.01) var coyote_time: float = 0.12
## مهلة تسجيل ضغط القفز قبل الهبوط (ث).
@export_range(0.0, 0.5, 0.01) var jump_buffer: float = 0.12
## أقصى سرعة سقوط (م/ث).
@export_range(5.0, 80.0, 0.5) var max_fall_speed: float = 38.0

@export_group("الاندفاع")
## سرعة الاندفاع اللحظية (م/ث).
@export_range(1.0, 40.0, 0.5) var dash_speed: float = 16.0
## مدة الاندفاع (ث).
@export_range(0.05, 1.0, 0.01) var dash_duration: float = 0.15
## زمن تهدئة الاندفاع قبل استخدامه مجددًا (ث).
@export_range(0.0, 5.0, 0.05) var dash_cooldown: float = 1.1
## عدد الاندفاعات الجوية المسموحة قبل لمس الأرض أو الالتقاط.
@export_range(0, 3, 1) var air_dashes: int = 1

@export_group("الصحة")
## عدد القلوب الابتدائي.
@export_range(1, 10, 1) var max_hearts: int = 3
## مدة الحماية بعد الإصابة (ث).
@export_range(0.0, 5.0, 0.05) var invulnerability_time: float = 1.2
## قوة الارتداد عند الإصابة (م/ث).
@export_range(0.0, 30.0, 0.5) var knockback_force: float = 7.5
## شدة اهتزاز الكاميرا عند الإصابة.
@export_range(0.0, 3.0, 0.05) var hurt_shake: float = 0.45
## أقصى عدد لخلايا الدرع المتاحة.
@export_range(0, 5, 1) var max_shields: int = 2

@export_group("الخطاف")
## أقصى مسافة التقاط للخطاف (م).
@export_range(1.0, 80.0, 0.5) var grapple_range: float = 55.0
## مساعدة التصويب: أقصى زاوية اختيار هدف قريب من الشعاع (درجات).
@export_range(0.0, 45.0, 0.5) var grapple_aim_assist_deg: float = 14.0
## تسارع التحكم المماسي أثناء التأرجح (م/ث²).
@export_range(0.0, 40.0, 0.5) var grapple_tangent_accel: float = 12.0
## تخميد السرعة أثناء التأرجح لكل ثانية (0.05 = خفيف جدًا).
@export_range(0.0, 2.0, 0.005) var grapple_damping: float = 0.05
## سرعة لفّ الحبل عند الضغط على W (م/ث).
@export_range(0.0, 20.0, 0.5) var grapple_reel_in: float = 6.0
## سرعة إرخاء الحبل عند الضغط على S (م/ث).
@export_range(0.0, 20.0, 0.5) var grapple_reel_out: float = 8.0
## دفعة السرعة عند التحرير (0.06 = +6%).
@export_range(0.0, 0.5, 0.01) var grapple_release_boost: float = 0.06
## مدة ركلة FOV عند التحرير (ث).
@export_range(0.0, 1.0, 0.01) var grapple_fov_kick_time: float = 0.25
## مقدار ركلة FOV بالدرجات.
@export_range(0.0, 30.0, 0.5) var grapple_fov_kick: float = 8.0
## أقصى طول حبل مسموح قبل الفك التلقائي (م).
@export_range(5.0, 120.0, 1.0) var grapple_max_rope: float = 60.0
## مدة انحجاب الحبل قبل الفك التلقائي (ث).
@export_range(0.0, 2.0, 0.01) var grapple_blocked_timeout: float = 0.25
## عدد مقاطع رسم الحبل.
@export_range(2, 40, 1) var grapple_rope_segments: int = 12
## أقصى سرعة مسموحة للاعب (م/ث) لمنع الانفجار الرقمي.
@export_range(5.0, 60.0, 0.5) var max_speed: float = 28.0

@export_group("الكاميرا")
## حساسية الفأرة (تقريبية، تُضرب في حركة الفأرة).
@export_range(0.0005, 0.01, 0.0001) var mouse_sensitivity: float = 0.0022
## مسافة الكاميرا خلف اللاعب (م).
@export_range(1.0, 12.0, 0.1) var camera_distance: float = 5.0
## أدنى زاوية نظر للأسفل (درجات).
@export_range(-89.0, 0.0, 1.0) var pitch_min: float = -65.0
## أقصى زاوية نظر للأعلى (درجات).
@export_range(0.0, 89.0, 1.0) var pitch_max: float = 55.0
## ارتفاع نقطة دوران الكاميرا فوق اللاعب (م).
@export_range(0.0, 3.0, 0.05) var camera_pivot_height: float = 1.2
