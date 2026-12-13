# AGENTS.md — قواعد العمل في Windhook

مشروع Godot **4.7.2** مستقل. أي وكيل يعمل هنا يتبع ما يلي قبل قول «انتهى».

## 1) سلسلة التحقق الإلزامية

من جذر المشروع، بهذا الترتيب، وكل أمر يجب أن ينجح (لا يُقبل «غالبًا يعمل»):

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

| الأمر | شرط النجاح |
|---|---|
| `--import` | بلا أخطاء استيراد |
| `data_check` | `configs=12 markers=43 errors=0` |
| `audio_check` | `failed=0`، الذروة ≤ 0.95، `loop=true` للموسيقى/الأجواء |
| `load_test` | `failed=0` لكل المشاهد والموارد |
| `ui_check` | `screens=6 issues=0` على 1280×720 |
| `test_gameplay` | ≥ 45 فحصًا و`ok:true` (ومنها فحوص الخطّاف السبعة) |
| `perf_check` | `draw_calls ≤ 350`، `triangles ≤ 250k` |
| `gd_check` | `error_count:0` |
| `smoke` | `ok:true` بلا أخطاء ولا تحذيرات |

### أمور تُنسى فتُطيل التصحيح

- `ui_check` و`test_gameplay` و`perf_check` **تُشغَّل كمشاهد** (`res://tools/X.tscn`) لا بـ `--script`،
  لأن `--script` لا يحمّل autoloads (`Settings`/`SaveManager`/`AudioManager`) فتنهار الموارد.
- سكربت المشهد الذي فيه خطأ تحليل يجعل Godot يدور بلا إخراج. كل فحص بمشهد يحتوي **watchdog**
  داخلي؛ ومع ذلك شغّله بمهلة في الصدفة، واقتل أي `Godot_v4.7.2-stable_win64` عالق.
- `--script` لا يحمّل autoloads ولا أصناف `class_name` وقت التحليل: استخدم `preload` و`get("field")`
  ومقارنة مسار السكربت بدل كتابة اسم الصنف.
- headless لا يرسم: `perf_check` يقيس الحمل الهندسي (شبكات/عناصر) تحليليًا، **ولا يدّعي** قياس زمن إطار.
- اللقطات تحتاج نافذة حقيقية: `& $env:GODOT_PATH --path . res://tools/capture.tscn` بلا `--headless`.

## 2) البنية

```text
scenes/ levels/ scripts/(autoload, grapple, player, enemies, items, level, ui, data)
data/ assets/ shaders/ ui/theme/ tools/
```

- **`scripts/` مرآة لـ `scenes/`**؛ لا تخلط منطق اللعب مع الموارد.
- موارد البيانات في `data/` و`levels/configs/` فقط. لا رقم قابل للتعديل داخل سكربت gameplay.
- 3 autoloads فقط وبالترتيب: `Settings` → `SaveManager` → `AudioManager`. لا منطق لعب فيها.
  `DataDB` صنف ساكن (`static func`) لا autoload.
- المشاهد والموارد **مولَّدة** عبر `tools/build_*.gd`. عدّل المولِّد وأعد تشغيله، أو عدّل من المحرر
  وتذكّر أن إعادة التوليد تكتب فوق التعديل اليدوي.

## 3) GDScript

- Godot 4 فقط: لا `yield`، لا `KinematicBody`، لا `Spatial`، لا `remote/master/puppet`.
- تحميل أنواع ثابت في كل مكان: `var speed: float = 5.0`، `Array[Node3D]`، نوع إرجاع لكل دالة،
  `-> void` على معالجات الإشارات أيضًا.
- إشارات بأنواع: `signal released(speed: float)`.
- كل `@export` له تعليق `##` عربي فوقه (tooltip في المفتش).
- سكربتات العلامات `@tool` وتنفّذ `_get_configuration_warnings()` بعربية.
- بعد أي `await` تحقق من `is_instance_valid()` قبل استخدام العقدة، ونظّف المراجع المحذوفة
  (هذا كان سبب فشل حقيقي في `GrappleHook._set_hover`).
- قبل إعلان سكربت جاهزًا: `--headless --quit` أو `gd_check.py` ثم الفحص السلوكي المناسب.

## 4) الخطّاف (منطقة حرجة)

الأرقام المرجعية في `data/player/player.tres` ويحرسها `test_gameplay`:
55 م مدى، 14° مساعدة، 12 م/ث² تسارع مماسي، 0.05/ث تخميد، 6/8 م/ث لف/إرخاء، +6% دفعة تحرير مع
ركلة FOV 0.25 ث، فك تلقائي عند 0.25 ث حجب أو > 60 م أو ملامسة الأرض، 12 مقطعًا للحبل،
سقف 28 م/ث، ولا NaN/Inf. أي تغيير فيها يلزمه تحديث الفحوص والأرقام هنا وفي `README.md`.

## 5) الأمان

- لا تحذف أو تعيد كتابة ملفات المستخدم أو الموارد «للتنظيف» دون طلب صريح.
- لا تلمس مشاريع مجاورة (`..\15`, `..\crystal-guardians`)؛ المشروع مستقل بالكامل.
- خذ نسخة قبل أي إعادة كتابة مدمّرة، ولا تُشغّل المحرر الرسومي أو لعبة طويلة دون إخبار المستخدم.
- ملفات `.import` و`.uid` و`out_*.png` تُحفظ في المستودع؛ لا تُضفها إلى `.gitignore`.
