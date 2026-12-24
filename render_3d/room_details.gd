extends RefCounted
const Joinery:=preload("res://render_3d/joinery.gd")


static func dress(m:Joinery, room: int) -> void:
	if room == 0:
		dairy(m)
	elif room == 1:
		dresser(m)
	elif room == 2:
		accounts(m)
	elif room == 3:
		greenhouse(m)
	elif room == 4:
		hearth(m)
	elif room == 5:
		washstand(m)


static func dairy(m:Joinery) -> void:
	var i: int = 0
	while i < 7:
		var fx: float = -1.38 + float(i) * 0.46
		var shade: String = "6E675C"
		if i % 2 == 0:
			shade = "7A7368"
		m.box(Vector3(fx, 0.018, 0.02), Vector3(0.44, 0.036, 0.82), shade)
		i += 1
	m.box(Vector3(0.0, 0.012, -0.38), Vector3(2.9, 0.024, 0.12), "5C564C")
	m.beam(Vector3(-1.42, 2.18, -0.40), Vector3(1.42, 2.18, -0.40), 0.055, "5A3A22")
	m.box(Vector3(-1.42, 2.18, -0.40), Vector3(0.08, 0.10, 0.06), "C4A35A")
	m.box(Vector3(1.42, 2.18, -0.40), Vector3(0.08, 0.10, 0.06), "C4A35A")
	m.rod(Vector3(-1.18, 2.18, -0.40), Vector3(-1.18, 2.02, -0.36), 0.012, "C4A35A", 6)
	m.rod(Vector3(-0.62, 2.18, -0.40), Vector3(-0.62, 2.00, -0.36), 0.012, "C4A35A", 6)
	m.rod(Vector3(-0.06, 2.18, -0.40), Vector3(-0.06, 2.04, -0.36), 0.012, "C4A35A", 6)
	m.rod(Vector3(0.50, 2.18, -0.40), Vector3(0.50, 2.01, -0.36), 0.012, "C4A35A", 6)
	m.rod(Vector3(1.06, 2.18, -0.40), Vector3(1.06, 2.03, -0.36), 0.012, "C4A35A", 6)
	collar(m, -1.18, 1.72, -0.34, "6B3A22", 7)
	collar(m, -0.62, 1.68, -0.33, "4A2E1C", 12)
	collar(m, -0.06, 1.74, -0.34, "7A4A28", 4)
	collar(m, 0.50, 1.70, -0.33, "5C3420", 19)
	strap(m, 1.06, 2.02, -0.35, 1.18, 1.22, -0.22, "5A3018")
	strap(m, 1.10, 2.00, -0.33, 1.28, 1.38, -0.18, "6E4024")
	strap(m, -1.22, 1.52, -0.32, -1.34, 0.92, -0.18, "4E2C16")
	churn(m, -0.92, 0.08, 0.0, "C8C2B4", "8A8478")
	churn(m, 0.18, 0.04, 0.02, "B8B2A4", "7A7468")
	stool(m, 1.12, 0.10)
	m.box(Vector3(-0.38, 0.04, 0.28), Vector3(0.42, 0.02, 0.22), "D8D0C0")
	m.rod(Vector3(-1.38, 0.55, -0.18), Vector3(-1.38, 0.92, -0.18), 0.018, "8B5A2B", 6)
	m.box(Vector3(-1.38, 0.96, -0.18), Vector3(0.10, 0.04, 0.16), "C4A574")
	m.box(Vector3(0.72, 0.08, 0.30), Vector3(0.18, 0.06, 0.12), "E8DCC4")
	m.box(Vector3(0.72, 0.12, 0.30), Vector3(0.14, 0.03, 0.09), "F2E8D0")


static func collar(m:Joinery, cx: float, cy: float, cz: float, leather: String, num: int) -> void:
	var i: int = 0
	var segs: int = 7
	while i < segs:
		var a0: float = float(i) * 6.283185 / float(segs)
		var a1: float = float(i + 1) * 6.283185 / float(segs)
		var p0: Vector3 = Vector3(cx + cos(a0) * 0.13, cy + sin(a0) * 0.10, cz)
		var p1: Vector3 = Vector3(cx + cos(a1) * 0.13, cy + sin(a1) * 0.10, cz)
		m.rod(p0, p1, 0.016, leather, 5)
		i += 1
	m.box(Vector3(cx, cy - 0.02, cz + 0.02), Vector3(0.10, 0.08, 0.02), "C4A574")
	digit_mark(m, num, cx, cy - 0.02, cz + 0.034)
	m.rod(Vector3(cx, cy + 0.10, cz), Vector3(cx, cy + 0.28, cz - 0.02), 0.010, "C4A35A", 5)
	m.box(Vector3(cx + 0.08, cy - 0.12, cz + 0.01), Vector3(0.04, 0.05, 0.03), "C4A35A")


static func digit_mark(m:Joinery, num: int, cx: float, cy: float, cz: float) -> void:
	var ink: String = "2A1A10"
	if num == 4:
		m.box(Vector3(cx - 0.02, cy + 0.01, cz), Vector3(0.012, 0.04, 0.008), ink)
		m.box(Vector3(cx + 0.02, cy, cz), Vector3(0.012, 0.055, 0.008), ink)
		m.box(Vector3(cx, cy, cz), Vector3(0.05, 0.012, 0.008), ink)
	elif num == 7:
		m.box(Vector3(cx, cy + 0.024, cz), Vector3(0.05, 0.012, 0.008), ink)
		m.box(Vector3(cx + 0.016, cy - 0.004, cz), Vector3(0.012, 0.05, 0.008), ink)
	elif num == 12:
		m.box(Vector3(cx - 0.022, cy, cz), Vector3(0.012, 0.05, 0.008), ink)
		m.box(Vector3(cx + 0.010, cy + 0.018, cz), Vector3(0.028, 0.012, 0.008), ink)
		m.box(Vector3(cx + 0.010, cy, cz), Vector3(0.028, 0.012, 0.008), ink)
		m.box(Vector3(cx + 0.010, cy - 0.018, cz), Vector3(0.028, 0.012, 0.008), ink)
		m.box(Vector3(cx + 0.022, cy + 0.009, cz), Vector3(0.012, 0.022, 0.008), ink)
		m.box(Vector3(cx - 0.002, cy - 0.009, cz), Vector3(0.012, 0.022, 0.008), ink)
	else:
		m.box(Vector3(cx - 0.018, cy, cz), Vector3(0.012, 0.05, 0.008), ink)
		m.box(Vector3(cx + 0.012, cy + 0.018, cz), Vector3(0.03, 0.012, 0.008), ink)
		m.box(Vector3(cx + 0.012, cy, cz), Vector3(0.03, 0.012, 0.008), ink)
		m.box(Vector3(cx + 0.024, cy + 0.009, cz), Vector3(0.012, 0.022, 0.008), ink)
		m.box(Vector3(cx + 0.024, cy - 0.012, cz), Vector3(0.012, 0.022, 0.008), ink)
		m.box(Vector3(cx + 0.012, cy - 0.022, cz), Vector3(0.03, 0.012, 0.008), ink)


