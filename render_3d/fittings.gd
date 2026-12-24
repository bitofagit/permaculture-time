extends RefCounted
const Joinery:=preload("res://render_3d/joinery.gd")

static func fit(m:Joinery, kind: int, p: Vector3) -> void:
	if kind == 0:
		_range_oven(m, p)
	elif kind == 1:
		_rolltop_desk(m, p)
	elif kind == 2:
		_potting_bench(m, p)
	elif kind == 3:
		_workbench(m, p)
	elif kind == 4:
		_sofa(m, p)
	elif kind == 5:
		_wardrobe(m, p)
	elif kind == 6:
		_milking_stand(m, p)
	elif kind == 7:
		_sideboard(m, p)
	elif kind == 8:
		_bed(m, p)
	elif kind == 9:
		_bookcase(m, p)

static func _at(p: Vector3, x: float, y: float, z: float) -> Vector3:
	return Vector3(p.x + x, p.y + y, p.z + z)

static func _leg4(m:Joinery, p: Vector3, hx: float, hz: float, h: float, w: float, col: String) -> void:
	m.box(_at(p, -hx, h * 0.5, -hz), Vector3(w, h, w), col)
	m.box(_at(p, hx, h * 0.5, -hz), Vector3(w, h, w), col)
	m.box(_at(p, -hx, h * 0.5, hz), Vector3(w, h, w), col)
	m.box(_at(p, hx, h * 0.5, hz), Vector3(w, h, w), col)

static func _knob(m:Joinery, c: Vector3, col: String) -> void:
	m.box(c, Vector3(0.028, 0.028, 0.022), col)

static func _book(m:Joinery, c: Vector3, w: float, h: float, d: float, col: String) -> void:
	m.box(c, Vector3(w, h, d), col)

static func _range_oven(m:Joinery, p: Vector3) -> void:
	var enamel: String = "B42318"
	var enamel_dk: String = "7A160F"
	var enamel_hi: String = "D44532"
	var iron: String = "2A2420"
	var iron_hi: String = "3D342C"
	var brass: String = "C9A227"
	var brass_dk: String = "8C7018"
	var cream: String = "F0E2C4"
	var steel: String = "C8CDD2"
	var steel_hi: String = "EEF2F5"
	var soot: String = "1A1614"
	m.box(_at(p, -0.52, 0.04, -0.28), Vector3(0.08, 0.08, 0.08), iron)
	m.box(_at(p, 0.52, 0.04, -0.28), Vector3(0.08, 0.08, 0.08), iron)
	m.box(_at(p, -0.52, 0.04, 0.28), Vector3(0.08, 0.08, 0.08), iron)
	m.box(_at(p, 0.52, 0.04, 0.28), Vector3(0.08, 0.08, 0.08), iron)
	m.box(_at(p, 0.0, 0.10, 0.0), Vector3(1.22, 0.08, 0.70), enamel_dk)
	m.box(_at(p, 0.0, 0.48, 0.0), Vector3(1.18, 0.68, 0.66), enamel)
	m.box(_at(p, -0.58, 0.48, 0.0), Vector3(0.04, 0.66, 0.64), enamel_dk)
	m.box(_at(p, 0.58, 0.48, 0.0), Vector3(0.04, 0.66, 0.64), enamel_dk)
	m.box(_at(p, 0.0, 0.48, -0.32), Vector3(1.16, 0.66, 0.04), enamel_dk)
	m.box(_at(p, 0.0, 0.22, 0.34), Vector3(1.10, 0.16, 0.04), enamel_hi)
	m.box(_at(p, 0.0, 0.22, 0.365), Vector3(0.18, 0.03, 0.03), brass)
	m.box(_at(p, 0.0, 0.50, 0.345), Vector3(0.72, 0.42, 0.05), enamel_dk)
	m.box(_at(p, 0.0, 0.50, 0.372), Vector3(0.62, 0.32, 0.02), iron)
	m.box(_at(p, 0.0, 0.50, 0.384), Vector3(0.50, 0.22, 0.012), "4A6A72")
	m.box(_at(p, 0.0, 0.50, 0.392), Vector3(0.42, 0.16, 0.008), "7AA0A8")
	m.rod(_at(p, -0.28, 0.68, 0.40), _at(p, 0.28, 0.68, 0.40), 0.016, brass, 8)
	m.box(_at(p, -0.30, 0.68, 0.40), Vector3(0.04, 0.05, 0.04), brass_dk)
	m.box(_at(p, 0.30, 0.68, 0.40), Vector3(0.04, 0.05, 0.04), brass_dk)
	m.box(_at(p, -0.34, 0.50, 0.40), Vector3(0.03, 0.08, 0.03), brass)
	m.box(_at(p, 0.34, 0.50, 0.40), Vector3(0.03, 0.08, 0.03), brass)
	m.box(_at(p, 0.0, 0.78, 0.345), Vector3(1.08, 0.08, 0.04), enamel_hi)
	m.box(_at(p, -0.36, 0.78, 0.372), Vector3(0.07, 0.07, 0.03), iron)
	m.box(_at(p, -0.12, 0.78, 0.372), Vector3(0.07, 0.07, 0.03), iron)
	m.box(_at(p, 0.12, 0.78, 0.372), Vector3(0.07, 0.07, 0.03), iron)
	m.box(_at(p, 0.36, 0.78, 0.372), Vector3(0.07, 0.07, 0.03), iron)
	m.box(_at(p, -0.36, 0.78, 0.390), Vector3(0.03, 0.03, 0.02), brass)
	m.box(_at(p, -0.12, 0.78, 0.390), Vector3(0.03, 0.03, 0.02), brass)
	m.box(_at(p, 0.12, 0.78, 0.390), Vector3(0.03, 0.03, 0.02), brass)
	m.box(_at(p, 0.36, 0.78, 0.390), Vector3(0.03, 0.03, 0.02), brass)
	m.box(_at(p, 0.0, 0.84, 0.0), Vector3(1.22, 0.06, 0.70), iron)
	m.box(_at(p, 0.0, 0.875, 0.0), Vector3(1.16, 0.02, 0.64), iron_hi)
	m.box(_at(p, -0.32, 0.89, -0.12), Vector3(0.28, 0.018, 0.28), soot)
	m.box(_at(p, 0.32, 0.89, -0.12), Vector3(0.28, 0.018, 0.28), soot)
	m.box(_at(p, -0.32, 0.89, 0.16), Vector3(0.22, 0.018, 0.22), soot)
	m.box(_at(p, 0.32, 0.89, 0.16), Vector3(0.22, 0.018, 0.22), soot)
	m.box(_at(p, -0.32, 0.898, -0.12), Vector3(0.18, 0.01, 0.18), iron)
	m.box(_at(p, 0.32, 0.898, -0.12), Vector3(0.18, 0.01, 0.18), iron)
	m.box(_at(p, -0.32, 0.898, 0.16), Vector3(0.14, 0.01, 0.14), iron)
	m.box(_at(p, 0.32, 0.898, 0.16), Vector3(0.14, 0.01, 0.14), iron)
	m.box(_at(p, 0.0, 1.02, -0.30), Vector3(1.18, 0.32, 0.05), enamel)
	m.box(_at(p, 0.0, 1.02, -0.272), Vector3(1.10, 0.26, 0.012), enamel_hi)
	m.box(_at(p, 0.0, 1.20, -0.30), Vector3(1.22, 0.04, 0.08), brass)
	m.rod(_at(p, 0.0, 1.18, -0.30), _at(p, 0.0, 1.62, -0.30), 0.055, iron, 8)
	m.rod(_at(p, 0.0, 1.18, -0.30), _at(p, 0.0, 1.24, -0.30), 0.07, brass_dk, 8)
	m.cone(_at(p, 0.0, 1.62, -0.30), _at(p, 0.0, 1.70, -0.30), 0.07, 0.09, iron, 8)
	m.box(_at(p, 0.0, 1.71, -0.30), Vector3(0.16, 0.02, 0.16), brass)
	m.box(_at(p, 0.0, 0.50, 0.40), Vector3(0.22, 0.05, 0.012), cream)
	m.box(_at(p, -0.56, 0.84, 0.32), Vector3(0.05, 0.03, 0.05), brass)
	m.box(_at(p, 0.56, 0.84, 0.32), Vector3(0.05, 0.03, 0.05), brass)
	m.box(_at(p, -0.56, 0.84, -0.32), Vector3(0.05, 0.03, 0.05), brass)
	m.box(_at(p, 0.56, 0.84, -0.32), Vector3(0.05, 0.03, 0.05), brass)
	m.cone(_at(p, 0.30, 0.90, 0.16), _at(p, 0.30, 1.06, 0.16), 0.09, 0.075, steel, 10)
	m.cone(_at(p, 0.30, 1.06, 0.16), _at(p, 0.30, 1.12, 0.16), 0.075, 0.05, steel_hi, 10)
	m.box(_at(p, 0.30, 1.13, 0.16), Vector3(0.11, 0.02, 0.11), steel)
	m.box(_at(p, 0.30, 1.15, 0.16), Vector3(0.03, 0.03, 0.03), brass)
	m.rod(_at(p, 0.38, 1.02, 0.16), _at(p, 0.48, 1.08, 0.16), 0.012, steel_hi, 6)
	m.cone(_at(p, 0.48, 1.08, 0.16), _at(p, 0.52, 1.10, 0.16), 0.014, 0.008, steel, 6)
	m.rod(_at(p, 0.22, 1.10, 0.16), _at(p, 0.22, 1.20, 0.16), 0.01, brass, 6)
	m.rod(_at(p, 0.22, 1.20, 0.16), _at(p, 0.38, 1.20, 0.16), 0.01, brass, 6)
	m.rod(_at(p, 0.38, 1.20, 0.16), _at(p, 0.38, 1.10, 0.16), 0.01, brass, 6)
	m.box(_at(p, 0.30, 1.00, 0.22), Vector3(0.04, 0.08, 0.02), steel_hi)
	m.box(_at(p, 0.0, 0.14, 0.34), Vector3(0.40, 0.03, 0.02), brass_dk)

