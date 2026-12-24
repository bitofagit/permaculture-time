extends RefCounted
const Joinery:=preload("res://render_3d/joinery.gd")

static func tractor(m:Joinery) -> void:
	m.box(Vector3(0.0, 0.76, -0.10), Vector3(0.56, 0.44, 2.55), "2E3136")
	m.box(Vector3(0.0, 0.54, -1.82), Vector3(0.78, 0.16, 0.18), "2E3136")
	m.box(Vector3(0.0, 0.56, 1.70), Vector3(0.50, 0.10, 0.36), "2E3136")
	m.rod(Vector3(-0.82, 0.48, -1.25), Vector3(0.82, 0.48, -1.25), 0.055, "2E3136", 8)
	m.rod(Vector3(-0.84, 0.78, 1.00), Vector3(0.84, 0.78, 1.00), 0.11, "2E3136", 8)
	m.box(Vector3(0.0, 1.24, -0.82), Vector3(0.70, 0.52, 1.62), "B8292F")
	m.box(Vector3(0.0, 1.52, -0.82), Vector3(0.58, 0.08, 1.56), "B8292F")
	m.box(Vector3(0.0, 1.28, -0.82), Vector3(0.73, 0.04, 1.54), "C99A3B")
	m.cone(Vector3(0.0, 1.56, -1.48), Vector3(0.0, 1.65, -1.48), 0.05, 0.04, "C99A3B", 8)
	m.rod(Vector3(-0.36, 1.48, -1.06), Vector3(-0.36, 2.24, -1.06), 0.045, "2E3136", 8)
	m.cone(Vector3(-0.36, 2.24, -1.06), Vector3(-0.36, 2.38, -1.10), 0.045, 0.055, "C99A3B", 8)
	m.box(Vector3(0.0, 1.18, -1.64), Vector3(0.60, 0.62, 0.06), "F2E8D5")
	m.box(Vector3(0.0, 1.18, -1.66), Vector3(0.48, 0.50, 0.04), "2E3136")
	for idx: int in range(4):
		var gy: float = 1.00 + float(idx) * 0.12
		m.box(Vector3(0.0, gy, -1.68), Vector3(0.44, 0.03, 0.03), "C99A3B")
	for side: float in [-1.0, 1.0]:
		m.rod(Vector3(side * 0.34, 1.16, -1.52), Vector3(side * 0.52, 1.18, -1.56), 0.025, "2E3136", 6)
		m.cone(Vector3(side * 0.52, 1.18, -1.48), Vector3(side * 0.52, 1.18, -1.62), 0.05, 0.11, "C99A3B", 8)
		m.cone(Vector3(side * 0.52, 1.18, -1.62), Vector3(side * 0.52, 1.18, -1.65), 0.10, 0.08, "FFF1C2", 8)
		m.box(Vector3(side * 0.80, 1.66, 1.00), Vector3(0.38, 0.07, 0.80), "B8292F")
		m.beam(Vector3(side * 0.80, 1.64, 0.62), Vector3(side * 0.80, 1.16, 0.18), 0.36, "B8292F")
		m.beam(Vector3(side * 0.80, 1.64, 1.38), Vector3(side * 0.80, 1.16, 1.82), 0.36, "B8292F")
		m.rod(Vector3(side * 0.20, 1.76, 0.92), Vector3(side * 0.14, 1.64, 0.48), 0.055, "3A5A6B", 6)
	m.box(Vector3(0.0, 0.88, 0.42), Vector3(1.16, 0.06, 0.72), "2E3136")
	m.rod(Vector3(0.0, 1.24, 0.06), Vector3(0.0, 1.62, 0.44), 0.03, "2E3136", 6)
	m.cone(Vector3(0.0, 1.60, 0.42), Vector3(0.0, 1.66, 0.48), 0.18, 0.18, "C99A3B", 8)
	m.box(Vector3(0.0, 1.28, 0.96), Vector3(0.44, 0.08, 0.40), "4E3420")
	m.box(Vector3(0.0, 1.48, 1.14), Vector3(0.42, 0.34, 0.08), "4E3420")
	m.box(Vector3(0.0, 1.36, 0.78), Vector3(0.38, 0.16, 0.36), "3B424C")
	m.box(Vector3(0.0, 1.64, 0.94), Vector3(0.38, 0.44, 0.24), "3A5A6B")
	m.cone(Vector3(0.0, 1.88, 0.92), Vector3(0.0, 2.12, 0.92), 0.11, 0.11, "E2B08A", 8)
	m.box(Vector3(0.0, 2.14, 0.88), Vector3(0.24, 0.07, 0.30), "5B6342")

