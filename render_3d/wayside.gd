extends RefCounted

const J := preload("res://render_3d/joinery.gd")


static func trough(m: J) -> void:
	var stone_a: String = "8A8476"
	var stone_b: String = "7C766A"
	var stone_c: String = "9A9284"
	var stone_d: String = "6E6A60"
	var stone_e: String = "A39B8C"
	var dark: String = "5C584E"
	var moss_a: String = "3E5A32"
	var moss_b: String = "4F6E3C"
	var moss_c: String = "2F4A28"
	var lichen: String = "B8A85A"
	var water: String = "3E6E7A"
	var water_hi: String = "4A7E88"
	var iron: String = "3E3C38"
	var rust: String = "6E3E2A"
	var oak: String = "6A4A2C"
	var oak_d: String = "5A3C22"
	var stain: String = "4A5A48"
	var mud: String = "6A5A42"
	var x: float = 0.0
	var z: float = 0.0
	m.box(Vector3(0.0, 0.035, 0.0), Vector3(2.08, 0.07, 0.78), stone_d)
	m.box(Vector3(-0.92, 0.055, 0.28), Vector3(0.22, 0.05, 0.16), stone_b)
	m.box(Vector3(0.88, 0.05, -0.26), Vector3(0.2, 0.045, 0.18), stone_a)
	m.box(Vector3(0.0, 0.12, 0.0), Vector3(1.92, 0.1, 0.64), stone_b)
	m.box(Vector3(0.0, 0.175, 0.0), Vector3(1.76, 0.03, 0.48), dark)
	m.box(Vector3(0.0, 0.195, 0.0), Vector3(1.7, 0.018, 0.42), water)
	m.box(Vector3(-0.18, 0.206, 0.04), Vector3(0.42, 0.006, 0.16), water_hi)
	m.box(Vector3(0.36, 0.204, -0.08), Vector3(0.22, 0.005, 0.1), water_hi)
	m.box(Vector3(0.0, 0.34, 0.275), Vector3(1.92, 0.38, 0.09), stone_a)
	m.box(Vector3(0.0, 0.335, -0.275), Vector3(1.92, 0.37, 0.09), stone_b)
	m.box(Vector3(-0.915, 0.345, 0.0), Vector3(0.09, 0.39, 0.64), stone_c)
	m.box(Vector3(0.915, 0.33, 0.0), Vector3(0.09, 0.36, 0.64), stone_a)
	m.box(Vector3(-0.42, 0.545, 0.278), Vector3(0.38, 0.055, 0.1), stone_e)
	m.box(Vector3(0.28, 0.538, 0.272), Vector3(0.46, 0.048, 0.095), stone_c)
	m.box(Vector3(-0.55, 0.532, -0.278), Vector3(0.34, 0.05, 0.098), stone_e)
	m.box(Vector3(0.4, 0.528, -0.27), Vector3(0.4, 0.046, 0.092), stone_a)
	m.box(Vector3(-0.918, 0.555, 0.12), Vector3(0.1, 0.05, 0.22), stone_e)
	m.box(Vector3(0.912, 0.528, -0.1), Vector3(0.098, 0.048, 0.24), stone_c)
	m.box(Vector3(-0.7, 0.22, 0.328), Vector3(0.16, 0.08, 0.04), stone_d)
	m.box(Vector3(0.15, 0.18, 0.326), Vector3(0.12, 0.06, 0.038), stone_b)
	m.box(Vector3(0.62, 0.26, -0.326), Vector3(0.14, 0.07, 0.036), stone_d)
	m.box(Vector3(-0.22, 0.4, 0.332), Vector3(0.08, 0.05, 0.028), dark)
	m.box(Vector3(-0.08, 0.4, 0.333), Vector3(0.06, 0.045, 0.026), dark)
	m.box(Vector3(0.06, 0.398, 0.331), Vector3(0.07, 0.048, 0.027), dark)
	m.box(Vector3(0.2, 0.402, 0.334), Vector3(0.05, 0.042, 0.025), dark)
	m.box(Vector3(-0.14, 0.34, 0.333), Vector3(0.04, 0.035, 0.024), dark)
	m.box(Vector3(0.02, 0.338, 0.332), Vector3(0.09, 0.032, 0.023), dark)
	m.box(Vector3(0.16, 0.342, 0.333), Vector3(0.05, 0.03, 0.024), dark)
	m.box(Vector3(0.0, 0.455, 0.33), Vector3(0.52, 0.012, 0.018), lichen)
	m.rod(Vector3(0.96, 0.3, 0.0), Vector3(1.18, 0.28, 0.0), 0.028, iron, 8)
	m.cone(Vector3(1.18, 0.28, 0.0), Vector3(1.28, 0.255, 0.0), 0.03, 0.022, rust, 8)
	m.rod(Vector3(1.26, 0.248, 0.0), Vector3(1.26, 0.08, 0.0), 0.01, water_hi, 6)
	m.box(Vector3(1.26, 0.04, 0.0), Vector3(0.22, 0.03, 0.18), stain)
	m.box(Vector3(1.32, 0.025, 0.06), Vector3(0.16, 0.02, 0.12), mud)
	m.box(Vector3(1.22, 0.022, -0.08), Vector3(0.12, 0.018, 0.1), mud)
	m.box(Vector3(0.98, 0.318, 0.0), Vector3(0.06, 0.05, 0.08), rust)
	m.rod(Vector3(-0.7, 0.56, 0.18), Vector3(-0.42, 0.62, 0.22), 0.012, oak, 6)
	m.cone(Vector3(-0.42, 0.62, 0.22), Vector3(-0.28, 0.58, 0.2), 0.038, 0.032, oak_d, 8)
	m.box(Vector3(-0.3, 0.545, 0.2), Vector3(0.07, 0.012, 0.05), oak)
	m.rod(Vector3(-0.88, 0.5, 0.3), Vector3(-0.88, 0.22, 0.34), 0.006, iron, 5)
	m.cone(Vector3(-0.88, 0.2, 0.34), Vector3(-0.88, 0.14, 0.34), 0.028, 0.022, "8A7040", 8)
	m.box(Vector3(-0.55, 0.08, 0.42), Vector3(0.36, 0.08, 0.22), stone_c)
	m.box(Vector3(-0.55, 0.145, 0.42), Vector3(0.32, 0.04, 0.18), stone_e)
	m.box(Vector3(-0.72, 0.42, -0.32), Vector3(0.28, 0.06, 0.05), moss_a)
	m.box(Vector3(-0.48, 0.38, -0.325), Vector3(0.22, 0.05, 0.045), moss_b)
	m.box(Vector3(-0.86, 0.28, -0.2), Vector3(0.05, 0.16, 0.18), moss_a)
	m.box(Vector3(-0.9, 0.18, 0.08), Vector3(0.045, 0.12, 0.2), moss_c)
	m.box(Vector3(0.7, 0.12, -0.3), Vector3(0.24, 0.05, 0.06), moss_b)
	m.box(Vector3(-0.2, 0.09, -0.34), Vector3(0.3, 0.04, 0.05), moss_a)
	m.box(Vector3(0.5, 0.5, -0.3), Vector3(0.12, 0.03, 0.04), lichen)
	m.box(Vector3(-0.3, 0.48, 0.31), Vector3(0.1, 0.025, 0.03), lichen)
	m.tri(Vector3(0.22, 0.208, 0.08), Vector3(0.3, 0.21, 0.02), Vector3(0.18, 0.209, -0.02), "5A6A32")
	m.tri(Vector3(0.24, 0.208, 0.06), Vector3(0.28, 0.211, 0.1), Vector3(0.2, 0.21, 0.12), "4A5A2A")
	for i:int in range(5):
		x = -0.7 + float(i) * 0.32
		z = 0.29 + float(i % 2) * 0.012
		m.box(Vector3(x, 0.5 + float(i % 3) * 0.008, z), Vector3(0.18, 0.028, 0.04), stone_e if i % 2 == 0 else stone_c)