static func _rolltop_desk(m:Joinery, p: Vector3) -> void:
	var oak: String = "8B5A2B"
	var oak_dk: String = "5C3A1A"
	var oak_hi: String = "A6743E"
	var oak_lt: String = "C49258"
	var brass: String = "C9A227"
	var brass_dk: String = "8C7018"
	var paper: String = "F3E6C4"
	var paper_old: String = "E2D0A0"
	var ink: String = "2A241C"
	var green: String = "1F6B3A"
	var green_hi: String = "2E8A4C"
	var green_dk: String = "144828"
	var cream: String = "F7F0DC"
	var red_wax: String = "8B1E1E"
	_leg4(m, p, 0.72, 0.32, 0.62, 0.07, oak_dk)
	m.box(_at(p, 0.0, 0.64, 0.0), Vector3(1.62, 0.08, 0.72), oak)
	m.box(_at(p, 0.0, 0.70, 0.02), Vector3(1.56, 0.04, 0.68), oak_hi)
	m.box(_at(p, -0.74, 0.40, 0.0), Vector3(0.08, 0.44, 0.66), oak)
	m.box(_at(p, 0.74, 0.40, 0.0), Vector3(0.08, 0.44, 0.66), oak)
	m.box(_at(p, -0.48, 0.40, 0.32), Vector3(0.42, 0.36, 0.04), oak_lt)
	m.box(_at(p, 0.48, 0.40, 0.32), Vector3(0.42, 0.36, 0.04), oak_lt)
	m.box(_at(p, 0.0, 0.28, 0.32), Vector3(0.46, 0.14, 0.04), oak_lt)
	m.box(_at(p, 0.0, 0.50, 0.32), Vector3(0.46, 0.14, 0.04), oak_lt)
	_knob(m, _at(p, -0.48, 0.40, 0.35), brass)
	_knob(m, _at(p, 0.48, 0.40, 0.35), brass)
	_knob(m, _at(p, 0.0, 0.28, 0.35), brass)
	_knob(m, _at(p, 0.0, 0.50, 0.35), brass)
	m.box(_at(p, 0.0, 0.40, -0.32), Vector3(1.50, 0.44, 0.04), oak_dk)
	m.box(_at(p, -0.78, 1.02, -0.02), Vector3(0.06, 0.64, 0.62), oak)
	m.box(_at(p, 0.78, 1.02, -0.02), Vector3(0.06, 0.64, 0.62), oak)
	m.box(_at(p, 0.0, 1.34, -0.28), Vector3(1.56, 0.08, 0.10), oak_dk)
	m.box(_at(p, 0.0, 1.30, -0.18), Vector3(1.48, 0.04, 0.08), oak_hi)
	m.box(_at(p, 0.0, 1.24, -0.10), Vector3(1.46, 0.035, 0.07), oak)
	m.box(_at(p, 0.0, 1.18, -0.02), Vector3(1.46, 0.035, 0.07), oak_lt)
	m.box(_at(p, 0.0, 1.12, 0.05), Vector3(1.46, 0.035, 0.07), oak)
	m.box(_at(p, 0.0, 1.06, 0.11), Vector3(1.46, 0.035, 0.07), oak_lt)
	m.box(_at(p, 0.0, 1.00, 0.16), Vector3(1.46, 0.035, 0.07), oak)
	m.box(_at(p, 0.0, 0.94, 0.20), Vector3(1.46, 0.035, 0.07), oak_lt)
	m.box(_at(p, 0.0, 0.88, 0.23), Vector3(1.46, 0.04, 0.06), oak_hi)
	m.box(_at(p, 0.0, 0.84, 0.26), Vector3(1.40, 0.05, 0.04), oak_dk)
	m.rod(_at(p, -0.16, 0.86, 0.29), _at(p, 0.16, 0.86, 0.29), 0.012, brass, 8)
	m.box(_at(p, 0.0, 1.10, -0.30), Vector3(1.48, 0.44, 0.04), oak_dk)
	m.box(_at(p, -0.36, 1.10, -0.22), Vector3(0.03, 0.36, 0.16), oak)
	m.box(_at(p, 0.0, 1.10, -0.22), Vector3(0.03, 0.36, 0.16), oak)
	m.box(_at(p, 0.36, 1.10, -0.22), Vector3(0.03, 0.36, 0.16), oak)
	m.box(_at(p, 0.0, 1.10, -0.22), Vector3(1.40, 0.03, 0.16), oak_hi)
	m.box(_at(p, -0.54, 1.00, -0.20), Vector3(0.28, 0.16, 0.12), paper)
	m.box(_at(p, -0.54, 1.10, -0.20), Vector3(0.26, 0.04, 0.11), paper_old)
	m.box(_at(p, -0.18, 1.00, -0.20), Vector3(0.28, 0.18, 0.12), paper_old)
	m.box(_at(p, 0.18, 1.00, -0.20), Vector3(0.28, 0.14, 0.12), paper)
	m.box(_at(p, 0.54, 1.00, -0.20), Vector3(0.28, 0.20, 0.12), paper_old)
	m.box(_at(p, -0.42, 0.74, 0.10), Vector3(0.28, 0.03, 0.20), paper)
	m.box(_at(p, -0.40, 0.77, 0.10), Vector3(0.26, 0.025, 0.18), paper_old)
	m.box(_at(p, -0.38, 0.795, 0.11), Vector3(0.24, 0.02, 0.17), paper)
	m.box(_at(p, -0.36, 0.815, 0.10), Vector3(0.22, 0.018, 0.16), cream)
	m.box(_at(p, -0.34, 0.832, 0.12), Vector3(0.20, 0.016, 0.14), paper_old)
	m.box(_at(p, 0.10, 0.735, 0.08), Vector3(0.22, 0.02, 0.16), paper)
	m.box(_at(p, 0.12, 0.755, 0.09), Vector3(0.20, 0.018, 0.14), paper_old)
	m.box(_at(p, 0.14, 0.772, 0.08), Vector3(0.18, 0.016, 0.13), cream)
	m.box(_at(p, -0.08, 0.73, 0.18), Vector3(0.36, 0.012, 0.22), "3D5A3A")
	m.box(_at(p, -0.62, 0.74, -0.08), Vector3(0.06, 0.05, 0.06), ink)
	m.box(_at(p, -0.62, 0.78, -0.08), Vector3(0.03, 0.03, 0.03), brass)
	m.rod(_at(p, -0.58, 0.74, -0.04), _at(p, -0.50, 0.86, 0.04), 0.006, ink, 5)
	m.box(_at(p, -0.22, 0.735, 0.22), Vector3(0.04, 0.012, 0.04), red_wax)
	m.box(_at(p, 0.52, 0.74, -0.16), Vector3(0.14, 0.04, 0.14), brass_dk)
	m.rod(_at(p, 0.52, 0.76, -0.16), _at(p, 0.52, 1.08, -0.16), 0.014, brass, 8)
	m.box(_at(p, 0.52, 1.10, -0.16), Vector3(0.05, 0.04, 0.05), brass)
	m.cone(_at(p, 0.52, 1.08, -0.16), _at(p, 0.52, 1.22, -0.16), 0.16, 0.07, green, 10)
	m.cone(_at(p, 0.52, 1.09, -0.16), _at(p, 0.52, 1.20, -0.16), 0.14, 0.06, green_hi, 10)
	m.box(_at(p, 0.52, 1.08, -0.16), Vector3(0.30, 0.02, 0.30), green_dk)
	m.box(_at(p, 0.52, 1.23, -0.16), Vector3(0.04, 0.03, 0.04), brass)
	m.box(_at(p, 0.52, 1.06, -0.16), Vector3(0.08, 0.04, 0.08), cream)
	m.box(_at(p, -0.76, 0.70, 0.32), Vector3(0.04, 0.03, 0.04), brass)
	m.box(_at(p, 0.76, 0.70, 0.32), Vector3(0.04, 0.03, 0.04), brass)

