extends RefCounted
const Joinery:=preload("res://render_3d/joinery.gd")

static func oak(m:Joinery, p: Vector3, k: int, quarter: int) -> void:
	var idx: int = clampi(k, 0, 80)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 104729 + idx * 7919
	var h: float = rng.randf_range(7.0, 10.0)
	var lx: float = rng.randf_range(0.55, 1.25)
	var lz: float = rng.randf_range(-0.35, 0.35)
	var r0: float = h * 0.058
	var t1: Vector3 = p + Vector3(lx * 0.22, h * 0.22, lz * 0.2)
	var t2: Vector3 = p + Vector3(lx * 0.62, h * 0.42, lz * 0.6)
	var t3: Vector3 = p + Vector3(lx * 1.02, h * 0.58, lz * 0.9)
	m.cone(p + Vector3(-0.55, 0.0, 0.25), p + Vector3(0.0, 0.95, 0.0), r0 * 0.72, r0 * 0.4, "4B382A", 6)
	m.cone(p + Vector3(0.48, 0.0, -0.38), p + Vector3(0.06, 0.85, 0.0), r0 * 0.68, r0 * 0.38, "3F2E22", 6)
	m.cone(p, t1, r0, r0 * 0.76, "523C2C", 7)
	m.cone(t1, t2, r0 * 0.76, r0 * 0.54, "5E4533", 7)
	m.cone(t2, t3, r0 * 0.54, r0 * 0.32, "4D3829", 7)
	m.box(t1.lerp(t2, 0.42) + Vector3(-0.18, 0.0, 0.14), Vector3(0.32, 0.38, 0.28), "3E2D20")
	m.box(t1 + Vector3(0.2, 0.22, -0.1), Vector3(0.24, 0.26, 0.22), "463325")
	var leaf_cols: PackedStringArray = PackedStringArray(["D99B26", "C46D24", "9E3D1E", "E5B63B", "B55320"])
	if quarter==1:leaf_cols=PackedStringArray(["94BA64","A7C14F","76A445","93A339","79B652"])
	if quarter==2:leaf_cols=PackedStringArray(["4F802F","547D34","365A27","78A94F","658D39"])
	for i: int in range(4):
		var ang: float = float(i) * 1.5708 + rng.randf_range(-0.35, 0.35)
		var reach: float = h * rng.randf_range(0.24, 0.34)
		var b_start: Vector3 = t2.lerp(t3, 0.25 + float(i) * 0.22)
		var b_mid: Vector3 = b_start + Vector3(cos(ang) * reach * 0.55 + lx * 0.25, h * 0.08, sin(ang) * reach * 0.55)
		var b_end: Vector3 = b_mid + Vector3(cos(ang + 0.35) * reach * 0.65 + lx * 0.28, h * rng.randf_range(0.05, 0.1), sin(ang + 0.35) * reach * 0.65)
		m.cone(b_start, b_mid, r0 * 0.34, r0 * 0.2, "543D2C", 6)
		m.cone(b_mid, b_end, r0 * 0.2, r0 * 0.09, "4A3526", 6)
		if quarter==0:continue
		var cr: float = h * rng.randf_range(0.14, 0.19)
		var c1: String = leaf_cols[(i + idx) % 5]
		var c2: String = leaf_cols[(i + idx + 2) % 5]
		m.cone(b_end - Vector3(0.0, cr * 0.42, 0.0), b_end + Vector3(lx * 0.18, cr * 0.55, 0.0), cr, cr * 0.42, c1, 6)
		m.cone(b_end + Vector3(0.0, cr * 0.18, 0.0), b_end + Vector3(lx * 0.24, cr * 0.95, 0.0), cr * 0.85, cr * 0.15, c2, 6)
	if quarter==0:return
	var top_r: float = h * 0.22
	var crown_base: Vector3 = t3 + Vector3(lx * 0.2, h * 0.06, lz * 0.1)
	var crown_tip: Vector3 = Vector3(t3.x + lx * 0.42, p.y + h, t3.z + lz * 0.2)
	m.cone(crown_base, crown_base.lerp(crown_tip, 0.55), top_r * 1.15, top_r * 0.72, leaf_cols[idx % 5], 6)
	m.cone(crown_base.lerp(crown_tip, 0.42), crown_tip, top_r * 0.85, top_r * 0.14, leaf_cols[(idx+3)%5], 6)

