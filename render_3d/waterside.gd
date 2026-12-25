extends RefCounted

const J := preload("res://render_3d/joinery.gd")

static func gauge(m: J) -> void:
	var stake_z: float = -0.032
	var board_z: float = 0.014
	var face_z: float = 0.028
	var i: int = 0
	var k: int = 0
	var y: float = 0.0
	var x: float = 0.0
	var band_h: float = 0.196
	var band_y: float = 0.0
	var tick_w: float = 0.0
	var pebble_x: float = 0.0
	var pebble_z: float = 0.0
	var pebble_r: float = 0.0
	var grass_x: float = 0.0
	var grass_z: float = 0.0
	var moss_x: float = 0.0
	var moss_z: float = 0.0
	var band_cols: PackedStringArray = PackedStringArray(["1F4E6B", "F4EFE4", "2A6A78", "F4EFE4", "3A7A62", "F4EFE4", "C45A32", "F4EFE4", "8B3A28"])
	m.cone(Vector3(0.0, -1.14, stake_z), Vector3(0.0, -0.98, stake_z), 0.005, 0.034, "3E2814", 8)
	m.rod(Vector3(0.0, -0.98, stake_z), Vector3(0.0, 1.86, stake_z), 0.034, "5C3A1E", 8)
	m.rod(Vector3(0.0, -0.96, stake_z), Vector3(0.0, 0.08, stake_z), 0.037, "4A2E16", 8)
	m.box(Vector3(0.0, 1.90, stake_z), Vector3(0.086, 0.046, 0.086), "6B4424")
	m.box(Vector3(0.0, 1.928, stake_z), Vector3(0.062, 0.018, 0.062), "7A5230")
	m.box(Vector3(0.0, 0.90, board_z), Vector3(0.168, 1.74, 0.022), "F3EEE3")
	m.box(Vector3(-0.088, 0.90, board_z), Vector3(0.012, 1.74, 0.026), "E8E0D0")
	m.box(Vector3(0.088, 0.90, board_z), Vector3(0.012, 1.74, 0.026), "E8E0D0")
	m.box(Vector3(0.0, 0.018, board_z), Vector3(0.176, 0.028, 0.028), "D9D0BE")
	m.box(Vector3(0.0, 1.782, board_z), Vector3(0.176, 0.028, 0.028), "D9D0BE")
	m.box(Vector3(0.0, 0.90, -0.012), Vector3(0.148, 1.70, 0.010), "EDE6D6")
	i = 0
	while i < 9:
		band_y = 0.12 + float(i) * 0.20
		m.box(Vector3(-0.018, band_y, face_z), Vector3(0.108, band_h, 0.006), band_cols[i])
		i += 1
	i = 0
	while i < 35:
		y = 0.06 + float(i) * 0.05
		if i % 10 == 0:
			tick_w = 0.072
			m.box(Vector3(0.046, y, face_z + 0.005), Vector3(tick_w, 0.010, 0.005), "1C1812")
			m.box(Vector3(-0.062, y, face_z + 0.005), Vector3(0.028, 0.010, 0.005), "1C1812")
		elif i % 2 == 0:
			tick_w = 0.048
			m.box(Vector3(0.034, y, face_z + 0.005), Vector3(tick_w, 0.007, 0.005), "2A241C")
		else:
			tick_w = 0.028
			m.box(Vector3(0.024, y, face_z + 0.005), Vector3(tick_w, 0.005, 0.005), "3A3228")
		i += 1
	m.tri(Vector3(-0.078, 0.50, face_z + 0.008), Vector3(-0.038, 0.50, face_z + 0.008), Vector3(-0.058, 0.468, face_z + 0.008), "B83228")
	m.tri(Vector3(-0.078, 1.00, face_z + 0.008), Vector3(-0.038, 1.00, face_z + 0.008), Vector3(-0.058, 0.968, face_z + 0.008), "B83228")
	m.tri(Vector3(-0.078, 1.50, face_z + 0.008), Vector3(-0.038, 1.50, face_z + 0.008), Vector3(-0.058, 1.468, face_z + 0.008), "B83228")
	m.tri(Vector3(0.078, 0.42, face_z + 0.009), Vector3(0.118, 0.40, face_z + 0.009), Vector3(0.078, 0.38, face_z + 0.009), "C45A32")
	m.box(Vector3(0.128, 0.40, face_z + 0.006), Vector3(0.046, 0.016, 0.008), "C45A32")
	m.tri(Vector3(0.078, 0.92, face_z + 0.009), Vector3(0.118, 0.90, face_z + 0.009), Vector3(0.078, 0.88, face_z + 0.009), "1F4E6B")
	m.box(Vector3(0.128, 0.90, face_z + 0.006), Vector3(0.046, 0.016, 0.008), "1F4E6B")
	m.box(Vector3(0.0, 1.70, face_z + 0.004), Vector3(0.092, 0.036, 0.006), "2A241C")
	m.tri(Vector3(-0.028, 1.70, face_z + 0.010), Vector3(0.028, 1.70, face_z + 0.010), Vector3(0.0, 1.648, face_z + 0.010), "F4EFE4")
	m.rod(Vector3(-0.052, 0.16, 0.006), Vector3(-0.052, 0.16, 0.038), 0.007, "C4A35A", 6)
	m.rod(Vector3(0.052, 0.16, 0.006), Vector3(0.052, 0.16, 0.038), 0.007, "C4A35A", 6)
	m.rod(Vector3(-0.052, 0.90, 0.006), Vector3(-0.052, 0.90, 0.038), 0.007, "C4A35A", 6)
	m.rod(Vector3(0.052, 0.90, 0.006), Vector3(0.052, 0.90, 0.038), 0.007, "C4A35A", 6)
	m.rod(Vector3(-0.052, 1.64, 0.006), Vector3(-0.052, 1.64, 0.038), 0.007, "C4A35A", 6)
	m.rod(Vector3(0.052, 1.64, 0.006), Vector3(0.052, 1.64, 0.038), 0.007, "C4A35A", 6)
	m.box(Vector3(-0.052, 0.16, 0.040), Vector3(0.018, 0.018, 0.006), "A88840")
	m.box(Vector3(0.052, 0.16, 0.040), Vector3(0.018, 0.018, 0.006), "A88840")
	m.box(Vector3(-0.052, 0.90, 0.040), Vector3(0.018, 0.018, 0.006), "A88840")
	m.box(Vector3(0.052, 0.90, 0.040), Vector3(0.018, 0.018, 0.006), "A88840")
	m.box(Vector3(-0.052, 1.64, 0.040), Vector3(0.018, 0.018, 0.006), "A88840")
	m.box(Vector3(0.052, 1.64, 0.040), Vector3(0.018, 0.018, 0.006), "A88840")
	m.beam(Vector3(-0.070, 0.08, -0.010), Vector3(0.070, 0.08, -0.010), 0.018, "6B4424")
	m.beam(Vector3(-0.070, 1.74, -0.010), Vector3(0.070, 1.74, -0.010), 0.018, "6B4424")
	m.box(Vector3(0.0, 0.012, 0.0), Vector3(0.42, 0.024, 0.36), "5A4630")
	m.box(Vector3(0.0, 0.004, 0.0), Vector3(0.50, 0.016, 0.44), "4A3A28")
	i = 0
	while i < 10:
		pebble_x = -0.20 + float(i % 5) * 0.10
		pebble_z = -0.16 + float(i / 5) * 0.28
		pebble_r = 0.018 + float(i % 3) * 0.006
		m.box(Vector3(pebble_x, 0.028, pebble_z), Vector3(pebble_r * 2.2, pebble_r, pebble_r * 1.6), "7A7060")
		i += 1
	k = 0
	while k < 8:
		grass_x = -0.22 + float(k) * 0.062
		grass_z = 0.18 if k % 2 == 0 else -0.20
		m.cone(Vector3(grass_x, 0.02, grass_z), Vector3(grass_x + 0.012, 0.11, grass_z + 0.008), 0.010, 0.002, "4A6A32", 5)
		k += 1
	i = 0
	while i < 6:
		moss_x = -0.10 + float(i) * 0.04
		moss_z = -0.06 + float(i % 2) * 0.04
		m.box(Vector3(moss_x, 0.022, moss_z), Vector3(0.036, 0.012, 0.028), "3E5A28")
		i += 1
	m.rod(Vector3(0.0, -0.02, stake_z), Vector3(0.0, 0.06, stake_z), 0.048, "3A4A28", 8)
	m.box(Vector3(0.16, 0.03, 0.08), Vector3(0.08, 0.04, 0.06), "6A6254")
	m.box(Vector3(-0.18, 0.026, -0.10), Vector3(0.07, 0.036, 0.05), "5E584C")
	m.cone(Vector3(0.20, 0.02, -0.12), Vector3(0.20, 0.09, -0.12), 0.016, 0.004, "3A5A2A", 5)
	m.cone(Vector3(-0.22, 0.02, 0.10), Vector3(-0.21, 0.10, 0.11), 0.014, 0.003, "456830", 5)

