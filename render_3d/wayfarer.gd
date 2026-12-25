extends RefCounted

const J := preload("res://render_3d/joinery.gd")

const STONE_A: String = "6A6860"
const STONE_B: String = "7A7870"
const STONE_C: String = "5A5850"
const STONE_D: String = "8A8680"
const STONE_E: String = "4E4C46"
const STONE_F: String = "736F66"
const LICHEN: String = "8A8A62"
const MOSS: String = "4A5A38"
const MOSS_B: String = "5C6B42"
const ASH: String = "C4B49A"
const ASH_D: String = "A89880"
const ASH_BARK: String = "8A7A62"
const RUBY: String = "8B1E2D"
const RUBY_D: String = "6E1622"
const RUBY_L: String = "A83040"
const OAK: String = "8B6B45"
const OAK_D: String = "6E5436"
const OAK_L: String = "A07C52"
const IRON: String = "2C2E30"
const IRON_L: String = "3E4246"
const IRON_D: String = "1C1E20"
const AMBER: String = "E09A3C"
const AMBER_D: String = "C47E28"
const AMBER_G: String = "F0C060"
const BRONZE: String = "8B6914"
const BRONZE_L: String = "A67C2A"
const BRONZE_D: String = "6A5010"
const PAINT_W: String = "F0EDE6"
const PAINT_K: String = "1A1A1A"
const WAY: String = "E8C84A"
const WAY_D: String = "C8A830"
const MILE: String = "9A9488"
const MILE_D: String = "7A756C"
const MILE_L: String = "B0AAA0"
const EARTH: String = "5A4A38"
const GRIT: String = "6E5A42"


