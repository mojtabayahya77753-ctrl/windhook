class_name SfxSynth
extends RefCounted
## توليد إجرائي لكل أصوات اللعبة (44.1 كHz، 16-bit mono) بلا أي ملفات صوتية.
## كل صوت يُطبَّع إلى ذروة 0.72، والحلقات تُبنى بـ crossfade بلا نقر.

const RATE: int = 44100
const PEAK: float = 0.72

## أسماء كل المؤثرات المطلوبة.
const SFX_NAMES: Array[StringName] = [
	&"grapple_attach",
	&"grapple_release",
	&"dash",
	&"jump",
	&"land",
	&"hurt",
	&"shield_break",
	&"core_pickup",
	&"time_shard",
	&"checkpoint",
	&"gate_open",
	&"win",
	&"lose",
	&"click",
]

## أسماء الحلقات الموسيقية/المحيطية.
const LOOP_NAMES: Array[StringName] = [&"music_storm", &"ambience_wind"]

static var _rng := RandomNumberGenerator.new()


## يبني كل الأصوات والحلقات في قاموس واحد. يُستدعى مرة عند بدء اللعبة.
static func build_all() -> Dictionary:
	var out: Dictionary = {}
	out[&"grapple_attach"] = _build_attach()
	out[&"grapple_release"] = _build_release()
	out[&"dash"] = _build_dash()
	out[&"jump"] = _build_jump()
	out[&"land"] = _build_land()
	out[&"hurt"] = _build_hurt()
	out[&"shield_break"] = _build_shield_break()
	out[&"core_pickup"] = _build_core()
	out[&"time_shard"] = _build_time_shard()
	out[&"checkpoint"] = _build_checkpoint()
	out[&"gate_open"] = _build_gate()
	out[&"win"] = _build_win()
	out[&"lose"] = _build_lose()
	out[&"click"] = _build_click()
	out[&"music_storm"] = _build_music()
	out[&"ambience_wind"] = _build_wind()
	return out


# ---------------------------------------------------------------- builders

static func _build_attach() -> AudioStreamWAV:
	_rng.seed = 1001
	var buf := _blank(0.32)
	_tone(buf, 0.0, 0.18, 190.0, 70.0, 0.55, 0.004, 2.2)
	_noise(buf, 0.0, 0.09, 0.35, 0.55, 0.15, 0.001)
	_tone(buf, 0.06, 0.16, 880.0, 620.0, 0.18, 0.002, 3.5)
	return _encode(buf, false)


static func _build_release() -> AudioStreamWAV:
	_rng.seed = 1002
	var buf := _blank(0.42)
	_noise(buf, 0.0, 0.38, 0.42, 0.32, 0.05, 0.02)
	_tone(buf, 0.0, 0.30, 260.0, 760.0, 0.16, 0.01, 1.8)
	return _encode(buf, false)


static func _build_dash() -> AudioStreamWAV:
	_rng.seed = 1003
	var buf := _blank(0.30)
	_noise(buf, 0.0, 0.26, 0.5, 0.45, 0.04, 0.012)
	_tone(buf, 0.01, 0.18, 140.0, 380.0, 0.14, 0.004, 2.0)
	return _encode(buf, false)


static func _build_jump() -> AudioStreamWAV:
	_rng.seed = 1004
	var buf := _blank(0.20)
	_tone(buf, 0.0, 0.17, 300.0, 520.0, 0.4, 0.006, 2.4)
	_noise(buf, 0.0, 0.04, 0.12, 0.3, 0.1, 0.002)
	return _encode(buf, false)


static func _build_land() -> AudioStreamWAV:
	_rng.seed = 1005
	var buf := _blank(0.24)
	_tone(buf, 0.0, 0.20, 95.0, 44.0, 0.55, 0.003, 2.6)
	_noise(buf, 0.0, 0.05, 0.28, 0.22, 0.06, 0.001)
	return _encode(buf, false)


static func _build_hurt() -> AudioStreamWAV:
	_rng.seed = 1006
	var buf := _blank(0.36)
	_tone(buf, 0.0, 0.26, 240.0, 110.0, 0.45, 0.004, 1.7)
	_tone(buf, 0.0, 0.24, 122.0, 58.0, 0.3, 0.004, 1.5)
	_noise(buf, 0.0, 0.12, 0.3, 0.5, 0.12, 0.002)
	return _encode(buf, false)