static func strap(m:Joinery, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, col: String) -> void:
	m.rod(Vector3(x0, y0, z0), Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5 - 0.04, (z0 + z1) * 0.5), 0.012, col, 5)
	m.rod(Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5 - 0.04, (z0 + z1) * 0.5), Vector3(x1, y1, z1), 0.011, col, 5)
	m.box(Vector3(x1, y1, z1), Vector3(0.03, 0.02, 0.02), "C4A35A")


static func churn(m:Joinery, cx: float, cz: float, lean: float, body: String, wear: String) -> void:
	m.cone(Vector3(cx, 0.04, cz), Vector3(cx + lean, 0.62, cz), 0.20, 0.17, body, 8)
	m.rod(Vector3(cx + lean, 0.62, cz), Vector3(cx + lean, 0.74, cz), 0.12, wear, 8)
	m.cone(Vector3(cx + lean, 0.74, cz), Vector3(cx + lean, 0.82, cz), 0.13, 0.10, body, 8)
	m.rod(Vector3(cx + lean, 0.82, cz), Vector3(cx + lean, 0.86, cz), 0.11, "C4A35A", 8)
	m.box(Vector3(cx + lean, 0.88, cz), Vector3(0.08, 0.03, 0.08), "B8860B")
	m.rod(Vector3(cx - 0.18, 0.50, cz), Vector3(cx - 0.24, 0.58, cz), 0.016, "C4A35A", 6)
	m.rod(Vector3(cx - 0.24, 0.58, cz), Vector3(cx - 0.18, 0.66, cz), 0.016, "C4A35A", 6)
	m.rod(Vector3(cx + 0.18 + lean, 0.50, cz), Vector3(cx + 0.24 + lean, 0.58, cz), 0.016, "C4A35A", 6)
	m.rod(Vector3(cx + 0.24 + lean, 0.58, cz), Vector3(cx + 0.18 + lean, 0.66, cz), 0.016, "C4A35A", 6)
	m.rod(Vector3(cx + lean * 0.3, 0.28, cz), Vector3(cx + lean * 0.3, 0.32, cz), 0.185, "C4A35A", 8)
	m.rod(Vector3(cx + lean * 0.6, 0.48, cz), Vector3(cx + lean * 0.6, 0.51, cz), 0.175, wear, 8)
	m.box(Vector3(cx + 0.06, 0.40, cz + 0.16), Vector3(0.08, 0.10, 0.02), wear)
	m.cone(Vector3(cx, 0.02, cz), Vector3(cx, 0.05, cz), 0.21, 0.20, wear, 8)


static func stool(m:Joinery, cx: float, cz: float) -> void:
	m.box(Vector3(cx, 0.46, cz), Vector3(0.34, 0.05, 0.30), "6B4226")
	m.box(Vector3(cx, 0.49, cz), Vector3(0.30, 0.02, 0.26), "7A4E2C")
	m.cone(Vector3(cx - 0.12, 0.0, cz - 0.10), Vector3(cx - 0.10, 0.44, cz - 0.08), 0.028, 0.018, "5A341C", 6)
	m.cone(Vector3(cx + 0.12, 0.0, cz - 0.10), Vector3(cx + 0.10, 0.44, cz - 0.08), 0.028, 0.018, "5A341C", 6)
	m.cone(Vector3(cx - 0.12, 0.0, cz + 0.10), Vector3(cx - 0.10, 0.44, cz + 0.08), 0.028, 0.018, "5A341C", 6)
	m.cone(Vector3(cx + 0.12, 0.0, cz + 0.10), Vector3(cx + 0.10, 0.44, cz + 0.08), 0.028, 0.018, "5A341C", 6)
	m.rod(Vector3(cx - 0.11, 0.18, cz - 0.09), Vector3(cx + 0.11, 0.18, cz - 0.09), 0.012, "4A2C16", 5)
	m.rod(Vector3(cx - 0.11, 0.18, cz + 0.09), Vector3(cx + 0.11, 0.18, cz + 0.09), 0.012, "4A2C16", 5)
	m.box(Vector3(cx + 0.04, 0.50, cz + 0.02), Vector3(0.10, 0.01, 0.08), "8A5A32")


static func dresser(m:Joinery) -> void:
	m.box(Vector3(0.0, 0.42, -0.18), Vector3(1.70, 0.84, 0.48), "145C56")
	m.box(Vector3(0.0, 0.86, -0.18), Vector3(1.78, 0.06, 0.54), "0F4742")
	m.box(Vector3(-0.42, 0.42, 0.07), Vector3(0.78, 0.70, 0.03), "1A6A64")
	m.box(Vector3(0.42, 0.42, 0.07), Vector3(0.78, 0.70, 0.03), "1A6A64")
	m.box(Vector3(-0.42, 0.42, 0.09), Vector3(0.62, 0.54, 0.02), "124E4A")
	m.box(Vector3(0.42, 0.42, 0.09), Vector3(0.62, 0.54, 0.02), "124E4A")
	m.rod(Vector3(-0.18, 0.42, 0.11), Vector3(-0.18, 0.42, 0.14), 0.016, "C4A35A", 6)
	m.rod(Vector3(0.18, 0.42, 0.11), Vector3(0.18, 0.42, 0.14), 0.016, "C4A35A", 6)
	m.box(Vector3(-0.42, 0.78, 0.08), Vector3(0.70, 0.10, 0.03), "0F4742")
	m.box(Vector3(0.42, 0.78, 0.08), Vector3(0.70, 0.10, 0.03), "0F4742")
	m.rod(Vector3(-0.42, 0.78, 0.10), Vector3(-0.42, 0.78, 0.13), 0.014, "C4A35A", 6)
	m.rod(Vector3(0.42, 0.78, 0.10), Vector3(0.42, 0.78, 0.13), 0.014, "C4A35A", 6)
	m.cone(Vector3(-0.78, 0.0, -0.36), Vector3(-0.76, 0.12, -0.34), 0.04, 0.03, "0C3A36", 6)
	m.cone(Vector3(0.78, 0.0, -0.36), Vector3(0.76, 0.12, -0.34), 0.04, 0.03, "0C3A36", 6)
	m.cone(Vector3(-0.78, 0.0, 0.02), Vector3(-0.76, 0.12, 0.00), 0.04, 0.03, "0C3A36", 6)
	m.cone(Vector3(0.78, 0.0, 0.02), Vector3(0.76, 0.12, 0.00), 0.04, 0.03, "0C3A36", 6)
	m.box(Vector3(0.0, 1.18, -0.28), Vector3(1.72, 0.58, 0.28), "145C56")
	m.box(Vector3(0.0, 1.48, -0.28), Vector3(1.80, 0.05, 0.34), "C4A35A")
	m.box(Vector3(0.0, 1.18, -0.14), Vector3(1.62, 0.04, 0.22), "0F4742")
	m.box(Vector3(0.0, 1.00, -0.14), Vector3(1.62, 0.03, 0.22), "0F4742")
	m.box(Vector3(-0.84, 1.18, -0.16), Vector3(0.05, 0.58, 0.26), "0C3A36")
	m.box(Vector3(0.84, 1.18, -0.16), Vector3(0.05, 0.58, 0.26), "0C3A36")
	m.box(Vector3(0.0, 0.90, -0.28), Vector3(1.74, 0.04, 0.30), "C4A35A")
	plate(m, -0.58, 1.08, -0.12, "F2E6C8", "C45C4A")
	plate(m, -0.38, 1.08, -0.11, "E8D8B0", "3A6EA5")
	plate(m, -0.18, 1.08, -0.12, "F4EAD4", "2F6B3A")
	plate(m, 0.22, 1.26, -0.12, "F0E2C4", "B8860B")
	plate(m, 0.42, 1.26, -0.11, "EDE0C0", "8B3A4A")
	plate(m, 0.62, 1.26, -0.12, "F6EED8", "1A5F5A")
	cup(m, -0.62, 1.22, -0.10, "F4E8D0")
	cup(m, -0.46, 1.22, -0.09, "E8C8A0")
	cup(m, 0.58, 1.04, -0.10, "D8E4C8")
	cup(m, 0.72, 1.04, -0.09, "F0D8C0")
	tin(m, -0.70, 0.96, -0.08, "B83A32", "E8C872")
	tin(m, -0.50, 0.96, -0.07, "2A5A8A", "F2E6C8")
	tin(m, 0.50, 1.22, -0.08, "C47A2A", "1A3A28")
	tin(m, 0.70, 1.22, -0.07, "3A6B3A", "E8C872")
	teapot(m, 0.02, 0.90, -0.02)
	herb_bunch(m, -0.28, 2.42, -0.38, "3D6B32")
	herb_bunch(m, 0.04, 2.48, -0.37, "4A7A38")
	herb_bunch(m, 0.34, 2.40, -0.38, "2F5A28")
	m.rod(Vector3(-0.40, 2.62, -0.42), Vector3(0.46, 2.62, -0.42), 0.012, "C4A35A", 6)
	m.box(Vector3(-0.40, 2.62, -0.42), Vector3(0.04, 0.04, 0.04), "B8860B")
	m.box(Vector3(0.46, 2.62, -0.42), Vector3(0.04, 0.04, 0.04), "B8860B")
	m.box(Vector3(0.0, 0.88, 0.08), Vector3(0.22, 0.03, 0.16), "E8D8B8")
	m.box(Vector3(0.0, 0.90, 0.08), Vector3(0.16, 0.02, 0.12), "F4EAD4")