static func cart(m: J) -> void:
	var oak: String = "6A4A2C"
	var oak_d: String = "5A3C22"
	var oak_l: String = "7C5A38"
	var grey: String = "6E6658"
	var grey_d: String = "5C564A"
	var iron: String = "3E3C38"
	var rust: String = "6E3E2A"
	var fern_a: String = "2F5C2A"
	var fern_b: String = "3E7034"
	var fern_c: String = "4A7C3A"
	var sack: String = "8A7A58"
	var nest: String = "7A6A48"
	var mud: String = "6A5A42"
	var moss: String = "3E5A32"
	var z: float = 0.0
	var a: float = 0.0
	var p0: Vector3 = Vector3.ZERO
	var p1: Vector3 = Vector3.ZERO
	m.box(Vector3(0.0, 0.018, 0.1), Vector3(1.7, 0.03, 2.3), mud)
	m.beam(Vector3(-0.58, 0.52, -1.05), Vector3(-0.58, 0.52, 0.95), 0.08, oak)
	m.beam(Vector3(0.58, 0.5, -1.05), Vector3(0.58, 0.46, 0.92), 0.08, oak_d)
	m.beam(Vector3(-0.58, 0.52, -1.05), Vector3(0.58, 0.5, -1.05), 0.07, oak)
	m.beam(Vector3(-0.58, 0.52, 0.95), Vector3(0.42, 0.47, 0.92), 0.07, grey)
	m.beam(Vector3(-0.58, 0.72, -1.02), Vector3(-0.58, 0.7, 0.55), 0.05, grey_d)
	m.beam(Vector3(0.58, 0.68, -1.02), Vector3(0.58, 0.62, 0.4), 0.05, oak_d)
	m.beam(Vector3(-0.58, 0.72, -1.02), Vector3(0.58, 0.68, -1.02), 0.05, oak)
	m.beam(Vector3(-0.5, 0.5, -0.7), Vector3(-0.5, 0.22, -0.7), 0.06, oak_d)
	m.beam(Vector3(0.5, 0.48, -0.7), Vector3(0.5, 0.22, -0.7), 0.06, oak)
	m.beam(Vector3(-0.5, 0.5, 0.55), Vector3(-0.5, 0.24, 0.55), 0.055, grey)
	m.beam(Vector3(0.5, 0.46, 0.55), Vector3(0.5, 0.08, 0.55), 0.055, oak_d)
	m.rod(Vector3(-0.78, 0.42, -0.7), Vector3(0.78, 0.42, -0.7), 0.035, iron, 8)
	m.rod(Vector3(-0.72, 0.38, 0.55), Vector3(0.55, 0.12, 0.58), 0.032, rust, 8)
	for i:int in range(6):
		z = -0.88 + float(i) * 0.28
		if i == 2 or i == 4:
			continue
		m.box(Vector3(-0.04, 0.545 + float(i % 2) * 0.008, z), Vector3(1.02, 0.028, 0.22), oak_l if i % 2 == 0 else grey)
	m.box(Vector3(-0.22, 0.538, -0.32), Vector3(0.7, 0.026, 0.18), oak_d)
	m.box(Vector3(0.18, 0.42, 0.22), Vector3(0.55, 0.024, 0.16), grey_d)
	m.beam(Vector3(-0.28, 0.5, 0.95), Vector3(-0.22, 0.38, 1.85), 0.05, oak)
	m.beam(Vector3(0.28, 0.46, 0.92), Vector3(0.34, 0.18, 1.55), 0.05, oak_d)
	m.box(Vector3(0.36, 0.12, 1.62), Vector3(0.08, 0.05, 0.22), grey)
	m.rod(Vector3(-0.22, 0.38, 1.85), Vector3(-0.18, 0.36, 2.05), 0.018, iron, 6)
	m.box(Vector3(-0.62, 0.62, -0.4), Vector3(0.04, 0.16, 0.7), oak)
	m.box(Vector3(0.62, 0.58, -0.55), Vector3(0.038, 0.14, 0.5), grey_d)
	m.box(Vector3(0.0, 0.64, -1.08), Vector3(0.9, 0.18, 0.04), oak_d)
	m.box(Vector3(-0.12, 0.66, -1.105), Vector3(0.28, 0.06, 0.012), "5A4030")
	m.box(Vector3(0.18, 0.655, -1.104), Vector3(0.22, 0.05, 0.011), "4A3828")
	_wheel(m, Vector3(-0.78, 0.42, -0.7), 0.42, oak, iron, false)
	_wheel(m, Vector3(0.78, 0.42, -0.7), 0.42, oak_d, rust, true)
	_wheel_fallen(m, Vector3(0.62, 0.07, 0.72), 0.4, grey, rust)
	m.rod(Vector3(-0.7, 0.42, 0.55), Vector3(-0.7, 0.42, 0.55), 0.05, iron, 8)
	m.cone(Vector3(-0.74, 0.42, 0.55), Vector3(-0.66, 0.42, 0.55), 0.055, 0.055, iron, 8)
	m.box(Vector3(-0.18, 0.6, -0.72), Vector3(0.32, 0.1, 0.24), sack)
	m.box(Vector3(-0.16, 0.66, -0.7), Vector3(0.26, 0.04, 0.18), "7A6A4A")
	m.box(Vector3(0.22, 0.58, -0.88), Vector3(0.16, 0.08, 0.14), nest)
	m.tri(Vector3(0.16, 0.62, -0.82), Vector3(0.28, 0.63, -0.9), Vector3(0.22, 0.68, -0.86), nest)
	m.box(Vector3(0.24, 0.64, -0.84), Vector3(0.05, 0.03, 0.04), "C8C0A8")
	_fern(m, Vector3(-0.1, 0.52, -0.3), 0.55, fern_a, fern_b)
	_fern(m, Vector3(0.12, 0.5, 0.18), 0.48, fern_b, fern_c)
	_fern(m, Vector3(-0.28, 0.48, 0.42), 0.4, fern_a, fern_c)
	_fern(m, Vector3(0.3, 0.2, 0.7), 0.36, fern_b, fern_a)
	_fern(m, Vector3(-0.45, 0.08, -0.2), 0.32, fern_c, fern_b)
	m.box(Vector3(-0.5, 0.08, -0.95), Vector3(0.2, 0.04, 0.12), moss)
	m.box(Vector3(0.4, 0.06, -1.0), Vector3(0.16, 0.035, 0.1), moss)
	m.rod(Vector3(0.5, 0.08, -0.15), Vector3(0.72, 0.06, 0.05), 0.012, rust, 6)
	m.cone(Vector3(0.72, 0.06, 0.05), Vector3(0.78, 0.055, 0.08), 0.02, 0.008, iron, 6)
	for i:int in range(4):
		a = float(i) * 0.4
		p0 = Vector3(-0.58, 0.56, -0.9 + a)
		p1 = Vector3(-0.58, 0.68, -0.82 + a)
		m.rod(p0, p1, 0.012, oak_d, 5)


