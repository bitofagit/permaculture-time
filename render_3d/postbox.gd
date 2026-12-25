extends RefCounted

const J:=preload("res://render_3d/joinery.gd")

static func board(m:J)->void:
	m.box(Vector3(-1.08, 0.68, -0.06), Vector3(0.11, 1.36, 0.11), "1A3328")
	m.box(Vector3(1.08, 0.68, -0.06), Vector3(0.11, 1.36, 0.11), "1A3328")
	m.box(Vector3(-1.08, 0.035, 0.02), Vector3(0.24, 0.07, 0.32), "14261E")
	m.box(Vector3(1.08, 0.035, 0.02), Vector3(0.24, 0.07, 0.32), "14261E")
	m.beam(Vector3(-1.22, 0.62, 0.00), Vector3(1.22, 0.62, 0.00), 0.09, "163528")
	m.beam(Vector3(-1.22, 2.18, 0.00), Vector3(1.22, 2.18, 0.00), 0.09, "163528")
	m.beam(Vector3(-1.22, 0.62, 0.00), Vector3(-1.22, 2.18, 0.00), 0.09, "163528")
	m.beam(Vector3(1.22, 0.62, 0.00), Vector3(1.22, 2.18, 0.00), 0.09, "163528")
	m.box(Vector3(0.0, 1.40, -0.045), Vector3(2.36, 1.56, 0.05), "1E4334")
	m.box(Vector3(0.0, 1.40, 0.018), Vector3(2.30, 1.50, 0.026), "D8BC8A")
	m.beam(Vector3(-1.16, 0.64, 0.038), Vector3(1.16, 0.64, 0.038), 0.045, "214536")
	m.beam(Vector3(-1.16, 2.16, 0.038), Vector3(1.16, 2.16, 0.038), 0.045, "214536")
	m.beam(Vector3(-1.16, 0.64, 0.038), Vector3(-1.16, 2.16, 0.038), 0.045, "214536")
	m.beam(Vector3(1.16, 0.64, 0.038), Vector3(1.16, 2.16, 0.038), 0.045, "214536")
	m.box(Vector3(-1.22, 0.62, 0.02), Vector3(0.12, 0.12, 0.12), "12281F")
	m.box(Vector3(1.22, 0.62, 0.02), Vector3(0.12, 0.12, 0.12), "12281F")
	m.box(Vector3(-1.22, 2.18, 0.02), Vector3(0.12, 0.12, 0.12), "12281F")
	m.box(Vector3(1.22, 2.18, 0.02), Vector3(0.12, 0.12, 0.12), "12281F")
	m.beam(Vector3(-1.08, 0.22, -0.06), Vector3(1.08, 0.48, -0.06), 0.05, "1A3328")
	m.beam(Vector3(1.08, 0.22, -0.06), Vector3(-1.08, 0.48, -0.06), 0.05, "1A3328")
	m.box(Vector3(0.0, 0.52, -0.02), Vector3(2.20, 0.06, 0.10), "1B3D2F")
	m.beam(Vector3(-1.18, 2.22, -0.08), Vector3(-1.18, 2.48, 0.28), 0.05, "6B1A24")
	m.beam(Vector3(1.18, 2.22, -0.08), Vector3(1.18, 2.48, 0.28), 0.05, "6B1A24")
	m.beam(Vector3(-1.28, 2.52, -0.10), Vector3(1.28, 2.52, -0.10), 0.06, "8B1E2A")
	m.beam(Vector3(-1.28, 2.38, 0.32), Vector3(1.28, 2.38, 0.32), 0.055, "9B2430")
	for i: int in 12:
		var sx: float = -1.21 + float(i) * 0.22
		m.box(Vector3(sx, 2.45, 0.10), Vector3(0.20, 0.035, 0.46), "A32834")
	m.box(Vector3(-1.26, 2.44, 0.10), Vector3(0.04, 0.16, 0.44), "7A1C26")
	m.box(Vector3(1.26, 2.44, 0.10), Vector3(0.04, 0.16, 0.44), "7A1C26")
	for i: int in 8:
		var cx: float = -1.05 + float(i) * 0.30
		m.box(Vector3(cx, 2.32, 0.34), Vector3(0.22, 0.08, 0.03), "B8323C")
	for i: int in 12:
		var tx: float = -1.05 + float(i) * 0.19
		m.cone(Vector3(tx, 2.08, 0.036), Vector3(tx, 2.08, 0.048), 0.012, 0.004, "C9A227", 6)
		m.cone(Vector3(tx, 0.72, 0.036), Vector3(tx, 0.72, 0.048), 0.012, 0.004, "C9A227", 6)
	for i: int in 6:
		var ty: float = 0.88 + float(i) * 0.20
		m.cone(Vector3(-1.08, ty, 0.036), Vector3(-1.08, ty, 0.048), 0.012, 0.004, "C9A227", 6)
		m.cone(Vector3(1.08, ty, 0.036), Vector3(1.08, ty, 0.048), 0.012, 0.004, "C9A227", 6)
	for i: int in 5:
		var gy: float = 0.20 + float(i) * 0.22
		m.rod(Vector3(-1.08, gy, -0.01), Vector3(-1.08, gy + 0.16, 0.00), 0.006, "243F32", 5)
		m.rod(Vector3(1.08, gy, -0.01), Vector3(1.08, gy + 0.16, 0.00), 0.006, "243F32", 5)
	for i: int in 24:
		var t: float = float(i) / 23.0
		var rx: float = -0.92 + t * 1.84
		var ry: float = 1.18 + sin(t * 6.2) * 0.22
		m.beam(Vector3(rx, ry, 0.036), Vector3(rx + 0.08, ry + 0.02, 0.036), 0.028, "7D684C")
	for i: int in 8:
		var rt: float = float(i) / 7.0
		m.rod(Vector3(-0.70 + rt * 0.35, 0.82 + rt * 1.10, 0.035), Vector3(-0.66 + rt * 0.35, 0.94 + rt * 1.10, 0.035), 0.018, "4A6B78", 6)
	for i: int in 10:
		var fx: float = -0.80 + float(i % 5) * 0.38
		var fy: float = 1.55 + float(i / 5) * 0.28
		var field_col: String = "8FA36A" if i % 2 == 0 else "7C9458"
		m.box(Vector3(fx, fy, 0.033), Vector3(0.28, 0.18, 0.006), field_col)
	for i: int in 5:
		var hx: float = -0.72 + float(i) * 0.36
		var hy: float = 1.28 + float(i % 2) * 0.18
		m.box(Vector3(hx, hy, 0.038), Vector3(0.10, 0.08, 0.012), "C4B49A")
		m.tri(Vector3(hx - 0.06, hy + 0.04, 0.040), Vector3(hx + 0.06, hy + 0.04, 0.040), Vector3(hx, hy + 0.10, 0.040), "6B3A32")
		m.tri(Vector3(hx - 0.06, hy + 0.04, 0.042), Vector3(hx, hy + 0.10, 0.042), Vector3(hx + 0.06, hy + 0.04, 0.042), "5A322C")
		m.box(Vector3(hx + 0.03, hy + 0.08, 0.039), Vector3(0.025, 0.04, 0.010), "4A4038")
	for i: int in 6:
		var trx: float = -0.90 + float(i) * 0.32
		m.rod(Vector3(trx, 1.72, 0.037), Vector3(trx, 1.82, 0.037), 0.008, "5C4030", 5)
		m.cone(Vector3(trx, 1.80, 0.037), Vector3(trx, 1.96, 0.037), 0.05, 0.008, "3D5C38", 6)
	for i: int in 8:
		var hillx: float = -0.88 + float(i) * 0.24
		m.tri(Vector3(hillx - 0.10, 1.92, 0.034), Vector3(hillx + 0.10, 1.92, 0.034), Vector3(hillx, 2.04, 0.034), "6E7F58")
	for i: int in 10:
		m.box(Vector3(-0.85 + float(i) * 0.18, 0.92, 0.035), Vector3(0.14, 0.025, 0.008), "9A9184")
	for i: int in 10:
		var ax: float = -1.08 + float(i) * 0.24
		m.cone(Vector3(ax, 2.38, 0.33), Vector3(ax, 2.38, 0.345), 0.010, 0.003, "C9A227", 6)
	m.cone(Vector3(-1.22, 2.24, 0.02), Vector3(-1.22, 2.34, 0.02), 0.04, 0.008, "C9A227", 6)
	m.cone(Vector3(1.22, 2.24, 0.02), Vector3(1.22, 2.34, 0.02), 0.04, 0.008, "C9A227", 6)
	m.cone(Vector3(-1.22, 0.56, 0.02), Vector3(-1.22, 0.50, 0.02), 0.035, 0.01, "B08A2A", 6)
	m.cone(Vector3(1.22, 0.56, 0.02), Vector3(1.22, 0.50, 0.02), 0.035, 0.01, "B08A2A", 6)
	for i: int in 12:
		var hxg: float = -0.96 + float(i) * 0.17
		m.cone(Vector3(hxg, 0.98, 0.036), Vector3(hxg, 1.08, 0.036), 0.035, 0.008, "4F6B3A", 5)
	m.box(Vector3(-0.42, 1.02, 0.037), Vector3(0.06, 0.10, 0.010), "6B5344")
	m.box(Vector3(-0.36, 1.06, 0.037), Vector3(0.08, 0.03, 0.010), "5A4638")
	m.rod(Vector3(-0.42, 0.96, 0.037), Vector3(-0.42, 1.10, 0.037), 0.008, "4A3A30", 5)
	m.rod(Vector3(-0.32, 0.96, 0.037), Vector3(-0.32, 1.10, 0.037), 0.008, "4A3A30", 5)
	m.beam(Vector3(0.48, 1.00, 0.037), Vector3(0.62, 1.00, 0.037), 0.018, "6A5A48")
	m.beam(Vector3(0.48, 1.00, 0.037), Vector3(0.48, 1.10, 0.037), 0.016, "6A5A48")
	m.beam(Vector3(0.62, 1.00, 0.037), Vector3(0.62, 1.10, 0.037), 0.016, "6A5A48")
	m.box(Vector3(0.55, 1.04, 0.038), Vector3(0.04, 0.05, 0.008), "8B7355")
	m.cone(Vector3(-1.16, 0.07, 0.14), Vector3(-1.16, 0.07, 0.155), 0.012, 0.004, "C9A227", 6)
	m.cone(Vector3(-1.00, 0.07, 0.14), Vector3(-1.00, 0.07, 0.155), 0.012, 0.004, "C9A227", 6)
	m.cone(Vector3(1.00, 0.07, 0.14), Vector3(1.00, 0.07, 0.155), 0.012, 0.004, "C9A227", 6)
	m.cone(Vector3(1.16, 0.07, 0.14), Vector3(1.16, 0.07, 0.155), 0.012, 0.004, "C9A227", 6)
	m.rod(Vector3(-1.18, 2.20, 0.06), Vector3(-1.18, 2.20, 0.12), 0.012, "8A7040", 6)
	m.rod(Vector3(1.18, 2.20, 0.06), Vector3(1.18, 2.20, 0.12), 0.012, "8A7040", 6)
	m.tri(Vector3(-1.26, 2.36, -0.08), Vector3(-1.26, 2.52, -0.08), Vector3(-1.26, 2.38, 0.30), "7A1C26")
	m.tri(Vector3(1.26, 2.36, -0.08), Vector3(1.26, 2.38, 0.30), Vector3(1.26, 2.52, -0.08), "7A1C26")
	m.box(Vector3(0.18, 1.46, 0.034), Vector3(0.16, 0.10, 0.006), "5B7A88")
	m.box(Vector3(-0.22, 1.68, 0.034), Vector3(0.12, 0.08, 0.006), "6A8A70")
	m.box(Vector3(0.70, 1.40, 0.034), Vector3(0.14, 0.09, 0.006), "C2A36A")

