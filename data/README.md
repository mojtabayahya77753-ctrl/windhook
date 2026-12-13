# data/ — كيف تعدّل اللعبة بلا لمس الكود

كل رقم يؤثر في اللعب موجود في مورد `.tres` هنا أو في `levels/configs/`. لا يوجد رقم سحري داخل السكربتات.
كل حقل في هذه الموارد له **tooltip عربي** (`##`) يظهر عند تمرير المؤشر عليه في المفتش.

بعد أي تعديل يدوي، شغّل الفحص ليتأكد أن المشروع ما زال سليمًا:

```powershell
& $env:GODOT_PATH --headless --path . --script tools/data_check.gd
# المطلوب: configs=12 markers=43 errors=0
```

> **تنبيه:** `tools/build_data.gd` يعيد كتابة هذه الملفات من الصفر. إن عدّلت `.tres` يدويًا وثم شغّلت
> المولِّد، ستُفقد تعديلاتك — عدّل القيمة الافتراضية في المولِّد أيضًا، أو لا تشغّله بعد التعديل اليدوي.

---

## جدول التعديل السريع

| ما تريد تغييره | الملف | الحقول المهمة | المدى الآمن |
|---|---|---|---|
| سرعة الجري، القفز، الاندفاع | `data/player/player.tres` | `run_speed` 7.2 · `jump_velocity` 6.8 · `dash_speed` 16 · `dash_cooldown` 1.1 | لا تتجاوز `max_speed` |
| إحساس الخطّاف | `data/player/player.tres` | `grapple_range` 55 · `grapple_aim_assist_deg` 14 · `grapple_tangent_accel` 12 · `grapple_damping` 0.05 | المدى 10–60، المساعدة 0–20° |
| طول الحبل وقطعه | `data/player/player.tres` | `grapple_max_rope` 60 · `grapple_rope_segments` 12 | القطع 2–40، والرسم = القطع + 1 رأس |
| لف/إرخاء الحبل | `data/player/player.tres` | `grapple_reel_in` 6 · `grapple_reel_out` 8 | 0–20 م/ث |
| دفعة التحرير | `data/player/player.tres` | `grapple_release_boost` 0.06 · `grapple_fov_kick_time` 0.25 · `grapple_fov_kick` 8 | الدفعة 0–0.5 (تُقيَّد عند +50%) |
| الصحة والدروع | `data/player/player.tres` | `max_hearts` 3 · `max_shields` 2 · `invulnerability_time` 1.2 | 1–10 قلوب |
| الكاميرا والحساسية | `data/player/player.tres` | `mouse_sensitivity` 0.0022 · `camera_distance` 5 · `pitch_min/max` | الحساسية تتضاعف من شاشة الإعدادات |
| الأعداء عامة | `data/game/balance.tres` | `enemy_speed_multiplier` · `enemy_damage_multiplier` · `enemy_sight_multiplier` · `time_bonus_multiplier` · `fall_penalty_multiplier` (كلها 1.0) | 0.25–3.0 |
| Sentry (مناورة ثابتة) | `data/enemies/sentry.tres` | `sight_range` · `telegraph_time` · `attack_cooldown` · `damage` · `projectile_speed` | `telegraph_time` ≥ 0.2 ليبقى عادلًا |
| Wisp (مناورة طائرة) | `data/enemies/wisp.tres` | `move_speed` · `sight_range` · `push_force` · `push_angle_deg` | `leash_range` 5–120 |
| Warden (حارس) | `data/enemies/warden.tres` | `push_range` · `push_force` · `push_height` · `respawn_time` | الدفع 1–40 |
| Shield Cell | `data/items/shield_cell.tres` | `max_shields` 2 · `respawn_time` 25 · `permanent` false | دروع ≤ 5 |
| Time Shard | `data/items/time_shard.tres` | `time_bonus` 8 ث · `permanent` true | 0–60 ث |
| Wind Cell | `data/items/wind_cell.tres` | `wind_boost_time` 3 ث · `wind_speed_multiplier` 1.15 · `respawn_time` 20 | المضاعف 1.0–2.0 |
| وقت المستوى وPar والنوى | `levels/configs/level_01..03.tres` | `time_limit` 110/130/150 · `par_time` 55/70/85 · `required_cores` 3 | `par_time` < `time_limit` |
| عقوبة السقوط | `levels/configs/level_0X.tres` | `fall_time_penalty` 3 ث · `kill_height` −30 م | الارتفاع سالب دائمًا |
| الميداليات | `levels/configs/level_0X.tres` → `medal_table` | `gold_offset` 0 · `silver_offset` +15 · `bronze_offset` +30 (ثوانٍ فوق Par) | تصاعدية: gold ≤ silver ≤ bronze |
| أسماء المستويات | `levels/configs/level_0X.tres` | `display_name_ar` · `tagline_ar` تتغير في شاشة الاختيار | UTF-8 |

