extends RefCounted

const J := preload("res://render_3d/joinery.gd")


static func mill(m: J) -> void:
	var stone_a: String = "8A8478"
	var stone_b: String = "7A7468"
	var stone_c: String = "9A9488"
	var stone_d: String = "6E685C"
	var stone_dark: String = "5C564C"
	var mortar: String = "A39C90"
	var plinth: String = "6A645A"
	var roof: String = "5A6A72"
	var roof_dark: String = "4A5A62"
	var roof_light: String = "6A7A82"
	var ridge_col: String = "3E4C54"
	var wood: String = "6B4A32"
	var wood_dark: String = "4E3420"
	var wood_light: String = "8B6240"
	var iron: String = "3A3A3C"
	var iron_rust: String = "6A4030"
	var glass: String = "3D4E54"
	var glass_dim: String = "2C3A40"
	var moss: String = "4A5838"
	var door_col: String = "5A3824"
	var stain: String = "5A6058"
	var wall_h: float = 8.2
	var peak_y: float = 10.55
	var eave_y: float = 8.08
	var row: int = 0
	var y: float = 0.38
	var x: float = 0.0
	var z: float = 0.0
	var w: float = 0.0
	var h: float = 0.0
	var col: String = stone_a
	var skip: bool = false
	var i: int = 0
	var wx: float = 0.0
	var wy: float = 0.0
	var course: int = 0
	var t: float = 0.0
	var z0: float = 0.0
	var z1: float = 0.0
	var y0: float = 0.0
	var y1: float = 0.0
	var shade: int = 0
	m.box(Vector3(0.0, 0.12, 0.0), Vector3(9.36, 0.24, 7.36), plinth)
	m.box(Vector3(0.0, 0.28, 0.0), Vector3(9.18, 0.12, 7.18), stone_d)
	m.box(Vector3(0.0, 4.22, 0.0), Vector3(9.0, 7.88, 7.0), stone_b)
	m.box(Vector3(0.0, 0.42, 3.46), Vector3(8.92, 0.18, 0.08), stain)
	m.box(Vector3(0.0, 0.42, -3.46), Vector3(8.92, 0.18, 0.08), stain)
	m.box(Vector3(4.46, 0.42, 0.0), Vector3(0.08, 0.18, 6.92), stain)
	m.box(Vector3(-4.46, 0.42, 0.0), Vector3(0.08, 0.18, 6.92), stain)
	row = 0
	y = 0.4
	while y < 8.05:
		x = -4.22
		if row % 2 == 1:
			x = -3.96
		while x < 4.22:
			w = 0.5 + 0.07 * float((row + int(absf(x) * 7.0)) % 4)
			h = 0.26 + 0.02 * float(row % 3)
			skip = false
			if y < 2.55 and abs(x) < 0.78:
				skip = true
			if y > 1.15 and y < 2.15 and abs(x) > 1.55 and abs(x) < 2.55:
				skip = true
			if y > 3.55 and y < 4.7:
				if abs(x) < 0.5 or (abs(x) > 1.7 and abs(x) < 2.7) or (abs(x) > 3.15 and abs(x) < 4.05):
					skip = true
			if y > 6.15 and y < 7.25:
				if abs(x) < 0.5 or (abs(x) > 1.85 and abs(x) < 2.85):
					skip = true
			if not skip:
				shade = (row * 3 + int(x * 5.0) + 11) % 5
				col = stone_a
				if shade == 1:
					col = stone_c
				elif shade == 2:
					col = stone_d
				elif shade == 3:
					col = stone_b
				elif shade == 4:
					col = mortar
				m.box(Vector3(x + w * 0.5, y + h * 0.5, 3.53), Vector3(w, h, 0.055), col)
				m.box(Vector3(x + w * 0.5, y + h * 0.5, -3.53), Vector3(w * 0.96, h, 0.055), col)
			x += w + 0.035
		y += 0.3
		row += 1
	row = 0
	y = 0.4
	while y < 8.05:
		z = -3.22
		if row % 2 == 1:
			z = -2.96
		while z < 3.22:
			w = 0.48 + 0.06 * float((row + int(absf(z) * 6.0)) % 4)
			h = 0.26
			skip = false
			if y > 1.05 and y < 2.35 and abs(z) < 0.42:
				skip = true
			if y > 3.6 and y < 4.65 and abs(z) > 1.15 and abs(z) < 2.15:
				skip = true
			if y > 6.2 and y < 7.2 and abs(z) < 0.48:
				skip = true
			if not skip:
				shade = (row * 2 + int(z * 4.0) + 5) % 4
				col = stone_a
				if shade == 1:
					col = stone_c
				elif shade == 2:
					col = stone_d
				elif shade == 3:
					col = stone_b
				m.box(Vector3(4.53, y + h * 0.5, z + w * 0.5), Vector3(0.055, h, w), col)
				m.box(Vector3(-4.53, y + h * 0.5, z + w * 0.5), Vector3(0.055, h, w * 0.97), col)
			z += w + 0.035
		y += 0.3
		row += 1
	i = 0
	while i < 9:
		y = 0.42 + float(i) * 0.88
		m.box(Vector3(4.48, y, 3.48), Vector3(0.28, 0.42, 0.28), stone_c)
		m.box(Vector3(-4.48, y, 3.48), Vector3(0.28, 0.42, 0.28), stone_a)
		m.box(Vector3(4.48, y, -3.48), Vector3(0.28, 0.42, 0.28), stone_d)
		m.box(Vector3(-4.48, y, -3.48), Vector3(0.28, 0.42, 0.28), stone_c)
		i += 1
	m.box(Vector3(0.0, 1.28, 3.58), Vector3(1.42, 2.42, 0.16), stone_dark)
	m.box(Vector3(0.0, 1.22, 3.62), Vector3(1.18, 2.22, 0.08), door_col)
	m.box(Vector3(0.0, 2.42, 3.66), Vector3(1.52, 0.22, 0.18), stone_c)
	m.box(Vector3(0.0, 0.18, 3.78), Vector3(1.55, 0.16, 0.42), stone_d)
	m.box(Vector3(0.0, 0.08, 4.02), Vector3(1.72, 0.12, 0.28), stone_a)
	m.box(Vector3(-0.28, 1.22, 3.67), Vector3(0.04, 2.1, 0.03), wood_dark)
	m.box(Vector3(0.28, 1.22, 3.67), Vector3(0.04, 2.1, 0.03), wood_dark)
	m.box(Vector3(0.0, 1.22, 3.675), Vector3(1.08, 0.05, 0.025), wood)
	m.box(Vector3(0.0, 0.72, 3.675), Vector3(1.08, 0.05, 0.025), wood)
	m.box(Vector3(0.0, 1.72, 3.675), Vector3(1.08, 0.05, 0.025), wood)
	m.rod(Vector3(-0.48, 1.55, 3.7), Vector3(-0.48, 1.55, 3.78), 0.035, iron, 8)
	m.rod(Vector3(0.42, 1.18, 3.68), Vector3(0.42, 1.18, 3.76), 0.028, iron_rust, 8)
	m.box(Vector3(-0.52, 1.85, 3.69), Vector3(0.16, 0.06, 0.04), iron)
	m.box(Vector3(-0.52, 0.62, 3.69), Vector3(0.16, 0.06, 0.04), iron)
	m.box(Vector3(0.52, 1.85, 3.69), Vector3(0.16, 0.06, 0.04), iron)
	m.box(Vector3(0.52, 0.62, 3.69), Vector3(0.16, 0.06, 0.04), iron)
	wx = -2.05
	wy = 1.62
	m.box(Vector3(wx, wy, 3.5), Vector3(0.78, 0.92, 0.18), stone_dark)
	m.box(Vector3(wx, wy, 3.56), Vector3(0.62, 0.76, 0.04), glass)
	m.box(Vector3(wx, wy, 3.59), Vector3(0.04, 0.76, 0.03), wood_dark)
	m.box(Vector3(wx, wy, 3.59), Vector3(0.62, 0.04, 0.03), wood_dark)
	m.box(Vector3(wx, wy - 0.5, 3.6), Vector3(0.86, 0.1, 0.16), stone_c)
	m.box(Vector3(wx, wy + 0.5, 3.58), Vector3(0.86, 0.12, 0.12), stone_a)
	wx = 2.05
	m.box(Vector3(wx, wy, 3.5), Vector3(0.78, 0.92, 0.18), stone_dark)
	m.box(Vector3(wx, wy, 3.56), Vector3(0.62, 0.76, 0.04), glass_dim)
	m.box(Vector3(wx, wy, 3.59), Vector3(0.04, 0.76, 0.03), wood_dark)
	m.box(Vector3(wx, wy, 3.59), Vector3(0.62, 0.04, 0.03), wood_dark)
	m.box(Vector3(wx, wy - 0.5, 3.6), Vector3(0.86, 0.1, 0.16), stone_c)
	m.box(Vector3(wx, wy + 0.5, 3.58), Vector3(0.86, 0.12, 0.12), stone_a)
	m.box(Vector3(wx + 0.42, wy, 3.62), Vector3(0.08, 0.82, 0.05), wood)
	wx = -2.2
	wy = 4.12
	m.box(Vector3(wx, wy, 3.5), Vector3(0.72, 0.88, 0.18), stone_dark)
	m.box(Vector3(wx, wy, 3.56), Vector3(0.56, 0.72, 0.04), glass)
	m.box(Vector3(wx, wy, 3.59), Vector3(0.035, 0.72, 0.03), wood)
	m.box(Vector3(wx, wy, 3.59), Vector3(0.56, 0.035, 0.03), wood)
	m.box(Vector3(wx, wy - 0.48, 3.6), Vector3(0.8, 0.09, 0.14), stone_c)
	wx = 0.0
	m.box(Vector3(wx, wy, 3.5), Vector3(0.72, 0.88, 0.18), stone_dark)
	m.box(Vector3(wx, wy, 3.56), Vector3(0.56, 0.72, 0.04), glass_dim)
	m.box(Vector3(wx, wy, 3.59), Vector3(0.035, 0.72, 0.03), wood)
	m.box(Vector3(wx, wy, 3.59), Vector3(0.56, 0.035, 0.03), wood)
	m.box(Vector3(wx, wy - 0.48, 3.6), Vector3(0.8, 0.09, 0.14), stone_c)
	wx = 2.2
	m.box(Vector3(wx, wy, 3.5), Vector3(0.72, 0.88, 0.18), stone_dark)
	m.box(Vector3(wx, wy, 3.56), Vector3(0.56, 0.72, 0.04), glass)
	m.box(Vector3(wx, wy, 3.59), Vector3(0.035, 0.72, 0.03), wood)
	m.box(Vector3(wx, wy, 3.59), Vector3(0.56, 0.035, 0.03), wood)
	m.box(Vector3(wx, wy - 0.48, 3.6), Vector3(0.8, 0.09, 0.14), stone_c)
	wx = -3.55
	m.box(Vector3(wx, wy, 3.5), Vector3(0.62, 0.8, 0.18), stone_dark)
	m.box(Vector3(wx, wy, 3.56), Vector3(0.48, 0.64, 0.04), glass)
	m.box(Vector3(wx, wy - 0.44, 3.6), Vector3(0.7, 0.08, 0.14), stone_c)
	wx = 3.55
	m.box(Vector3(wx, wy, 3.5), Vector3(0.62, 0.8, 0.18), stone_dark)
	m.box(Vector3(wx, wy, 3.56), Vector3(0.48, 0.64, 0.04), glass_dim)
	m.box(Vector3(wx, wy - 0.44, 3.6), Vector3(0.7, 0.08, 0.14), stone_c)
	wx = -2.35
	wy = 6.68
	m.box(Vector3(wx, wy, 3.5), Vector3(0.68, 0.82, 0.18), stone_dark)
	m.box(Vector3(wx, wy, 3.56), Vector3(0.52, 0.66, 0.04), glass)
	m.box(Vector3(wx, wy, 3.59), Vector3(0.03, 0.66, 0.03), wood_dark)
	m.box(Vector3(wx, wy - 0.45, 3.6), Vector3(0.76, 0.08, 0.14), stone_c)
	wx = 0.0
	m.box(Vector3(wx, 6.72, 3.52), Vector3(1.15, 1.35, 0.16), wood_dark)
	m.box(Vector3(wx, 6.72, 3.58), Vector3(0.98, 1.18, 0.06), wood)
	m.box(Vector3(wx, 6.72, 3.62), Vector3(0.04, 1.18, 0.03), wood_light)
	m.box(Vector3(-0.28, 6.72, 3.62), Vector3(0.04, 1.18, 0.03), wood_light)
	m.box(Vector3(0.28, 6.72, 3.62), Vector3(0.04, 1.18, 0.03), wood_light)
	m.box(Vector3(0.0, 7.48, 3.7), Vector3(1.35, 0.12, 0.28), stone_c)
	m.beam(Vector3(0.0, 7.85, 3.42), Vector3(0.0, 7.85, 4.35), 0.12, wood_dark)
	m.rod(Vector3(0.0, 7.85, 4.28), Vector3(0.0, 7.35, 4.28), 0.025, iron, 8)
	m.box(Vector3(0.0, 7.28, 4.28), Vector3(0.12, 0.08, 0.12), iron_rust)
	wx = 2.35
	m.box(Vector3(wx, wy, 3.5), Vector3(0.68, 0.82, 0.18), stone_dark)
	m.box(Vector3(wx, wy, 3.56), Vector3(0.52, 0.66, 0.04), glass_dim)
	m.box(Vector3(wx, wy, 3.59), Vector3(0.03, 0.66, 0.03), wood_dark)
	m.box(Vector3(wx, wy - 0.45, 3.6), Vector3(0.76, 0.08, 0.14), stone_c)
	wx = -2.1
	wy = 1.7
	m.box(Vector3(wx, wy, -3.5), Vector3(0.7, 0.84, 0.18), stone_dark)
	m.box(Vector3(wx, wy, -3.56), Vector3(0.54, 0.68, 0.04), glass)
	m.box(Vector3(wx, wy - 0.46, -3.6), Vector3(0.78, 0.09, 0.14), stone_c)
	wx = 2.1
	m.box(Vector3(wx, wy, -3.5), Vector3(0.7, 0.84, 0.18), stone_dark)
	m.box(Vector3(wx, wy, -3.56), Vector3(0.54, 0.68, 0.04), glass_dim)
	m.box(Vector3(wx, wy - 0.46, -3.6), Vector3(0.78, 0.09, 0.14), stone_c)
	wx = -2.1
	wy = 4.15
	m.box(Vector3(wx, wy, -3.5), Vector3(0.68, 0.82, 0.18), stone_dark)
	m.box(Vector3(wx, wy, -3.56), Vector3(0.52, 0.66, 0.04), glass)
	m.box(Vector3(wx, wy - 0.45, -3.6), Vector3(0.76, 0.08, 0.14), stone_c)
	wx = 2.1
	m.box(Vector3(wx, wy, -3.5), Vector3(0.68, 0.82, 0.18), stone_dark)
	m.box(Vector3(wx, wy, -3.56), Vector3(0.52, 0.66, 0.04), glass)
	m.box(Vector3(wx, wy - 0.45, -3.6), Vector3(0.76, 0.08, 0.14), stone_c)
	wx = 0.0
	wy = 6.65
	m.box(Vector3(wx, wy, -3.5), Vector3(0.64, 0.76, 0.18), stone_dark)
	m.box(Vector3(wx, wy, -3.56), Vector3(0.48, 0.6, 0.04), glass_dim)
	m.box(Vector3(wx, wy - 0.42, -3.6), Vector3(0.72, 0.08, 0.14), stone_c)
	m.box(Vector3(-4.5, 1.7, -1.65), Vector3(0.18, 0.8, 0.68), stone_dark)
	m.box(Vector3(-4.56, 1.7, -1.65), Vector3(0.04, 0.64, 0.52), glass)
	m.box(Vector3(-4.58, 1.26, -1.65), Vector3(0.14, 0.08, 0.76), stone_c)
	m.box(Vector3(-4.5, 4.15, 1.65), Vector3(0.18, 0.78, 0.66), stone_dark)
	m.box(Vector3(-4.56, 4.15, 1.65), Vector3(0.04, 0.62, 0.5), glass_dim)
	m.box(Vector3(-4.58, 3.72, 1.65), Vector3(0.14, 0.08, 0.74), stone_c)
	m.box(Vector3(-4.5, 6.68, 0.0), Vector3(0.18, 0.74, 0.62), stone_dark)
	m.box(Vector3(-4.56, 6.68, 0.0), Vector3(0.04, 0.58, 0.46), glass)
	m.box(Vector3(4.5, 4.15, -1.65), Vector3(0.18, 0.78, 0.66), stone_dark)
	m.box(Vector3(4.56, 4.15, -1.65), Vector3(0.04, 0.62, 0.5), glass)
	m.box(Vector3(4.58, 3.72, -1.65), Vector3(0.14, 0.08, 0.74), stone_c)
	m.box(Vector3(4.5, 4.15, 1.65), Vector3(0.18, 0.78, 0.66), stone_dark)
	m.box(Vector3(4.56, 4.15, 1.65), Vector3(0.04, 0.62, 0.5), glass_dim)
	m.box(Vector3(4.58, 3.72, 1.65), Vector3(0.14, 0.08, 0.74), stone_c)
	m.box(Vector3(4.5, 6.68, 0.0), Vector3(0.18, 0.74, 0.62), stone_dark)
	m.box(Vector3(4.56, 6.68, 0.0), Vector3(0.04, 0.58, 0.46), glass)
	m.box(Vector3(4.58, 6.26, 0.0), Vector3(0.14, 0.08, 0.7), stone_c)
	m.box(Vector3(-3.6, 1.1, 3.56), Vector3(0.55, 0.22, 0.04), moss)
	m.box(Vector3(3.4, 0.85, 3.56), Vector3(0.42, 0.18, 0.04), moss)
	m.box(Vector3(-4.56, 2.4, 2.2), Vector3(0.04, 0.35, 0.5), moss)
	m.box(Vector3(2.8, 0.7, -3.56), Vector3(0.6, 0.2, 0.04), moss)
	m.tri(Vector3(-4.54, wall_h, -3.5), Vector3(-4.54, wall_h, 3.5), Vector3(-4.54, peak_y - 0.08, 0.0), stone_b)
	m.tri(Vector3(4.54, wall_h, 3.5), Vector3(4.54, wall_h, -3.5), Vector3(4.54, peak_y - 0.08, 0.0), stone_b)
	m.tri(Vector3(-4.72, eave_y, 3.78), Vector3(4.72, eave_y, 3.78), Vector3(4.72, peak_y, 0.0), roof)
	m.tri(Vector3(-4.72, eave_y, 3.78), Vector3(4.72, peak_y, 0.0), Vector3(-4.72, peak_y, 0.0), roof)
	m.tri(Vector3(4.72, eave_y, -3.78), Vector3(-4.72, eave_y, -3.78), Vector3(-4.72, peak_y, 0.0), roof_dark)
	m.tri(Vector3(4.72, eave_y, -3.78), Vector3(-4.72, peak_y, 0.0), Vector3(4.72, peak_y, 0.0), roof_dark)
	course = 0
	while course < 11:
		t = (float(course) + 0.35) / 11.0
		z0 = 3.72 * (1.0 - t)
		z1 = 3.72 * (1.0 - t - 0.07)
		y0 = eave_y + (peak_y - eave_y) * t + 0.035
		y1 = eave_y + (peak_y - eave_y) * (t + 0.07) + 0.035
		col = roof_light
		if course % 2 == 0:
			col = roof
		if course % 3 == 0:
			col = roof_dark
		m.tri(Vector3(-4.68, y0, z0), Vector3(4.68, y0, z0), Vector3(4.68, y1, z1), col)
		m.tri(Vector3(-4.68, y0, z0), Vector3(4.68, y1, z1), Vector3(-4.68, y1, z1), col)
		m.tri(Vector3(4.68, y0, -z0), Vector3(-4.68, y0, -z0), Vector3(-4.68, y1, -z1), col)
		m.tri(Vector3(4.68, y0, -z0), Vector3(-4.68, y1, -z1), Vector3(4.68, y1, -z1), col)
		course += 1
	m.beam(Vector3(-4.78, peak_y + 0.04, 0.0), Vector3(4.78, peak_y + 0.04, 0.0), 0.16, ridge_col)
	m.beam(Vector3(-4.74, eave_y - 0.02, 3.8), Vector3(4.74, eave_y - 0.02, 3.8), 0.1, wood_dark)
	m.beam(Vector3(-4.74, eave_y - 0.02, -3.8), Vector3(4.74, eave_y - 0.02, -3.8), 0.1, wood_dark)
	m.beam(Vector3(-4.58, wall_h, 3.52), Vector3(-4.58, peak_y, 0.0), 0.1, wood)
	m.beam(Vector3(-4.58, wall_h, -3.52), Vector3(-4.58, peak_y, 0.0), 0.1, wood)
	m.beam(Vector3(4.58, wall_h, 3.52), Vector3(4.58, peak_y, 0.0), 0.1, wood)
	m.beam(Vector3(4.58, wall_h, -3.52), Vector3(4.58, peak_y, 0.0), 0.1, wood)
	m.box(Vector3(-2.4, 9.55, -1.15), Vector3(0.72, 1.55, 0.72), stone_d)
	m.box(Vector3(-2.4, 10.38, -1.15), Vector3(0.82, 0.16, 0.82), stone_c)
	m.box(Vector3(-2.4, 10.52, -1.15), Vector3(0.38, 0.18, 0.38), stone_dark)
	m.box(Vector3(-2.4, 9.2, -1.15), Vector3(0.78, 0.12, 0.78), mortar)
	m.rod(Vector3(4.15, 1.2, 0.0), Vector3(5.35, 1.2, 0.0), 0.13, wood_dark, 12)
	m.rod(Vector3(4.42, 1.2, 0.0), Vector3(4.58, 1.2, 0.0), 0.175, iron, 12)
	m.rod(Vector3(5.05, 1.2, 0.0), Vector3(5.22, 1.2, 0.0), 0.16, iron_rust, 12)
	m.box(Vector3(4.52, 1.2, 0.0), Vector3(0.1, 0.42, 0.42), stone_dark)
	m.rod(Vector3(4.48, 1.2, 0.0), Vector3(4.62, 1.2, 0.0), 0.2, iron, 10)
	m.box(Vector3(3.85, 3.15, 3.62), Vector3(0.08, 5.6, 0.08), iron)
	m.cone(Vector3(3.85, 5.95, 3.62), Vector3(3.85, 5.72, 3.78), 0.05, 0.07, iron_rust, 8)
	m.box(Vector3(-3.9, 7.95, 3.72), Vector3(0.12, 0.1, 0.18), iron)
	m.box(Vector3(3.9, 7.95, 3.72), Vector3(0.12, 0.1, 0.18), iron)
	m.beam(Vector3(-4.35, 3.38, 3.58), Vector3(4.35, 3.38, 3.58), 0.08, wood_dark)
	m.beam(Vector3(-4.35, 5.98, 3.58), Vector3(4.35, 5.98, 3.58), 0.08, wood_dark)
	m.box(Vector3(0.0, 8.05, 0.0), Vector3(8.7, 0.08, 6.7), wood)