static func shelter(m: J) -> void:
	var stone_a: String = "8A8476"
	var stone_b: String = "7C766A"
	var stone_c: String = "9A9284"
	var stone_d: String = "6E6A60"
	var slate_a: String = "4A4E52"
	var slate_b: String = "3E4246"
	var slate_c: String = "565A5E"
	var oak: String = "6A4A2C"
	var oak_d: String = "5A3C22"
	var earth: String = "6A5A42"
	var flag: String = "8A8274"
	var moss: String = "3E5A32"
	var moss_b: String = "4F6E3C"
	var lichen: String = "B8A85A"
	var iron: String = "3E3C38"
	var soot: String = "3A3834"
	var kettle: String = "4A4640"
	var paper: String = "C4B898"
	var x: float = 0.0
	var z: float = 0.0
	var y: float = 0.0
	m.box(Vector3(0.0, 0.03, 0.0), Vector3(4.7, 0.06, 3.7), earth)
	for i:int in range(8):
		x = -1.9 + float(i % 4) * 1.15
		z = -1.2 + float(i / 4) * 1.5
		m.box(Vector3(x, 0.065 + float(i % 3) * 0.004, z), Vector3(1.05, 0.03, 1.35), flag if i % 2 == 0 else "827A6C")
	_wall_x(m, -1.92, -2.42, 2.42, 0.06, 2.22, 0.38, stone_a, stone_b, stone_c)
	_wall_z(m, -2.42, -1.92, 1.55, 0.06, 2.18, 0.38, stone_b, stone_d, stone_a)
	_wall_z(m, 2.42, -1.92, 1.55, 0.06, 2.18, 0.38, stone_c, stone_a, stone_b)
	_wall_x(m, 1.92, -2.42, -1.15, 0.06, 2.05, 0.36, stone_a, stone_c, stone_d)
	_wall_x(m, 1.92, 1.15, 2.42, 0.06, 2.05, 0.36, stone_b, stone_a, stone_c)
	m.box(Vector3(-1.15, 1.05, 1.92), Vector3(0.36, 2.0, 0.36), stone_d)
	m.box(Vector3(1.15, 1.05, 1.92), Vector3(0.36, 2.0, 0.36), stone_a)
	m.beam(Vector3(-1.35, 2.08, 1.92), Vector3(1.35, 2.08, 1.92), 0.12, oak)
	m.beam(Vector3(-2.35, 2.28, -1.85), Vector3(-2.35, 2.28, 1.85), 0.1, oak_d)
	m.beam(Vector3(2.35, 2.28, -1.85), Vector3(2.35, 2.28, 1.85), 0.1, oak)
	m.beam(Vector3(-2.4, 2.72, 0.0), Vector3(2.4, 2.72, 0.0), 0.12, oak_d)
	for i:int in range(7):
		x = -2.1 + float(i) * 0.7
		m.beam(Vector3(x, 2.24, -1.95), Vector3(x, 2.7, 0.02), 0.07, oak)
		m.beam(Vector3(x, 2.7, -0.02), Vector3(x, 2.18, 1.95), 0.07, oak_d)
	for i:int in range(9):
		z = -1.85 + float(i) * 0.22
		y = 2.28 + (1.85 + z) * 0.22
		m.box(Vector3(0.0, y + 0.04, z), Vector3(5.05, 0.035, 0.26), slate_a if i % 2 == 0 else slate_b)
	for i:int in range(9):
		z = 0.18 + float(i) * 0.22
		y = 2.7 - z * 0.26
		m.box(Vector3(0.0, y + 0.045, z), Vector3(5.05, 0.035, 0.26), slate_c if i % 2 == 0 else slate_a)
	m.box(Vector3(0.0, 2.78, 0.0), Vector3(5.12, 0.06, 0.16), slate_b)
	m.box(Vector3(-1.55, 0.42, -1.55), Vector3(1.5, 0.12, 0.42), stone_c)
	m.box(Vector3(-1.55, 0.52, -1.55), Vector3(1.42, 0.06, 0.36), oak)
	m.beam(Vector3(-2.15, 0.5, -1.55), Vector3(-2.15, 0.12, -1.55), 0.08, oak_d)
	m.beam(Vector3(-0.95, 0.5, -1.55), Vector3(-0.95, 0.12, -1.55), 0.08, oak)
	m.box(Vector3(1.55, 0.38, -1.62), Vector3(0.7, 0.55, 0.42), stone_d)
	m.box(Vector3(1.55, 0.68, -1.62), Vector3(0.5, 0.08, 0.28), soot)
	m.box(Vector3(1.55, 1.35, -1.78), Vector3(0.42, 1.3, 0.32), stone_b)
	m.box(Vector3(1.55, 2.08, -1.78), Vector3(0.48, 0.12, 0.38), stone_a)
	m.box(Vector3(1.55, 2.22, -1.78), Vector3(0.28, 0.16, 0.22), soot)
	m.rod(Vector3(1.55, 0.78, -1.5), Vector3(1.55, 0.92, -1.5), 0.01, iron, 6)
	m.cone(Vector3(1.48, 0.9, -1.5), Vector3(1.62, 0.9, -1.5), 0.07, 0.07, kettle, 8)
	m.rod(Vector3(1.62, 0.9, -1.5), Vector3(1.72, 0.94, -1.5), 0.012, iron, 5)
	m.box(Vector3(-2.15, 1.15, 0.2), Vector3(0.08, 0.28, 0.36), oak_d)
	m.box(Vector3(-2.12, 1.15, 0.2), Vector3(0.04, 0.22, 0.3), paper)
	m.box(Vector3(-2.1, 1.22, 0.2), Vector3(0.02, 0.04, 0.18), "5A4030")
	m.box(Vector3(0.0, 1.55, 1.78), Vector3(0.7, 0.18, 0.04), stone_d)
	m.box(Vector3(0.0, 1.55, 1.81), Vector3(0.62, 0.12, 0.02), lichen)
	m.box(Vector3(-0.18, 1.56, 1.825), Vector3(0.08, 0.04, 0.01), "3A3428")
	m.box(Vector3(0.0, 1.56, 1.825), Vector3(0.1, 0.04, 0.01), "3A3428")
	m.box(Vector3(0.18, 1.56, 1.825), Vector3(0.08, 0.04, 0.01), "3A3428")
	m.box(Vector3(-1.7, 0.08, 1.7), Vector3(0.22, 0.06, 0.1), iron)
	m.rod(Vector3(-1.7, 0.1, 1.7), Vector3(-1.7, 0.16, 1.7), 0.04, iron, 6)
	m.rod(Vector3(1.55, 0.08, 1.35), Vector3(1.62, 1.35, 1.42), 0.016, oak, 6)
	m.rod(Vector3(1.7, 0.08, 1.28), Vector3(1.58, 1.28, 1.38), 0.014, oak_d, 6)
	m.cone(Vector3(1.62, 1.35, 1.42), Vector3(1.64, 1.42, 1.44), 0.02, 0.008, iron, 5)
	m.box(Vector3(-2.2, 0.9, -1.7), Vector3(0.12, 0.5, 0.08), moss)
	m.box(Vector3(2.2, 0.7, -1.5), Vector3(0.1, 0.4, 0.1), moss_b)
	m.box(Vector3(-1.8, 0.12, -1.85), Vector3(0.4, 0.06, 0.1), moss)
	m.box(Vector3(0.4, 2.15, -1.95), Vector3(0.3, 0.05, 0.06), lichen)
	m.box(Vector3(-0.9, 1.4, 1.95), Vector3(0.18, 0.04, 0.05), lichen)
	m.tri(Vector3(-2.3, 2.2, 1.7), Vector3(-2.15, 2.55, 1.55), Vector3(-2.35, 2.18, 1.5), stone_c)
	m.tri(Vector3(2.3, 2.2, 1.7), Vector3(2.15, 2.55, 1.55), Vector3(2.35, 2.18, 1.5), stone_a)
	m.box(Vector3(0.55, 0.09, 0.4), Vector3(0.18, 0.03, 0.28), "5C564A")
	m.box(Vector3(0.72, 0.088, 0.55), Vector3(0.16, 0.028, 0.26), "5C564A")