static func postbox(m:J)->void:
	m.box(Vector3(0.0, 0.03, 0.0), Vector3(0.52, 0.06, 0.52), "5A4038")
	for i: int in 32:
		var ang: float = float(i) * TAU / 32.0
		var fx: float = cos(ang) * 0.22
		var fz: float = sin(ang) * 0.22
		var flute_col: String = "8E1A2C" if i % 2 == 0 else "7A1826"
		m.rod(Vector3(fx, 0.06, fz), Vector3(fx, 0.30, fz), 0.018, flute_col, 6)
	m.rod(Vector3(0.0, 0.30, 0.0), Vector3(0.0, 0.36, 0.0), 0.235, "6E1624", 16)
	m.rod(Vector3(0.0, 0.36, 0.0), Vector3(0.0, 0.78, 0.0), 0.20, "9B1B30", 16)
	m.rod(Vector3(0.0, 0.78, 0.0), Vector3(0.0, 1.08, 0.0), 0.198, "8F1A2C", 16)
	m.rod(Vector3(0.0, 1.08, 0.0), Vector3(0.0, 1.18, 0.0), 0.205, "7A1828", 16)
	m.cone(Vector3(0.0, 1.18, 0.0), Vector3(0.0, 1.26, 0.0), 0.21, 0.16, "6E1624", 16)
	m.cone(Vector3(0.0, 1.26, 0.0), Vector3(0.0, 1.30, 0.0), 0.16, 0.08, "5C1420", 14)
	m.box(Vector3(0.0, 0.78, 0.198), Vector3(0.22, 0.46, 0.028), "7A1828")
	m.box(Vector3(0.0, 0.78, 0.210), Vector3(0.18, 0.40, 0.012), "6A1422")
	m.box(Vector3(0.0, 0.96, 0.222), Vector3(0.14, 0.028, 0.018), "1A1A1A")
	m.box(Vector3(0.0, 0.985, 0.228), Vector3(0.16, 0.018, 0.016), "2A2A2A")
	m.box(Vector3(0.0, 0.62, 0.220), Vector3(0.12, 0.06, 0.010), "5A121C")
	m.rod(Vector3(-0.10, 0.58, 0.214), Vector3(-0.10, 0.70, 0.214), 0.010, "3A3030", 6)
	m.rod(Vector3(-0.10, 0.86, 0.214), Vector3(-0.10, 0.98, 0.214), 0.010, "3A3030", 6)
	for i: int in 16:
		var da: float = float(i) * TAU / 16.0
		var dx: float = cos(da) * 0.09
		var dy: float = 0.78 + sin(da) * 0.18
		m.cone(Vector3(dx, dy, 0.216), Vector3(dx, dy, 0.228), 0.008, 0.003, "C6A24A", 5)
	for i: int in 24:
		var ba: float = float(i) * TAU / 24.0
		var bx: float = cos(ba) * 0.202
		var bz: float = sin(ba) * 0.202
		var by: float = 0.50 + float(i % 3) * 0.22
		m.cone(Vector3(bx, by, bz), Vector3(bx * 1.04, by, bz * 1.04), 0.009, 0.003, "B08A2A", 5)
	for b: int in 3:
		var band_y: float = 0.42 + float(b) * 0.28
		for i: int in 18:
			var a0: float = float(i) * TAU / 18.0
			var a1: float = float(i + 1) * TAU / 18.0
			m.rod(Vector3(cos(a0) * 0.205, band_y, sin(a0) * 0.205), Vector3(cos(a1) * 0.205, band_y, sin(a1) * 0.205), 0.012, "C6A24A", 6)
	m.rod(Vector3(0.0, 1.30, 0.0), Vector3(0.0, 1.325, 0.0), 0.09, "C6A24A", 12)
	for i: int in 8:
		var ca: float = float(i) * TAU / 8.0
		var x0: float = cos(ca) * 0.085
		var z0: float = sin(ca) * 0.085
		var x1: float = cos(ca) * 0.035
		var z1: float = sin(ca) * 0.035
		m.rod(Vector3(x0, 1.325, z0), Vector3(x0, 1.345, z0), 0.010, "D4AF37", 6)
		m.rod(Vector3(x0, 1.345, z0), Vector3(x1, 1.365, z1), 0.009, "C6A24A", 6)
		m.rod(Vector3(x1, 1.365, z1), Vector3(0.0, 1.372, 0.0), 0.008, "D4AF37", 6)
	for i: int in 8:
		var pa: float = float(i) * TAU / 8.0
		var px: float = cos(pa) * 0.085
		var pz: float = sin(pa) * 0.085
		m.cone(Vector3(px, 1.345, pz), Vector3(px, 1.358, pz), 0.014, 0.003, "E0C060", 5)
	m.cone(Vector3(0.0, 1.368, 0.0), Vector3(0.0, 1.392, 0.0), 0.022, 0.006, "D4AF37", 8)
	m.beam(Vector3(-0.028, 1.392, 0.0), Vector3(0.028, 1.392, 0.0), 0.010, "C6A24A")
	m.beam(Vector3(0.0, 1.378, 0.0), Vector3(0.0, 1.408, 0.0), 0.010, "C6A24A")
	for i: int in 30:
		var wa: float = float(i) * 0.73
		var wy: float = 0.40 + float(i % 10) * 0.07
		var wr: float = 0.201
		var wcol: String = "6E2A28" if i % 3 == 0 else "7A3030"
		m.box(Vector3(cos(wa) * wr, wy, sin(wa) * wr), Vector3(0.04, 0.03, 0.012), wcol)
	for i: int in 16:
		var ra: float = float(i) * TAU / 16.0 + 0.2
		var rx: float = cos(ra) * 0.203
		var rz: float = sin(ra) * 0.203
		m.rod(Vector3(rx, 0.44, rz), Vector3(rx, 0.70, rz), 0.006, "5A2824", 5)
	m.box(Vector3(-0.08, 0.96, 0.226), Vector3(0.012, 0.04, 0.010), "C6A24A")
	m.box(Vector3(0.08, 0.96, 0.226), Vector3(0.012, 0.04, 0.010), "C6A24A")
	m.box(Vector3(0.0, 0.978, 0.226), Vector3(0.16, 0.010, 0.010), "C6A24A")
	m.box(Vector3(0.0, 0.942, 0.226), Vector3(0.16, 0.010, 0.010), "C6A24A")
	m.rod(Vector3(0.0, 0.36, -0.20), Vector3(0.0, 1.18, -0.20), 0.008, "5C1420", 6)
	m.box(Vector3(0.0, 0.955, 0.232), Vector3(0.13, 0.012, 0.008), "111111")
	m.cone(Vector3(0.07, 0.70, 0.218), Vector3(0.07, 0.70, 0.236), 0.014, 0.006, "C6A24A", 6)
	m.box(Vector3(0.0, 0.055, 0.0), Vector3(0.46, 0.02, 0.46), "4A342E")