static func wheel(m: J) -> void:
	var wood: String = "6B4A32"
	var wood_dark: String = "4E3420"
	var wood_light: String = "8B6240"
	var iron: String = "3A3A3C"
	var iron_rust: String = "6A4030"
	var wet: String = "5A5348"
	var moss: String = "4A5838"
	var i: int = 0
	var n: int = 16
	var ang: float = 0.0
	var ang2: float = 0.0
	var cy: float = 0.0
	var cz: float = 0.0
	var ny: float = 0.0
	var nz: float = 0.0
	var r_out: float = 2.4
	var r_in: float = 1.82
	var r_hub: float = 0.28
	var half_w: float = 0.48
	var x0: float = -half_w
	var x1: float = half_w
	var py: float = 0.0
	var pz: float = 0.0
	var qy: float = 0.0
	var qz: float = 0.0
	var thick: float = 0.045
	m.rod(Vector3(-0.72, 0.0, 0.0), Vector3(0.72, 0.0, 0.0), 0.11, iron, 12)
	m.rod(Vector3(-0.22, 0.0, 0.0), Vector3(0.22, 0.0, 0.0), 0.3, wood_dark, 12)
	m.rod(Vector3(-0.26, 0.0, 0.0), Vector3(-0.18, 0.0, 0.0), 0.34, iron, 12)
	m.rod(Vector3(0.18, 0.0, 0.0), Vector3(0.26, 0.0, 0.0), 0.34, iron_rust, 12)
	m.cone(Vector3(-0.08, 0.0, 0.0), Vector3(0.08, 0.0, 0.0), 0.32, 0.32, wood, 12)
	i = 0
	while i < 8:
		ang = float(i) * TAU / 8.0
		cy = cos(ang)
		cz = sin(ang)
		m.beam(Vector3(0.0, cy * r_hub, cz * r_hub), Vector3(0.0, cy * (r_in - 0.04), cz * (r_in - 0.04)), 0.09, wood)
		m.beam(Vector3(-0.02, cy * 0.55, cz * 0.55), Vector3(-0.02, cy * 1.35, cz * 1.35), 0.05, wood_light)
		i += 1
	i = 0
	while i < n:
		ang = float(i) * TAU / float(n)
		ang2 = float(i + 1) * TAU / float(n)
		cy = cos(ang)
		cz = sin(ang)
		ny = cos(ang2)
		nz = sin(ang2)
		m.beam(Vector3(x0, cy * r_out, cz * r_out), Vector3(x0, ny * r_out, nz * r_out), 0.1, wood_dark)
		m.beam(Vector3(x1, cy * r_out, cz * r_out), Vector3(x1, ny * r_out, nz * r_out), 0.1, wood_dark)
		m.beam(Vector3(x0, cy * r_in, cz * r_in), Vector3(x0, ny * r_in, nz * r_in), 0.08, wood)
		m.beam(Vector3(x1, cy * r_in, cz * r_in), Vector3(x1, ny * r_in, nz * r_in), 0.08, wood)
		m.beam(Vector3(x0, cy * r_in, cz * r_in), Vector3(x0, cy * r_out, cz * r_out), 0.07, wood_light)
		m.beam(Vector3(x1, cy * r_in, cz * r_in), Vector3(x1, cy * r_out, cz * r_out), 0.07, wood_light)
		py = cy * r_in
		pz = cz * r_in
		qy = cy * r_out
		qz = cz * r_out
		m.tri(Vector3(x0, py, pz), Vector3(x1, py, pz), Vector3(x1, qy, qz), wood)
		m.tri(Vector3(x0, py, pz), Vector3(x1, qy, qz), Vector3(x0, qy, qz), wood)
		m.tri(Vector3(x0, py + cy * thick, pz + cz * thick), Vector3(x0, qy + cy * thick, qz + cz * thick), Vector3(x1, qy + cy * thick, qz + cz * thick), wood_dark)
		m.tri(Vector3(x0, py + cy * thick, pz + cz * thick), Vector3(x1, qy + cy * thick, qz + cz * thick), Vector3(x1, py + cy * thick, pz + cz * thick), wood_dark)
		m.tri(Vector3(x0, qy, qz), Vector3(x1, qy, qz), Vector3(x1, ny * r_out, nz * r_out), wet)
		m.tri(Vector3(x0, qy, qz), Vector3(x1, ny * r_out, nz * r_out), Vector3(x0, ny * r_out, nz * r_out), wet)
		m.tri(Vector3(x0 + 0.02, cy * (r_in + 0.06), cz * (r_in + 0.06)), Vector3(x1 - 0.02, cy * (r_in + 0.06), cz * (r_in + 0.06)), Vector3(x1 - 0.02, ny * (r_in + 0.06), nz * (r_in + 0.06)), wood_light)
		m.tri(Vector3(x0 + 0.02, cy * (r_in + 0.06), cz * (r_in + 0.06)), Vector3(x1 - 0.02, ny * (r_in + 0.06), nz * (r_in + 0.06)), Vector3(x0 + 0.02, ny * (r_in + 0.06), nz * (r_in + 0.06)), wood_light)
		m.rod(Vector3(x0 - 0.03, cy * r_out, cz * r_out), Vector3(x0 + 0.03, cy * r_out, cz * r_out), 0.035, iron, 6)
		m.rod(Vector3(x1 - 0.03, cy * r_out, cz * r_out), Vector3(x1 + 0.03, cy * r_out, cz * r_out), 0.035, iron_rust, 6)
		i += 1
	m.rod(Vector3(x0, 0.0, 0.0), Vector3(x0 - 0.04, 0.0, 0.0), 2.28, wood_dark, 20)
	m.rod(Vector3(x1, 0.0, 0.0), Vector3(x1 + 0.04, 0.0, 0.0), 2.28, wood_dark, 20)
	i = 0
	while i < 8:
		ang = float(i) * TAU / 8.0 + 0.2
		cy = cos(ang)
		cz = sin(ang)
		m.box(Vector3(0.0, cy * 2.22, cz * 2.22), Vector3(0.18, 0.08, 0.08), moss)
		i += 1
	m.rod(Vector3(-0.55, 0.0, 0.0), Vector3(-0.42, 0.0, 0.0), 0.15, iron, 10)
	m.rod(Vector3(0.42, 0.0, 0.0), Vector3(0.55, 0.0, 0.0), 0.15, iron_rust, 10)