static func plate(m:Joinery, cx: float, cy: float, cz: float, china: String, rim: String) -> void:
	m.rod(Vector3(cx, cy, cz - 0.01), Vector3(cx, cy, cz + 0.01), 0.09, china, 8)
	m.rod(Vector3(cx, cy, cz + 0.012), Vector3(cx, cy, cz + 0.018), 0.07, rim, 8)
	m.box(Vector3(cx, cy, cz - 0.02), Vector3(0.03, 0.10, 0.02), "C4A574")


static func cup(m:Joinery, cx: float, cy: float, cz: float, col: String) -> void:
	m.cone(Vector3(cx, cy, cz), Vector3(cx, cy + 0.08, cz), 0.028, 0.034, col, 7)
	m.rod(Vector3(cx + 0.034, cy + 0.03, cz), Vector3(cx + 0.05, cy + 0.05, cz), 0.008, col, 5)
	m.rod(Vector3(cx, cy, cz), Vector3(cx, cy + 0.01, cz), 0.03, "C4A35A", 7)


static func tin(m:Joinery, cx: float, cy: float, cz: float, body: String, lid: String) -> void:
	m.box(Vector3(cx, cy + 0.07, cz), Vector3(0.12, 0.14, 0.10), body)
	m.box(Vector3(cx, cy + 0.15, cz), Vector3(0.13, 0.03, 0.11), lid)
	m.box(Vector3(cx, cy + 0.08, cz + 0.052), Vector3(0.06, 0.04, 0.01), "F2E6C8")


static func teapot(m:Joinery, cx: float, cy: float, cz: float) -> void:
	m.cone(Vector3(cx, cy + 0.02, cz), Vector3(cx, cy + 0.16, cz), 0.09, 0.07, "E8D8B8", 8)
	m.rod(Vector3(cx, cy + 0.16, cz), Vector3(cx, cy + 0.18, cz), 0.05, "C4A35A", 8)
	m.box(Vector3(cx, cy + 0.20, cz), Vector3(0.03, 0.03, 0.03), "B8860B")
	m.cone(Vector3(cx + 0.07, cy + 0.10, cz), Vector3(cx + 0.16, cy + 0.14, cz + 0.02), 0.022, 0.012, "E8D8B8", 6)
	m.rod(Vector3(cx - 0.08, cy + 0.08, cz), Vector3(cx - 0.12, cy + 0.14, cz), 0.012, "C4A35A", 6)
	m.rod(Vector3(cx - 0.12, cy + 0.14, cz), Vector3(cx - 0.07, cy + 0.16, cz), 0.012, "C4A35A", 6)
	m.box(Vector3(cx, cy + 0.09, cz + 0.07), Vector3(0.05, 0.04, 0.01), "1A5F5A")


static func herb_bunch(m:Joinery, cx: float, cy: float, cz: float, leaf: String) -> void:
	m.rod(Vector3(cx, cy + 0.18, cz), Vector3(cx, cy, cz), 0.010, "C4A574", 5)
	m.cone(Vector3(cx, cy, cz), Vector3(cx - 0.04, cy - 0.22, cz + 0.02), 0.02, 0.05, leaf, 6)
	m.cone(Vector3(cx, cy - 0.02, cz), Vector3(cx + 0.05, cy - 0.24, cz - 0.01), 0.018, 0.045, leaf, 6)
	m.cone(Vector3(cx, cy - 0.04, cz), Vector3(cx, cy - 0.28, cz + 0.03), 0.016, 0.04, "2A4A22", 6)
	m.box(Vector3(cx, cy + 0.02, cz), Vector3(0.04, 0.03, 0.03), "8B5A2B")