static func wall(m:Joinery, p: Vector3) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 314159
	var stones: PackedStringArray = PackedStringArray(["7A746B", "6B655C", "877E72", "5E584F", "736B60"])
	var caps: PackedStringArray = PackedStringArray(["6E7555", "5A6644", "7C7A65", "4F5C3D"])
	var counts: PackedInt32Array = PackedInt32Array([8, 8, 9])
	var y_bot: PackedFloat32Array = PackedFloat32Array([0.0, 0.34, 0.66])
	var y_top: PackedFloat32Array = PackedFloat32Array([0.34, 0.66, 0.93])
	var depths: PackedFloat32Array = PackedFloat32Array([0.62, 0.55, 0.48])
	for r: int in range(3):
		var n: int = counts[r]
		var step: float = 5.0 / float(n)
		var prev_x: float = -2.5
		for i: int in range(n):
			var next_x: float = 2.5 if i == n - 1 else -2.5 + float(i + 1) * step + rng.randf_range(-0.11, 0.11)
			var w: float = maxf(0.18, (next_x - prev_x) - 0.02)
			var sh: float = (y_top[r] - y_bot[r]) - rng.randf_range(0.0, 0.025)
			var sd: float = depths[r] + rng.randf_range(-0.04, 0.04)
			var cx: float = (prev_x + next_x) * 0.5
			var cy: float = y_bot[r] + sh * 0.5
			m.box(p + Vector3(cx, cy, rng.randf_range(-0.02, 0.02)), Vector3(w, sh, sd), stones[rng.randi_range(0, 4)])
			prev_x = next_x
	var cap_x: float = -2.5
	for i: int in range(10):
		var next_cx: float = 2.5 if i == 9 else -2.5 + float(i + 1) * 0.5 + rng.randf_range(-0.07, 0.07)
		var cw: float = maxf(0.22, (next_cx - cap_x) - 0.02)
		var ch: float = rng.randf_range(0.18, 0.22)
		var cd: float = rng.randf_range(0.46, 0.54)
		m.box(p + Vector3((cap_x + next_cx) * 0.5, 0.93 + ch * 0.5, rng.randf_range(-0.015, 0.015)), Vector3(cw, ch, cd), caps[rng.randi_range(0, 3)])
		cap_x = next_cx
	m.box(p + Vector3(0.0, 0.72, 0.27), Vector3(0.16, 0.11, 0.03), "C9A23F")

static func reeds(m:Joinery, p: Vector3) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 271828
	var blades: PackedStringArray = PackedStringArray(["4A7A3B", "6C8E3A", "C99738", "3B6334"])
	var heads: PackedStringArray = PackedStringArray(["5C2E18", "6E361B", "4E2614", "753B1F"])
	m.cone(p, p + Vector3(0.0, 0.14, 0.0), 0.36, 0.22, "4E5A35", 7)
	m.cone(p + Vector3(0.14, 0.42, -0.06), p + Vector3(0.22, 0.62, -0.1), 0.055, 0.01, "E8B838", 6)
	for i: int in range(4):
		var a: float = float(i) * 1.5708 + 0.35 + rng.randf_range(-0.22, 0.22)
		var stem_base: Vector3 = p + Vector3(cos(a) * 0.14, 0.04, sin(a) * 0.14)
		var sh: float = rng.randf_range(0.95, 1.32)
		var top: Vector3 = stem_base + Vector3(cos(a) * 0.18, sh, sin(a) * 0.18)
		m.rod(stem_base, top, 0.018, "4E6E35", 6)
		m.rod(stem_base.lerp(top, 0.68), stem_base.lerp(top, 0.9), 0.042, heads[i], 7)
		var la: float = a + 0.78
		var l_end: Vector3 = stem_base + Vector3(cos(la) * 0.34, rng.randf_range(0.55, 0.85), sin(la) * 0.34)
		m.beam(stem_base, l_end, 0.045, blades[i])