static func sluice(m: J) -> void:
	var stone_a: String = "8A8478"
	var stone_b: String = "7A7468"
	var stone_c: String = "9A9488"
	var stone_d: String = "6E685C"
	var stone_dark: String = "5C564C"
	var wood: String = "6B4A32"
	var wood_dark: String = "4E3420"
	var wood_light: String = "8B6240"
	var iron: String = "3A3A3C"
	var iron_rust: String = "6A4030"
	var moss: String = "4A5838"
	var wet: String = "5A6058"
	var i: int = 0
	var y: float = 0.0
	var ang: float = 0.0
	var cy: float = 0.0
	var cx: float = 0.0
	var gx: float = 0.0
	var gy: float = 2.18
	var gz: float = 0.42
	var px: float = 0.38
	var py: float = 2.18
	var pz: float = 0.42
	m.box(Vector3(0.0, 0.1, 0.0), Vector3(2.15, 0.2, 1.35), stone_d)
	m.box(Vector3(0.0, 0.22, 0.0), Vector3(1.72, 0.08, 1.22), wet)
	m.box(Vector3(-1.02, 0.85, 0.0), Vector3(0.28, 1.5, 1.28), stone_b)
	m.box(Vector3(1.02, 0.85, 0.0), Vector3(0.28, 1.5, 1.28), stone_a)
	m.box(Vector3(-1.02, 1.62, 0.0), Vector3(0.32, 0.12, 1.32), stone_c)
	m.box(Vector3(1.02, 1.62, 0.0), Vector3(0.32, 0.12, 1.32), stone_c)
	m.box(Vector3(-1.18, 0.55, 0.0), Vector3(0.22, 0.9, 1.45), stone_d)
	m.box(Vector3(1.18, 0.55, 0.0), Vector3(0.22, 0.9, 1.45), stone_d)
	m.box(Vector3(-1.02, 0.42, 0.62), Vector3(0.18, 0.16, 0.12), moss)
	m.box(Vector3(0.95, 0.38, -0.58), Vector3(0.2, 0.14, 0.1), moss)
	m.box(Vector3(-0.82, 1.35, 0.18), Vector3(0.12, 2.3, 0.12), wood_dark)
	m.box(Vector3(0.82, 1.35, 0.18), Vector3(0.12, 2.3, 0.12), wood_dark)
	m.box(Vector3(-0.82, 1.35, -0.22), Vector3(0.1, 2.3, 0.1), wood)
	m.box(Vector3(0.82, 1.35, -0.22), Vector3(0.1, 2.3, 0.1), wood)
	m.beam(Vector3(-0.95, 2.52, 0.18), Vector3(0.95, 2.52, 0.18), 0.14, wood)
	m.beam(Vector3(-0.95, 2.52, -0.22), Vector3(0.95, 2.52, -0.22), 0.12, wood_dark)
	m.beam(Vector3(-0.82, 2.52, -0.28), Vector3(-0.82, 2.52, 0.28), 0.1, wood_light)
	m.beam(Vector3(0.82, 2.52, -0.28), Vector3(0.82, 2.52, 0.28), 0.1, wood_light)
	i = 0
	while i < 8:
		y = 0.32 + float(i) * 0.2
		m.box(Vector3(0.0, y, 0.02), Vector3(1.52, 0.17, 0.08), wood)
		m.box(Vector3(0.0, y, 0.07), Vector3(1.46, 0.03, 0.02), wood_dark)
		i += 1
	m.box(Vector3(0.0, 1.05, 0.08), Vector3(1.58, 1.62, 0.04), wood_light)
	m.box(Vector3(-0.7, 1.05, 0.12), Vector3(0.06, 1.55, 0.05), iron)
	m.box(Vector3(0.7, 1.05, 0.12), Vector3(0.06, 1.55, 0.05), iron)
	m.box(Vector3(0.0, 0.28, 0.12), Vector3(1.5, 0.08, 0.06), iron_rust)
	m.box(Vector3(0.0, 1.82, 0.12), Vector3(1.5, 0.08, 0.06), iron)
	i = 0
	while i < 14:
		y = 0.38 + float(i) * 0.12
		m.box(Vector3(0.0, y, 0.16), Vector3(0.1, 0.07, 0.06), iron)
		m.box(Vector3(0.0, y + 0.05, 0.2), Vector3(0.08, 0.04, 0.05), iron_rust)
		i += 1
	m.rod(Vector3(-0.12, gy, gz), Vector3(0.12, gy, gz), 0.07, iron, 10)
	m.cone(Vector3(gx - 0.04, gy, gz), Vector3(gx + 0.04, gy, gz), 0.16, 0.16, wood_dark, 14)
	i = 0
	while i < 10:
		ang = float(i) * TAU / 10.0
		cx = cos(ang)
		cy = sin(ang)
		m.beam(Vector3(cx * 0.14, gy + cy * 0.14, gz), Vector3(cx * 0.22, gy + cy * 0.22, gz), 0.045, wood)
		i += 1
	m.rod(Vector3(px - 0.05, py, pz), Vector3(px + 0.05, py, pz), 0.06, iron, 10)
	m.cone(Vector3(px - 0.045, py, pz), Vector3(px + 0.045, py, pz), 0.34, 0.34, wood, 16)
	m.cone(Vector3(px - 0.02, py, pz + 0.01), Vector3(px + 0.02, py, pz + 0.01), 0.1, 0.1, iron_rust, 10)
	i = 0
	while i < 16:
		ang = float(i) * TAU / 16.0
		cx = cos(ang)
		cy = sin(ang)
		m.beam(Vector3(px, py + cy * 0.32, pz + cx * 0.32), Vector3(px, py + cy * 0.42, pz + cx * 0.42), 0.05, wood_dark)
		i += 1
	i = 0
	while i < 6:
		ang = float(i) * TAU / 6.0
		cx = cos(ang)
		cy = sin(ang)
		m.beam(Vector3(px, py, pz), Vector3(px, py + cy * 0.3, pz + cx * 0.3), 0.04, wood_light)
		i += 1
	m.rod(Vector3(px, py, pz), Vector3(px, py, 0.78), 0.045, iron, 8)
	m.rod(Vector3(px, py, 0.78), Vector3(px + 0.22, py, 0.78), 0.035, iron_rust, 8)
	m.rod(Vector3(px + 0.22, py, 0.78), Vector3(px + 0.22, py - 0.16, 0.78), 0.03, wood_light, 8)
	m.cone(Vector3(px + 0.22, py - 0.16, 0.78), Vector3(px + 0.22, py - 0.28, 0.78), 0.04, 0.035, wood, 8)
	m.box(Vector3(0.0, 2.62, 0.42), Vector3(0.55, 0.08, 0.18), wood_dark)
	m.box(Vector3(-0.22, 2.7, 0.42), Vector3(0.08, 0.12, 0.08), iron)
	m.box(Vector3(0.55, 2.7, 0.42), Vector3(0.08, 0.12, 0.08), iron)
	m.rod(Vector3(-0.82, 2.58, 0.18), Vector3(-0.82, 2.72, 0.18), 0.04, iron, 6)
	m.rod(Vector3(0.82, 2.58, 0.18), Vector3(0.82, 2.72, 0.18), 0.04, iron, 6)
	m.box(Vector3(0.0, 0.18, 0.55), Vector3(1.9, 0.08, 0.22), stone_c)
	m.box(Vector3(0.0, 0.18, -0.55), Vector3(1.9, 0.08, 0.22), stone_a)
	m.beam(Vector3(-0.78, 1.9, 0.22), Vector3(0.78, 1.9, 0.22), 0.06, iron_rust)
	m.box(Vector3(-1.02, 1.15, 0.55), Vector3(0.08, 0.9, 0.08), iron)
	m.box(Vector3(1.02, 1.15, 0.55), Vector3(0.08, 0.9, 0.08), iron)