static func _potting_bench(m:Joinery, p: Vector3) -> void:
	var pine: String = "B08958"
	var pine_dk: String = "7A5A32"
	var pine_hi: String = "C9A46A"
	var weathered: String = "8A7350"
	var soil: String = "3D2A1C"
	var soil_hi: String = "5A3E28"
	var clay: String = "B85A32"
	var clay_dk: String = "8A3E22"
	var leaf: String = "3F7A38"
	var leaf_hi: String = "5A9A48"
	var stem: String = "2F5A28"
	var glass: String = "A8D0CC"
	var glass_hi: String = "D4EEEA"
	var glass_dk: String = "6A9A96"
	var zinc: String = "8A9094"
	var twine: String = "C4A86A"
	var paper: String = "E8D8A8"
	_leg4(m, p, 0.78, 0.34, 0.78, 0.07, pine_dk)
	m.box(_at(p, 0.0, 0.80, 0.0), Vector3(1.72, 0.06, 0.78), pine)
	m.box(_at(p, 0.0, 0.84, 0.0), Vector3(1.68, 0.03, 0.74), pine_hi)
	m.box(_at(p, 0.0, 0.36, 0.0), Vector3(1.56, 0.04, 0.64), weathered)
	m.box(_at(p, 0.0, 1.08, -0.36), Vector3(1.70, 0.50, 0.05), pine_dk)
	m.box(_at(p, 0.0, 1.34, -0.36), Vector3(1.72, 0.04, 0.08), pine)
	m.box(_at(p, -0.50, 0.38, 0.0), Vector3(0.22, 0.16, 0.22), clay)
	m.box(_at(p, -0.50, 0.47, 0.0), Vector3(0.18, 0.04, 0.18), soil)
	m.box(_at(p, -0.22, 0.38, 0.08), Vector3(0.18, 0.14, 0.18), clay_dk)
	m.box(_at(p, -0.22, 0.46, 0.08), Vector3(0.14, 0.03, 0.14), soil_hi)
	m.box(_at(p, 0.08, 0.38, -0.06), Vector3(0.20, 0.15, 0.20), clay)
	m.box(_at(p, 0.08, 0.465, -0.06), Vector3(0.16, 0.03, 0.16), soil)
	m.rod(_at(p, -0.50, 0.49, 0.0), _at(p, -0.50, 0.62, 0.0), 0.008, stem, 5)
	m.box(_at(p, -0.50, 0.64, 0.0), Vector3(0.08, 0.03, 0.06), leaf)
	m.box(_at(p, -0.46, 0.62, 0.02), Vector3(0.06, 0.02, 0.05), leaf_hi)
	m.rod(_at(p, -0.22, 0.48, 0.08), _at(p, -0.22, 0.58, 0.08), 0.007, stem, 5)
	m.box(_at(p, -0.22, 0.60, 0.08), Vector3(0.07, 0.025, 0.05), leaf_hi)
	m.rod(_at(p, 0.08, 0.48, -0.06), _at(p, 0.08, 0.60, -0.06), 0.007, stem, 5)
	m.box(_at(p, 0.08, 0.62, -0.06), Vector3(0.08, 0.025, 0.06), leaf)
	m.box(_at(p, -0.48, 0.86, 0.10), Vector3(0.52, 0.04, 0.28), pine_dk)
	m.box(_at(p, -0.48, 0.89, 0.10), Vector3(0.48, 0.03, 0.24), soil)
	m.rod(_at(p, -0.64, 0.91, 0.04), _at(p, -0.64, 1.00, 0.04), 0.006, stem, 5)
	m.box(_at(p, -0.64, 1.02, 0.04), Vector3(0.05, 0.02, 0.04), leaf)
	m.rod(_at(p, -0.52, 0.91, 0.10), _at(p, -0.52, 1.02, 0.10), 0.006, stem, 5)
	m.box(_at(p, -0.52, 1.04, 0.10), Vector3(0.05, 0.02, 0.04), leaf_hi)
	m.rod(_at(p, -0.40, 0.91, 0.06), _at(p, -0.40, 0.99, 0.06), 0.006, stem, 5)
	m.box(_at(p, -0.40, 1.01, 0.06), Vector3(0.05, 0.02, 0.04), leaf)
	m.rod(_at(p, -0.32, 0.91, 0.14), _at(p, -0.32, 1.03, 0.14), 0.006, stem, 5)
	m.box(_at(p, -0.32, 1.05, 0.14), Vector3(0.05, 0.02, 0.04), leaf_hi)
	m.box(_at(p, 0.42, 0.86, 0.04), Vector3(0.36, 0.03, 0.32), glass_dk)
	m.box(_at(p, 0.42, 0.98, -0.10), Vector3(0.34, 0.22, 0.02), glass)
	m.box(_at(p, 0.42, 0.98, 0.18), Vector3(0.34, 0.22, 0.02), glass_hi)
	m.box(_at(p, 0.26, 0.98, 0.04), Vector3(0.02, 0.22, 0.30), glass)
	m.box(_at(p, 0.58, 0.98, 0.04), Vector3(0.02, 0.22, 0.30), glass_hi)
	m.cone(_at(p, 0.42, 1.08, 0.04), _at(p, 0.42, 1.22, 0.04), 0.18, 0.04, glass, 10)
	m.box(_at(p, 0.42, 1.23, 0.04), Vector3(0.05, 0.04, 0.05), glass_dk)
	m.box(_at(p, 0.42, 0.90, 0.04), Vector3(0.22, 0.04, 0.18), soil_hi)
	m.rod(_at(p, 0.36, 0.92, 0.04), _at(p, 0.36, 1.04, 0.04), 0.006, stem, 5)
	m.box(_at(p, 0.36, 1.06, 0.04), Vector3(0.06, 0.02, 0.04), leaf)
	m.rod(_at(p, 0.48, 0.92, 0.08), _at(p, 0.48, 1.02, 0.08), 0.006, stem, 5)
	m.box(_at(p, 0.48, 1.04, 0.08), Vector3(0.05, 0.02, 0.04), leaf_hi)
	m.box(_at(p, 0.70, 0.92, -0.18), Vector3(0.16, 0.14, 0.12), zinc)
	m.rod(_at(p, 0.78, 0.96, -0.18), _at(p, 0.90, 1.02, -0.10), 0.012, zinc, 6)
	m.cone(_at(p, 0.90, 1.02, -0.10), _at(p, 0.94, 1.04, -0.08), 0.018, 0.03, zinc, 6)
	m.rod(_at(p, 0.64, 1.00, -0.18), _at(p, 0.64, 1.08, -0.18), 0.01, zinc, 6)
	m.rod(_at(p, 0.64, 1.08, -0.18), _at(p, 0.76, 1.08, -0.18), 0.01, zinc, 6)
	m.rod(_at(p, 0.76, 1.08, -0.18), _at(p, 0.76, 1.00, -0.18), 0.01, zinc, 6)
	m.beam(_at(p, 0.18, 0.86, 0.28), _at(p, 0.34, 0.86, 0.32), 0.02, weathered)
	m.box(_at(p, 0.36, 0.86, 0.33), Vector3(0.06, 0.02, 0.04), zinc)
	m.box(_at(p, -0.10, 0.86, -0.22), Vector3(0.10, 0.02, 0.14), paper)
	m.box(_at(p, -0.10, 0.875, -0.22), Vector3(0.08, 0.01, 0.10), "C45A3A")
	m.box(_at(p, 0.62, 0.38, 0.16), Vector3(0.10, 0.08, 0.10), twine)
	m.box(_at(p, 0.62, 0.43, 0.16), Vector3(0.08, 0.03, 0.08), "A88848")
	m.box(_at(p, 0.40, 0.38, 0.18), Vector3(0.16, 0.12, 0.16), clay_dk)
	m.box(_at(p, 0.40, 0.45, 0.18), Vector3(0.12, 0.03, 0.12), soil)