static func cairn(m: J) -> void:
	var i: int = 0
	var a: float = 0.0
	var x: float = 0.0
	var z: float = 0.0
	var y: float = 0.0
	var r: float = 0.0
	m.box(Vector3(0.0, 0.018, 0.0), Vector3(1.42, 0.036, 1.38), EARTH)
	m.box(Vector3(0.08, 0.028, -0.06), Vector3(0.92, 0.028, 0.86), GRIT)
	i = 0
	while i < 10:
		a = TAU * float(i) / 10.0 + 0.17
		r = 0.58 + 0.06 * float(i % 3)
		x = cos(a) * r
		z = sin(a) * r * 0.94
		y = 0.055 + 0.012 * float(i % 4)
		m.rod(Vector3(x - 0.07, y, z + 0.02), Vector3(x + 0.08, y + 0.03, z - 0.03), 0.055 + 0.01 * float(i % 3), STONE_C if i % 2 == 0 else STONE_A, 6)
		i += 1
	m.rod(Vector3(-0.38, 0.16, -0.22), Vector3(0.22, 0.22, -0.28), 0.20, STONE_A, 6)
	m.rod(Vector3(0.18, 0.15, -0.30), Vector3(0.42, 0.20, 0.08), 0.18, STONE_B, 6)
	m.rod(Vector3(0.28, 0.17, 0.18), Vector3(-0.12, 0.24, 0.36), 0.19, STONE_C, 6)
	m.rod(Vector3(-0.32, 0.16, 0.22), Vector3(-0.40, 0.22, -0.10), 0.17, STONE_D, 6)
	m.box(Vector3(-0.06, 0.20, -0.04), Vector3(0.52, 0.28, 0.48), STONE_F)
	m.box(Vector3(0.16, 0.22, 0.10), Vector3(0.38, 0.24, 0.34), STONE_B)
	m.cone(Vector3(-0.22, 0.10, 0.08), Vector3(-0.18, 0.34, 0.04), 0.16, 0.11, STONE_E, 6)
	m.rod(Vector3(-0.28, 0.42, -0.16), Vector3(0.18, 0.50, -0.22), 0.17, STONE_B, 6)
	m.rod(Vector3(0.22, 0.44, -0.10), Vector3(0.30, 0.52, 0.22), 0.16, STONE_A, 6)
	m.rod(Vector3(0.10, 0.46, 0.24), Vector3(-0.24, 0.54, 0.18), 0.155, STONE_C, 6)
	m.rod(Vector3(-0.26, 0.45, 0.08), Vector3(-0.18, 0.53, -0.18), 0.15, STONE_D, 6)
	m.box(Vector3(0.02, 0.50, 0.02), Vector3(0.40, 0.22, 0.38), STONE_F)
	m.box(Vector3(-0.12, 0.54, -0.08), Vector3(0.26, 0.16, 0.22), STONE_A)
	m.rod(Vector3(-0.20, 0.70, -0.12), Vector3(0.16, 0.78, -0.18), 0.145, STONE_C, 6)
	m.rod(Vector3(0.18, 0.72, -0.06), Vector3(0.22, 0.80, 0.18), 0.14, STONE_B, 6)
	m.rod(Vector3(0.06, 0.74, 0.20), Vector3(-0.20, 0.82, 0.12), 0.135, STONE_A, 6)
	m.rod(Vector3(-0.18, 0.73, 0.04), Vector3(-0.10, 0.81, -0.16), 0.13, STONE_D, 6)
	m.box(Vector3(0.04, 0.78, -0.02), Vector3(0.32, 0.18, 0.30), STONE_F)
	m.cone(Vector3(0.14, 0.68, 0.08), Vector3(0.16, 0.90, 0.06), 0.12, 0.08, STONE_E, 5)
	m.rod(Vector3(-0.16, 0.96, -0.10), Vector3(0.12, 1.04, -0.14), 0.125, STONE_B, 6)
	m.rod(Vector3(0.14, 0.98, -0.04), Vector3(0.16, 1.06, 0.14), 0.12, STONE_A, 6)
	m.rod(Vector3(0.04, 1.00, 0.16), Vector3(-0.16, 1.08, 0.08), 0.118, STONE_C, 6)
	m.rod(Vector3(-0.14, 0.99, 0.02), Vector3(-0.06, 1.07, -0.12), 0.112, STONE_D, 6)
	m.box(Vector3(-0.02, 1.04, 0.00), Vector3(0.26, 0.16, 0.24), STONE_F)
	m.box(Vector3(0.10, 1.08, 0.06), Vector3(0.16, 0.12, 0.14), STONE_B)
	m.rod(Vector3(-0.12, 1.22, -0.08), Vector3(0.10, 1.30, -0.10), 0.108, STONE_A, 6)
	m.rod(Vector3(0.12, 1.24, -0.02), Vector3(0.10, 1.32, 0.12), 0.102, STONE_C, 6)
	m.rod(Vector3(0.02, 1.26, 0.12), Vector3(-0.12, 1.34, 0.04), 0.098, STONE_B, 6)
	m.box(Vector3(0.00, 1.30, -0.02), Vector3(0.22, 0.14, 0.20), STONE_D)
	m.rod(Vector3(-0.10, 1.46, -0.06), Vector3(0.08, 1.54, -0.08), 0.092, STONE_C, 6)
	m.rod(Vector3(0.09, 1.48, 0.00), Vector3(0.06, 1.56, 0.10), 0.088, STONE_A, 6)
	m.rod(Vector3(0.00, 1.50, 0.09), Vector3(-0.10, 1.58, 0.02), 0.084, STONE_B, 6)
	m.box(Vector3(0.02, 1.54, 0.00), Vector3(0.18, 0.12, 0.16), STONE_F)
	m.cone(Vector3(-0.04, 1.44, 0.04), Vector3(-0.02, 1.64, 0.02), 0.09, 0.06, STONE_E, 5)
	m.rod(Vector3(-0.08, 1.70, -0.04), Vector3(0.06, 1.78, -0.06), 0.078, STONE_B, 6)
	m.rod(Vector3(0.07, 1.72, 0.00), Vector3(0.04, 1.80, 0.08), 0.074, STONE_A, 6)
	m.rod(Vector3(-0.02, 1.74, 0.07), Vector3(-0.08, 1.82, 0.00), 0.070, STONE_C, 6)
	m.box(Vector3(0.00, 1.78, 0.00), Vector3(0.14, 0.10, 0.13), STONE_D)
	m.rod(Vector3(-0.06, 1.92, -0.03), Vector3(0.05, 2.00, -0.04), 0.064, STONE_A, 5)
	m.rod(Vector3(0.05, 1.94, 0.01), Vector3(0.02, 2.02, 0.06), 0.060, STONE_B, 5)
	m.box(Vector3(0.01, 1.98, 0.00), Vector3(0.12, 0.09, 0.11), STONE_F)
	m.rod(Vector3(-0.04, 2.12, -0.02), Vector3(0.04, 2.20, -0.03), 0.052, STONE_C, 5)
	m.rod(Vector3(0.03, 2.14, 0.02), Vector3(-0.03, 2.22, 0.03), 0.048, STONE_A, 5)
	m.box(Vector3(0.00, 2.20, 0.00), Vector3(0.10, 0.08, 0.09), STONE_D)
	m.cone(Vector3(0.00, 2.24, 0.00), Vector3(0.01, 2.36, -0.01), 0.055, 0.028, STONE_B, 5)
	m.rod(Vector3(-0.22, 0.36, 0.28), Vector3(-0.10, 0.40, 0.34), 0.07, STONE_E, 5)
	m.rod(Vector3(0.30, 0.62, -0.22), Vector3(0.38, 0.66, -0.14), 0.06, STONE_C, 5)
	m.rod(Vector3(-0.28, 0.88, -0.08), Vector3(-0.20, 0.92, -0.16), 0.055, STONE_A, 5)
	m.rod(Vector3(0.22, 1.16, 0.18), Vector3(0.28, 1.20, 0.12), 0.05, STONE_D, 5)
	m.box(Vector3(-0.18, 0.58, 0.22), Vector3(0.10, 0.04, 0.08), MOSS)
	m.box(Vector3(0.20, 0.86, -0.16), Vector3(0.09, 0.035, 0.07), MOSS_B)
	m.box(Vector3(-0.14, 1.14, -0.12), Vector3(0.08, 0.03, 0.06), LICHEN)
	m.box(Vector3(0.12, 1.42, 0.10), Vector3(0.07, 0.028, 0.055), MOSS)
	m.box(Vector3(-0.08, 1.68, 0.08), Vector3(0.06, 0.025, 0.05), LICHEN)
	m.box(Vector3(0.06, 1.90, -0.06), Vector3(0.05, 0.022, 0.04), MOSS_B)
	m.box(Vector3(-0.30, 0.28, -0.18), Vector3(0.12, 0.03, 0.09), MOSS)
	m.box(Vector3(0.26, 0.32, 0.24), Vector3(0.11, 0.028, 0.08), LICHEN)
	m.rod(Vector3(0.02, 2.28, 0.01), Vector3(0.04, 3.42, -0.02), 0.028, ASH, 7)
	m.rod(Vector3(0.025, 2.32, 0.008), Vector3(0.038, 2.72, -0.012), 0.032, ASH_BARK, 6)
	m.rod(Vector3(0.03, 2.70, -0.01), Vector3(0.036, 3.08, -0.016), 0.030, ASH_D, 6)
	m.cone(Vector3(0.038, 3.38, -0.018), Vector3(0.042, 3.52, -0.022), 0.026, 0.008, ASH_D, 6)
	m.rod(Vector3(0.018, 2.40, 0.012), Vector3(0.046, 2.40, 0.012), 0.034, IRON_D, 6)
	m.rod(Vector3(0.020, 3.18, -0.012), Vector3(0.048, 3.18, -0.012), 0.030, IRON, 6)
	m.rod(Vector3(0.022, 3.28, -0.014), Vector3(0.050, 3.28, -0.014), 0.028, BRONZE_D, 6)
	m.tri(Vector3(0.05, 3.26, -0.01), Vector3(0.05, 2.78, -0.01), Vector3(0.62, 3.04, 0.06), RUBY)
	m.tri(Vector3(0.05, 3.26, -0.01), Vector3(0.62, 3.04, 0.06), Vector3(0.58, 3.18, 0.10), RUBY_L)
	m.tri(Vector3(0.05, 2.78, -0.01), Vector3(0.48, 2.86, 0.08), Vector3(0.62, 3.04, 0.06), RUBY_D)
	m.tri(Vector3(0.05, 3.26, -0.02), Vector3(0.05, 2.78, -0.02), Vector3(0.60, 3.02, -0.08), RUBY_D)
	m.tri(Vector3(0.05, 3.26, -0.02), Vector3(0.60, 3.02, -0.08), Vector3(0.54, 3.16, -0.12), RUBY)
	m.tri(Vector3(0.05, 2.78, -0.02), Vector3(0.46, 2.84, -0.10), Vector3(0.60, 3.02, -0.08), RUBY_L)
	m.beam(Vector3(0.05, 3.26, -0.015), Vector3(0.05, 2.78, -0.015), 0.018, RUBY_D)
	m.box(Vector3(0.22, 3.08, 0.02), Vector3(0.10, 0.018, 0.04), RUBY_L)
	m.box(Vector3(-0.42, 0.04, 0.18), Vector3(0.16, 0.05, 0.12), STONE_C)
	m.box(Vector3(0.46, 0.038, -0.22), Vector3(0.14, 0.046, 0.11), STONE_A)
	m.box(Vector3(0.12, 0.034, 0.52), Vector3(0.13, 0.042, 0.10), STONE_D)
	m.rod(Vector3(-0.50, 0.05, -0.36), Vector3(-0.38, 0.08, -0.28), 0.045, STONE_B, 5)
	m.rod(Vector3(0.44, 0.05, 0.40), Vector3(0.54, 0.07, 0.32), 0.042, STONE_E, 5)


