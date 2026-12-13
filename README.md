# خطّاف الريح — Windhook

لعبة منصّات ثلاثية الأبعاد من منظور الشخص الثالث، بطلها يتنقّل بين أطلال عائمة **بحبل خطّاف** لا بأجنحة.
المحرك: **Godot 4.7.2** (Forward+)، لغة **GDScript** فقط، وكل الأصول (المواد، الثيم، الأصوات، المشاهد) مولَّدة
داخل المحرك عبر سكربتات في `tools/`.

| | |
|---|---|
| المشروع | `windhook/` (مستقل تمامًا، لا يعتمد على أي مشروع مجاور) |
| مشهد البداية | `res://scenes/main_menu.tscn` |
| الدقة المرجعية | 1280×720، stretch: `canvas_items / expand` |
| الحفظ | `user://save.cfg` (أفضل الأزمنة + الميداليات + فتح المستويات) |

---

## 1) الفتح والتشغيل

```powershell
# افتح المشروع في المحرر
& $env:GODOT_PATH --path . -e

# أو شغّل اللعبة مباشرة
& $env:GODOT_PATH --path . 
```

إن لم يكن `GODOT_PATH` مضبوطًا، استخدم المسار الكامل:
`C:\Users\CHINA PC\Desktop\Godot_v4.7.2-stable_win64.exe`.

بعد أول استنساخ للمستودع نفّذ مرة واحدة:

```powershell
& $env:GODOT_PATH --headless --path . --import
```

ليبني المحرك `.godot/` وذاكرة الأصناف (`class_name`) وإعدادات الاستيراد للخط والأيقونة.

> ملفات `.import` و`.uid` **محفوظة في المستودع** عمدًا؛ حذفها يغيّر نتائج الاستيراد والمراجع.

---

## 2) التحكم

| الفعل | المفاتيح | ملاحظات |
|---|---|---|
| الحركة | `W A S D` أو الأسهم | نسبةً لاتجاه الكاميرا |
| القفز | `Space` | coyote time 0.12 ث + jump buffer 0.12 ث |
| الاندفاع | `Shift` | اندفاعة هوائية واحدة، تهدئة 1.1 ث |
| الخطّاف (إطلاق/فك) | `E` أو زر الفأرة الأيمن | مدى 55 م، مساعدة تصويب 14° |
| لف الحبل / إرخاؤه | `W` / `S` أثناء التعليق | 6 م/ث لفًّا، 8 م/ث إرخاءً |
| إيقاف مؤقت | `Esc` | قائمة إيقاف كاملة |
| إعادة المستوى | `R` | |

الخطّاف يتحرر تلقائيًا عند: 0.25 ث حجب، أو مسافة > 60 م، أو ملامسة الأرض — وهذا جزء من تصميم الحركة لا خطأ.

---

## 3) المستويات

| # | الاسم | الوقت | Par (ذهبي) | منصات | مراسي | أعداء | لقطات |
|---|---|---|---|---|---|---|---|
| 1 | الأبراج المهدّمة | 110 ث | 55 ث | 5 | 4 | 2 Sentry | `out_level_1.png` |
| 2 | حقول العواصف | 130 ث | 70 ث | 6 | 5 | 3 Wisp + 1 Sentry | `out_level_2.png` |
| 3 | قلب الإعصار | 150 ث | 85 ث | 7 | 6 | 2 Warden + Sentry + Wisp | `out_level_3.png` |

كل مستوى: **3 نوى عاصفة** تفتح بوابة الهدف، من 3 إلى 4 نقاط تفتيش، عقوبة سقوط 3 ث، وميداليات
(ذهبي/فضي/برونزي) تُحسب من Par عبر `MedalTable`.

الأعداء: **Sentry** (مناورة ثابتة تطلق مقذوفات)، **Wisp** (مناورة طائرة تطارد)، **Warden** (حرّاس يدفعونك عن المسار).
الأدوات: **Shield Cell** (دروع)، **Time Shard** (+8 ث)، **Wind Cell** (دفعة ريح +15% سرعة لثلاث ثوان).

---

## 4) بنية المشروع