static func _workbench(m:Joinery, p: Vector3) -> void:
	var oak: String = "7A542C"
	var oak_dk: String = "4E3418"
	var oak_hi: String = "9A6A38"
	var iron: String = "3A3834"
	var iron_hi: String = "5A5850"
	var steel: String = "A8AEB4"
	var wood: String = "C4A06A"
	var brass: String = "C9A227"
	var rust: String = "8A4A28"
	var saw_steel: String = "C0C6CC"
	_leg4(m, p, 0.78, 0.34, 0.82, 0.09, oak_dk)
	m.box(_at(p, 0.0, 0.84, 0.0), Vector3(1.76, 0.10, 0.80), oak)
	m.box(_at(p, 0.0, 0.90, 0.0), Vector3(1.72, 0.04, 0.76), oak_hi)
	m.box(_at(p, 0.0, 0.28, 0.0), Vector3(1.50, 0.05, 0.62), oak_dk)
	m.beam(_at(p, -0.78, 0.40, -0.34), _at(p, 0.78, 0.40, -0.34), 0.06, oak)
	m.beam(_at(p, -0.78, 0.40, 0.34), _at(p, 0.78, 0.40, 0.34), 0.06, oak)
	m.box(_at(p, 0.0, 1.18, -0.36), Vector3(1.70, 0.56, 0.04), oak_dk)
	m.box(_at(p, -0.50, 1.18, -0.33), Vector3(0.04, 0.04, 0.04), iron)
	m.box(_at(p, -0.20, 1.18, -0.33), Vector3(0.04, 0.04, 0.04), iron)
	m.box(_at(p, 0.10, 1.18, -0.33), Vector3(0.04, 0.04, 0.04), iron)
	m.box(_at(p, 0.40, 1.18, -0.33), Vector3(0.04, 0.04, 0.04), iron)
	m.box(_at(p, 0.70, 1.18, -0.33), Vector3(0.04, 0.04, 0.04), iron)
	m.box(_at(p, -0.62, 0.98, 0.38), Vector3(0.22, 0.16, 0.10), iron)
	m.box(_at(p, -0.62, 1.00, 0.44), Vector3(0.18, 0.12, 0.04), iron_hi)
	m.box(_at(p, -0.62, 1.00, 0.30), Vector3(0.16, 0.10, 0.06), iron)
	m.rod(_at(p, -0.62, 1.00, 0.48), _at(p, -0.62, 1.00, 0.58), 0.016, steel, 8)
	m.rod(_at(p, -0.74, 1.00, 0.58), _at(p, -0.50, 1.00, 0.58), 0.012, steel, 6)
	m.box(_at(p, -0.74, 1.00, 0.58), Vector3(0.03, 0.03, 0.03), brass)
	m.box(_at(p, -0.50, 1.00, 0.58), Vector3(0.03, 0.03, 0.03), brass)
	m.box(_at(p, -0.62, 0.90, 0.36), Vector3(0.10, 0.08, 0.08), iron)
	m.box(_at(p, 0.18, 0.94, 0.10), Vector3(0.10, 0.06, 0.06), iron)
	m.box(_at(p, 0.18, 0.94, 0.10), Vector3(0.12, 0.04, 0.04), iron_hi)
	m.rod(_at(p, 0.18, 0.94, 0.10), _at(p, 0.18, 0.94, 0.32), 0.012, wood, 6)
	m.box(_at(p, 0.18, 0.94, 0.34), Vector3(0.03, 0.03, 0.04), oak_dk)
	m.box(_at(p, 0.42, 0.93, -0.08), Vector3(0.46, 0.012, 0.08), saw_steel)
	m.box(_at(p, 0.18, 0.93, -0.08), Vector3(0.04, 0.02, 0.08), saw_steel)
	m.box(_at(p, 0.22, 0.925, -0.08), Vector3(0.02, 0.018, 0.08), saw_steel)
	m.box(_at(p, 0.26, 0.925, -0.08), Vector3(0.02, 0.018, 0.08), saw_steel)
	m.box(_at(p, 0.30, 0.925, -0.08), Vector3(0.02, 0.018, 0.08), saw_steel)
	m.box(_at(p, 0.68, 0.94, -0.08), Vector3(0.10, 0.05, 0.10), oak_hi)
	m.box(_at(p, 0.68, 0.94, -0.08), Vector3(0.04, 0.06, 0.04), oak_dk)
	m.box(_at(p, -0.20, 0.94, -0.16), Vector3(0.22, 0.05, 0.08), oak)
	m.box(_at(p, -0.08, 0.95, -0.16), Vector3(0.04, 0.04, 0.04), iron)
	m.rod(_at(p, -0.28, 0.93, 0.22), _at(p, -0.10, 0.93, 0.22), 0.01, wood, 6)
	m.box(_at(p, -0.08, 0.93, 0.22), Vector3(0.04, 0.012, 0.02), steel)
	m.box(_at(p, 0.50, 0.93, 0.22), Vector3(0.28, 0.04, 0.10), wood)
	m.box(_at(p, 0.50, 0.96, 0.22), Vector3(0.26, 0.02, 0.08), "D4B47A")
	m.box(_at(p, -0.40, 0.30, 0.10), Vector3(0.24, 0.08, 0.16), oak_hi)
	m.box(_at(p, 0.10, 0.30, -0.08), Vector3(0.18, 0.06, 0.12), wood)
	m.box(_at(p, 0.40, 0.30, 0.12), Vector3(0.14, 0.10, 0.14), rust)
	m.box(_at(p, -0.50, 1.32, -0.33), Vector3(0.18, 0.04, 0.03), steel)
	m.rod(_at(p, -0.20, 1.18, -0.33), _at(p, -0.20, 1.36, -0.33), 0.01, wood, 6)
	m.box(_at(p, -0.20, 1.38, -0.33), Vector3(0.05, 0.04, 0.03), iron)
	m.box(_at(p, 0.40, 1.30, -0.33), Vector3(0.12, 0.16, 0.02), saw_steel)
	m.box(_at(p, 0.40, 1.40, -0.33), Vector3(0.08, 0.05, 0.03), oak_hi)
	m.box(_at(p, 0.70, 1.28, -0.33), Vector3(0.10, 0.14, 0.03), oak)
	m.box(_at(p, 0.0, 0.90, 0.36), Vector3(1.60, 0.03, 0.04), oak_dk)
	m.box(_at(p, -0.70, 0.92, 0.20), Vector3(0.08, 0.02, 0.08), "C9B070")
	m.box(_at(p, 0.08, 0.92, 0.28), Vector3(0.06, 0.015, 0.05), "C9B070")
	m.box(_at(p, 0.62, 0.92, 0.08), Vector3(0.10, 0.02, 0.06), brass)

static func _sofa(m:Joinery, p: Vector3) -> void:
	var wood: String = "5C3A1A"
	var wood_hi: String = "7A4E24"
	var cloth: String = "8B3A3A"
	var cloth_dk: String = "6A2828"
	var cloth_hi: String = "A44A42"
	var ochre: String = "C4923A"
	var cream: String = "E8D4A8"
	var floral: String = "3F6A48"
	var brass: String = "C9A227"
	var nail: String = "B8860B"
	_leg4(m, p, 0.78, 0.32, 0.12, 0.07, wood)
	m.box(_at(p, -0.78, 0.08, 0.32), Vector3(0.05, 0.04, 0.05), brass)
	m.box(_at(p, 0.78, 0.08, 0.32), Vector3(0.05, 0.04, 0.05), brass)
	m.box(_at(p, 0.0, 0.18, 0.0), Vector3(1.78, 0.10, 0.78), wood)
	m.box(_at(p, 0.0, 0.30, 0.02), Vector3(1.62, 0.16, 0.68), cloth)
	m.box(_at(p, -0.40, 0.40, 0.04), Vector3(0.74, 0.10, 0.60), cloth_hi)
	m.box(_at(p, 0.40, 0.40, 0.04), Vector3(0.74, 0.10, 0.60), cloth_hi)
	m.box(_at(p, -0.40, 0.46, 0.04), Vector3(0.70, 0.04, 0.56), cloth)
	m.box(_at(p, 0.40, 0.46, 0.04), Vector3(0.70, 0.04, 0.56), cloth)
	m.box(_at(p, 0.0, 0.62, -0.28), Vector3(1.62, 0.52, 0.16), cloth_dk)
	m.box(_at(p, -0.40, 0.64, -0.20), Vector3(0.72, 0.42, 0.10), cloth)
	m.box(_at(p, 0.40, 0.64, -0.20), Vector3(0.72, 0.42, 0.10), cloth)
	m.box(_at(p, -0.40, 0.78, -0.18), Vector3(0.20, 0.16, 0.04), cloth_hi)
	m.box(_at(p, 0.40, 0.78, -0.18), Vector3(0.20, 0.16, 0.04), cloth_hi)
	m.box(_at(p, -0.40, 0.54, -0.18), Vector3(0.18, 0.12, 0.04), cloth_dk)
	m.box(_at(p, 0.40, 0.54, -0.18), Vector3(0.18, 0.12, 0.04), cloth_dk)
	m.box(_at(p, 0.0, 0.90, -0.28), Vector3(1.70, 0.10, 0.20), cloth_hi)
	m.box(_at(p, 0.0, 0.96, -0.28), Vector3(1.50, 0.04, 0.16), cloth)
	m.box(_at(p, -0.86, 0.48, 0.0), Vector3(0.16, 0.52, 0.76), cloth_dk)
	m.box(_at(p, 0.86, 0.48, 0.0), Vector3(0.16, 0.52, 0.76), cloth_dk)
	m.box(_at(p, -0.86, 0.76, 0.10), Vector3(0.18, 0.12, 0.50), cloth)
	m.box(_at(p, 0.86, 0.76, 0.10), Vector3(0.18, 0.12, 0.50), cloth)
	m.cone(_at(p, -0.86, 0.70, 0.32), _at(p, -0.86, 0.82, 0.32), 0.10, 0.08, cloth_hi, 8)
	m.cone(_at(p, 0.86, 0.70, 0.32), _at(p, 0.86, 0.82, 0.32), 0.10, 0.08, cloth_hi, 8)
	m.box(_at(p, -0.86, 0.22, 0.0), Vector3(0.14, 0.08, 0.72), wood_hi)
	m.box(_at(p, 0.86, 0.22, 0.0), Vector3(0.14, 0.08, 0.72), wood_hi)
	m.box(_at(p, -0.52, 0.52, -0.08), Vector3(0.28, 0.22, 0.10), ochre)
	m.box(_at(p, -0.52, 0.52, -0.02), Vector3(0.24, 0.18, 0.04), cream)
	m.box(_at(p, 0.50, 0.52, -0.06), Vector3(0.26, 0.20, 0.10), floral)
	m.box(_at(p, 0.50, 0.52, 0.0), Vector3(0.22, 0.16, 0.04), cream)
	m.box(_at(p, 0.10, 0.48, 0.18), Vector3(0.50, 0.04, 0.36), ochre)
	m.box(_at(p, 0.10, 0.50, 0.18), Vector3(0.46, 0.02, 0.32), "D4A84A")
	m.box(_at(p, -0.70, 0.48, 0.36), Vector3(0.03, 0.03, 0.02), nail)
	m.box(_at(p, -0.40, 0.48, 0.36), Vector3(0.03, 0.03, 0.02), nail)
	m.box(_at(p, -0.10, 0.48, 0.36), Vector3(0.03, 0.03, 0.02), nail)
	m.box(_at(p, 0.20, 0.48, 0.36), Vector3(0.03, 0.03, 0.02), nail)
	m.box(_at(p, 0.50, 0.48, 0.36), Vector3(0.03, 0.03, 0.02), nail)
	m.box(_at(p, 0.70, 0.48, 0.36), Vector3(0.03, 0.03, 0.02), nail)
	m.box(_at(p, -0.70, 0.88, -0.18), Vector3(0.03, 0.03, 0.02), nail)
	m.box(_at(p, -0.35, 0.88, -0.18), Vector3(0.03, 0.03, 0.02), nail)
	m.box(_at(p, 0.0, 0.88, -0.18), Vector3(0.03, 0.03, 0.02), nail)
	m.box(_at(p, 0.35, 0.88, -0.18), Vector3(0.03, 0.03, 0.02), nail)
	m.box(_at(p, 0.70, 0.88, -0.18), Vector3(0.03, 0.03, 0.02), nail)
	m.box(_at(p, 0.0, 0.24, 0.38), Vector3(1.60, 0.04, 0.04), wood)
	m.box(_at(p, -0.20, 0.46, 0.10), Vector3(0.08, 0.02, 0.08), cloth_dk)