static func sampler(m: J) -> void:
	var i: int = 0
	var j: int = 0
	var lx: float = 0.0
	var lz: float = 0.0
	var jar_x: float = 0.0
	var jar_z: float = 0.0
	var tray_x: float = 0.0
	var pebble_i: int = 0
	var px: float = 0.0
	var pz: float = 0.0
	var page_y: float = 0.0
	var pencil_x: float = 0.0
	var wood: String = "8A5A2E"
	var wood_dk: String = "6B4220"
	var oak: String = "A06A38"
	var brass: String = "C4A04A"
	var brass_dk: String = "8A7030"
	var glass: String = "C8DCE0"
	var glass_dk: String = "A8C4C8"
	m.box(Vector3(0.0, 0.742, 0.0), Vector3(1.36, 0.046, 0.74), oak)
	m.box(Vector3(0.0, 0.716, 0.0), Vector3(1.32, 0.018, 0.70), wood)
	m.box(Vector3(0.0, 0.768, 0.0), Vector3(1.34, 0.008, 0.72), "B07840")
	i = 0
	while i < 7:
		m.box(Vector3(-0.54 + float(i) * 0.18, 0.770, 0.0), Vector3(0.012, 0.004, 0.70), "8A5428")
		i += 1
	lx = -0.58
	lz = -0.30
	m.beam(Vector3(lx, 0.02, lz), Vector3(lx, 0.70, lz), 0.058, wood_dk)
	m.beam(Vector3(-lx, 0.02, lz), Vector3(-lx, 0.70, lz), 0.058, wood_dk)
	m.beam(Vector3(lx, 0.02, -lz), Vector3(lx, 0.70, -lz), 0.058, wood_dk)
	m.beam(Vector3(-lx, 0.02, -lz), Vector3(-lx, 0.70, -lz), 0.058, wood_dk)
	m.box(Vector3(lx, 0.018, lz), Vector3(0.072, 0.028, 0.072), "5A3818")
	m.box(Vector3(-lx, 0.018, lz), Vector3(0.072, 0.028, 0.072), "5A3818")
	m.box(Vector3(lx, 0.018, -lz), Vector3(0.072, 0.028, 0.072), "5A3818")
	m.box(Vector3(-lx, 0.018, -lz), Vector3(0.072, 0.028, 0.072), "5A3818")
	m.beam(Vector3(lx, 0.62, lz), Vector3(-lx, 0.62, lz), 0.036, wood)
	m.beam(Vector3(lx, 0.62, -lz), Vector3(-lx, 0.62, -lz), 0.036, wood)
	m.beam(Vector3(lx, 0.62, lz), Vector3(lx, 0.62, -lz), 0.036, wood)
	m.beam(Vector3(-lx, 0.62, lz), Vector3(-lx, 0.62, -lz), 0.036, wood)
	m.beam(Vector3(lx, 0.28, lz), Vector3(-lx, 0.28, -lz), 0.028, wood_dk)
	m.beam(Vector3(-lx, 0.28, lz), Vector3(lx, 0.28, -lz), 0.028, wood_dk)
	m.box(Vector3(0.0, 0.22, 0.0), Vector3(1.10, 0.022, 0.52), "7A4E26")
	m.box(Vector3(-0.42, 0.792, -0.16), Vector3(0.22, 0.028, 0.16), brass_dk)
	m.box(Vector3(-0.42, 0.812, -0.16), Vector3(0.18, 0.016, 0.12), brass)
	m.rod(Vector3(-0.42, 0.82, -0.20), Vector3(-0.42, 1.08, -0.20), 0.018, brass, 8)
	m.beam(Vector3(-0.42, 1.06, -0.20), Vector3(-0.42, 1.10, -0.08), 0.028, brass)
	m.rod(Vector3(-0.42, 1.08, -0.10), Vector3(-0.42, 1.22, -0.10), 0.016, brass, 8)
	m.cone(Vector3(-0.42, 1.22, -0.10), Vector3(-0.42, 1.30, -0.10), 0.020, 0.012, brass_dk, 8)
	m.rod(Vector3(-0.42, 1.30, -0.10), Vector3(-0.42, 1.34, -0.10), 0.010, "3A3428", 8)
	m.box(Vector3(-0.42, 0.90, -0.10), Vector3(0.10, 0.012, 0.08), "2A2820")
	m.box(Vector3(-0.42, 0.908, -0.10), Vector3(0.07, 0.006, 0.05), "D8E4E8")
	m.cone(Vector3(-0.42, 0.92, -0.10), Vector3(-0.42, 0.98, -0.10), 0.014, 0.008, brass, 8)
	m.cone(Vector3(-0.40, 0.92, -0.08), Vector3(-0.40, 0.97, -0.08), 0.010, 0.006, brass_dk, 6)
	m.rod(Vector3(-0.50, 0.96, -0.20), Vector3(-0.54, 0.96, -0.20), 0.012, brass, 6)
	m.rod(Vector3(-0.34, 0.96, -0.20), Vector3(-0.30, 0.96, -0.20), 0.012, brass, 6)
	m.box(Vector3(-0.54, 0.96, -0.20), Vector3(0.016, 0.028, 0.028), brass_dk)
	m.box(Vector3(-0.30, 0.96, -0.20), Vector3(0.016, 0.028, 0.028), brass_dk)
	m.rod(Vector3(-0.48, 0.84, -0.12), Vector3(-0.48, 0.84, -0.08), 0.008, brass, 6)
	m.box(Vector3(-0.36, 0.828, -0.08), Vector3(0.04, 0.010, 0.03), "C8A050")
	m.tri(Vector3(-0.50, 0.90, -0.06), Vector3(-0.46, 0.90, -0.04), Vector3(-0.48, 0.90, -0.08), "E8F0F2")
	jar_x = -0.12
	jar_z = -0.18
	m.rod(Vector3(jar_x, 0.78, jar_z), Vector3(jar_x, 0.96, jar_z), 0.042, glass, 10)
	m.rod(Vector3(jar_x, 0.80, jar_z), Vector3(jar_x, 0.90, jar_z), 0.034, "6A5A38", 10)
	m.box(Vector3(jar_x, 0.82, jar_z), Vector3(0.04, 0.03, 0.04), "4A3A22")
	m.cone(Vector3(jar_x, 0.96, jar_z), Vector3(jar_x, 1.00, jar_z), 0.042, 0.028, glass_dk, 10)
	m.rod(Vector3(jar_x, 1.00, jar_z), Vector3(jar_x, 1.03, jar_z), 0.026, "8A7040", 8)
	m.box(Vector3(jar_x, 0.86, jar_z + 0.040), Vector3(0.036, 0.028, 0.004), "E8D8A8")
	jar_x = 0.02
	m.rod(Vector3(jar_x, 0.78, jar_z), Vector3(jar_x, 0.96, jar_z), 0.042, glass, 10)
	m.rod(Vector3(jar_x, 0.80, jar_z), Vector3(jar_x, 0.92, jar_z), 0.034, "3A6A38", 10)
	m.box(Vector3(jar_x, 0.88, jar_z), Vector3(0.03, 0.04, 0.03), "2A5A28")
	m.cone(Vector3(jar_x, 0.96, jar_z), Vector3(jar_x, 1.00, jar_z), 0.042, 0.028, glass_dk, 10)
	m.rod(Vector3(jar_x, 1.00, jar_z), Vector3(jar_x, 1.03, jar_z), 0.026, "8A7040", 8)
	m.box(Vector3(jar_x, 0.86, jar_z + 0.040), Vector3(0.036, 0.028, 0.004), "E8D8A8")
	jar_x = 0.16
	m.rod(Vector3(jar_x, 0.78, jar_z), Vector3(jar_x, 0.96, jar_z), 0.042, glass, 10)
	m.rod(Vector3(jar_x, 0.80, jar_z), Vector3(jar_x, 0.90, jar_z), 0.034, "8A6A40", 10)
	m.box(Vector3(jar_x, 0.84, jar_z), Vector3(0.028, 0.05, 0.028), "5A4030")
	m.cone(Vector3(jar_x, 0.96, jar_z), Vector3(jar_x, 1.00, jar_z), 0.042, 0.028, glass_dk, 10)
	m.rod(Vector3(jar_x, 1.00, jar_z), Vector3(jar_x, 1.03, jar_z), 0.026, "8A7040", 8)
	m.box(Vector3(jar_x, 0.86, jar_z + 0.040), Vector3(0.036, 0.028, 0.004), "E8D8A8")
	jar_x = -0.12
	jar_z = 0.02
	m.rod(Vector3(jar_x, 0.78, jar_z), Vector3(jar_x, 0.96, jar_z), 0.042, "D4E8EC", 10)
	m.rod(Vector3(jar_x, 0.80, jar_z), Vector3(jar_x, 0.93, jar_z), 0.032, "B8D8E0", 10)
	m.cone(Vector3(jar_x, 0.96, jar_z), Vector3(jar_x, 1.00, jar_z), 0.042, 0.028, glass, 10)
	m.rod(Vector3(jar_x, 1.00, jar_z), Vector3(jar_x, 1.03, jar_z), 0.026, "C4A35A", 8)
	m.box(Vector3(jar_x, 0.86, jar_z + 0.040), Vector3(0.036, 0.028, 0.004), "F0E8D0")
	jar_x = 0.02
	m.rod(Vector3(jar_x, 0.78, jar_z), Vector3(jar_x, 0.96, jar_z), 0.042, "D4E8EC", 10)
	m.rod(Vector3(jar_x, 0.80, jar_z), Vector3(jar_x, 0.93, jar_z), 0.032, "C0DCE4", 10)
	m.cone(Vector3(jar_x, 0.96, jar_z), Vector3(jar_x, 1.00, jar_z), 0.042, 0.028, glass, 10)
	m.rod(Vector3(jar_x, 1.00, jar_z), Vector3(jar_x, 1.03, jar_z), 0.026, "C4A35A", 8)
	m.box(Vector3(jar_x, 0.86, jar_z + 0.040), Vector3(0.036, 0.028, 0.004), "F0E8D0")
	jar_x = 0.16
	m.rod(Vector3(jar_x, 0.78, jar_z), Vector3(jar_x, 0.94, jar_z), 0.038, "D4E8EC", 10)
	m.rod(Vector3(jar_x, 0.80, jar_z), Vector3(jar_x, 0.91, jar_z), 0.028, "C8E0E6", 10)
	m.cone(Vector3(jar_x, 0.94, jar_z), Vector3(jar_x, 0.98, jar_z), 0.038, 0.024, glass, 10)
	m.rod(Vector3(jar_x, 0.98, jar_z), Vector3(jar_x, 1.01, jar_z), 0.022, "C4A35A", 8)
	m.box(Vector3(jar_x, 0.85, jar_z + 0.036), Vector3(0.032, 0.024, 0.004), "F0E8D0")
	tray_x = 0.40
	m.box(Vector3(tray_x, 0.786, -0.16), Vector3(0.28, 0.028, 0.20), wood)
	m.box(Vector3(tray_x, 0.802, -0.16), Vector3(0.24, 0.012, 0.16), "C4A070")
	m.box(Vector3(tray_x, 0.808, -0.16), Vector3(0.22, 0.008, 0.14), "6A5A40")
	pebble_i = 0
	while pebble_i < 8:
		px = tray_x - 0.08 + float(pebble_i % 4) * 0.05
		pz = -0.20 + float(pebble_i / 4) * 0.08
		m.box(Vector3(px, 0.818, pz), Vector3(0.028, 0.016, 0.022), "7A7060")
		pebble_i += 1
	m.box(Vector3(tray_x, 0.786, 0.08), Vector3(0.28, 0.028, 0.20), wood)
	m.box(Vector3(tray_x, 0.802, 0.08), Vector3(0.24, 0.012, 0.16), "C4A070")
	m.box(Vector3(tray_x, 0.808, 0.08), Vector3(0.22, 0.008, 0.14), "4A6A48")
	m.box(Vector3(tray_x - 0.06, 0.818, 0.06), Vector3(0.04, 0.014, 0.03), "3A5A30")
	m.box(Vector3(tray_x + 0.04, 0.818, 0.10), Vector3(0.05, 0.012, 0.028), "2E4A28")
	m.box(Vector3(tray_x + 0.02, 0.816, 0.04), Vector3(0.03, 0.010, 0.024), "5A4A30")
	m.cone(Vector3(tray_x - 0.04, 0.81, 0.12), Vector3(tray_x - 0.03, 0.86, 0.12), 0.012, 0.003, "3A6A32", 5)
	m.box(Vector3(0.40, 0.786, 0.28), Vector3(0.22, 0.022, 0.12), "7A5428")
	m.box(Vector3(0.40, 0.800, 0.28), Vector3(0.18, 0.010, 0.09), "5A4830")
	m.box(Vector3(-0.08, 0.786, 0.26), Vector3(0.26, 0.018, 0.18), "3A4A38")
	m.box(Vector3(-0.08, 0.798, 0.26), Vector3(0.24, 0.010, 0.16), "F0E8D4")
	j = 0
	while j < 4:
		page_y = 0.804 + float(j) * 0.004
		m.box(Vector3(-0.078, page_y, 0.262), Vector3(0.22, 0.003, 0.15), "F4EEDC")
		j += 1
	m.box(Vector3(-0.08, 0.822, 0.26), Vector3(0.23, 0.006, 0.16), "2E3A2C")
	m.box(Vector3(-0.08, 0.812, 0.18), Vector3(0.04, 0.016, 0.02), "C4A35A")
	i = 0
	while i < 5:
		m.box(Vector3(-0.14, 0.818, 0.22 + float(i) * 0.018), Vector3(0.10, 0.002, 0.004), "4A4030")
		i += 1
	pencil_x = 0.10
	m.rod(Vector3(pencil_x, 0.792, 0.30), Vector3(pencil_x + 0.16, 0.792, 0.22), 0.006, "D4B44A", 6)
	m.cone(Vector3(pencil_x + 0.16, 0.792, 0.22), Vector3(pencil_x + 0.19, 0.792, 0.205), 0.006, 0.001, "E8D8B0", 6)
	m.rod(Vector3(pencil_x + 0.19, 0.792, 0.205), Vector3(pencil_x + 0.198, 0.792, 0.200), 0.002, "2A241C", 5)
	m.rod(Vector3(pencil_x, 0.792, 0.30), Vector3(pencil_x - 0.012, 0.792, 0.306), 0.006, "C45A48", 6)
	m.rod(Vector3(pencil_x + 0.02, 0.800, 0.32), Vector3(pencil_x + 0.18, 0.800, 0.26), 0.006, "3A6A48", 6)
	m.cone(Vector3(pencil_x + 0.18, 0.800, 0.26), Vector3(pencil_x + 0.21, 0.800, 0.248), 0.006, 0.001, "E8D8B0", 6)
	m.rod(Vector3(pencil_x + 0.21, 0.800, 0.248), Vector3(pencil_x + 0.218, 0.800, 0.244), 0.002, "2A241C", 5)
	m.rod(Vector3(-0.28, 0.792, 0.28), Vector3(-0.18, 0.792, 0.32), 0.005, "8A8A88", 6)
	m.rod(Vector3(-0.18, 0.792, 0.32), Vector3(-0.16, 0.792, 0.328), 0.004, "C0C0B8", 6)
	m.rod(Vector3(-0.30, 0.790, 0.22), Vector3(-0.22, 0.790, 0.18), 0.004, brass, 6)
	m.cone(Vector3(-0.22, 0.790, 0.18), Vector3(-0.20, 0.790, 0.170), 0.008, 0.002, glass, 6)
	m.box(Vector3(-0.32, 0.800, 0.24), Vector3(0.05, 0.018, 0.04), "6A3A28")
	m.rod(Vector3(0.28, 0.80, -0.28), Vector3(0.28, 0.86, -0.28), 0.028, glass, 8)
	m.rod(Vector3(0.28, 0.81, -0.28), Vector3(0.28, 0.85, -0.28), 0.020, "A8C8D0", 8)
	m.box(Vector3(0.22, 0.792, 0.18), Vector3(0.08, 0.012, 0.06), "E8DCC0")
	m.box(Vector3(-0.52, 0.792, 0.22), Vector3(0.10, 0.016, 0.08), "5A4030")
	m.box(Vector3(-0.52, 0.804, 0.22), Vector3(0.08, 0.008, 0.06), "C8B898")
	m.cone(Vector3(0.52, 0.02, 0.28), Vector3(0.53, 0.10, 0.29), 0.014, 0.003, "3E5A28", 5)
	m.cone(Vector3(-0.54, 0.02, -0.28), Vector3(-0.53, 0.09, -0.27), 0.012, 0.003, "456830", 5)
	m.box(Vector3(0.50, 0.02, -0.30), Vector3(0.08, 0.03, 0.06), "6A6254")
	m.box(Vector3(-0.48, 0.018, 0.30), Vector3(0.07, 0.026, 0.05), "5E584C")