static func bench(m: J) -> void:
	var oak: String = "6A4A2C"
	var oak_d: String = "5A3C22"
	var oak_l: String = "7C5A38"
	var worn: String = "8A6A42"
	var iron: String = "3E3C38"
	var brass: String = "8A7040"
	var plaque: String = "3A3428"
	var moss: String = "3E5A32"
	var moss_b: String = "4F6E3C"
	var heather: String = "6A3A58"
	var leaf: String = "3E5A32"
	var stone: String = "8A8476"
	var x: float = 0.0
	m.box(Vector3(-0.72, 0.04, 0.0), Vector3(0.28, 0.08, 0.5), stone)
	m.box(Vector3(0.72, 0.04, 0.0), Vector3(0.28, 0.08, 0.5), stone)
	m.box(Vector3(-0.72, 0.24, 0.02), Vector3(0.12, 0.4, 0.42), oak_d)
	m.box(Vector3(0.72, 0.24, 0.02), Vector3(0.12, 0.4, 0.42), oak)
	m.box(Vector3(-0.72, 0.46, 0.16), Vector3(0.14, 0.08, 0.12), oak_l)
	m.box(Vector3(0.72, 0.46, 0.16), Vector3(0.14, 0.08, 0.12), oak_l)
	m.box(Vector3(-0.72, 0.62, -0.16), Vector3(0.12, 0.36, 0.1), oak)
	m.box(Vector3(0.72, 0.62, -0.16), Vector3(0.12, 0.36, 0.1), oak_d)
	m.box(Vector3(0.0, 0.455, 0.12), Vector3(1.62, 0.05, 0.14), worn)
	m.box(Vector3(0.0, 0.452, -0.02), Vector3(1.62, 0.048, 0.13), oak_l)
	m.box(Vector3(0.0, 0.45, -0.16), Vector3(1.62, 0.046, 0.12), oak)
	m.box(Vector3(0.0, 0.7, -0.2), Vector3(1.58, 0.08, 0.06), oak_d)
	m.box(Vector3(0.0, 0.58, -0.2), Vector3(1.58, 0.07, 0.055), oak)
	m.box(Vector3(0.0, 0.82, -0.21), Vector3(1.62, 0.1, 0.07), oak_l)
	m.box(Vector3(0.0, 0.78, -0.175), Vector3(0.7, 0.16, 0.03), plaque)
	m.box(Vector3(0.0, 0.78, -0.155), Vector3(0.64, 0.12, 0.012), brass)
	m.box(Vector3(-0.18, 0.8, -0.146), Vector3(0.08, 0.018, 0.006), plaque)
	m.box(Vector3(-0.04, 0.8, -0.146), Vector3(0.1, 0.018, 0.006), plaque)
	m.box(Vector3(0.12, 0.8, -0.146), Vector3(0.09, 0.018, 0.006), plaque)
	m.box(Vector3(-0.1, 0.76, -0.146), Vector3(0.22, 0.014, 0.006), plaque)
	m.box(Vector3(0.14, 0.76, -0.146), Vector3(0.16, 0.014, 0.006), plaque)
	m.box(Vector3(0.0, 0.72, -0.146), Vector3(0.36, 0.012, 0.006), plaque)
	m.box(Vector3(-0.78, 0.5, 0.18), Vector3(0.08, 0.05, 0.28), oak_l)
	m.box(Vector3(0.78, 0.5, 0.18), Vector3(0.08, 0.05, 0.28), oak_l)
	m.rod(Vector3(-0.72, 0.42, 0.22), Vector3(-0.72, 0.42, -0.18), 0.012, iron, 6)
	m.rod(Vector3(0.72, 0.42, 0.22), Vector3(0.72, 0.42, -0.18), 0.012, iron, 6)
	m.cone(Vector3(-0.72, 0.42, 0.23), Vector3(-0.72, 0.42, 0.25), 0.018, 0.018, iron, 6)
	m.cone(Vector3(0.72, 0.42, 0.23), Vector3(0.72, 0.42, 0.25), 0.018, 0.018, iron, 6)
	m.box(Vector3(-0.38, 0.78, -0.168), Vector3(0.1, 0.08, 0.02), oak_d)
	m.tri(Vector3(-0.42, 0.8, -0.155), Vector3(-0.34, 0.8, -0.155), Vector3(-0.38, 0.86, -0.155), "C8C0A8")
	m.box(Vector3(-0.38, 0.76, -0.155), Vector3(0.06, 0.04, 0.018), "C8C0A8")
	m.box(Vector3(-0.4, 0.745, -0.155), Vector3(0.015, 0.03, 0.012), oak_d)
	m.box(Vector3(-0.36, 0.745, -0.155), Vector3(0.015, 0.03, 0.012), oak_d)
	m.box(Vector3(0.38, 0.8, -0.168), Vector3(0.08, 0.06, 0.02), oak)
	m.cone(Vector3(0.38, 0.84, -0.15), Vector3(0.38, 0.88, -0.15), 0.025, 0.008, "6A4A28", 6)
	m.box(Vector3(-0.7, 0.08, 0.22), Vector3(0.16, 0.05, 0.1), moss)
	m.box(Vector3(0.68, 0.07, -0.2), Vector3(0.14, 0.045, 0.1), moss_b)
	m.box(Vector3(-0.2, 0.05, -0.28), Vector3(0.22, 0.04, 0.08), moss)
	m.rod(Vector3(-0.55, 0.06, 0.28), Vector3(-0.52, 0.22, 0.3), 0.008, leaf, 5)
	m.rod(Vector3(-0.48, 0.06, 0.3), Vector3(-0.5, 0.2, 0.32), 0.007, leaf, 5)
	m.cone(Vector3(-0.52, 0.22, 0.3), Vector3(-0.52, 0.28, 0.3), 0.03, 0.008, heather, 6)
	m.cone(Vector3(-0.5, 0.2, 0.32), Vector3(-0.5, 0.25, 0.32), 0.025, 0.006, "7A4A62", 6)
	m.rod(Vector3(0.5, 0.06, 0.26), Vector3(0.54, 0.18, 0.28), 0.007, leaf, 5)
	m.cone(Vector3(0.54, 0.18, 0.28), Vector3(0.54, 0.23, 0.28), 0.022, 0.006, heather, 6)
	m.box(Vector3(0.0, 0.47, 0.12), Vector3(0.5, 0.008, 0.08), "9A7A4A")
	for i:int in range(4):
		x = -0.54 + float(i) * 0.36
		m.box(Vector3(x, 0.468, -0.02), Vector3(0.04, 0.012, 0.04), iron)


