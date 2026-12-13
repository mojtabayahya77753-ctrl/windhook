class_name BalanceConfig
extends Resource
## مضاعفات عامة تُطبَّق فوق أرقام الأعداء والأدوات والمستويات.

@export_group("الأعداء")
## مضاعف سرعة كل الأعداء (1 = بلا تغيير).
@export_range(0.25, 3.0, 0.05) var enemy_speed_multiplier: float = 1.0
## مضاعف ضرر كل الأعداء (يُقرَّب للأعلى).
@export_range(0.0, 3.0, 0.25) var enemy_damage_multiplier: float = 1.0
## مضاعف مدى رؤية الأعداء.
@export_range(0.25, 3.0, 0.05) var enemy_sight_multiplier: float = 1.0

@export_group("اللاعب والوقت")
## مضاعف مكافأة الوقت من شظايا الوقت.
@export_range(0.0, 3.0, 0.05) var time_bonus_multiplier: float = 1.0
## مضاعف عقوبة السقوط بالثواني.
@export_range(0.0, 3.0, 0.05) var fall_penalty_multiplier: float = 1.0

## يطبّق المضاعفات على ضرر عدو ويعيد عددًا صحيحًا.
func scaled_damage(base_damage: int) -> int:
	return int(ceil(float(base_damage) * enemy_damage_multiplier))