static func _wardrobe(m:Joinery, p: Vector3) -> void:
	var walnut: String = "5A3218"
	var walnut_dk: String = "3A2010"
	var walnut_hi: String = "7A4A28"
	var walnut_lt: String = "8C5A34"
	var brass: String = "C9A227"
	var brass_dk: String = "8C7018"
	var mirror: String = "B8C8D0"
	var mirror_hi: String = "E4EEF2"
	var mirror_dk: String = "7A8A94"
	var cream: String = "E8D8B0"
	m.box(_at(p, -0.62, 0.05, -0.22), Vector3(0.10, 0.10, 0.10), walnut_dk)
	m.box(_at(p, 0.62, 0.05, -0.22), Vector3(0.10, 0.10, 0.10), walnut_dk)
	m.box(_at(p, -0.62, 0.05, 0.22), Vector3(0.10, 0.10, 0.10), walnut_dk)
	m.box(_at(p, 0.62, 0.05, 0.22), Vector3(0.10, 0.10, 0.10), walnut_dk)
	m.box(_at(p, -0.62, 0.10, -0.22), Vector3(0.06, 0.04, 0.06), brass_dk)
	m.box(_at(p, 0.62, 0.10, -0.22), Vector3(0.06, 0.04, 0.06), brass_dk)
	m.box(_at(p, -0.62, 0.10, 0.22), Vector3(0.06, 0.04, 0.06), brass_dk)
	m.box(_at(p, 0.62, 0.10, 0.22), Vector3(0.06, 0.04, 0.06), brass_dk)
	m.box(_at(p, 0.0, 1.00, 0.0), Vector3(1.40, 1.80, 0.58), walnut)
	m.box(_at(p, -0.68, 1.00, 0.0), Vector3(0.06, 1.78, 0.56), walnut_dk)
	m.box(_at(p, 0.68, 1.00, 0.0), Vector3(0.06, 1.78, 0.56), walnut_dk)
	m.box(_at(p, 0.0, 1.00, -0.28), Vector3(1.36, 1.76, 0.04), walnut_dk)
	m.box(_at(p, -0.34, 1.00, 0.30), Vector3(0.64, 1.68, 0.04), walnut_hi)
	m.box(_at(p, 0.34, 1.00, 0.30), Vector3(0.64, 1.68, 0.04), walnut_hi)
	m.box(_at(p, -0.34, 1.00, 0.325), Vector3(0.50, 1.50, 0.015), walnut_lt)
	m.box(_at(p, 0.34, 1.00, 0.325), Vector3(0.50, 1.50, 0.015), walnut_lt)
	m.box(_at(p, -0.34, 1.42, 0.335), Vector3(0.42, 0.70, 0.012), walnut)
	m.box(_at(p, -0.34, 0.58, 0.335), Vector3(0.42, 0.70, 0.012), walnut)
	m.box(_at(p, 0.0, 1.00, 0.33), Vector3(0.04, 1.70, 0.03), walnut_dk)
	m.box(_at(p, 0.34, 1.28, 0.338), Vector3(0.40, 0.78, 0.02), brass)
	m.box(_at(p, 0.34, 1.28, 0.350), Vector3(0.34, 0.72, 0.012), mirror_dk)
	m.box(_at(p, 0.34, 1.28, 0.358), Vector3(0.30, 0.68, 0.008), mirror)
	m.box(_at(p, 0.28, 1.42, 0.364), Vector3(0.10, 0.28, 0.004), mirror_hi)
	m.box(_at(p, 0.40, 1.16, 0.364), Vector3(0.08, 0.18, 0.004), mirror_hi)
	m.box(_at(p, 0.34, 0.58, 0.335), Vector3(0.42, 0.52, 0.012), walnut)
	m.box(_at(p, -0.08, 1.00, 0.35), Vector3(0.03, 0.10, 0.03), brass)
	m.box(_at(p, 0.08, 1.00, 0.35), Vector3(0.03, 0.10, 0.03), brass)
	m.box(_at(p, -0.08, 1.00, 0.368), Vector3(0.04, 0.04, 0.02), brass_dk)
	m.box(_at(p, 0.08, 1.00, 0.368), Vector3(0.04, 0.04, 0.02), brass_dk)
	m.box(_at(p, -0.66, 1.70, 0.30), Vector3(0.04, 0.08, 0.03), brass)
	m.box(_at(p, -0.66, 0.30, 0.30), Vector3(0.04, 0.08, 0.03), brass)
	m.box(_at(p, 0.66, 1.70, 0.30), Vector3(0.04, 0.08, 0.03), brass)
	m.box(_at(p, 0.66, 0.30, 0.30), Vector3(0.04, 0.08, 0.03), brass)
	m.box(_at(p, 0.0, 1.92, 0.0), Vector3(1.48, 0.08, 0.64), walnut_dk)
	m.box(_at(p, 0.0, 1.98, 0.0), Vector3(1.52, 0.05, 0.68), walnut)
	m.box(_at(p, 0.0, 2.03, 0.0), Vector3(1.40, 0.05, 0.56), walnut_hi)
	m.box(_at(p, 0.0, 2.08, 0.0), Vector3(0.18, 0.06, 0.10), brass)
	m.box(_at(p, -0.50, 2.04, 0.28), Vector3(0.08, 0.04, 0.04), brass_dk)
	m.box(_at(p, 0.50, 2.04, 0.28), Vector3(0.08, 0.04, 0.04), brass_dk)
	m.box(_at(p, 0.0, 0.14, 0.0), Vector3(1.42, 0.08, 0.60), walnut_dk)
	m.box(_at(p, 0.0, 1.88, 0.30), Vector3(1.28, 0.04, 0.03), brass)
	m.box(_at(p, 0.0, 0.20, 0.30), Vector3(1.28, 0.03, 0.03), brass_dk)
	m.box(_at(p, -0.34, 1.00, 0.34), Vector3(0.02, 1.48, 0.01), walnut_dk)
	m.box(_at(p, 0.0, 1.86, 0.0), Vector3(1.20, 0.03, 0.40), cream)
	m.box(_at(p, 0.34, 1.70, 0.34), Vector3(0.36, 0.03, 0.02), brass)