```text
project.godot          إعدادات المحرك + Input Map (11 فعلًا) + 3 autoloads
scenes/                main_menu · level_select · settings · player · grapple_anchor
                       cores/ · enemies/ · items/ · hud · pause · result
levels/                level_01..03.tscn (+ configs/level_01..03.tres)
scripts/
  autoload/            Settings · SaveManager · AudioManager (لا منطق لعب)
  grapple/             grapple_math.gd (حسابات خالصة) · grapple_hook.gd (عقدة الحبل)
  player/ enemies/ items/ level/ ui/ data/
data/                  PlayerConfig · EnemyConfig · ItemConfig · BalanceConfig · MedalTable (+README)
assets/                materials · env · fonts (Cairo + OFL) · icons
shaders/               menu_storm · fog_card · pickup_glow
ui/theme/              main_theme.tres (يُبنى بـ tools/build_theme.gd)
tools/                 bootstrap · build_* · *_check · capture (سكربتات البناء والتحقق)
```

**قاعدة مهمة:** المشاهد والموارد مولَّدة. عدّل السكربت المولِّد (`tools/build_*.gd`) ثم أعده،
أو عدّل `.tscn` من المحرر مباشرة — لكن إعادة تشغيل المولِّد ستكتب فوق التعديلات اليدوية.

| لتغيير | عدّل | ثم نفّذ |
|---|---|---|
| الثيم/الخط | `tools/build_theme.gd` | `--script tools/build_theme.gd` |
| المواد والبيئة | `tools/build_assets.gd` | `--script tools/build_assets.gd` |
| الأرقام والتوازن | `tools/build_data.gd` + `data/` | `--script tools/build_data.gd` |
| اللاعب والخطاف مشاهد | `tools/build_player_scenes.gd` | `--script tools/build_player_scenes.gd` |
| شاشات الواجهة | `tools/build_ui_scenes.gd` | `--script tools/build_ui_scenes.gd` |
| تخطيط المستويات | `tools/build_levels.gd` | `--script tools/build_levels.gd` |

---

## 5) الأداء

الهدف: **≤ 350 draw call** و**≤ 250k مثلث** في أثقل مستوى على 1280×720. القياس يتم تحليليًا في
`tools/perf_check.tscn` (الوضع headless لا يرسم، فلا يمكنه قياس زمن الإطار بصدق):

```text
level_01.tscn draw_calls=48 triangles=4416 meshes=38 controls=10
level_02.tscn draw_calls=57 triangles=5084 meshes=47 controls=10
level_03.tscn draw_calls=63 triangles=5296 meshes=53 controls=10
```

أي أن الثقيل (المستوى 3) يستخدم 18% من ميزانية نداءات الرسم و2% من ميزانية المثلثات.
يقيس السكربت المستوى بعد تجميد معالجته (`process_mode = DISABLED`) قبل العدّ، فتكون النتيجة نفسها
في كل تشغيل؛ الوميض اللحظي (4224 مثلثًا) والمقذوفات الطائرة غير محسوبة، وكلها داخل الهامش.

---

## 6) التحقق (سلسلة القبول)

من جذر المشروع، وكل أمر يجب أن ينجح قبل أي تسليم:

```powershell
& $env:GODOT_PATH --headless --path . --import
& $env:GODOT_PATH --headless --path . --script tools/data_check.gd
& $env:GODOT_PATH --headless --path . --script tools/audio_check.gd
& $env:GODOT_PATH --headless --path . --script tools/load_test.gd
& $env:GODOT_PATH --headless --path . res://tools/ui_check.tscn
& $env:GODOT_PATH --headless --path . res://tools/test_gameplay.tscn
& $env:GODOT_PATH --headless --path . res://tools/perf_check.tscn
python "$env:USERPROFILE\.config\opencode\skills\godot-gdscript\scripts\gd_check.py" .
python "$env:USERPROFILE\.config\opencode\skills\godot-core\scripts\run_godot.py" smoke --frames 120
```

`ui_check` و`test_gameplay` و`perf_check` تُشغَّل **كمشاهد** لا بـ `--script`، لأن `--script` لا يحمّل autoloads.

لإعادة توليد اللقطات (تحتاج نافذة حقيقية، بلا `--headless`):

```powershell
& $env:GODOT_PATH --path . res://tools/capture.tscn
```

ينتج `out_menu.png`, `out_level_select.png`, `out_level_1..3.png`.

---

## 7) الصوت

5 باصات: `Master` / `Music −16 dB` / `Ambience −14 dB` / `SFX −7 dB` / `UI −11 dB`.
لا ملفات صوتية في المستودع: `SfxSynth` يولّد 16 صوتًا (14 مؤثرًا + موسيقى وأجواء) بتردد 44.1 kHz،
أحادي، 16-bit، ذروة 0.72، وحلقات بـ crossfade بلا نقر — و`AudioManager` يستخدم pools ثابتة
(16 مشغّل SFX و6 مشغّلات UI) بدل إنشاء مشغّل لكل صوت.
