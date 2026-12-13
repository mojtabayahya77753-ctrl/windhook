class_name MedalTable
extends Resource
## عتبات الميداليات: ذهبي = Par، فضي = Par + 15، برونزي = Par + 30 افتراضيًا.

enum Medal { NONE, BRONZE, SILVER, GOLD }

@export_group("العتبات (ثوانٍ فوق Par)")
## فارق الثواني المسموح فوق Par للذهبي.
@export_range(0.0, 60.0, 0.5) var gold_offset: float = 0.0
## فارق الثواني المسموح فوق Par للفضي.
@export_range(0.0, 120.0, 0.5) var silver_offset: float = 15.0
## فارق الثواني المسموح فوق Par للبرونزي.
@export_range(0.0, 180.0, 0.5) var bronze_offset: float = 30.0

@export_group("الأسماء والألوان")
## اسم الميدالية الذهبية.
@export var gold_name_ar: String = "ذهبي"
## اسم الميدالية الفضية.
@export var silver_name_ar: String = "فضي"
## اسم الميدالية البرونزية.
@export var bronze_name_ar: String = "برونزي"
## اسم حالة الإكمال بلا ميدالية.
@export var none_name_ar: String = "أكملت"
## لون الميدالية الذهبية.
@export var gold_color: Color = Color(0.98, 0.75, 0.14, 1.0)
## لون الميدالية الفضية.
@export var silver_color: Color = Color(0.8, 0.85, 0.9, 1.0)
## لون الميدالية البرونزية.
@export var bronze_color: Color = Color(0.82, 0.55, 0.3, 1.0)
## لون حالة بلا ميدالية.
@export var none_color: Color = Color(0.55, 0.65, 0.72, 1.0)

## يرجع الميدالية المستحقة لزمن معين مقابل Par المستوى.
func medal_for(elapsed: float, par_time: float) -> int:
	if elapsed <= par_time + gold_offset:
		return Medal.GOLD
	if elapsed <= par_time + silver_offset:
		return Medal.SILVER
	if elapsed <= par_time + bronze_offset:
		return Medal.BRONZE
	return Medal.NONE

## اسم الميدالية بالعربية.
func medal_name(medal: int) -> String:
	match medal:
		Medal.GOLD:
			return gold_name_ar
		Medal.SILVER:
			return silver_name_ar
		Medal.BRONZE:
			return bronze_name_ar
		_:
			return none_name_ar

## لون الميدالية.
func medal_color(medal: int) -> Color:
	match medal:
		Medal.GOLD:
			return gold_color
		Medal.SILVER:
			return silver_color
		Medal.BRONZE:
			return bronze_color
		_:
			return none_color

## ترتيب رقمي للمقارنة (الأعلى أفضل).
static func rank(medal: int) -> int:
	match medal:
		Medal.GOLD:
			return 3
		Medal.SILVER:
			return 2
		Medal.BRONZE:
			return 1
		_:
			return 0