static func accounts(m:Joinery) -> void:
	m.box(Vector3(0.0, 0.74, 0.00), Vector3(2.20, 0.06, 0.78), "5A341C")
	m.box(Vector3(0.0, 0.70, 0.00), Vector3(2.10, 0.04, 0.70), "6B4226")
	m.cone(Vector3(-0.96, 0.0, -0.28), Vector3(-0.92, 0.68, -0.26), 0.045, 0.032, "4A2C16", 6)
	m.cone(Vector3(0.96, 0.0, -0.28), Vector3(0.92, 0.68, -0.26), 0.045, 0.032, "4A2C16", 6)
	m.cone(Vector3(-0.96, 0.0, 0.28), Vector3(-0.92, 0.68, 0.26), 0.045, 0.032, "4A2C16", 6)
	m.cone(Vector3(0.96, 0.0, 0.28), Vector3(0.92, 0.68, 0.26), 0.045, 0.032, "4A2C16", 6)
	m.beam(Vector3(-0.90, 0.22, -0.26), Vector3(0.90, 0.22, -0.26), 0.03, "3E2412")
	m.beam(Vector3(-0.90, 0.22, 0.26), Vector3(0.90, 0.22, 0.26), 0.03, "3E2412")
	m.box(Vector3(0.0, 0.40, 0.00), Vector3(0.08, 0.04, 0.50), "3E2412")
	mug(m, 0.92, 0.78, -0.22)
	m.box(Vector3(-0.10, 0.80, 0.32), Vector3(0.18, 0.02, 0.04), "2A1A10")
	m.rod(Vector3(-0.18, 0.81, 0.32), Vector3(0.02, 0.81, 0.34), 0.006, "C4A35A", 5)
	pinboard(m)
	wall_clock(m, 0.0, 2.42, -0.42)


static func post(m:Joinery, amount:int) -> void:
	if amount==0:
		mug(m,-.5,.78,.02)
		m.box(Vector3(.08,.78,.16),Vector3(.45,.012,.26),"446A41")
		m.box(Vector3(.08,.79,.16),Vector3(.31,.012,.16),"F5E9BC")
		return
	for i:int in 7:
		var n:=ceili(amount*(.18+.19*(.5+.5*sin(i*7.))))
		var x:=-.87+.28*i
		var z:=.11 if i%2 else -.13
		paper_pile(m,x,.77,z,n,.03*cos(i))
		var top:=Vector3(x,.775+n*.012,z)
		m.box(top,Vector3(.25,.009,.19),"F9DD99")
		m.box(top+Vector3(.079,.006,-.055),Vector3(.06,.008,.05),"BC2F28")
		for line:int in 3:
			m.box(top+Vector3(-.025,.01,line*.017),Vector3(.112,.004,.005),"694029")

static func paper_pile(m:Joinery, cx: float, cy: float, cz: float, sheets: int, skew: float) -> void:
	var i: int = 0
	while i < sheets:
		var ox: float = skew * float(i) * 0.15
		var oz: float = skew * float(i % 3) * 0.08
		var tone: String = "F4EEDC"
		if i % 2 == 0:
			tone = "E8E0C8"
		if i % 3 == 0:
			tone = "F7F1E2"
		m.box(Vector3(cx + ox, cy + 0.008 + float(i) * 0.012, cz + oz), Vector3(0.28, 0.010, 0.20), tone)
		i += 1


static func mug(m:Joinery, cx: float, cy: float, cz: float) -> void:
	m.cone(Vector3(cx, cy, cz), Vector3(cx, cy + 0.10, cz), 0.038, 0.042, "D8C8A8", 8)
	m.rod(Vector3(cx + 0.042, cy + 0.04, cz), Vector3(cx + 0.07, cy + 0.07, cz), 0.010, "C4A574", 5)
	m.rod(Vector3(cx, cy + 0.09, cz), Vector3(cx, cy + 0.095, cz), 0.034, "6B3A22", 8)
	m.box(Vector3(cx, cy + 0.05, cz + 0.04), Vector3(0.03, 0.03, 0.008), "1A5F5A")


static func pinboard(m:Joinery) -> void:
	m.box(Vector3(0.0, 1.78, -0.43), Vector3(1.70, 0.92, 0.04), "6B4226")
	m.box(Vector3(0.0, 1.78, -0.41), Vector3(1.58, 0.80, 0.02), "C4A574")
	m.box(Vector3(-0.82, 1.78, -0.42), Vector3(0.05, 0.92, 0.05), "C4A35A")
	m.box(Vector3(0.82, 1.78, -0.42), Vector3(0.05, 0.92, 0.05), "C4A35A")
	m.box(Vector3(0.0, 2.22, -0.42), Vector3(1.70, 0.05, 0.05), "C4A35A")
	m.box(Vector3(0.0, 1.34, -0.42), Vector3(1.70, 0.05, 0.05), "C4A35A")
	letter(m, -0.52, 1.96, -0.39, "F4EEDC")
	letter(m, -0.18, 2.00, -0.39, "E8DCC0")
	letter(m, 0.20, 1.94, -0.39, "F7F1E2")
	letter(m, 0.54, 1.98, -0.39, "EDE4CC")
	letter(m, -0.48, 1.58, -0.39, "F0E6D0")
	letter(m, -0.10, 1.54, -0.39, "F4EEDC")
	letter(m, 0.28, 1.60, -0.39, "E8D8B8")
	letter(m, 0.58, 1.52, -0.39, "F7F1E2")
	m.box(Vector3(-0.52, 2.08, -0.38), Vector3(0.02, 0.02, 0.02), "C41E3A")
	m.box(Vector3(-0.18, 2.12, -0.38), Vector3(0.02, 0.02, 0.02), "C4A35A")
	m.box(Vector3(0.20, 2.06, -0.38), Vector3(0.02, 0.02, 0.02), "C41E3A")
	m.box(Vector3(0.54, 2.10, -0.38), Vector3(0.02, 0.02, 0.02), "2A5A8A")
	m.box(Vector3(-0.48, 1.70, -0.38), Vector3(0.02, 0.02, 0.02), "C4A35A")
	m.box(Vector3(-0.10, 1.66, -0.38), Vector3(0.02, 0.02, 0.02), "C41E3A")
	m.box(Vector3(0.28, 1.72, -0.38), Vector3(0.02, 0.02, 0.02), "3A6B3A")
	m.box(Vector3(0.58, 1.64, -0.38), Vector3(0.02, 0.02, 0.02), "C41E3A")


static func letter(m:Joinery, cx: float, cy: float, cz: float, paper: String) -> void:
	m.box(Vector3(cx, cy, cz), Vector3(0.26, 0.20, 0.012), paper)
	m.box(Vector3(cx, cy + 0.04, cz + 0.008), Vector3(0.16, 0.012, 0.006), "8A7A62")
	m.box(Vector3(cx, cy, cz + 0.008), Vector3(0.18, 0.010, 0.006), "8A7A62")
	m.box(Vector3(cx - 0.02, cy - 0.04, cz + 0.008), Vector3(0.14, 0.010, 0.006), "8A7A62")