static func _milking_stand(m:Joinery, p: Vector3) -> void:
	var wood: String = "8A7358"
	var wood_dk: String = "5C4A34"
	var wood_hi: String = "A89070"
	var grey: String = "7A7468"
	var grey_dk: String = "5A564C"
	var iron: String = "3A3834"
	var brass: String = "B8962A"
	var brass_dk: String = "7A6418"
	var bell: String = "C4A03A"
	var bell_hi: String = "E0C060"
	var leather: String = "6A3E22"
	var zinc: String = "8A9094"
	var milk: String = "F0E8D0"
	var straw: String = "C4B070"
	m.box(_at(p, -0.70, 0.28, -0.28), Vector3(0.08, 0.56, 0.08), wood_dk)
	m.box(_at(p, 0.70, 0.28, -0.28), Vector3(0.08, 0.56, 0.08), wood_dk)
	m.box(_at(p, -0.70, 0.28, 0.28), Vector3(0.08, 0.56, 0.08), wood_dk)
	m.box(_at(p, 0.70, 0.28, 0.28), Vector3(0.08, 0.56, 0.08), wood_dk)
	m.box(_at(p, 0.0, 0.56, 0.0), Vector3(1.56, 0.08, 0.70), wood)
	m.box(_at(p, 0.0, 0.61, 0.0), Vector3(1.50, 0.03, 0.64), wood_hi)
	m.box(_at(p, -0.40, 0.62, 0.10), Vector3(0.30, 0.012, 0.20), grey)
	m.box(_at(p, 0.30, 0.62, -0.08), Vector3(0.24, 0.012, 0.16), grey_dk)
	m.beam(_at(p, -0.70, 0.22, -0.28), _at(p, 0.70, 0.22, -0.28), 0.05, wood)
	m.beam(_at(p, -0.70, 0.22, 0.28), _at(p, 0.70, 0.22, 0.28), 0.05, wood)
	m.box(_at(p, -0.78, 0.70, -0.30), Vector3(0.08, 0.84, 0.08), wood_dk)
	m.box(_at(p, 0.78, 0.70, -0.30), Vector3(0.08, 0.84, 0.08), wood_dk)
	m.beam(_at(p, -0.78, 1.08, -0.30), _at(p, 0.78, 1.08, -0.30), 0.06, wood)
	m.beam(_at(p, -0.78, 0.86, -0.30), _at(p, 0.78, 0.86, -0.30), 0.05, grey)
	m.box(_at(p, 0.0, 1.08, -0.30), Vector3(0.10, 0.10, 0.10), iron)
	m.box(_at(p, -0.50, 0.70, 0.22), Vector3(0.28, 0.06, 0.22), wood_hi)
	m.box(_at(p, -0.50, 0.74, 0.22), Vector3(0.24, 0.03, 0.18), grey)
	m.rod(_at(p, -0.58, 0.62, 0.16), _at(p, -0.62, 0.08, 0.10), 0.018, wood_dk, 6)
	m.rod(_at(p, -0.42, 0.62, 0.16), _at(p, -0.38, 0.08, 0.10), 0.018, wood_dk, 6)
	m.rod(_at(p, -0.50, 0.62, 0.30), _at(p, -0.50, 0.08, 0.36), 0.018, wood_dk, 6)
	m.box(_at(p, 0.42, 0.70, 0.18), Vector3(0.22, 0.16, 0.22), zinc)
	m.box(_at(p, 0.42, 0.79, 0.18), Vector3(0.18, 0.03, 0.18), milk)
	m.rod(_at(p, 0.32, 0.80, 0.18), _at(p, 0.32, 0.90, 0.18), 0.01, zinc, 6)
	m.rod(_at(p, 0.32, 0.90, 0.18), _at(p, 0.52, 0.90, 0.18), 0.01, zinc, 6)
	m.rod(_at(p, 0.52, 0.90, 0.18), _at(p, 0.52, 0.80, 0.18), 0.01, zinc, 6)
	m.box(_at(p, 0.42, 0.64, 0.18), Vector3(0.24, 0.03, 0.24), iron)
	m.rod(_at(p, 0.0, 1.08, -0.30), _at(p, 0.0, 0.96, -0.22), 0.012, leather, 6)
	m.cone(_at(p, 0.0, 0.96, -0.22), _at(p, 0.0, 0.78, -0.22), 0.04, 0.09, bell, 8)
	m.box(_at(p, 0.0, 0.76, -0.22), Vector3(0.16, 0.03, 0.16), brass_dk)
	m.box(_at(p, 0.0, 0.72, -0.22), Vector3(0.03, 0.06, 0.03), iron)
	m.box(_at(p, 0.0, 0.90, -0.16), Vector3(0.04, 0.06, 0.02), bell_hi)
	m.box(_at(p, 0.0, 0.98, -0.22), Vector3(0.05, 0.04, 0.05), brass)
	m.box(_at(p, -0.20, 0.08, 0.20), Vector3(0.40, 0.04, 0.24), straw)
	m.box(_at(p, 0.50, 0.08, -0.10), Vector3(0.30, 0.03, 0.20), straw)
	m.box(_at(p, 0.10, 0.62, 0.24), Vector3(0.16, 0.02, 0.10), leather)
	m.box(_at(p, -0.78, 0.40, -0.30), Vector3(0.10, 0.04, 0.10), iron)
	m.box(_at(p, 0.78, 0.40, -0.30), Vector3(0.10, 0.04, 0.10), iron)
	m.box(_at(p, 0.20, 0.62, -0.20), Vector3(0.18, 0.015, 0.12), grey_dk)
	m.box(_at(p, -0.70, 0.56, 0.0), Vector3(0.06, 0.04, 0.50), wood_dk)
	m.box(_at(p, 0.70, 0.56, 0.0), Vector3(0.06, 0.04, 0.50), wood_dk)

static func _sideboard(m:Joinery, p: Vector3) -> void:
	var oak: String = "6E4424"
	var oak_dk: String = "4A2C14"
	var oak_hi: String = "8A5A32"
	var oak_lt: String = "A07040"
	var brass: String = "C9A227"
	var brass_dk: String = "8C7018"
	var radio: String = "5A3218"
	var radio_hi: String = "7A4A28"
	var grille: String = "C4A86A"
	var grille_dk: String = "8A7040"
	var dial: String = "E8D8A8"
	var cream: String = "F0E4C4"
	var cloth: String = "3A4A38"
	_leg4(m, p, 0.70, 0.28, 0.14, 0.07, oak_dk)
	m.box(_at(p, 0.0, 0.16, 0.0), Vector3(1.58, 0.06, 0.64), oak_dk)
	m.box(_at(p, 0.0, 0.50, 0.0), Vector3(1.62, 0.64, 0.66), oak)
	m.box(_at(p, 0.0, 0.84, 0.0), Vector3(1.68, 0.06, 0.70), oak_hi)
	m.box(_at(p, 0.0, 0.88, 0.0), Vector3(1.64, 0.03, 0.66), oak_lt)
	m.box(_at(p, -0.78, 0.50, 0.0), Vector3(0.05, 0.62, 0.64), oak_dk)
	m.box(_at(p, 0.78, 0.50, 0.0), Vector3(0.05, 0.62, 0.64), oak_dk)
	m.box(_at(p, -0.40, 0.68, 0.34), Vector3(0.70, 0.18, 0.03), oak_lt)
	m.box(_at(p, 0.40, 0.68, 0.34), Vector3(0.70, 0.18, 0.03), oak_lt)
	m.box(_at(p, -0.40, 0.40, 0.34), Vector3(0.70, 0.36, 0.03), oak_hi)
	m.box(_at(p, 0.40, 0.40, 0.34), Vector3(0.70, 0.36, 0.03), oak_hi)
	m.box(_at(p, -0.40, 0.40, 0.358), Vector3(0.56, 0.26, 0.012), oak)
	m.box(_at(p, 0.40, 0.40, 0.358), Vector3(0.56, 0.26, 0.012), oak)
	m.box(_at(p, -0.40, 0.68, 0.36), Vector3(0.10, 0.025, 0.025), brass)
	m.box(_at(p, 0.40, 0.68, 0.36), Vector3(0.10, 0.025, 0.025), brass)
	m.box(_at(p, -0.12, 0.40, 0.36), Vector3(0.03, 0.08, 0.025), brass)
	m.box(_at(p, 0.12, 0.40, 0.36), Vector3(0.03, 0.08, 0.025), brass)
	m.box(_at(p, 0.0, 0.50, 0.34), Vector3(0.04, 0.60, 0.03), oak_dk)
	m.box(_at(p, 0.0, 0.84, 0.32), Vector3(1.50, 0.02, 0.03), brass_dk)
	m.box(_at(p, 0.0, 1.08, -0.04), Vector3(0.62, 0.36, 0.28), radio)
	m.box(_at(p, 0.0, 1.08, 0.11), Vector3(0.58, 0.32, 0.03), radio_hi)
	m.box(_at(p, 0.0, 1.28, -0.04), Vector3(0.66, 0.05, 0.30), oak_dk)
	m.box(_at(p, 0.0, 0.90, -0.04), Vector3(0.66, 0.04, 0.30), oak_dk)
	m.box(_at(p, -0.16, 1.08, 0.128), Vector3(0.22, 0.22, 0.012), grille_dk)
	m.box(_at(p, -0.16, 1.08, 0.136), Vector3(0.18, 0.18, 0.008), grille)
	m.box(_at(p, -0.16, 1.14, 0.142), Vector3(0.16, 0.015, 0.006), grille_dk)
	m.box(_at(p, -0.16, 1.08, 0.142), Vector3(0.16, 0.015, 0.006), grille_dk)
	m.box(_at(p, -0.16, 1.02, 0.142), Vector3(0.16, 0.015, 0.006), grille_dk)
	m.box(_at(p, -0.16, 1.08, 0.142), Vector3(0.015, 0.16, 0.006), grille_dk)
	m.box(_at(p, 0.14, 1.14, 0.128), Vector3(0.22, 0.10, 0.012), dial)
	m.box(_at(p, 0.14, 1.14, 0.136), Vector3(0.18, 0.07, 0.008), cream)
	m.box(_at(p, 0.10, 1.14, 0.142), Vector3(0.01, 0.05, 0.006), "8B1E1E")
	m.box(_at(p, 0.06, 1.00, 0.128), Vector3(0.05, 0.05, 0.02), brass)
	m.box(_at(p, 0.18, 1.00, 0.128), Vector3(0.05, 0.05, 0.02), brass)
	m.box(_at(p, 0.06, 1.00, 0.142), Vector3(0.02, 0.02, 0.012), brass_dk)
	m.box(_at(p, 0.18, 1.00, 0.142), Vector3(0.02, 0.02, 0.012), brass_dk)
	m.box(_at(p, 0.0, 1.08, 0.128), Vector3(0.54, 0.02, 0.01), brass)
	m.rod(_at(p, 0.26, 1.30, -0.10), _at(p, 0.26, 1.52, -0.10), 0.008, brass, 6)
	m.box(_at(p, 0.26, 1.53, -0.10), Vector3(0.03, 0.03, 0.03), brass_dk)
	m.box(_at(p, -0.28, 1.08, -0.04), Vector3(0.04, 0.28, 0.22), oak_dk)
	m.box(_at(p, 0.28, 1.08, -0.04), Vector3(0.04, 0.28, 0.22), oak_dk)
	m.box(_at(p, 0.52, 0.90, 0.10), Vector3(0.16, 0.04, 0.16), cloth)
	m.box(_at(p, 0.52, 0.96, 0.10), Vector3(0.08, 0.10, 0.08), cream)
	m.box(_at(p, 0.52, 1.02, 0.10), Vector3(0.06, 0.04, 0.06), "C45A3A")
	m.box(_at(p, -0.56, 0.90, 0.08), Vector3(0.18, 0.03, 0.14), cream)
	m.box(_at(p, -0.56, 0.92, 0.08), Vector3(0.14, 0.02, 0.10), "E8D4A0")
	m.box(_at(p, -0.70, 0.90, -0.18), Vector3(0.10, 0.04, 0.10), brass_dk)
	m.box(_at(p, 0.70, 0.90, -0.18), Vector3(0.10, 0.04, 0.10), brass_dk)