static func hide(m: J) -> void:
	var i: int = 0
	var k: int = 0
	var x: float = 0.0
	var z: float = 0.0
	var y: float = 0.0
	var plank_y: float = 0.0
	var side: float = 0.0
	var roof_t: float = 0.0
	var shingle_x: float = 0.0
	var nail_x: float = 0.0
	var moss_x: float = 0.0
	var timber: String = "6B4424"
	var timber_dk: String = "4A2E16"
	var plank: String = "8A5A32"
	var plank_b: String = "7A4E28"
	var plank_c: String = "946438"
	var roof_a: String = "5A4030"
	var roof_b: String = "4A3424"
	var post_h: float = 2.18
	m.box(Vector3(-1.92, 0.06, -0.92), Vector3(0.16, 0.12, 0.16), "6A6254")
	m.box(Vector3(1.92, 0.06, -0.92), Vector3(0.16, 0.12, 0.16), "6A6254")
	m.box(Vector3(-1.92, 0.06, 0.92), Vector3(0.16, 0.12, 0.16), "5E584C")
	m.box(Vector3(1.92, 0.06, 0.92), Vector3(0.16, 0.12, 0.16), "5E584C")
	m.box(Vector3(0.0, 0.05, -0.92), Vector3(0.14, 0.10, 0.14), "6A6254")
	m.box(Vector3(0.0, 0.05, 0.92), Vector3(0.14, 0.10, 0.14), "5E584C")
	m.beam(Vector3(-1.92, 0.10, -0.92), Vector3(-1.92, post_h, -0.92), 0.10, timber_dk)
	m.beam(Vector3(1.92, 0.10, -0.92), Vector3(1.92, post_h, -0.92), 0.10, timber_dk)
	m.beam(Vector3(-1.92, 0.10, 0.92), Vector3(-1.92, post_h, 0.92), 0.10, timber)
	m.beam(Vector3(1.92, 0.10, 0.92), Vector3(1.92, post_h, 0.92), 0.10, timber)
	m.beam(Vector3(0.0, 0.10, -0.92), Vector3(0.0, post_h, -0.92), 0.08, timber_dk)
	m.beam(Vector3(-1.92, 0.10, 0.0), Vector3(-1.92, post_h, 0.0), 0.08, timber)
	m.beam(Vector3(1.92, 0.10, 0.0), Vector3(1.92, post_h, 0.0), 0.08, timber)
	m.beam(Vector3(-1.92, 2.16, -0.92), Vector3(1.92, 2.16, -0.92), 0.08, timber)
	m.beam(Vector3(-1.92, 2.16, 0.92), Vector3(1.92, 2.16, 0.92), 0.08, timber)
	m.beam(Vector3(-1.92, 2.16, -0.92), Vector3(-1.92, 2.16, 0.92), 0.08, timber)
	m.beam(Vector3(1.92, 2.16, -0.92), Vector3(1.92, 2.16, 0.92), 0.08, timber)
	m.beam(Vector3(-1.92, 1.22, -0.92), Vector3(1.92, 1.22, -0.92), 0.07, timber_dk)
	m.beam(Vector3(-1.92, 1.88, -0.92), Vector3(1.92, 1.88, -0.92), 0.07, timber_dk)
	m.beam(Vector3(-0.92, 1.22, -0.92), Vector3(-0.92, 1.88, -0.92), 0.06, timber)
	m.beam(Vector3(0.92, 1.22, -0.92), Vector3(0.92, 1.88, -0.92), 0.06, timber)
	i = 0
	while i < 20:
		z = -0.90 + float(i) * 0.094
		plank_y = -0.054
		if i % 2 == 0:
			m.box(Vector3(0.0, plank_y, z), Vector3(3.72, 0.028, 0.086), plank)
		else:
			m.box(Vector3(0.0, plank_y - 0.002, z), Vector3(3.70, 0.026, 0.084), plank_b)
		i += 1
	m.box(Vector3(0.0, -0.072, 0.0), Vector3(3.80, 0.016, 1.88), timber_dk)
	i = 0
	while i < 12:
		y = 0.04 + float(i) * 0.096
		x = -1.84 + float(i % 2) * 0.02
		if i % 3 == 0:
			m.box(Vector3(x, y, -0.978), Vector3(3.62, 0.088, 0.028), plank)
		elif i % 3 == 1:
			m.box(Vector3(x, y, -0.982), Vector3(3.60, 0.086, 0.026), plank_b)
		else:
			m.box(Vector3(x, y, -0.974), Vector3(3.58, 0.084, 0.024), plank_c)
		i += 1
	i = 0
	while i < 4:
		y = 1.92 + float(i) * 0.058
		m.box(Vector3(0.0, y, -0.976), Vector3(3.60, 0.050, 0.026), plank_b)
		i += 1
	m.box(Vector3(-1.42, 1.55, -0.978), Vector3(0.92, 0.58, 0.028), plank)
	m.box(Vector3(1.42, 1.55, -0.978), Vector3(0.92, 0.58, 0.028), plank_c)
	m.box(Vector3(0.0, 1.22, -0.968), Vector3(1.88, 0.04, 0.036), timber)
	m.box(Vector3(0.0, 1.88, -0.968), Vector3(1.88, 0.04, 0.036), timber)
	m.box(Vector3(-0.94, 1.55, -0.968), Vector3(0.04, 0.62, 0.036), timber)
	m.box(Vector3(0.94, 1.55, -0.968), Vector3(0.04, 0.62, 0.036), timber)
	m.box(Vector3(0.0, 1.55, -0.990), Vector3(1.80, 0.56, 0.008), "1A1814")
	side = -1.0
	while side < 1.5:
		i = 0
		while i < 18:
			y = 0.06 + float(i) * 0.112
			z = -0.02 + float(i % 2) * 0.012
			if i % 2 == 0:
				m.box(Vector3(side * 1.978, y, z), Vector3(0.028, 0.104, 1.72), plank)
			else:
				m.box(Vector3(side * 1.982, y, z), Vector3(0.026, 0.100, 1.70), plank_b)
			i += 1
		side += 2.0
	m.beam(Vector3(-1.92, 2.16, 0.0), Vector3(1.92, 2.16, 0.0), 0.07, timber)
	m.beam(Vector3(0.0, 2.16, -0.92), Vector3(0.0, 2.52, 0.0), 0.07, timber_dk)
	m.beam(Vector3(0.0, 2.52, 0.0), Vector3(0.0, 2.16, 0.92), 0.07, timber_dk)
	m.beam(Vector3(-1.92, 2.16, -0.92), Vector3(-1.92, 2.50, 0.0), 0.06, timber)
	m.beam(Vector3(-1.92, 2.50, 0.0), Vector3(-1.92, 2.16, 0.92), 0.06, timber)
	m.beam(Vector3(1.92, 2.16, -0.92), Vector3(1.92, 2.50, 0.0), 0.06, timber)
	m.beam(Vector3(1.92, 2.50, 0.0), Vector3(1.92, 2.16, 0.92), 0.06, timber)
	m.beam(Vector3(-2.08, 2.52, 0.0), Vector3(2.08, 2.52, 0.0), 0.08, timber_dk)
	i = 0
	while i < 9:
		roof_t = float(i) / 8.0
		z = -1.08 + roof_t * 1.08
		y = 2.18 + roof_t * 0.36
		k = 0
		while k < 11:
			shingle_x = -1.90 + float(k) * 0.38
			if (i + k) % 2 == 0:
				m.box(Vector3(shingle_x, y, z), Vector3(0.36, 0.022, 0.16), roof_a)
			else:
				m.box(Vector3(shingle_x, y + 0.004, z), Vector3(0.34, 0.020, 0.15), roof_b)
			k += 1
		i += 1
	i = 0
	while i < 9:
		roof_t = float(i) / 8.0
		z = 1.08 - roof_t * 1.08
		y = 2.18 + roof_t * 0.36
		k = 0
		while k < 11:
			shingle_x = -1.90 + float(k) * 0.38
			if (i + k) % 2 == 0:
				m.box(Vector3(shingle_x, y, z), Vector3(0.36, 0.022, 0.16), roof_b)
			else:
				m.box(Vector3(shingle_x, y + 0.004, z), Vector3(0.34, 0.020, 0.15), roof_a)
			k += 1
		i += 1
	m.tri(Vector3(-2.02, 2.16, -1.10), Vector3(-2.02, 2.16, 1.10), Vector3(-2.02, 2.54, 0.0), plank_b)
	m.tri(Vector3(2.02, 2.16, -1.10), Vector3(2.02, 2.54, 0.0), Vector3(2.02, 2.16, 1.10), plank)
	m.box(Vector3(0.0, 2.545, 0.0), Vector3(4.16, 0.04, 0.10), timber_dk)
	m.beam(Vector3(-1.70, 2.10, 0.92), Vector3(-1.70, 1.55, 0.92), 0.05, timber)
	m.beam(Vector3(1.70, 2.10, 0.92), Vector3(1.70, 1.55, 0.92), 0.05, timber)
	m.beam(Vector3(-1.70, 1.55, 0.92), Vector3(1.70, 1.55, 0.92), 0.05, timber)
	i = 0
	while i < 8:
		nail_x = -1.60 + float(i) * 0.46
		m.box(Vector3(nail_x, 0.48, -0.996), Vector3(0.016, 0.016, 0.010), "3A3428")
		m.box(Vector3(nail_x, 1.08, -0.996), Vector3(0.016, 0.016, 0.010), "3A3428")
		m.box(Vector3(nail_x, 2.00, -0.996), Vector3(0.016, 0.016, 0.010), "3A3428")
		i += 1
	i = 0
	while i < 6:
		moss_x = -1.50 + float(i) * 0.60
		m.box(Vector3(moss_x, 0.10, -1.00), Vector3(0.18, 0.04, 0.04), "3E5A28")
		m.box(Vector3(-2.00, 0.12, -0.60 + float(i) * 0.24), Vector3(0.04, 0.05, 0.12), "3A5426")
		i += 1
	m.cone(Vector3(-2.10, 0.02, -1.05), Vector3(-2.08, 0.14, -1.04), 0.018, 0.004, "3E5A28", 5)
	m.cone(Vector3(2.12, 0.02, -1.02), Vector3(2.10, 0.13, -1.00), 0.016, 0.003, "456830", 5)
	m.cone(Vector3(-2.08, 0.02, 1.06), Vector3(-2.06, 0.12, 1.08), 0.015, 0.003, "3A5A2A", 5)
	m.cone(Vector3(2.10, 0.02, 1.04), Vector3(2.12, 0.11, 1.06), 0.014, 0.003, "4A6A32", 5)
	m.box(Vector3(-2.14, 0.03, 0.20), Vector3(0.10, 0.05, 0.08), "6A6254")
	m.box(Vector3(2.16, 0.028, -0.30), Vector3(0.09, 0.046, 0.07), "5E584C")
	m.box(Vector3(0.40, 0.024, 1.12), Vector3(0.12, 0.04, 0.08), "6A6254")
	m.box(Vector3(-0.50, 0.022, -1.12), Vector3(0.10, 0.036, 0.07), "5A5448")
	m.beam(Vector3(-1.92, 0.22, -0.92), Vector3(-1.70, 0.22, -0.70), 0.04, timber_dk)
	m.beam(Vector3(1.92, 0.22, -0.92), Vector3(1.70, 0.22, -0.70), 0.04, timber_dk)
	m.box(Vector3(0.0, 1.55, -0.958), Vector3(1.76, 0.012, 0.018), "2A241C")
	m.rod(Vector3(-0.88, 1.26, -0.95), Vector3(-0.88, 1.84, -0.95), 0.012, timber, 6)
	m.rod(Vector3(0.88, 1.26, -0.95), Vector3(0.88, 1.84, -0.95), 0.012, timber, 6)