static func wall_clock(m:Joinery, cx: float, cy: float, cz: float) -> void:
	m.box(Vector3(cx, cy, cz), Vector3(0.36, 0.36, 0.05), "5A341C")
	m.rod(Vector3(cx, cy, cz + 0.02), Vector3(cx, cy, cz + 0.03), 0.15, "F2E6C8", 10)
	m.rod(Vector3(cx, cy, cz + 0.03), Vector3(cx, cy, cz + 0.035), 0.13, "E8DCC0", 10)
	m.box(Vector3(cx, cy, cz + 0.04), Vector3(0.03, 0.03, 0.02), "C4A35A")
	m.rod(Vector3(cx, cy, cz + 0.04), Vector3(cx + 0.09, cy, cz + 0.04), 0.008, "2A1A10", 5)
	m.rod(Vector3(cx, cy, cz + 0.042), Vector3(cx, cy + 0.11, cz + 0.042), 0.006, "2A1A10", 5)
	m.box(Vector3(cx, cy + 0.12, cz + 0.036), Vector3(0.02, 0.02, 0.01), "2A1A10")
	m.box(Vector3(cx + 0.12, cy, cz + 0.036), Vector3(0.02, 0.02, 0.01), "2A1A10")
	m.box(Vector3(cx, cy - 0.12, cz + 0.036), Vector3(0.02, 0.02, 0.01), "2A1A10")
	m.box(Vector3(cx - 0.12, cy, cz + 0.036), Vector3(0.02, 0.02, 0.01), "2A1A10")
	m.box(Vector3(cx, cy + 0.20, cz), Vector3(0.08, 0.04, 0.04), "C4A35A")


static func greenhouse(m:Joinery) -> void:
	m.box(Vector3(0.0, 0.46, -0.10), Vector3(2.10, 0.08, 0.62), "6B4A2A")
	m.box(Vector3(0.0, 0.22, -0.10), Vector3(2.00, 0.40, 0.54), "5A3C22")
	m.box(Vector3(-0.50, 0.22, 0.18), Vector3(0.90, 0.32, 0.03), "6B4A2A")
	m.box(Vector3(0.50, 0.22, 0.18), Vector3(0.90, 0.32, 0.03), "6B4A2A")
	m.rod(Vector3(-0.18, 0.22, 0.20), Vector3(-0.18, 0.22, 0.24), 0.014, "C4A35A", 6)
	m.rod(Vector3(0.18, 0.22, 0.20), Vector3(0.18, 0.22, 0.24), 0.014, "C4A35A", 6)
	m.cone(Vector3(-0.96, 0.0, -0.32), Vector3(-0.94, 0.10, -0.30), 0.04, 0.03, "4A3018", 6)
	m.cone(Vector3(0.96, 0.0, -0.32), Vector3(0.94, 0.10, -0.30), 0.04, 0.03, "4A3018", 6)
	m.cone(Vector3(-0.96, 0.0, 0.12), Vector3(-0.94, 0.10, 0.10), 0.04, 0.03, "4A3018", 6)
	m.cone(Vector3(0.96, 0.0, 0.12), Vector3(0.94, 0.10, 0.10), 0.04, 0.03, "4A3018", 6)
	m.box(Vector3(0.0, 0.51, -0.10), Vector3(2.16, 0.03, 0.66), "C4A35A")
	seedling_pot(m, -0.82, 0.52, -0.18, "C45C26", 0.10, 0.16)
	seedling_pot(m, -0.58, 0.52, -0.08, "B85C38", 0.09, 0.14)
	seedling_pot(m, -0.34, 0.52, -0.20, "D4784A", 0.11, 0.18)
	seedling_pot(m, -0.10, 0.52, -0.06, "C45C26", 0.08, 0.12)
	seedling_pot(m, 0.16, 0.52, -0.18, "B85C38", 0.10, 0.15)
	tomato_cane(m, 0.42, 0.52, -0.10)
	tomato_cane(m, 0.62, 0.52, -0.16)
	empty_pot(m, 0.86, 0.52, -0.04, "C45C26")
	empty_pot(m, -0.88, 0.52, 0.12, "D4784A")
	empty_pot(m, 0.78, 0.52, 0.14, "B85C38")
	watering_can(m, -0.20, 0.52, 0.16)
	m.box(Vector3(0.30, 0.54, 0.18), Vector3(0.16, 0.03, 0.10), "8B5A2B")
	m.rod(Vector3(0.30, 0.56, 0.18), Vector3(0.30, 0.70, 0.18), 0.008, "C4A574", 5)
	m.cone(Vector3(0.30, 0.70, 0.18), Vector3(0.30, 0.78, 0.18), 0.03, 0.01, "3D6B32", 6)
	hanging_basket(m, 0.0, 2.55, -0.28)
	m.rod(Vector3(-0.70, 2.20, -0.42), Vector3(-0.70, 1.70, -0.36), 0.010, "C4A35A", 5)
	m.cone(Vector3(-0.70, 1.70, -0.36), Vector3(-0.70, 1.52, -0.34), 0.06, 0.04, "C45C26", 7)
	m.cone(Vector3(-0.70, 1.58, -0.34), Vector3(-0.74, 1.40, -0.30), 0.02, 0.04, "3D6B32", 5)
	m.cone(Vector3(-0.70, 1.58, -0.34), Vector3(-0.64, 1.38, -0.32), 0.02, 0.04, "4A7A38", 5)


static func seedling_pot(m:Joinery, cx: float, cy: float, cz: float, clay: String, rad: float, tall: float) -> void:
	m.cone(Vector3(cx, cy, cz), Vector3(cx, cy + tall, cz), rad * 0.78, rad, clay, 8)
	m.rod(Vector3(cx, cy + tall - 0.02, cz), Vector3(cx, cy + tall, cz), rad * 1.05, clay, 8)
	m.rod(Vector3(cx, cy + tall - 0.01, cz), Vector3(cx, cy + tall + 0.01, cz), rad * 0.82, "3A2A18", 7)
	m.rod(Vector3(cx, cy + tall, cz), Vector3(cx, cy + tall + 0.10, cz), 0.008, "3D6B32", 5)
	m.box(Vector3(cx - 0.03, cy + tall + 0.08, cz), Vector3(0.05, 0.02, 0.03), "4A7A38")
	m.box(Vector3(cx + 0.03, cy + tall + 0.09, cz + 0.01), Vector3(0.05, 0.02, 0.03), "2F5A28")
	m.box(Vector3(cx, cy + tall + 0.12, cz), Vector3(0.04, 0.02, 0.03), "5A8F42")


static func empty_pot(m:Joinery, cx: float, cy: float, cz: float, clay: String) -> void:
	m.cone(Vector3(cx, cy, cz), Vector3(cx, cy + 0.12, cz), 0.07, 0.09, clay, 8)
	m.rod(Vector3(cx, cy + 0.11, cz), Vector3(cx, cy + 0.13, cz), 0.095, clay, 8)
	m.rod(Vector3(cx, cy + 0.10, cz), Vector3(cx, cy + 0.11, cz), 0.07, "3A2A18", 7)


