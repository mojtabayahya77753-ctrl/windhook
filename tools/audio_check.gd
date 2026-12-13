extends SceneTree
## يبني كل الأصوات الإجرائية ويتحقق من الذروة والحلقات. يطبع failed=0 وpeak_max.

const REQUIRED_SFX := 14
const REQUIRED_LOOPS := 2


func _initialize() -> void:
	var synth := load("res://scripts/autoload/sfx_synth.gd") as GDScript
	if synth == null:
		print("audio_check: failed=1 (SfxSynth)")
		quit(1)
		return
	var built: Dictionary = synth.call("build_all")
	var issues: Array[String] = []
	var peak_max := 0.0
	var loops_ok := 0
	var sfx_ok := 0
	var names: Array = built.keys()
	names.sort()
	for key in names:
		var stream := built[key] as AudioStreamWAV
		var label := str(key)
		if stream == null:
			issues.append("%s ليس AudioStreamWAV" % label)
			continue
		if stream.mix_rate != 44100:
			issues.append("%s: mix_rate=%d (المطلوب 44100)" % [label, stream.mix_rate])
		if stream.stereo:
			issues.append("%s: ستيريو (المطلوب mono)" % label)
		if stream.format != AudioStreamWAV.FORMAT_16_BITS:
			issues.append("%s: الصيغة ليست 16-bit" % label)
		var data := stream.data
		if data.size() < 2048:
			issues.append("%s: البيانات قصيرة جدًا (%d بايت)" % [label, data.size()])
			continue
		var peak := _peak_of(data)
		peak_max = maxf(peak_max, peak)
		if peak > 0.95:
			issues.append("%s: الذروة %s > 0.95" % [label, str(peak)])
		if peak < 0.20:
			issues.append("%s: الذروة منخفضة جدًا (%s) — الصوت شبه صامت" % [label, str(peak)])
		if stream.loop_mode != AudioStreamWAV.LOOP_DISABLED:
			if stream.loop_begin < 0 or stream.loop_end <= stream.loop_begin:
				issues.append("%s: نطاق حلقة غير صالح" % label)
			loops_ok += 1
		else:
			sfx_ok += 1
		# نقر البداية/النهاية: أول وآخر عيّنة قريبتان من الصفر.
		var first := _sample_at(data, 0)
		var last := _sample_at(data, data.size() / 2 - 1)
		if key in [&"music_storm", &"ambience_wind"]:
			var seam := absf(float(first - last)) / 32768.0
			if seam > 0.02:
				issues.append("%s: فجوة الحلقة %s — نقر مسموع" % [label, str(seam)])
	if built.size() != REQUIRED_SFX + REQUIRED_LOOPS:
		issues.append("عدد الأصوات %d والمطلوب %d" % [built.size(), REQUIRED_SFX + REQUIRED_LOOPS])
	if loops_ok != REQUIRED_LOOPS:
		issues.append("الحلقات المضبوطة %d والمطلوب %d" % [loops_ok, REQUIRED_LOOPS])
	for message in issues:
		print("  ✗ ", message)
	print("streams=%d failed=%d peak_max=%.3f loops=%d loop_flag=%s sfx=%d" % [
		built.size(), issues.size(), peak_max, loops_ok, str(loops_ok == REQUIRED_LOOPS), sfx_ok,
	])
	quit(0 if issues.is_empty() else 1)


func _peak_of(data: PackedByteArray) -> float:
	var peak := 0
	var count := data.size() / 2
	var step := maxi(1, count / 4000)
	var i := 0
	while i < count:
		var v := absi(_sample_at(data, i))
		if v > peak:
			peak = v
		i += step
	return float(peak) / 32768.0


func _sample_at(data: PackedByteArray, index: int) -> int:
	var byte_index := index * 2
	if byte_index < 0 or byte_index + 1 >= data.size():
		return 0
	var raw := int(data[byte_index]) | (int(data[byte_index + 1]) << 8)
	if raw >= 32768:
		raw -= 65536
	return raw