static func _build_shield_break() -> AudioStreamWAV:
	_rng.seed = 1007
	var buf := _blank(0.48)
	_tone(buf, 0.0, 0.30, 1760.0, 1500.0, 0.18, 0.002, 2.5)
	_tone(buf, 0.02, 0.28, 2350.0, 2100.0, 0.14, 0.002, 2.8)
	_tone(buf, 0.04, 0.26, 3100.0, 2700.0, 0.1, 0.002, 3.0)
	_noise(buf, 0.0, 0.16, 0.22, 0.75, 0.3, 0.002)
	return _encode(buf, false)


static func _build_core() -> AudioStreamWAV:
	_rng.seed = 1008
	var buf := _blank(0.62)
	_tone(buf, 0.0, 0.26, 659.3, 659.3, 0.34, 0.008, 1.8)
	_tone(buf, 0.12, 0.30, 880.0, 880.0, 0.3, 0.008, 1.8)
	_tone(buf, 0.24, 0.36, 1318.5, 1318.5, 0.24, 0.008, 2.0)
	return _encode(buf, false)


static func _build_time_shard() -> AudioStreamWAV:
	_rng.seed = 1009
	var buf := _blank(0.70)
	_tone(buf, 0.0, 0.32, 523.3, 523.3, 0.3, 0.012, 1.6)
	_tone(buf, 0.10, 0.34, 784.0, 784.0, 0.26, 0.012, 1.7)
	_tone(buf, 0.20, 0.42, 1046.5, 1046.5, 0.2, 0.012, 1.9)
	_noise(buf, 0.16, 0.3, 0.08, 0.6, 0.4, 0.05)
	return _encode(buf, false)


static func _build_checkpoint() -> AudioStreamWAV:
	_rng.seed = 1010
	var buf := _blank(0.55)
	_tone(buf, 0.0, 0.24, 440.0, 440.0, 0.32, 0.01, 1.7)
	_tone(buf, 0.14, 0.34, 660.0, 660.0, 0.28, 0.01, 1.9)
	return _encode(buf, false)


static func _build_gate() -> AudioStreamWAV:
	_rng.seed = 1011
	var buf := _blank(1.10)
	_tone(buf, 0.0, 0.85, 220.0, 440.0, 0.26, 0.08, 1.2)
	_tone(buf, 0.2, 0.8, 330.0, 660.0, 0.2, 0.1, 1.3)
	_noise(buf, 0.0, 0.9, 0.09, 0.2, 0.55, 0.3)
	return _encode(buf, false)


static func _build_win() -> AudioStreamWAV:
	_rng.seed = 1012
	var buf := _blank(1.40)
	var notes: Array[float] = [523.3, 659.3, 784.0, 1046.5]
	for i in notes.size():
		_tone(buf, 0.12 * i, 0.55, notes[i], notes[i], 0.3, 0.01, 1.6)
		_tone(buf, 0.12 * i, 0.55, notes[i] * 2.0, notes[i] * 2.0, 0.08, 0.01, 2.0)
	return _encode(buf, false)


static func _build_lose() -> AudioStreamWAV:
	_rng.seed = 1013
	var buf := _blank(1.30)
	_tone(buf, 0.0, 0.5, 330.0, 320.0, 0.3, 0.02, 1.4)
	_tone(buf, 0.28, 0.5, 247.0, 240.0, 0.28, 0.02, 1.5)
	_tone(buf, 0.58, 0.66, 165.0, 160.0, 0.26, 0.02, 1.8)
	return _encode(buf, false)


static func _build_click() -> AudioStreamWAV:
	_rng.seed = 1014
	var buf := _blank(0.08)
	_tone(buf, 0.0, 0.05, 1500.0, 1100.0, 0.22, 0.001, 2.5)
	return _encode(buf, false)


static func _build_music() -> AudioStreamWAV:
	_rng.seed = 2001
	var dur := 8.0
	var buf := _blank(dur)
	var n := buf.size()
	var drone: Array[float] = [55.0, 82.5, 110.0, 164.8]
	var amps: Array[float] = [0.30, 0.18, 0.14, 0.07]
	for vi in drone.size():
		var phase := 0.0
		var base: float = drone[vi]
		for i in n:
			var t := float(i) / float(n)
			var lfo := 0.65 + 0.35 * sin(TAU * 2.0 * t + float(vi))
			phase += TAU * base / RATE
			buf[i] += sin(phase) * amps[vi] * lfo
	# تنفّس ضوضاء منخفض التردد يتغيّر ببطء.
	var lp := 0.0
	for i in n:
		var t := float(i) / float(n)
		var white := _rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, white, 0.012)
		var swell := 0.06 + 0.04 * sin(TAU * 1.0 * t)
		buf[i] += lp * swell * 3.2
	return _encode(buf, true, 1.0)