static func bootbrush(m:J)->void:
	m.box(Vector3(0.0, 0.04, 0.0), Vector3(0.92, 0.08, 0.42), "6B4A32")
	m.box(Vector3(-0.28, 0.16, -0.08), Vector3(0.06, 0.24, 0.08), "3A3A3C")
	m.box(Vector3(-0.08, 0.16, -0.08), Vector3(0.06, 0.24, 0.08), "3A3A3C")
	m.beam(Vector3(-0.32, 0.10, 0.02), Vector3(-0.04, 0.10, 0.02), 0.035, "4A4A4E")
	m.beam(Vector3(-0.32, 0.26, -0.08), Vector3(-0.04, 0.26, -0.08), 0.03, "2E2E30")
	for i: int in 8:
		var bx: float = -0.30 + float(i % 4) * 0.07
		var by: float = 0.12 + float(i / 4) * 0.12
		m.cone(Vector3(bx, by, -0.03), Vector3(bx, by, -0.01), 0.010, 0.004, "8A8A8E", 6)
	for i: int in 14:
		var tx: float = -0.30 + float(i) * 0.018
		m.box(Vector3(tx, 0.125, 0.04), Vector3(0.010, 0.03, 0.04), "5A5A5E")
	m.rod(Vector3(0.22, 0.10, 0.06), Vector3(0.22, 0.42, 0.04), 0.018, "8B6238", 8)
	m.rod(Vector3(0.22, 0.42, 0.04), Vector3(0.22, 0.78, 0.02), 0.016, "7A5430", 8)
	m.rod(Vector3(0.22, 0.78, 0.02), Vector3(0.22, 1.08, 0.00), 0.015, "6B4A2C", 8)
	m.rod(Vector3(0.22, 1.08, 0.00), Vector3(0.22, 1.18, -0.01), 0.017, "5C3E26", 8)
	m.box(Vector3(0.22, 0.12, 0.08), Vector3(0.16, 0.08, 0.10), "7A5430")
	for i: int in 8:
		var bind_y: float = 0.10 + float(i) * 0.012
		m.rod(Vector3(0.14, bind_y, 0.08), Vector3(0.30, bind_y, 0.08), 0.006, "C4B08A", 6)
	for i: int in 90:
		var col: int = i % 10
		var row: int = i / 10
		var brx: float = 0.15 + float(col) * 0.015
		var brz: float = 0.04 + float(row) * 0.012
		var lean: float = 0.02 + float(row) * 0.004
		var br_col: String = "C4A46A" if i % 3 == 0 else "B89258"
		m.cone(Vector3(brx, 0.10, brz), Vector3(brx + lean * 0.2, 0.02, brz + lean), 0.006, 0.002, br_col, 5)
	for i: int in 30:
		var tcol: int = i % 10
		var trow: int = i / 10
		var txx: float = 0.152 + float(tcol) * 0.015
		var tzz: float = 0.05 + float(trow) * 0.018
		m.rod(Vector3(txx, 0.028, tzz), Vector3(txx, 0.012, tzz + 0.01), 0.003, "A07A42", 4)
	for i: int in 16:
		var gx: float = -0.40 + float(i) * 0.05
		m.rod(Vector3(gx, 0.082, -0.16), Vector3(gx + 0.03, 0.082, 0.16), 0.004, "5C3E26", 4)
	for i: int in 20:
		var mx: float = -0.38 + float(i % 10) * 0.08
		var mz: float = -0.14 + float(i / 10) * 0.22
		var mcol: String = "4A3A28" if i % 2 == 0 else "3E3224"
		m.box(Vector3(mx, 0.086, mz), Vector3(0.05, 0.012, 0.04), mcol)
	for i: int in 16:
		var wx: float = -0.36 + float(i) * 0.045
		m.box(Vector3(wx, 0.078, 0.18), Vector3(0.03, 0.008, 0.04), "5A4030")
	m.box(Vector3(-0.28, 0.05, -0.08), Vector3(0.10, 0.04, 0.12), "2A2A2C")
	m.box(Vector3(-0.08, 0.05, -0.08), Vector3(0.10, 0.04, 0.12), "2A2A2C")
	m.box(Vector3(0.16, 0.10, 0.08), Vector3(0.03, 0.06, 0.08), "6B4A2C")
	m.box(Vector3(0.28, 0.10, 0.08), Vector3(0.03, 0.06, 0.08), "6B4A2C")
	m.box(Vector3(0.22, 0.10, 0.03), Vector3(0.14, 0.05, 0.03), "5C3E26")
	m.box(Vector3(0.22, 0.10, 0.13), Vector3(0.14, 0.05, 0.03), "5C3E26")
	m.rod(Vector3(-0.40, 0.08, 0.16), Vector3(-0.40, 0.22, 0.16), 0.012, "4A4A4E", 6)
	m.rod(Vector3(0.40, 0.08, 0.16), Vector3(0.40, 0.22, 0.16), 0.012, "4A4A4E", 6)
	m.cone(Vector3(-0.40, 0.22, 0.16), Vector3(-0.40, 0.26, 0.16), 0.016, 0.006, "8A8A8E", 6)
	m.cone(Vector3(0.40, 0.22, 0.16), Vector3(0.40, 0.26, 0.16), 0.016, 0.006, "8A8A8E", 6)
	m.beam(Vector3(-0.40, 0.20, 0.16), Vector3(0.40, 0.20, 0.16), 0.018, "3A3A3C")
	m.box(Vector3(0.0, 0.03, 0.0), Vector3(0.96, 0.04, 0.46), "5C3E26")
	m.box(Vector3(-0.34, 0.09, 0.10), Vector3(0.06, 0.02, 0.05), "3A3024")
	m.box(Vector3(-0.18, 0.09, -0.16), Vector3(0.07, 0.018, 0.04), "3E3224")
	m.box(Vector3(0.02, 0.09, 0.14), Vector3(0.05, 0.016, 0.05), "4A3A28")
	m.box(Vector3(0.34, 0.09, -0.12), Vector3(0.06, 0.02, 0.04), "3A3024")
	m.cone(Vector3(-0.18, 0.12, 0.02), Vector3(-0.18, 0.12, 0.04), 0.008, 0.003, "C9A227", 5)
	m.cone(Vector3(-0.18, 0.22, 0.02), Vector3(-0.18, 0.22, 0.04), 0.008, 0.003, "C9A227", 5)