static func _bed(m:Joinery, p: Vector3) -> void:
	var oak: String = "6A4424"
	var oak_dk: String = "3E2814"
	var oak_hi: String = "8A5A32"
	var linen: String = "F0E6D0"
	var linen_dk: String = "D8C8A8"
	var quilt: String = "3F6A48"
	var quilt_hi: String = "5A8A58"
	var quilt_dk: String = "2A4A32"
	var rose: String = "A44A52"
	var cream: String = "E8D4A8"
	var ochre: String = "C4923A"
	var brass: String = "C9A227"
	var pillow: String = "F4EEE0"
	m.box(_at(p, -0.88, 0.08, -0.88), Vector3(0.10, 0.16, 0.10), oak_dk)
	m.box(_at(p, 0.88, 0.08, -0.88), Vector3(0.10, 0.16, 0.10), oak_dk)
	m.box(_at(p, -0.88, 0.08, 0.88), Vector3(0.10, 0.16, 0.10), oak_dk)
	m.box(_at(p, 0.88, 0.08, 0.88), Vector3(0.10, 0.16, 0.10), oak_dk)
	m.box(_at(p, -0.88, 0.18, -0.88), Vector3(0.06, 0.04, 0.06), brass)
	m.box(_at(p, 0.88, 0.18, -0.88), Vector3(0.06, 0.04, 0.06), brass)
	m.box(_at(p, -0.88, 0.18, 0.88), Vector3(0.06, 0.04, 0.06), brass)
	m.box(_at(p, 0.88, 0.18, 0.88), Vector3(0.06, 0.04, 0.06), brass)
	m.box(_at(p, 0.0, 0.22, 0.0), Vector3(1.84, 0.12, 1.84), oak)
	m.box(_at(p, 0.0, 0.30, 0.0), Vector3(1.76, 0.08, 1.76), oak_hi)
	m.box(_at(p, 0.0, 0.40, 0.04), Vector3(1.70, 0.14, 1.70), linen)
	m.box(_at(p, 0.0, 0.48, 0.10), Vector3(1.68, 0.06, 1.52), quilt)
	m.box(_at(p, 0.0, 0.52, 0.10), Vector3(1.60, 0.03, 1.44), quilt_hi)
	m.box(_at(p, -0.40, 0.54, -0.10), Vector3(0.36, 0.02, 0.36), quilt_dk)
	m.box(_at(p, 0.40, 0.54, -0.10), Vector3(0.36, 0.02, 0.36), quilt_dk)
	m.box(_at(p, -0.40, 0.54, 0.30), Vector3(0.36, 0.02, 0.36), quilt_dk)
	m.box(_at(p, 0.40, 0.54, 0.30), Vector3(0.36, 0.02, 0.36), quilt_dk)
	m.box(_at(p, 0.0, 0.545, 0.10), Vector3(0.28, 0.018, 0.28), rose)
	m.box(_at(p, -0.40, 0.545, 0.10), Vector3(0.22, 0.016, 0.22), ochre)
	m.box(_at(p, 0.40, 0.545, 0.10), Vector3(0.22, 0.016, 0.22), ochre)
	m.box(_at(p, 0.0, 0.545, -0.30), Vector3(0.22, 0.016, 0.22), cream)
	m.box(_at(p, 0.0, 0.545, 0.50), Vector3(0.22, 0.016, 0.22), cream)
	m.box(_at(p, -0.78, 0.50, 0.10), Vector3(0.08, 0.04, 1.40), quilt_dk)
	m.box(_at(p, 0.78, 0.50, 0.10), Vector3(0.08, 0.04, 1.40), quilt_dk)
	m.box(_at(p, 0.0, 0.50, 0.86), Vector3(1.64, 0.04, 0.10), quilt_dk)
	m.box(_at(p, 0.0, 0.46, -0.62), Vector3(1.64, 0.05, 0.28), linen_dk)
	m.box(_at(p, -0.38, 0.56, -0.70), Vector3(0.62, 0.12, 0.32), pillow)
	m.box(_at(p, 0.38, 0.56, -0.70), Vector3(0.62, 0.12, 0.32), pillow)
	m.box(_at(p, -0.38, 0.62, -0.70), Vector3(0.56, 0.04, 0.26), linen)
	m.box(_at(p, 0.38, 0.62, -0.70), Vector3(0.56, 0.04, 0.26), linen)
	m.box(_at(p, 0.0, 0.58, -0.58), Vector3(0.36, 0.10, 0.22), rose)
	m.box(_at(p, 0.0, 0.64, -0.58), Vector3(0.30, 0.03, 0.16), cream)
	m.box(_at(p, -0.90, 0.70, -0.92), Vector3(0.10, 1.10, 0.10), oak_dk)
	m.box(_at(p, 0.90, 0.70, -0.92), Vector3(0.10, 1.10, 0.10), oak_dk)
	m.box(_at(p, 0.0, 1.22, -0.92), Vector3(1.84, 0.10, 0.10), oak)
	m.box(_at(p, 0.0, 0.86, -0.92), Vector3(1.70, 0.56, 0.06), oak_hi)
	m.box(_at(p, -0.42, 0.86, -0.88), Vector3(0.70, 0.42, 0.03), oak)
	m.box(_at(p, 0.42, 0.86, -0.88), Vector3(0.70, 0.42, 0.03), oak)
	m.box(_at(p, 0.0, 1.28, -0.92), Vector3(0.16, 0.08, 0.08), brass)
	m.box(_at(p, -0.90, 1.28, -0.92), Vector3(0.12, 0.08, 0.12), brass)
	m.box(_at(p, 0.90, 1.28, -0.92), Vector3(0.12, 0.08, 0.12), brass)
	m.box(_at(p, -0.90, 0.48, 0.92), Vector3(0.10, 0.56, 0.10), oak_dk)
	m.box(_at(p, 0.90, 0.48, 0.92), Vector3(0.10, 0.56, 0.10), oak_dk)
	m.box(_at(p, 0.0, 0.74, 0.92), Vector3(1.84, 0.08, 0.10), oak)
	m.box(_at(p, 0.0, 0.56, 0.92), Vector3(1.70, 0.28, 0.06), oak_hi)
	m.box(_at(p, -0.90, 0.78, 0.92), Vector3(0.12, 0.06, 0.12), brass)
	m.box(_at(p, 0.90, 0.78, 0.92), Vector3(0.12, 0.06, 0.12), brass)
	m.box(_at(p, 0.0, 0.28, -0.90), Vector3(1.76, 0.06, 0.06), oak_dk)
	m.box(_at(p, 0.0, 0.28, 0.90), Vector3(1.76, 0.06, 0.06), oak_dk)
	m.box(_at(p, -0.90, 0.28, 0.0), Vector3(0.06, 0.06, 1.76), oak_dk)
	m.box(_at(p, 0.90, 0.28, 0.0), Vector3(0.06, 0.06, 1.76), oak_dk)
	m.box(_at(p, 0.62, 0.54, 0.70), Vector3(0.28, 0.03, 0.18), rose)
	m.box(_at(p, -0.20, 0.54, 0.72), Vector3(0.40, 0.025, 0.16), cream)