static func cairn_seat(m: J) -> void:
	var i: int = 0
	var k: int = 0
	var ang: float = 0.0
	var x: float = 0.0
	var z: float = 0.0
	var y: float = 0.0
	var rad: float = 1.62
	var span: float = 1.234
	var half: float = span * 0.5
	var n: int = 9
	var cols: PackedStringArray = PackedStringArray([STONE_A, STONE_B, STONE_C, STONE_D, STONE_F, STONE_E])
	var col: String = STONE_A
	m.box(Vector3(0.0, 0.016, -0.18), Vector3(2.12, 0.032, 1.18), EARTH)
	m.box(Vector3(0.0, 0.026, -0.22), Vector3(1.86, 0.024, 0.92), GRIT)
	k = 0
	while k < 5:
		i = 0
		while i < n:
			ang = -half + span * (float(i) + 0.5) / float(n) + 0.03 * float((k + i) % 3) - 0.03
			x = rad * sin(ang)
			z = rad * cos(ang) - rad
			y = 0.10 + float(k) * 0.175 + 0.012 * float((i + k) % 2)
			col = cols[(i + k * 2) % 6]
			m.box(Vector3(x, y, z), Vector3(0.20 + 0.03 * float(i % 3), 0.15 + 0.02 * float(k % 2), 0.28 + 0.02 * float((i + k) % 3)), col)
			m.box(Vector3(x + 0.04 * float((i % 2) * 2 - 1), y + 0.05, z + 0.03), Vector3(0.10, 0.08, 0.12), cols[(i + k + 1) % 6])
			i += 1
		k += 1
	i = 0
	while i < 11:
		ang = -half + span * float(i) / 10.0
		x = rad * sin(ang)
		z = rad * cos(ang) - rad
		m.box(Vector3(x, 0.96 + 0.01 * float(i % 2), z), Vector3(0.18, 0.10, 0.34), STONE_D if i % 2 == 0 else STONE_B)
		m.box(Vector3(x, 1.04, z + 0.01), Vector3(0.16, 0.06, 0.30), STONE_A if i % 3 == 0 else STONE_F)
		i += 1
	i = 0
	while i < 8:
		ang = -half + 0.08 + span * float(i) / 7.0
		x = (rad - 0.02) * sin(ang)
		z = (rad - 0.02) * cos(ang) - rad
		m.box(Vector3(x, 0.28 + 0.16 * float(i % 3), z - 0.12), Vector3(0.06, 0.05, 0.08), STONE_E)
		i += 1
	ang = -half
	x = rad * sin(ang)
	z = rad * cos(ang) - rad
	m.box(Vector3(x - 0.04, 0.48, z), Vector3(0.22, 0.92, 0.36), STONE_C)
	m.box(Vector3(x - 0.02, 0.98, z), Vector3(0.24, 0.12, 0.38), STONE_A)
	m.rod(Vector3(x - 0.08, 0.18, z - 0.04), Vector3(x + 0.06, 0.28, z + 0.06), 0.12, STONE_B, 6)
	ang = half
	x = rad * sin(ang)
	z = rad * cos(ang) - rad
	m.box(Vector3(x + 0.04, 0.48, z), Vector3(0.22, 0.92, 0.36), STONE_E)
	m.box(Vector3(x + 0.02, 0.98, z), Vector3(0.24, 0.12, 0.38), STONE_D)
	m.rod(Vector3(x + 0.08, 0.18, z - 0.04), Vector3(x - 0.06, 0.28, z + 0.06), 0.12, STONE_F, 6)
	m.beam(Vector3(-0.52, 0.46, -0.42), Vector3(0.52, 0.46, -0.42), 0.07, OAK)
	m.beam(Vector3(-0.50, 0.46, -0.34), Vector3(0.50, 0.46, -0.34), 0.065, OAK_L)
	m.beam(Vector3(-0.48, 0.46, -0.26), Vector3(0.48, 0.46, -0.26), 0.06, OAK_D)
	m.beam(Vector3(-0.46, 0.455, -0.19), Vector3(0.46, 0.455, -0.19), 0.055, OAK)
	m.box(Vector3(-0.50, 0.30, -0.40), Vector3(0.08, 0.28, 0.08), OAK_D)
	m.box(Vector3(0.50, 0.30, -0.40), Vector3(0.08, 0.28, 0.08), OAK_D)
	m.box(Vector3(-0.48, 0.30, -0.22), Vector3(0.07, 0.28, 0.07), OAK)
	m.box(Vector3(0.48, 0.30, -0.22), Vector3(0.07, 0.28, 0.07), OAK)
	m.beam(Vector3(-0.50, 0.18, -0.40), Vector3(-0.48, 0.18, -0.22), 0.04, OAK_D)
	m.beam(Vector3(0.50, 0.18, -0.40), Vector3(0.48, 0.18, -0.22), 0.04, OAK_D)
	m.beam(Vector3(-0.50, 0.42, -0.40), Vector3(-0.18, 0.42, -0.08), 0.035, IRON_D)
	m.beam(Vector3(0.50, 0.42, -0.40), Vector3(0.18, 0.42, -0.08), 0.035, IRON_D)
	m.rod(Vector3(-0.50, 0.48, -0.42), Vector3(-0.50, 0.50, -0.42), 0.018, IRON, 6)
	m.rod(Vector3(0.50, 0.48, -0.42), Vector3(0.50, 0.50, -0.42), 0.018, IRON, 6)
	m.rod(Vector3(-0.22, 0.48, -0.34), Vector3(-0.22, 0.50, -0.34), 0.014, IRON_L, 5)
	m.rod(Vector3(0.22, 0.48, -0.34), Vector3(0.22, 0.50, -0.34), 0.014, IRON_L, 5)
	m.rod(Vector3(-0.36, 0.48, -0.26), Vector3(-0.36, 0.50, -0.26), 0.014, IRON_L, 5)
	m.rod(Vector3(0.36, 0.48, -0.26), Vector3(0.36, 0.50, -0.26), 0.014, IRON_L, 5)
	m.box(Vector3(-0.62, 0.08, -0.58), Vector3(0.28, 0.06, 0.22), STONE_C)
	m.box(Vector3(0.64, 0.075, -0.56), Vector3(0.26, 0.055, 0.20), STONE_A)
	m.box(Vector3(0.00, 0.06, -0.72), Vector3(0.34, 0.05, 0.18), GRIT)
	m.box(Vector3(-0.28, 0.22, -0.08), Vector3(0.10, 0.03, 0.07), MOSS)
	m.box(Vector3(0.32, 0.40, -0.06), Vector3(0.09, 0.028, 0.06), MOSS_B)
	m.box(Vector3(-0.08, 0.58, -0.04), Vector3(0.08, 0.025, 0.055), LICHEN)
	m.box(Vector3(0.18, 0.74, -0.05), Vector3(0.09, 0.026, 0.06), MOSS)
	m.box(Vector3(-0.40, 0.88, -0.02), Vector3(0.08, 0.024, 0.05), LICHEN)
	m.box(Vector3(0.44, 0.52, -0.03), Vector3(0.07, 0.022, 0.05), MOSS_B)
	m.box(Vector3(0.02, 1.08, 0.02), Vector3(0.14, 0.02, 0.08), MOSS)
	m.box(Vector3(-0.36, 1.07, 0.00), Vector3(0.10, 0.018, 0.07), LICHEN)
	m.rod(Vector3(-0.70, 0.12, 0.18), Vector3(-0.58, 0.16, 0.10), 0.07, STONE_B, 5)
	m.rod(Vector3(0.68, 0.11, 0.16), Vector3(0.56, 0.15, 0.08), 0.065, STONE_D, 5)
	m.box(Vector3(-0.12, 0.50, -0.30), Vector3(0.16, 0.012, 0.04), OAK_L)
	m.box(Vector3(0.14, 0.50, -0.38), Vector3(0.14, 0.012, 0.035), OAK_D)