static func wheel(m:Joinery, rear: bool) -> void:
	var rad: float = 0.78 if rear else 0.48
	var half_w: float = 0.18 if rear else 0.11
	var lugs: int = 16 if rear else 12
	var lug_r: float = 0.045 if rear else 0.028
	m.cone(Vector3(-half_w, 0.0, 0.0), Vector3(half_w, 0.0, 0.0), rad, rad, "222428", 16)
	m.cone(Vector3(-half_w - 0.015, 0.0, 0.0), Vector3(half_w + 0.015, 0.0, 0.0), rad * 0.62, rad * 0.62, "F2E8D5", 12)
	m.cone(Vector3(-half_w - 0.04, 0.0, 0.0), Vector3(half_w + 0.04, 0.0, 0.0), rad * 0.26, rad * 0.22, "B8292F", 10)
	m.cone(Vector3(-half_w - 0.06, 0.0, 0.0), Vector3(half_w + 0.06, 0.0, 0.0), rad * 0.13, rad * 0.11, "C99A3B", 8)
	for idx: int in range(lugs):
		var ang: float = TAU * float(idx) / float(lugs)
		var cy: float = cos(ang) * (rad - 0.01)
		var cz: float = sin(ang) * (rad - 0.01)
		m.rod(Vector3(-half_w + 0.02, cy, cz), Vector3(half_w - 0.02, cy, cz), lug_r, "1A1C20", 6)

static func shed(m:Joinery, p: Vector3) -> void:
	m.box(p + Vector3(0.0, 0.08, 0.0), Vector3(14.0, 0.16, 9.0), "8A857D")
	m.box(p + Vector3(0.0, 1.70, -4.30), Vector3(14.0, 3.20, 0.40), "9A8F7E")
	for side: float in [-1.0, 1.0]:
		m.box(p + Vector3(side * 6.80, 1.70, 0.0), Vector3(0.40, 3.20, 9.0), "9A8F7E")
		m.box(p + Vector3(side * 6.80, 4.05, 0.0), Vector3(0.32, 1.50, 4.6), "6E4B2E")
	m.beam(p + Vector3(-7.10, 3.32, 4.30), p + Vector3(7.10, 3.32, 4.30), 0.22, "4E3420")
	m.beam(p + Vector3(-7.20, 5.15, 0.0), p + Vector3(7.20, 5.15, 0.0), 0.24, "3A434C")
	for idx: int in range(5):
		var px: float = -6.70 + float(idx) * 3.35
		m.box(p + Vector3(px, 0.35, 4.30), Vector3(0.36, 0.54, 0.36), "786E5F")
		m.beam(p + Vector3(px, 0.62, 4.30), p + Vector3(px, 3.32, 4.30), 0.22, "6E4B2E")
		m.beam(p + Vector3(px, 3.22, -4.40), p + Vector3(px, 5.10, 0.0), 0.18, "6E4B2E")
		m.beam(p + Vector3(px, 3.22, 4.40), p + Vector3(px, 5.10, 0.0), 0.18, "6E4B2E")
	for row: int in range(5):
		var frac: float = (float(row) + 0.5) / 5.0
		var ry: float = 3.28 + frac * 1.82
		var rz: float = (1.0 - frac) * 4.55
		m.box(p + Vector3(0.0, ry, -rz), Vector3(14.6, 0.14, 1.05), "4D5863")
		m.box(p + Vector3(0.0, ry, rz), Vector3(14.6, 0.14, 1.05), "4D5863")
	m.cone(p + Vector3(0.0, 3.16, 4.55), p + Vector3(0.0, 2.86, 4.55), 0.09, 0.13, "C99A3B", 8)

static func silo(m:Joinery, p: Vector3) -> void:
	m.cone(p, p + Vector3(0.0, 0.45, 0.0), 3.15, 3.05, "B2AA9E", 16)
	m.cone(p + Vector3(0.0, 0.45, 0.0), p + Vector3(0.0, 9.95, 0.0), 3.00, 3.00, "9DA7B0", 16)
	for idx: int in range(6):
		var hy: float = 1.40 + float(idx) * 1.50
		m.cone(p + Vector3(0.0, hy, 0.0), p + Vector3(0.0, hy + 0.09, 0.0), 3.06, 3.06, "C99A3B", 16)
	m.cone(p + Vector3(0.0, 9.95, 0.0), p + Vector3(0.0, 12.15, 0.0), 3.25, 0.45, "4D5863", 16)
	m.cone(p + Vector3(0.0, 12.15, 0.0), p + Vector3(0.0, 12.55, 0.0), 0.50, 0.06, "C99A3B", 12)
	m.box(p + Vector3(0.0, 5.10, 3.18), Vector3(0.75, 9.20, 0.55), "78828B")
	for side: float in [-1.0, 1.0]:
		m.rod(p + Vector3(side * 0.22, 0.45, 3.55), p + Vector3(side * 0.22, 10.05, 3.55), 0.03, "4E3420", 6)
	for rung: int in range(16):
		var ly: float = 0.85 + float(rung) * 0.58
		m.rod(p + Vector3(-0.22, ly, 3.55), p + Vector3(0.22, ly, 3.55), 0.02, "C99A3B", 6)
