class_name LevelConfig
extends Resource
## إعدادات مستوى واحد: الاسم، الوقت، Par، عدد النوى، عقوبة السقوط.

## رقم المستوى (1..3)، يُستخدم في الحفظ وشاشة اختيار المستويات.
@export_range(1, 20, 1) var index: int = 1
## اسم المستوى بالعربية.
@export var display_name_ar: String = "الأبراج المهدّمة"
## جملة قصيرة تصف فكرة المستوى.
@export var tagline_ar: String = "تعلّم الخطّاف بين أبراج متقاربة."
## مسار مشهد المستوى.
@export_file("*.tscn") var scene_path: String = "res://levels/level_01.tscn"
## وقت العاصفة الكلي (ث).
@export_range(10.0, 900.0, 1.0) var time_limit: float = 110.0
## زمن Par للحصول على الميدالية الذهبية (ث).
@export_range(5.0, 900.0, 1.0) var par_time: float = 55.0
## عدد نوى العاصفة المطلوبة لفتح البوابة.
@export_range(1, 8, 1) var required_cores: int = 3
## ثوانٍ تُخصم من الوقت عند السقوط في الفراغ.
@export_range(0.0, 30.0, 0.5) var fall_time_penalty: float = 3.0
## ارتفاع السقوط الذي يعتبر خروجًا عن المستوى (م).
@export_range(-200.0, -5.0, 1.0) var kill_height: float = -25.0
## جدول الميداليات المستخدم.
@export var medal_table: MedalTable