static func _wheel(m: J, hub: Vector3, radius: float, wood: String, iron: String, broken: bool) -> void:
	var segs: int = 12
	var spokes: int = 8
	var a0: float = 0.0
	var a1: float = 0.0
	var p0: Vector3 = Vector3.ZERO
	var p1: Vector3 = Vector3.ZERO
	var rim_r: float = radius
	m.rod(hub + Vector3(-0.04, 0.0, 0.0), hub + Vector3(0.04, 0.0, 0.0), 0.055, iron, 8)
	m.cone(hub + Vector3(-0.05, 0.0, 0.0), hub + Vector3(-0.02, 0.0, 0.0), 0.07, 0.06, wood, 8)
	for i:int in range(spokes):
		if broken and (i == 1 or i == 4):
			continue
		a0 = TAU * float(i) / float(spokes)
		p1 = hub + Vector3(0.0, sin(a0) * (rim_r - 0.05), cos(a0) * (rim_r - 0.05))
		m.rod(hub, p1, 0.016, wood, 5)
	if broken:
		m.rod(hub, hub + Vector3(0.02, -0.18, 0.12), 0.014, wood, 5)
	for i:int in range(segs):
		if broken and i >= 8:
			continue
		a0 = TAU * float(i) / float(segs)
		a1 = TAU * float(i + 1) / float(segs)
		p0 = hub + Vector3(0.0, sin(a0) * rim_r, cos(a0) * rim_r)
		p1 = hub + Vector3(0.0, sin(a1) * rim_r, cos(a1) * rim_r)
		m.rod(p0, p1, 0.032, wood, 6)
		m.rod(p0 + Vector3(0.012, 0.0, 0.0), p1 + Vector3(0.012, 0.0, 0.0), 0.018, iron, 6)