static func tomato_cane(m:Joinery, cx: float, cy: float, cz: float) -> void:
	m.cone(Vector3(cx, cy, cz), Vector3(cx, cy + 0.16, cz), 0.08, 0.10, "C45C26", 8)
	m.rod(Vector3(cx, cy + 0.15, cz), Vector3(cx, cy + 0.17, cz), 0.105, "C45C26", 8)
	m.rod(Vector3(cx, cy + 0.14, cz), Vector3(cx, cy + 0.16, cz), 0.08, "3A2A18", 7)
	m.rod(Vector3(cx, cy + 0.16, cz), Vector3(cx + 0.02, cy + 0.72, cz), 0.010, "8B6A3A", 5)
	m.rod(Vector3(cx, cy + 0.28, cz), Vector3(cx - 0.06, cy + 0.36, cz + 0.02), 0.008, "3D6B32", 5)
	m.box(Vector3(cx - 0.08, cy + 0.38, cz + 0.02), Vector3(0.07, 0.02, 0.04), "4A7A38")
	m.rod(Vector3(cx + 0.01, cy + 0.44, cz), Vector3(cx + 0.08, cy + 0.50, cz - 0.02), 0.008, "2F5A28", 5)
	m.box(Vector3(cx + 0.10, cy + 0.52, cz - 0.02), Vector3(0.07, 0.02, 0.04), "5A8F42")
	m.box(Vector3(cx + 0.02, cy + 0.40, cz + 0.04), Vector3(0.04, 0.04, 0.04), "C41E3A")
	m.box(Vector3(cx - 0.02, cy + 0.34, cz + 0.03), Vector3(0.035, 0.035, 0.035), "9B1B30")


static func watering_can(m:Joinery, cx: float, cy: float, cz: float) -> void:
	m.cone(Vector3(cx, cy, cz), Vector3(cx, cy + 0.16, cz), 0.09, 0.08, "B87333", 8)
	m.rod(Vector3(cx, cy + 0.16, cz), Vector3(cx, cy + 0.18, cz), 0.06, "C47A3A", 8)
	m.cone(Vector3(cx + 0.08, cy + 0.10, cz), Vector3(cx + 0.26, cy + 0.18, cz + 0.04), 0.022, 0.012, "B87333", 6)
	m.rod(Vector3(cx + 0.26, cy + 0.18, cz + 0.04), Vector3(cx + 0.30, cy + 0.20, cz + 0.05), 0.028, "C4A35A", 7)
	m.rod(Vector3(cx - 0.02, cy + 0.18, cz), Vector3(cx - 0.10, cy + 0.28, cz), 0.012, "C47A3A", 6)
	m.rod(Vector3(cx - 0.10, cy + 0.28, cz), Vector3(cx + 0.04, cy + 0.26, cz), 0.012, "C47A3A", 6)
	m.box(Vector3(cx, cy + 0.08, cz + 0.08), Vector3(0.04, 0.04, 0.01), "C4A35A")


static func hanging_basket(m:Joinery, cx: float, cy: float, cz: float) -> void:
	m.rod(Vector3(cx, cy, -0.42), Vector3(cx, cy - 0.18, cz), 0.008, "C4A35A", 5)
	m.rod(Vector3(cx - 0.10, cy - 0.18, cz), Vector3(cx, cy - 0.28, cz), 0.008, "C4A35A", 5)
	m.rod(Vector3(cx + 0.10, cy - 0.18, cz), Vector3(cx, cy - 0.28, cz), 0.008, "C4A35A", 5)
	m.rod(Vector3(cx, cy - 0.18, cz), Vector3(cx, cy - 0.28, cz), 0.008, "C4A35A", 5)
	m.cone(Vector3(cx, cy - 0.28, cz), Vector3(cx, cy - 0.42, cz), 0.14, 0.10, "8B5A2B", 8)
	m.rod(Vector3(cx, cy - 0.30, cz), Vector3(cx, cy - 0.28, cz), 0.13, "3A2A18", 8)
	m.cone(Vector3(cx, cy - 0.30, cz), Vector3(cx - 0.12, cy - 0.52, cz + 0.04), 0.03, 0.06, "3D6B32", 6)
	m.cone(Vector3(cx, cy - 0.30, cz), Vector3(cx + 0.13, cy - 0.54, cz - 0.02), 0.03, 0.06, "4A7A38", 6)
	m.cone(Vector3(cx, cy - 0.30, cz), Vector3(cx + 0.02, cy - 0.58, cz + 0.06), 0.025, 0.05, "2F5A28", 6)
	m.box(Vector3(cx - 0.06, cy - 0.34, cz + 0.08), Vector3(0.05, 0.04, 0.04), "C45C4A")
	m.box(Vector3(cx + 0.07, cy - 0.36, cz + 0.06), Vector3(0.04, 0.04, 0.04), "E8C872")


static func hearth(m:Joinery) -> void:
	m.box(Vector3(-0.55, 0.08, -0.20), Vector3(1.40, 0.16, 0.48), "6E675C")
	m.box(Vector3(-1.18, 0.70, -0.28), Vector3(0.22, 1.24, 0.28), "7A7368")
	m.box(Vector3(0.08, 0.70, -0.28), Vector3(0.22, 1.24, 0.28), "7A7368")
	m.box(Vector3(-0.55, 1.28, -0.28), Vector3(1.48, 0.18, 0.30), "8A8175")
	m.box(Vector3(-1.18, 0.28, -0.28), Vector3(0.24, 0.18, 0.30), "6B6358")
	m.box(Vector3(0.08, 0.28, -0.28), Vector3(0.24, 0.18, 0.30), "6B6358")
	m.box(Vector3(-1.18, 0.92, -0.28), Vector3(0.20, 0.16, 0.26), "8A8175")
	m.box(Vector3(0.08, 0.88, -0.28), Vector3(0.20, 0.18, 0.26), "6E675C")
	m.box(Vector3(-0.55, 0.62, -0.40), Vector3(1.00, 0.90, 0.08), "3A322C")
	m.box(Vector3(-0.55, 0.18, -0.22), Vector3(0.92, 0.08, 0.28), "4A4038")
	m.box(Vector3(-0.70, 0.22, -0.18), Vector3(0.18, 0.06, 0.10), "E85D04")
	m.box(Vector3(-0.48, 0.24, -0.16), Vector3(0.14, 0.08, 0.10), "FF6B1A")
	m.box(Vector3(-0.58, 0.26, -0.20), Vector3(0.10, 0.06, 0.08), "C41E3A")
	m.box(Vector3(-0.40, 0.22, -0.22), Vector3(0.12, 0.05, 0.08), "E8C872")
	m.box(Vector3(-0.62, 0.28, -0.14), Vector3(0.08, 0.05, 0.06), "FF8A2A")
	m.rod(Vector3(-0.78, 0.20, -0.10), Vector3(-0.42, 0.20, -0.10), 0.012, "2A2420", 6)
	m.rod(Vector3(-0.70, 0.20, -0.24), Vector3(-0.70, 0.20, -0.08), 0.012, "2A2420", 6)
	m.rod(Vector3(-0.50, 0.20, -0.24), Vector3(-0.50, 0.20, -0.08), 0.012, "2A2420", 6)
	m.box(Vector3(-0.55, 1.42, -0.18), Vector3(1.62, 0.08, 0.36), "5A341C")
	m.box(Vector3(-0.55, 1.38, -0.18), Vector3(1.54, 0.03, 0.32), "C4A35A")
	photo(m, -0.92, 1.62, -0.36, "8B3A4A")
	photo(m, -0.62, 1.64, -0.36, "2A5A8A")
	photo(m, -0.32, 1.60, -0.36, "3A6B3A")
	photo(m, -0.04, 1.63, -0.36, "6B4226")
	m.rod(Vector3(-1.28, 0.0, 0.10), Vector3(-1.28, 0.70, 0.08), 0.016, "2A2420", 6)
	m.box(Vector3(-1.28, 0.74, 0.08), Vector3(0.10, 0.04, 0.08), "2A2420")
	m.rod(Vector3(-1.40, 0.0, 0.16), Vector3(-1.38, 0.62, 0.14), 0.014, "3A322C", 6)
	m.box(Vector3(-1.38, 0.66, 0.14), Vector3(0.08, 0.10, 0.04), "4A4038")
	m.box(Vector3(-0.20, 0.06, 0.18), Vector3(0.28, 0.08, 0.16), "5A341C")
	m.box(Vector3(-0.20, 0.12, 0.18), Vector3(0.22, 0.04, 0.12), "6B4226")
	grandfather(m, 1.05, -0.22)