static func milestone(m: J) -> void:
	var i: int = 0
	var a: float = 0.0
	var x: float = 0.0
	var z: float = 0.0
	m.box(Vector3(0.0, 0.03, 0.0), Vector3(0.52, 0.06, 0.52), EARTH)
	m.box(Vector3(0.0, 0.08, 0.0), Vector3(0.46, 0.08, 0.46), MILE_D)
	m.box(Vector3(0.0, 0.14, 0.0), Vector3(0.40, 0.06, 0.40), MILE)
	m.box(Vector3(0.0, 0.58, 0.0), Vector3(0.30, 0.84, 0.30), MILE)
	m.box(Vector3(0.0, 0.58, 0.0), Vector3(0.28, 0.80, 0.28), MILE_L)
	m.box(Vector3(-0.145, 0.58, 0.0), Vector3(0.03, 0.78, 0.26), MILE_D)
	m.box(Vector3(0.145, 0.58, 0.0), Vector3(0.03, 0.78, 0.26), MILE_D)
	m.box(Vector3(0.0, 0.58, -0.145), Vector3(0.26, 0.78, 0.03), MILE_D)
	m.box(Vector3(0.0, 0.58, 0.145), Vector3(0.26, 0.78, 0.03), MILE_D)
	m.box(Vector3(0.0, 1.02, 0.0), Vector3(0.34, 0.06, 0.34), PAINT_W)
	m.box(Vector3(0.0, 1.07, 0.0), Vector3(0.36, 0.05, 0.36), PAINT_K)
	m.box(Vector3(0.0, 1.13, 0.0), Vector3(0.32, 0.07, 0.32), PAINT_W)
	m.box(Vector3(0.0, 1.185, 0.0), Vector3(0.28, 0.04, 0.28), PAINT_K)
	m.box(Vector3(0.0, 1.22, 0.0), Vector3(0.22, 0.03, 0.22), PAINT_W)
	m.cone(Vector3(0.0, 1.23, 0.0), Vector3(0.0, 1.30, 0.0), 0.12, 0.04, PAINT_K, 4)
	m.rod(Vector3(0.0, 1.30, 0.0), Vector3(0.0, 1.325, 0.0), 0.055, BRONZE, 10)
	m.rod(Vector3(0.0, 1.325, 0.0), Vector3(0.0, 1.338, 0.0), 0.048, BRONZE_L, 10)
	m.rod(Vector3(0.0, 1.338, 0.0), Vector3(0.0, 1.346, 0.0), 0.018, BRONZE_D, 8)
	i = 0
	while i < 8:
		a = TAU * float(i) / 8.0
		x = cos(a) * 0.042
		z = sin(a) * 0.042
		m.box(Vector3(x, 1.342, z), Vector3(0.008, 0.006, 0.008), BRONZE_D)
		i += 1
	m.tri(Vector3(0.0, 1.348, 0.038), Vector3(-0.012, 1.348, 0.0), Vector3(0.012, 1.348, 0.0), PAINT_K)
	m.tri(Vector3(0.0, 1.348, -0.034), Vector3(-0.010, 1.348, 0.0), Vector3(0.010, 1.348, 0.0), BRONZE_L)
	m.box(Vector3(0.0, 1.347, 0.0), Vector3(0.012, 0.005, 0.012), BRONZE)
	m.box(Vector3(0.0, 0.78, 0.162), Vector3(0.16, 0.10, 0.012), WAY)
	m.tri(Vector3(-0.02, 0.86, 0.168), Vector3(-0.02, 0.70, 0.168), Vector3(0.10, 0.78, 0.168), WAY_D)
	m.box(Vector3(0.0, 0.58, 0.162), Vector3(0.12, 0.04, 0.010), PAINT_K)
	m.box(Vector3(0.0, 0.78, -0.162), Vector3(0.16, 0.10, 0.012), WAY)
	m.tri(Vector3(0.02, 0.86, -0.168), Vector3(0.02, 0.70, -0.168), Vector3(-0.10, 0.78, -0.168), WAY_D)
	m.box(Vector3(0.0, 0.58, -0.162), Vector3(0.12, 0.04, 0.010), PAINT_K)
	m.box(Vector3(0.162, 0.78, 0.0), Vector3(0.012, 0.10, 0.16), WAY)
	m.tri(Vector3(0.168, 0.86, 0.02), Vector3(0.168, 0.70, 0.02), Vector3(0.168, 0.78, -0.10), WAY_D)
	m.box(Vector3(0.162, 0.58, 0.0), Vector3(0.010, 0.04, 0.12), PAINT_K)
	m.box(Vector3(-0.162, 0.78, 0.0), Vector3(0.012, 0.10, 0.16), WAY)
	m.tri(Vector3(-0.168, 0.86, -0.02), Vector3(-0.168, 0.70, -0.02), Vector3(-0.168, 0.78, 0.10), WAY_D)
	m.box(Vector3(-0.162, 0.58, 0.0), Vector3(0.010, 0.04, 0.12), PAINT_K)
	m.box(Vector3(0.0, 0.40, 0.158), Vector3(0.14, 0.08, 0.008), PAINT_W)
	m.box(Vector3(0.0, 0.40, 0.163), Vector3(0.10, 0.018, 0.006), PAINT_K)
	m.box(Vector3(0.0, 0.36, 0.163), Vector3(0.08, 0.012, 0.006), PAINT_K)
	m.box(Vector3(0.0, 0.40, -0.158), Vector3(0.14, 0.08, 0.008), PAINT_W)
	m.box(Vector3(0.0, 0.40, -0.163), Vector3(0.10, 0.018, 0.006), PAINT_K)
	m.box(Vector3(0.0, 0.36, -0.163), Vector3(0.08, 0.012, 0.006), PAINT_K)
	m.box(Vector3(0.158, 0.40, 0.0), Vector3(0.008, 0.08, 0.14), PAINT_W)
	m.box(Vector3(0.163, 0.40, 0.0), Vector3(0.006, 0.018, 0.10), PAINT_K)
	m.box(Vector3(0.163, 0.36, 0.0), Vector3(0.006, 0.012, 0.08), PAINT_K)
	m.box(Vector3(-0.158, 0.40, 0.0), Vector3(0.008, 0.08, 0.14), PAINT_W)
	m.box(Vector3(-0.163, 0.40, 0.0), Vector3(0.006, 0.018, 0.10), PAINT_K)
	m.box(Vector3(-0.163, 0.36, 0.0), Vector3(0.006, 0.012, 0.08), PAINT_K)
	m.box(Vector3(0.0, 0.22, 0.156), Vector3(0.08, 0.08, 0.008), BRONZE)
	m.rod(Vector3(0.0, 0.22, 0.158), Vector3(0.0, 0.22, 0.168), 0.022, BRONZE_L, 8)
	m.box(Vector3(-0.10, 0.92, 0.152), Vector3(0.04, 0.03, 0.008), LICHEN)
	m.box(Vector3(0.11, 0.28, -0.152), Vector3(0.05, 0.025, 0.008), MOSS)
	m.box(Vector3(0.152, 0.70, 0.08), Vector3(0.008, 0.03, 0.04), MOSS_B)
	m.box(Vector3(-0.18, 0.05, 0.16), Vector3(0.10, 0.04, 0.08), STONE_C)
	m.box(Vector3(0.20, 0.045, -0.14), Vector3(0.09, 0.038, 0.07), STONE_A)
	m.rod(Vector3(-0.22, 0.04, -0.18), Vector3(-0.14, 0.06, -0.12), 0.035, STONE_D, 5)
	m.box(Vector3(0.0, 1.00, 0.155), Vector3(0.20, 0.018, 0.010), PAINT_K)
	m.box(Vector3(0.0, 1.00, -0.155), Vector3(0.20, 0.018, 0.010), PAINT_K)
	m.box(Vector3(0.155, 1.00, 0.0), Vector3(0.010, 0.018, 0.20), PAINT_K)
	m.box(Vector3(-0.155, 1.00, 0.0), Vector3(0.010, 0.018, 0.20), PAINT_K)