static func _wheel_fallen(m: J, hub: Vector3, radius: float, wood: String, iron: String) -> void:
	var segs: int = 12
	var a0: float = 0.0
	var a1: float = 0.0
	var p0: Vector3 = Vector3.ZERO
	var p1: Vector3 = Vector3.ZERO
	m.rod(hub + Vector3(0.0, -0.02, 0.0), hub + Vector3(0.0, 0.04, 0.0), 0.055, iron, 8)
	for i:int in range(6):
		a0 = TAU * float(i) / 6.0
		p1 = hub + Vector3(sin(a0) * (radius - 0.05), 0.0, cos(a0) * (radius - 0.05))
		m.rod(hub, p1, 0.015, wood, 5)
	for i:int in range(segs):
		a0 = TAU * float(i) / float(segs)
		a1 = TAU * float(i + 1) / float(segs)
		p0 = hub + Vector3(sin(a0) * radius, 0.0, cos(a0) * radius)
		p1 = hub + Vector3(sin(a1) * radius, 0.0, cos(a1) * radius)
		m.rod(p0, p1, 0.03, wood, 6)
		m.rod(p0 + Vector3(0.0, 0.012, 0.0), p1 + Vector3(0.0, 0.012, 0.0), 0.016, iron, 6)


static func _fern(m: J, origin: Vector3, height: float, c0: String, c1: String) -> void:
	var a: float = 0.0
	var tip: Vector3 = origin + Vector3(0.04, height, 0.02)
	var mid: Vector3 = origin + Vector3(0.02, height * 0.55, 0.01)
	var side: Vector3 = Vector3.ZERO
	m.rod(origin, tip, 0.012, c0, 5)
	for i:int in range(5):
		a = -0.7 + float(i) * 0.35
		side = mid + Vector3(cos(a) * 0.16, 0.04 + float(i) * 0.05, sin(a) * 0.12)
		m.tri(mid, side, mid + Vector3(0.02, 0.08, 0.0), c1 if i % 2 == 0 else c0)
		m.tri(mid + Vector3(0.0, 0.06, 0.0), side + Vector3(0.03, 0.02, -0.02), tip, c0)