static func _bookcase(m:Joinery, p: Vector3) -> void:
	var pine: String = "C4A06A"
	var pine_dk: String = "8A6A3A"
	var pine_hi: String = "D4B47A"
	var pine_lt: String = "E0C890"
	var brass: String = "C9A227"
	var red: String = "8B2E2E"
	var green: String = "2F5A38"
	var blue: String = "2A4A6A"
	var brown: String = "6A3E22"
	var ochre: String = "C4923A"
	var cream: String = "E8D8A8"
	var navy: String = "1E3048"
	var rust: String = "A05028"
	var paper: String = "F0E4C4"
	m.box(_at(p, -0.72, 0.04, -0.28), Vector3(0.10, 0.08, 0.10), pine_dk)
	m.box(_at(p, 0.72, 0.04, -0.28), Vector3(0.10, 0.08, 0.10), pine_dk)
	m.box(_at(p, -0.72, 0.04, 0.28), Vector3(0.10, 0.08, 0.10), pine_dk)
	m.box(_at(p, 0.72, 0.04, 0.28), Vector3(0.10, 0.08, 0.10), pine_dk)
	m.box(_at(p, 0.0, 0.10, 0.0), Vector3(1.56, 0.08, 0.70), pine_dk)
	m.box(_at(p, -0.74, 0.92, 0.0), Vector3(0.08, 1.64, 0.68), pine)
	m.box(_at(p, 0.74, 0.92, 0.0), Vector3(0.08, 1.64, 0.68), pine)
	m.box(_at(p, 0.0, 0.92, -0.32), Vector3(1.48, 1.60, 0.04), pine_dk)
	m.box(_at(p, 0.0, 1.76, 0.0), Vector3(1.60, 0.08, 0.72), pine_hi)
	m.box(_at(p, 0.0, 1.82, 0.0), Vector3(1.64, 0.05, 0.76), pine)
	m.box(_at(p, 0.0, 1.86, 0.0), Vector3(0.20, 0.05, 0.10), brass)
	m.box(_at(p, 0.0, 0.22, 0.0), Vector3(1.44, 0.04, 0.62), pine_hi)
	m.box(_at(p, 0.0, 0.58, 0.0), Vector3(1.44, 0.04, 0.62), pine_hi)
	m.box(_at(p, 0.0, 0.94, 0.0), Vector3(1.44, 0.04, 0.62), pine_hi)
	m.box(_at(p, 0.0, 1.30, 0.0), Vector3(1.44, 0.04, 0.62), pine_hi)
	m.box(_at(p, 0.0, 1.66, 0.0), Vector3(1.44, 0.04, 0.62), pine_hi)
	m.box(_at(p, -0.74, 0.92, 0.34), Vector3(0.04, 1.60, 0.04), pine_lt)
	m.box(_at(p, 0.74, 0.92, 0.34), Vector3(0.04, 1.60, 0.04), pine_lt)
	_book(m, _at(p, -0.58, 0.40, 0.04), 0.08, 0.30, 0.22, red)
	_book(m, _at(p, -0.48, 0.38, 0.04), 0.10, 0.26, 0.22, green)
	_book(m, _at(p, -0.36, 0.42, 0.04), 0.07, 0.34, 0.22, blue)
	_book(m, _at(p, -0.26, 0.36, 0.04), 0.09, 0.22, 0.22, brown)
	_book(m, _at(p, -0.14, 0.40, 0.04), 0.08, 0.30, 0.22, ochre)
	_book(m, _at(p, -0.02, 0.39, 0.04), 0.11, 0.28, 0.22, navy)
	_book(m, _at(p, 0.12, 0.41, 0.04), 0.07, 0.32, 0.22, rust)
	_book(m, _at(p, 0.24, 0.37, 0.04), 0.10, 0.24, 0.22, cream)
	_book(m, _at(p, 0.38, 0.40, 0.04), 0.08, 0.30, 0.22, green)
	_book(m, _at(p, 0.50, 0.38, 0.04), 0.09, 0.26, 0.22, red)
	_book(m, _at(p, 0.62, 0.42, 0.04), 0.07, 0.34, 0.22, blue)
	_book(m, _at(p, -0.56, 0.76, 0.04), 0.09, 0.28, 0.22, ochre)
	_book(m, _at(p, -0.44, 0.74, 0.04), 0.08, 0.24, 0.22, navy)
	_book(m, _at(p, -0.32, 0.78, 0.04), 0.10, 0.32, 0.22, rust)
	_book(m, _at(p, -0.18, 0.75, 0.04), 0.07, 0.26, 0.22, cream)
	_book(m, _at(p, -0.06, 0.77, 0.04), 0.11, 0.30, 0.22, green)
	_book(m, _at(p, 0.10, 0.74, 0.04), 0.08, 0.24, 0.22, red)
	_book(m, _at(p, 0.22, 0.78, 0.04), 0.09, 0.32, 0.22, blue)
	_book(m, _at(p, 0.36, 0.76, 0.04), 0.10, 0.28, 0.22, brown)
	_book(m, _at(p, 0.50, 0.75, 0.04), 0.07, 0.26, 0.22, ochre)
	_book(m, _at(p, 0.62, 0.77, 0.04), 0.08, 0.30, 0.22, navy)
	_book(m, _at(p, -0.54, 1.12, 0.04), 0.10, 0.28, 0.22, blue)
	_book(m, _at(p, -0.40, 1.10, 0.04), 0.08, 0.24, 0.22, red)
	_book(m, _at(p, -0.28, 1.14, 0.04), 0.09, 0.32, 0.22, cream)
	_book(m, _at(p, -0.14, 1.11, 0.04), 0.07, 0.26, 0.22, rust)
	_book(m, _at(p, 0.00, 1.13, 0.04), 0.11, 0.30, 0.22, green)
	_book(m, _at(p, 0.16, 1.10, 0.04), 0.08, 0.24, 0.22, ochre)
	_book(m, _at(p, 0.28, 1.14, 0.04), 0.10, 0.32, 0.22, navy)
	_book(m, _at(p, 0.42, 1.12, 0.04), 0.07, 0.28, 0.22, brown)
	_book(m, _at(p, 0.54, 1.11, 0.04), 0.09, 0.26, 0.22, red)
	_book(m, _at(p, 0.64, 1.13, 0.04), 0.06, 0.30, 0.22, blue)
	_book(m, _at(p, -0.50, 1.48, 0.04), 0.12, 0.26, 0.22, cream)
	_book(m, _at(p, -0.34, 1.46, 0.04), 0.08, 0.22, 0.22, green)
	_book(m, _at(p, -0.20, 1.50, 0.04), 0.10, 0.30, 0.22, rust)
	_book(m, _at(p, -0.04, 1.47, 0.04), 0.07, 0.24, 0.22, navy)
	_book(m, _at(p, 0.10, 1.49, 0.04), 0.11, 0.28, 0.22, ochre)
	_book(m, _at(p, 0.26, 1.46, 0.04), 0.08, 0.22, 0.22, red)
	_book(m, _at(p, 0.40, 1.48, 0.04), 0.09, 0.26, 0.22, blue)
	_book(m, _at(p, 0.54, 1.47, 0.04), 0.10, 0.24, 0.22, brown)
	m.box(_at(p, 0.20, 0.26, 0.08), Vector3(0.28, 0.04, 0.18), paper)
	m.box(_at(p, 0.20, 0.30, 0.08), Vector3(0.26, 0.03, 0.16), cream)
	m.box(_at(p, -0.40, 1.70, 0.06), Vector3(0.16, 0.10, 0.12), brass)
	m.box(_at(p, -0.40, 1.78, 0.06), Vector3(0.10, 0.06, 0.08), "C45A3A")
	m.box(_at(p, 0.46, 1.70, 0.04), Vector3(0.18, 0.08, 0.14), pine_dk)
	m.box(_at(p, 0.46, 1.75, 0.04), Vector3(0.14, 0.03, 0.10), paper)
	m.box(_at(p, 0.0, 0.14, 0.32), Vector3(1.40, 0.03, 0.03), brass)
	m.box(_at(p, -0.70, 1.82, 0.32), Vector3(0.06, 0.03, 0.04), brass)
	m.box(_at(p, 0.70, 1.82, 0.32), Vector3(0.06, 0.03, 0.04), brass)