---

## ملفات البيانات (12)

| الملف | الصنف | ماذا يضبط |
|---|---|---|
| `data/player/player.tres` | `PlayerConfig` | كل حركة اللاعب وكاميرته وخطّافه |
| `data/game/balance.tres` | `BalanceConfig` | مضاعفات صعوبة عالمية (أعداء، وقت) |
| `data/enemies/sentry.tres` | `EnemyConfig` | عدوّ أرضي ثابت يطلق مقذوفات |
| `data/enemies/wisp.tres` | `EnemyConfig` | عدوّ طائر يطارد ويقترب |
| `data/enemies/warden.tres` | `EnemyConfig` | حارس يدفع اللاعب عن المسار |
| `data/items/shield_cell.tres` | `ItemConfig` | دروع إضافية |
| `data/items/time_shard.tres` | `ItemConfig` | وقت إضافي |
| `data/items/wind_cell.tres` | `ItemConfig` | سرعة مؤقتة |
| `data/effects/medals.tres` | `MedalTable` | عتبات وأسماء وألوان الميداليات الافتراضية |
| `levels/configs/level_01.tres` | `LevelConfig` | وقت/Par/عقوبة مستوى 1 |
| `levels/configs/level_02.tres` | `LevelConfig` | مستوى 2 |
| `levels/configs/level_03.tres` | `LevelConfig` | مستوى 3 |

الوصول من الكود عبر `DataDB` (صنف ساكن، لا autoload):

```gdscript
var cfg: PlayerConfig = DataDB.player()
var level: LevelConfig = DataDB.level(1)
var balance: BalanceConfig = DataDB.balance()
```

## العلامات داخل المشاهد (43)

عدا الموارد، تحمل المستويات علامات صغيرة داخل شجرة العقد. تُقرأ أثناء `_ready` وتُبنى منها الكائنات:

| العقدة | السكربت | الحقول القابلة للتعديل |
|---|---|---|
| `CoreSpawn` | `scripts/level/core_spawn.gd` | `id` · `float_height` 0.6 · `pickup_radius` 1.6 |
| `ItemSpawn` | `scripts/level/item_spawn.gd` | `id` · `config` (ملف `ItemConfig`) · `float_height` 0.9 |
| `EnemySpawn` | `scripts/level/enemy_spawn.gd` | `id` · `config` (ملف `EnemyConfig`) · `spawn_height` 1.2 · أبناء `Marker3D` = نقاط دورية |
| `Checkpoint` | `scripts/level/checkpoint.gd` | `order` · `radius` |
| `GrappleAnchor` | `scripts/grapple/grapple_anchor.gd` | موضعه فقط (ينضم لمجموعة `grappleable`) |

كل سكربتات العلامات `@tool` وتعرض تحذيرًا عربيًا في المفتش (`_get_configuration_warnings()`)
إن كان المسار مفقودًا أو الحقل ناقصًا أو الترقيم مكررًا — لا حاجة لتشغيل اللعبة لاكتشاف ذلك.
