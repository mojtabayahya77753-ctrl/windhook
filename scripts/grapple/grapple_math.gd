class_name GrappleMath
extends RefCounted
## حسابات الخطاف النقية (بلا عقد أو فيزياء) حتى تُختبر وحدها بشكل حتمي.

const EPSILON: float = 0.0001


## يختار أفضل هدف تصويب: أصغر زاوية داخل المخروط، ثم الأقرب.
## يرجع فهرس الهدف في candidates أو -1.
static func pick_target(origin: Vector3, forward: Vector3, candidates: Array[Vector3], max_range: float, assist_deg: float) -> int:
	if candidates.is_empty() or forward.length_squared() < EPSILON:
		return -1
	var fwd := forward.normalized()
	var best_index := -1
	var best_angle := 180.0
	var best_dist := INF
	for i in candidates.size():
		var to_target := candidates[i] - origin
		var dist := to_target.length()
		if dist <= EPSILON or dist > max_range:
			continue
		var angle := rad_to_deg(acos(clampf(fwd.dot(to_target / dist), -1.0, 1.0)))
		if angle > assist_deg:
			continue
		if angle < best_angle - 0.001 or (absf(angle - best_angle) <= 0.001 and dist < best_dist):
			best_angle = angle
			best_dist = dist
			best_index = i
	return best_index


## يقيد الموضع على سطح كرة الحبل ويحذف مركبة السرعة الشعاعية للخارج فقط.
## يعيد {position, velocity, constrained}.
static func constrain(pos: Vector3, anchor: Vector3, rope_length: float, vel: Vector3) -> Dictionary:
	var delta := pos - anchor
	var dist := delta.length()
	if dist <= rope_length + EPSILON or dist <= EPSILON:
		return {"position": pos, "velocity": vel, "constrained": false}
	var dir := delta / dist
	var outward := vel.dot(dir)
	var new_vel := vel
	if outward > 0.0:
		new_vel = vel - dir * outward
	return {
		"position": anchor + dir * rope_length,
		"velocity": new_vel,
		"constrained": true,
	}


## يضيف دفعة التحرير على اتجاه الحركة (+6% افتراضيًا).
static func release_boost(vel: Vector3, boost: float) -> Vector3:
	return vel * (1.0 + clampf(boost, 0.0, 0.5))


## تحكم هوائي مماسي: يزيل المركبة الشعاعية من اتجاه الرغبة ويضيف تسارعًا.
static func tangential_input(vel: Vector3, pos: Vector3, anchor: Vector3, wish_dir: Vector3, accel: float, dt: float) -> Vector3:
	var to_player := pos - anchor
	if to_player.length_squared() <= EPSILON:
		return vel
	var radial := to_player.normalized()
	var tangent := wish_dir - radial * wish_dir.dot(radial)
	if tangent.length() > 1.0:
		tangent = tangent.normalized()
	return vel + tangent * accel * dt


## تخميد لطيف يحافظ على الزخم: v *= (1 - damping*dt).
static func damp(vel: Vector3, damping: float, dt: float) -> Vector3:
	return vel * maxf(0.0, 1.0 - damping * dt)


## يحد السرعة القصوى (28 م/ث افتراضيًا).
static func clamp_speed(vel: Vector3, max_speed: float) -> Vector3:
	var speed := vel.length()
	if speed <= max_speed or speed <= EPSILON:
		return vel
	return vel / speed * max_speed


## هل كل مكوّنات المتجه أعداد حقيقية منتهية؟
static func is_finite_vec(v: Vector3) -> bool:
	return is_finite(v.x) and is_finite(v.y) and is_finite(v.z)


## مسافة الحبل التي تُعتبر تجاوزًا (الفك التلقائي).
static func rope_exceeded(pos: Vector3, anchor: Vector3, max_rope: float) -> bool:
	return pos.distance_to(anchor) > max_rope