static func _wall_x(m: J, z: float, x0: float, x1: float, y0: float, y1: float, thick: float, c0: String, c1: String, c2: String) -> void:
	var course: int = 0
	var y: float = y0
	var x: float = 0.0
	var h: float = 0.0
	var w: float = 0.0
	var z_off: float = 0.0
	var col: String = c0
	while y < y1 - 0.05:
		h = 0.18 + float(course % 3) * 0.02
		if y + h > y1:
			h = y1 - y
		x = x0 + (0.1 if course % 2 == 1 else 0.0)
		while x < x1 - 0.08:
			w = 0.28 + float((course + int(x * 10.0)) % 3) * 0.06
			if x + w > x1:
				w = x1 - x
			z_off = float((course + int(x * 7.0)) % 3) * 0.008 - 0.008
			if (course + int(x * 5.0)) % 3 == 0:
				col = c0
			elif (course + int(x * 5.0)) % 3 == 1:
				col = c1
			else:
				col = c2
			m.box(Vector3(x + w * 0.5, y + h * 0.5, z + z_off), Vector3(w - 0.014, h - 0.01, thick), col)
			x += w
		y += h + 0.01
		course += 1


static func _wall_z(m: J, x: float, z0: float, z1: float, y0: float, y1: float, thick: float, c0: String, c1: String, c2: String) -> void:
	var course: int = 0
	var y: float = y0
	var z: float = 0.0
	var h: float = 0.0
	var d: float = 0.0
	var x_off: float = 0.0
	var col: String = c0
	while y < y1 - 0.05:
		h = 0.18 + float(course % 3) * 0.02
		if y + h > y1:
			h = y1 - y
		z = z0 + (0.1 if course % 2 == 1 else 0.0)
		while z < z1 - 0.08:
			d = 0.28 + float((course + int(z * 10.0)) % 3) * 0.06
			if z + d > z1:
				d = z1 - z
			x_off = float((course + int(z * 7.0)) % 3) * 0.008 - 0.008
			if (course + int(z * 5.0)) % 3 == 0:
				col = c0
			elif (course + int(z * 5.0)) % 3 == 1:
				col = c1
			else:
				col = c2
			m.box(Vector3(x + x_off, y + h * 0.5, z + d * 0.5), Vector3(thick, h - 0.01, d - 0.014), col)
			z += d
		y += h + 0.01
		course += 1