static func lantern(m: J) -> void:
	var i: int = 0
	var a: float = 0.0
	var x: float = 0.0
	var z: float = 0.0
	m.box(Vector3(0.0, 0.03, 0.0), Vector3(0.46, 0.06, 0.46), EARTH)
	m.box(Vector3(0.0, 0.08, 0.0), Vector3(0.40, 0.08, 0.40), IRON_D)
	m.box(Vector3(0.0, 0.14, 0.0), Vector3(0.34, 0.06, 0.34), IRON)
	m.box(Vector3(0.0, 0.19, 0.0), Vector3(0.28, 0.05, 0.28), IRON_L)
	i = 0
	while i < 4:
		a = TAU * float(i) / 4.0 + 0.785
		x = cos(a) * 0.16
		z = sin(a) * 0.16
		m.rod(Vector3(x, 0.05, z), Vector3(x, 0.12, z), 0.018, IRON_D, 6)
		m.cone(Vector3(x, 0.12, z), Vector3(x, 0.16, z), 0.022, 0.010, IRON, 6)
		i += 1
	m.cone(Vector3(0.0, 0.21, 0.0), Vector3(0.0, 0.32, 0.0), 0.12, 0.08, IRON, 8)
	m.rod(Vector3(0.0, 0.32, 0.0), Vector3(0.0, 0.38, 0.0), 0.078, IRON_L, 8)
	m.rod(Vector3(0.0, 0.38, 0.0), Vector3(0.0, 0.44, 0.0), 0.070, IRON, 8)
	m.cone(Vector3(0.0, 0.44, 0.0), Vector3(0.0, 2.18, 0.0), 0.062, 0.042, IRON, 8)
	i = 0
	while i < 6:
		a = TAU * float(i) / 6.0
		x = cos(a) * 0.052
		z = sin(a) * 0.052
		m.rod(Vector3(x, 0.50, z), Vector3(x * 0.78, 2.10, z * 0.78), 0.008, IRON_L, 5)
		i += 1
	m.rod(Vector3(0.0, 0.72, 0.0), Vector3(0.0, 0.78, 0.0), 0.072, IRON_D, 8)
	m.rod(Vector3(0.0, 1.18, 0.0), Vector3(0.0, 1.24, 0.0), 0.064, IRON_L, 8)
	m.rod(Vector3(0.0, 1.62, 0.0), Vector3(0.0, 1.68, 0.0), 0.056, IRON_D, 8)
	m.rod(Vector3(0.0, 2.18, 0.0), Vector3(0.0, 2.26, 0.0), 0.050, IRON, 8)
	m.rod(Vector3(0.0, 2.26, 0.0), Vector3(0.0, 2.32, 0.0), 0.062, IRON_L, 8)
	m.beam(Vector3(0.07, 1.42, 0.0), Vector3(0.22, 1.42, 0.0), 0.022, IRON)
	m.beam(Vector3(0.22, 1.42, 0.0), Vector3(0.22, 1.28, 0.0), 0.018, IRON_D)
	m.rod(Vector3(0.22, 1.26, 0.0), Vector3(0.22, 1.30, 0.0), 0.016, IRON_L, 6)
	m.box(Vector3(0.0, 2.36, 0.0), Vector3(0.28, 0.04, 0.28), IRON_D)
	m.box(Vector3(0.0, 2.40, 0.0), Vector3(0.24, 0.04, 0.24), IRON)
	m.rod(Vector3(-0.10, 2.42, -0.10), Vector3(-0.10, 2.78, -0.10), 0.016, IRON, 6)
	m.rod(Vector3(0.10, 2.42, -0.10), Vector3(0.10, 2.78, -0.10), 0.016, IRON, 6)
	m.rod(Vector3(-0.10, 2.42, 0.10), Vector3(-0.10, 2.78, 0.10), 0.016, IRON, 6)
	m.rod(Vector3(0.10, 2.42, 0.10), Vector3(0.10, 2.78, 0.10), 0.016, IRON, 6)
	m.box(Vector3(0.0, 2.60, 0.092), Vector3(0.16, 0.32, 0.012), AMBER)
	m.box(Vector3(0.0, 2.60, -0.092), Vector3(0.16, 0.32, 0.012), AMBER_D)
	m.box(Vector3(0.092, 2.60, 0.0), Vector3(0.012, 0.32, 0.16), AMBER)
	m.box(Vector3(-0.092, 2.60, 0.0), Vector3(0.012, 0.32, 0.16), AMBER_D)
	m.box(Vector3(0.0, 2.60, 0.078), Vector3(0.12, 0.26, 0.008), AMBER_G)
	m.box(Vector3(0.0, 2.60, -0.078), Vector3(0.12, 0.26, 0.008), AMBER)
	m.box(Vector3(0.078, 2.60, 0.0), Vector3(0.008, 0.26, 0.12), AMBER_G)
	m.box(Vector3(-0.078, 2.60, 0.0), Vector3(0.008, 0.26, 0.12), AMBER)
	m.beam(Vector3(-0.10, 2.44, 0.10), Vector3(0.10, 2.44, 0.10), 0.018, IRON_L)
	m.beam(Vector3(-0.10, 2.44, -0.10), Vector3(0.10, 2.44, -0.10), 0.018, IRON_L)
	m.beam(Vector3(0.10, 2.44, -0.10), Vector3(0.10, 2.44, 0.10), 0.018, IRON_L)
	m.beam(Vector3(-0.10, 2.44, -0.10), Vector3(-0.10, 2.44, 0.10), 0.018, IRON_L)
	m.beam(Vector3(-0.10, 2.76, 0.10), Vector3(0.10, 2.76, 0.10), 0.018, IRON)
	m.beam(Vector3(-0.10, 2.76, -0.10), Vector3(0.10, 2.76, -0.10), 0.018, IRON)
	m.beam(Vector3(0.10, 2.76, -0.10), Vector3(0.10, 2.76, 0.10), 0.018, IRON)
	m.beam(Vector3(-0.10, 2.76, -0.10), Vector3(-0.10, 2.76, 0.10), 0.018, IRON)
	m.beam(Vector3(-0.10, 2.60, 0.10), Vector3(0.10, 2.60, 0.10), 0.012, IRON_D)
	m.beam(Vector3(-0.10, 2.60, -0.10), Vector3(0.10, 2.60, -0.10), 0.012, IRON_D)
	m.beam(Vector3(0.10, 2.60, -0.10), Vector3(0.10, 2.60, 0.10), 0.012, IRON_D)
	m.beam(Vector3(-0.10, 2.60, -0.10), Vector3(-0.10, 2.60, 0.10), 0.012, IRON_D)
	m.rod(Vector3(0.0, 2.46, 0.0), Vector3(0.0, 2.74, 0.0), 0.018, AMBER_G, 6)
	m.cone(Vector3(0.0, 2.72, 0.0), Vector3(0.0, 2.78, 0.0), 0.028, 0.012, BRONZE, 6)
	m.box(Vector3(0.0, 2.80, 0.0), Vector3(0.30, 0.03, 0.30), IRON_D)
	m.tri(Vector3(-0.15, 2.82, 0.15), Vector3(0.15, 2.82, 0.15), Vector3(0.0, 2.96, 0.0), IRON)
	m.tri(Vector3(0.15, 2.82, 0.15), Vector3(0.15, 2.82, -0.15), Vector3(0.0, 2.96, 0.0), IRON_L)
	m.tri(Vector3(0.15, 2.82, -0.15), Vector3(-0.15, 2.82, -0.15), Vector3(0.0, 2.96, 0.0), IRON)
	m.tri(Vector3(-0.15, 2.82, -0.15), Vector3(-0.15, 2.82, 0.15), Vector3(0.0, 2.96, 0.0), IRON_L)
	m.cone(Vector3(0.0, 2.94, 0.0), Vector3(0.0, 3.00, 0.0), 0.028, 0.010, IRON_D, 6)
	m.rod(Vector3(0.0, 2.99, 0.0), Vector3(0.0, 3.04, 0.0), 0.012, BRONZE, 6)
	m.cone(Vector3(0.0, 3.03, 0.0), Vector3(0.0, 3.08, 0.0), 0.016, 0.004, BRONZE_L, 6)
	m.box(Vector3(0.0, 2.50, 0.108), Vector3(0.06, 0.10, 0.012), IRON_L)
	m.rod(Vector3(-0.02, 2.50, 0.114), Vector3(0.02, 2.50, 0.114), 0.008, BRONZE_D, 5)
	m.beam(Vector3(-0.08, 2.38, 0.08), Vector3(-0.14, 2.32, 0.14), 0.014, IRON)
	m.beam(Vector3(0.08, 2.38, 0.08), Vector3(0.14, 2.32, 0.14), 0.014, IRON)
	m.beam(Vector3(-0.08, 2.38, -0.08), Vector3(-0.14, 2.32, -0.14), 0.014, IRON)
	m.beam(Vector3(0.08, 2.38, -0.08), Vector3(0.14, 2.32, -0.14), 0.014, IRON)
	m.rod(Vector3(-0.14, 2.32, 0.14), Vector3(-0.14, 2.36, 0.14), 0.012, IRON_L, 5)
	m.rod(Vector3(0.14, 2.32, 0.14), Vector3(0.14, 2.36, 0.14), 0.012, IRON_L, 5)
	m.rod(Vector3(-0.14, 2.32, -0.14), Vector3(-0.14, 2.36, -0.14), 0.012, IRON_L, 5)
	m.rod(Vector3(0.14, 2.32, -0.14), Vector3(0.14, 2.36, -0.14), 0.012, IRON_L, 5)
	m.box(Vector3(0.0, 0.24, 0.12), Vector3(0.10, 0.04, 0.04), IRON_L)
	m.box(Vector3(0.0, 0.24, -0.12), Vector3(0.10, 0.04, 0.04), IRON_L)
	m.box(Vector3(0.12, 0.24, 0.0), Vector3(0.04, 0.04, 0.10), IRON_L)
	m.box(Vector3(-0.12, 0.24, 0.0), Vector3(0.04, 0.04, 0.10), IRON_L)
	m.cone(Vector3(0.0, 2.32, 0.0), Vector3(0.0, 2.38, 0.0), 0.08, 0.11, IRON, 8)
	m.box(Vector3(0.18, 0.04, 0.16), Vector3(0.08, 0.03, 0.06), STONE_C)
	m.box(Vector3(-0.16, 0.038, -0.18), Vector3(0.07, 0.028, 0.06), STONE_A)
	m.rod(Vector3(0.0, 0.86, 0.0), Vector3(0.0, 0.90, 0.0), 0.068, BRONZE_D, 8)
	m.box(Vector3(0.0, 2.60, 0.0), Vector3(0.04, 0.08, 0.04), AMBER_G)