static func _build_wind() -> AudioStreamWAV:
	_rng.seed = 2002
	var dur := 6.0
	var buf := _blank(dur)
	var n := buf.size()
	var lp := 0.0
	var lp2 := 0.0
	for i in n:
		var t := float(i) / float(n)
		var white := _rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, white, 0.02 + 0.02 * sin(TAU * 2.0 * t))
		lp2 = lerpf(lp2, lp, 0.3)
		var swell := 0.5 + 0.5 * sin(TAU * 1.0 * t)
		buf[i] += lp2 * (0.32 + 0.18 * swell)
	return _encode(buf, true, 1.5)


# ---------------------------------------------------------------- helpers

static func _blank(seconds: float) -> PackedFloat32Array:
	var buf := PackedFloat32Array()
	buf.resize(maxi(1, int(round(seconds * RATE))))
	return buf


## نغمة جيبية مع انزلاق ترددي وغلاف هجومي/انحلالي ناعم.
static func _tone(buf: PackedFloat32Array, start_sec: float, dur_sec: float, f_start: float, f_end: float, amp: float, attack_sec: float, decay_power: float) -> void:
	var i0 := int(start_sec * RATE)
	var n := int(dur_sec * RATE)
	if n <= 0:
		return
	var phase := 0.0
	var atk := clampf(attack_sec / dur_sec, 0.0005, 0.5)
	for k in n:
		var idx := i0 + k
		if idx < 0 or idx >= buf.size():
			continue
		var t := float(k) / float(n)
		var freq := lerpf(f_start, f_end, t)
		phase += TAU * freq / RATE
		var env := 1.0
		if t < atk:
			env = t / atk
		else:
			env = pow(maxf(0.0, 1.0 - (t - atk) / (1.0 - atk)), decay_power)
		buf[idx] += sin(phase) * amp * env


## ضوضاء بيضاء بتمرير منخفض متغيّر (lowpass) وغلاف ناعم.
static func _noise(buf: PackedFloat32Array, start_sec: float, dur_sec: float, amp: float, cut_start: float, cut_end: float, attack_sec: float) -> void:
	var i0 := int(start_sec * RATE)
	var n := int(dur_sec * RATE)
	if n <= 0:
		return
	var lp := 0.0
	var atk := clampf(attack_sec / dur_sec, 0.0005, 0.5)
	for k in n:
		var idx := i0 + k
		if idx < 0 or idx >= buf.size():
			continue
		var t := float(k) / float(n)
		var cut := clampf(lerpf(cut_start, cut_end, t), 0.005, 1.0)
		lp = lerpf(lp, _rng.randf_range(-1.0, 1.0), cut)
		var env := 1.0
		if t < atk:
			env = t / atk
		else:
			env = pow(maxf(0.0, 1.0 - (t - atk) / (1.0 - atk)), 1.6)
		buf[idx] += lp * amp * env


## crossfade بين نهاية الحلقة وبدايتها، ثم قصّ الذيل. النتيجة حلقة بلا نقرة.
static func _crossfade_loop(buf: PackedFloat32Array, fade_samples: int) -> PackedFloat32Array:
	var n := buf.size()
	var fade := clampi(fade_samples, 1, n / 2)
	var length := n - fade
	var out := buf.slice(0, length)
	for i in fade:
		var w := float(i) / float(fade)
		out[i] = buf[i] * w + buf[length + i] * (1.0 - w)
	return out


## يطبّع الذروة إلى PEAK ثم يرمّز إلى AudioStreamWAV.
static func _encode(buf: PackedFloat32Array, looped: bool, fade_seconds: float = 0.0) -> AudioStreamWAV:
	var work := buf
	if looped and fade_seconds > 0.0:
		work = _crossfade_loop(buf, int(fade_seconds * RATE))
	var peak := 0.0
	for v in work:
		peak = maxf(peak, absf(v))
	var scale := 1.0
	if peak > 0.0001:
		scale = PEAK / peak
	var bytes := PackedByteArray()
	bytes.resize(work.size() * 2)
	for i in work.size():
		var s := int(round(clampf(work[i] * scale, -1.0, 1.0) * 32767.0))
		bytes.encode_s16(i * 2, s)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = bytes
	if looped:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = work.size()
	return stream


## أعلى قيمة مطلقة في بيانات ستريم (للتحقق من الذروة).
static func peak_of(stream: AudioStreamWAV) -> float:
	if stream == null:
		return 0.0
	var data := stream.data
	var peak := 0.0
	var count := data.size() / 2
	for i in count:
		var v := float(data.decode_s16(i * 2)) / 32767.0
		peak = maxf(peak, absf(v))
	return peak