static func photo(m:Joinery, cx: float, cy: float, cz: float, tint: String) -> void:
	m.box(Vector3(cx, cy, cz), Vector3(0.22, 0.26, 0.03), "C4A35A")
	m.box(Vector3(cx, cy, cz + 0.016), Vector3(0.16, 0.20, 0.012), "E8DCC4")
	m.box(Vector3(cx, cy + 0.02, cz + 0.022), Vector3(0.10, 0.10, 0.008), tint)
	m.box(Vector3(cx, cy - 0.06, cz + 0.022), Vector3(0.12, 0.05, 0.008), "8A7A62")


static func grandfather(m:Joinery, cx: float, cz: float) -> void:
	m.box(Vector3(cx, 0.10, cz), Vector3(0.42, 0.20, 0.28), "4A2C16")
	m.box(Vector3(cx, 1.20, cz), Vector3(0.36, 2.00, 0.24), "5A341C")
	m.box(Vector3(cx, 2.28, cz), Vector3(0.42, 0.22, 0.28), "4A2C16")
	m.box(Vector3(cx, 2.44, cz), Vector3(0.28, 0.12, 0.22), "5A341C")
	m.cone(Vector3(cx, 2.50, cz), Vector3(cx, 2.68, cz), 0.10, 0.02, "C4A35A", 7)
	m.box(Vector3(cx, 2.10, cz + 0.13), Vector3(0.28, 0.28, 0.03), "C4A35A")
	m.rod(Vector3(cx, 2.10, cz + 0.14), Vector3(cx, 2.10, cz + 0.15), 0.11, "F2E6C8", 10)
	m.box(Vector3(cx, 2.10, cz + 0.16), Vector3(0.02, 0.02, 0.02), "2A1A10")
	m.rod(Vector3(cx, 2.10, cz + 0.16), Vector3(cx + 0.07, 2.10, cz + 0.16), 0.006, "2A1A10", 5)
	m.rod(Vector3(cx, 2.10, cz + 0.162), Vector3(cx, 2.18, cz + 0.162), 0.005, "2A1A10", 5)
	m.box(Vector3(cx, 1.20, cz + 0.13), Vector3(0.22, 0.70, 0.02), "3A2414")
	m.rod(Vector3(cx, 1.48, cz + 0.10), Vector3(cx, 0.92, cz + 0.10), 0.008, "C4A35A", 5)
	m.rod(Vector3(cx, 0.92, cz + 0.10), Vector3(cx, 0.88, cz + 0.10), 0.04, "C4A35A", 8)
	m.box(Vector3(cx - 0.16, 1.20, cz + 0.12), Vector3(0.03, 1.90, 0.03), "C4A35A")
	m.box(Vector3(cx + 0.16, 1.20, cz + 0.12), Vector3(0.03, 1.90, 0.03), "C4A35A")
	m.box(Vector3(cx, 0.22, cz + 0.14), Vector3(0.30, 0.04, 0.02), "C4A35A")
	m.cone(Vector3(cx - 0.16, 0.0, cz - 0.10), Vector3(cx - 0.16, 0.08, cz - 0.10), 0.03, 0.025, "3E2412", 6)
	m.cone(Vector3(cx + 0.16, 0.0, cz - 0.10), Vector3(cx + 0.16, 0.08, cz - 0.10), 0.03, 0.025, "3E2412", 6)
	m.cone(Vector3(cx - 0.16, 0.0, cz + 0.10), Vector3(cx - 0.16, 0.08, cz + 0.10), 0.03, 0.025, "3E2412", 6)
	m.cone(Vector3(cx + 0.16, 0.0, cz + 0.10), Vector3(cx + 0.16, 0.08, cz + 0.10), 0.03, 0.025, "3E2412", 6)


static func washstand(m:Joinery) -> void:
	m.box(Vector3(-0.20, 0.78, -0.08), Vector3(1.10, 0.06, 0.52), "E8DCC8")
	m.box(Vector3(-0.20, 0.40, -0.08), Vector3(1.02, 0.70, 0.46), "D8CCB4")
	m.box(Vector3(-0.20, 0.28, 0.16), Vector3(0.70, 0.22, 0.03), "C8BCA4")
	m.rod(Vector3(-0.20, 0.28, 0.18), Vector3(-0.20, 0.28, 0.22), 0.014, "C4A35A", 6)
	m.cone(Vector3(-0.64, 0.0, -0.26), Vector3(-0.62, 0.74, -0.24), 0.035, 0.024, "C4B89C", 6)
	m.cone(Vector3(0.24, 0.0, -0.26), Vector3(0.22, 0.74, -0.24), 0.035, 0.024, "C4B89C", 6)
	m.cone(Vector3(-0.64, 0.0, 0.10), Vector3(-0.62, 0.74, 0.08), 0.035, 0.024, "C4B89C", 6)
	m.cone(Vector3(0.24, 0.0, 0.10), Vector3(0.22, 0.74, 0.08), 0.035, 0.024, "C4B89C", 6)
	m.box(Vector3(-0.20, 0.82, -0.08), Vector3(1.14, 0.03, 0.54), "C4A35A")
	m.cone(Vector3(-0.28, 0.84, -0.06), Vector3(-0.28, 0.92, -0.06), 0.16, 0.18, "F2EDE4", 8)
	m.rod(Vector3(-0.28, 0.90, -0.06), Vector3(-0.28, 0.93, -0.06), 0.17, "E8E0D4", 8)
	m.rod(Vector3(-0.28, 0.86, -0.06), Vector3(-0.28, 0.88, -0.06), 0.12, "D0E4F0", 8)
	jug(m, 0.18, 0.84, -0.02)
	oval_mirror(m, -0.20, 1.72, -0.40)
	lamp(m, -0.62, 0.84, -0.18)
	m.box(Vector3(0.22, 0.86, 0.12), Vector3(0.16, 0.03, 0.10), "F4F0E8")
	m.box(Vector3(0.22, 0.89, 0.12), Vector3(0.14, 0.02, 0.08), "E8E4DC")
	m.box(Vector3(-0.02, 0.85, 0.16), Vector3(0.08, 0.03, 0.05), "E8D8C0")
	m.rod(Vector3(0.70, 2.10, -0.42), Vector3(0.70, 1.96, -0.36), 0.012, "C4A35A", 6)
	towel(m, 0.70, 1.70, -0.32)
	m.rod(Vector3(1.18, 2.20, -0.42), Vector3(1.18, 2.06, -0.36), 0.012, "C4A35A", 6)
	shirt(m, 1.18, 1.62, -0.30)
	m.box(Vector3(-0.20, 0.04, 0.28), Vector3(0.70, 0.03, 0.22), "C8BCA8")
	m.box(Vector3(0.40, 0.06, 0.20), Vector3(0.18, 0.08, 0.12), "6B4226")


static func jug(m:Joinery, cx: float, cy: float, cz: float) -> void:
	m.cone(Vector3(cx, cy, cz), Vector3(cx + 0.06, cy + 0.20, cz + 0.04), 0.07, 0.055, "3A6EA5", 8)
	m.rod(Vector3(cx + 0.06, cy + 0.20, cz + 0.04), Vector3(cx + 0.08, cy + 0.24, cz + 0.05), 0.04, "5B8FBF", 8)
	m.cone(Vector3(cx + 0.10, cy + 0.16, cz + 0.05), Vector3(cx + 0.18, cy + 0.20, cz + 0.08), 0.02, 0.012, "3A6EA5", 6)
	m.rod(Vector3(cx - 0.02, cy + 0.10, cz), Vector3(cx - 0.08, cy + 0.18, cz + 0.02), 0.012, "5B8FBF", 6)
	m.rod(Vector3(cx - 0.08, cy + 0.18, cz + 0.02), Vector3(cx + 0.02, cy + 0.22, cz + 0.04), 0.012, "5B8FBF", 6)
	m.box(Vector3(cx + 0.04, cy + 0.10, cz + 0.08), Vector3(0.04, 0.05, 0.01), "F2EDE4")
	m.rod(Vector3(cx + 0.01, cy + 0.02, cz + 0.01), Vector3(cx + 0.02, cy + 0.04, cz + 0.01), 0.065, "C4A35A", 8)


static func oval_mirror(m:Joinery, cx: float, cy: float, cz: float) -> void:
	m.box(Vector3(cx, cy, cz), Vector3(0.40, 0.54, 0.03), "C4A35A")
	m.box(Vector3(cx, cy, cz), Vector3(0.48, 0.30, 0.028), "C4A35A")
	m.box(Vector3(cx, cy, cz + 0.012), Vector3(0.32, 0.44, 0.016), "A8C4D4")
	m.box(Vector3(cx, cy, cz + 0.012), Vector3(0.40, 0.24, 0.014), "B7D0DC")
	m.box(Vector3(cx, cy + 0.28, cz), Vector3(0.10, 0.06, 0.03), "B8860B")
	m.box(Vector3(cx, cy - 0.28, cz), Vector3(0.10, 0.06, 0.03), "B8860B")
	m.box(Vector3(cx - 0.24, cy, cz), Vector3(0.05, 0.10, 0.03), "B8860B")
	m.box(Vector3(cx + 0.24, cy, cz), Vector3(0.05, 0.10, 0.03), "B8860B")
	m.box(Vector3(cx - 0.06, cy + 0.08, cz + 0.02), Vector3(0.08, 0.16, 0.006), "D8E8F0")
	m.rod(Vector3(cx, cy - 0.30, cz), Vector3(cx, cy - 0.42, cz + 0.02), 0.012, "C4A35A", 6)


static func lamp(m:Joinery, cx: float, cy: float, cz: float) -> void:
	m.rod(Vector3(cx, cy, cz), Vector3(cx, cy + 0.04, cz), 0.05, "C4A35A", 8)
	m.cone(Vector3(cx, cy + 0.04, cz), Vector3(cx, cy + 0.16, cz), 0.04, 0.03, "B8860B", 7)
	m.rod(Vector3(cx, cy + 0.16, cz), Vector3(cx, cy + 0.28, cz), 0.012, "C4A35A", 6)
	m.cone(Vector3(cx, cy + 0.26, cz), Vector3(cx, cy + 0.40, cz), 0.08, 0.05, "F2E6C8", 8)
	m.box(Vector3(cx, cy + 0.32, cz), Vector3(0.04, 0.06, 0.04), "E8C872")
	m.rod(Vector3(cx, cy + 0.40, cz), Vector3(cx, cy + 0.43, cz), 0.02, "C4A35A", 6)


static func towel(m:Joinery, cx: float, cy: float, cz: float) -> void:
	m.box(Vector3(cx, cy, cz), Vector3(0.22, 0.50, 0.04), "E8E0D4")
	m.box(Vector3(cx, cy + 0.18, cz + 0.01), Vector3(0.22, 0.04, 0.03), "3A6EA5")
	m.box(Vector3(cx - 0.04, cy - 0.10, cz + 0.02), Vector3(0.10, 0.28, 0.03), "F4F0E8")
	m.box(Vector3(cx + 0.06, cy - 0.16, cz + 0.01), Vector3(0.08, 0.22, 0.03), "E0D8CC")
	m.box(Vector3(cx, cy + 0.24, cz), Vector3(0.06, 0.04, 0.04), "C4A35A")


static func shirt(m:Joinery, cx: float, cy: float, cz: float) -> void:
	m.box(Vector3(cx, cy, cz), Vector3(0.28, 0.42, 0.05), "F4F0E8")
	m.box(Vector3(cx, cy + 0.18, cz + 0.01), Vector3(0.16, 0.08, 0.04), "E8E4DC")
	m.box(Vector3(cx - 0.18, cy + 0.10, cz), Vector3(0.12, 0.22, 0.04), "F4F0E8")
	m.box(Vector3(cx + 0.18, cy + 0.08, cz + 0.01), Vector3(0.12, 0.20, 0.04), "F0ECE4")
	m.box(Vector3(cx, cy + 0.22, cz + 0.02), Vector3(0.10, 0.04, 0.03), "E8E0D4")
	m.box(Vector3(cx, cy + 0.06, cz + 0.03), Vector3(0.02, 0.02, 0.01), "C4A35A")
	m.box(Vector3(cx, cy - 0.02, cz + 0.03), Vector3(0.02, 0.02, 0.01), "C4A35A")
	m.box(Vector3(cx, cy - 0.10, cz + 0.03), Vector3(0.02, 0.02, 0.01), "C4A35A")
	m.box(Vector3(cx - 0.04, cy - 0.20, cz + 0.01), Vector3(0.12, 0.08, 0.04), "E8E4DC")
	m.box(Vector3(cx + 0.05, cy - 0.22, cz), Vector3(0.10, 0.06, 0.04), "F4F0E8")
	m.rod(Vector3(cx, cy + 0.24, cz), Vector3(cx, cy + 0.40, cz - 0.04), 0.010, "C4A35A", 5)
	m.box(Vector3(cx, cy + 0.12, cz + 0.028), Vector3(0.01, 0.28, 0.008), "D8D0C4")
