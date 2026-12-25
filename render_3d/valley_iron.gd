extends RefCounted
const Joinery:=preload("res://render_3d/joinery.gd")

const C_CHERRY: String = "A82424"
const C_CHERRY_HI: String = "C23834"
const C_CHERRY_DK: String = "7A191B"
const C_CREAM: String = "E8DFC8"
const C_CREAM_DK: String = "C7BDA4"
const C_BRASS: String = "D4A438"
const C_BRASS_HI: String = "F0C454"
const C_BRASS_DK: String = "9C7222"
const C_IRON: String = "2D3036"
const C_STEEL: String = "464B52"
const C_SOOT: String = "1B1D20"
const C_TYRE: String = "232528"
const C_TREAD: String = "313438"
const C_LEATHER: String = "3D281C"
const C_LAMP: String = "F7E59C"
const C_AMBER: String = "E07A26"
const C_RUBY: String = "C92820"
const C_TWEED: String = "4F5E42"
const C_TWEED_DK: String = "3B4632"
const C_VEST: String = "8F4A26"
const C_SKIN: String = "E4AD86"
const C_HAIR: String = "6A4A34"
const C_STONE: String = "7A756B"
const C_CONCRETE: String = "969084"
const C_ZINC: String = "8E99A2"
const C_ZINC_DK: String = "737E87"
const C_ZINC_HI: String = "A6B0B9"
const C_SKYLIGHT: String = "C6D6DF"
const C_OAK: String = "6E4E32"
const C_SAGE: String = "5A7256"
const C_HAY: String = "BA8E4A"


static func tractor(m:Joinery,occupied:=true) -> void:
	# Chassis, sump, engine block, brass fuel bowl and front counterweights
	m.box(Vector3(0.0, 0.56, -0.25), Vector3(0.46, 0.22, 2.82), C_IRON)
	m.box(Vector3(0.0, 0.40, -0.72), Vector3(0.36, 0.14, 0.84), C_IRON)
	m.box(Vector3(0.0, 0.78, -0.72), Vector3(0.50, 0.26, 0.90), C_IRON)
	m.box(Vector3(0.0, 0.94, -0.72), Vector3(0.44, 0.10, 0.84), C_STEEL)
	m.cone(Vector3(0.27, 0.78, -0.92), Vector3(0.27, 0.86, -0.92), 0.032, 0.038, C_BRASS, 10)
	m.rod(Vector3(0.27, 0.84, -0.92), Vector3(0.25, 0.92, -0.35), 0.014, C_BRASS_HI, 6)
	m.box(Vector3(0.0, 0.55, -1.75), Vector3(0.54, 0.20, 0.20), C_IRON)
	m.box(Vector3(0.0, 0.58, -1.81), Vector3(0.44, 0.26, 0.14), C_STEEL)
	m.rod(Vector3(0.0, 0.42, -1.87), Vector3(0.0, 0.75, -1.87), 0.022, C_BRASS, 8)
	m.cone(Vector3(0.0, 0.74, -1.87), Vector3(0.0, 0.78, -1.87), 0.034, 0.028, C_BRASS_HI, 8)

	# Weathered cherry red 1970s bonnet, brass radiator cap and side flashes
	m.box(Vector3(0.0, 1.12, -0.87), Vector3(0.66, 0.36, 1.58), C_CHERRY)
	m.box(Vector3(0.0, 1.32, -0.86), Vector3(0.54, 0.08, 1.54), C_CHERRY_HI)
	m.box(Vector3(0.0, 0.81, -1.44), Vector3(0.64, 0.28, 0.44), C_CHERRY_DK)
	m.cone(Vector3(0.0, 1.35, -1.50), Vector3(0.0, 1.40, -1.50), 0.032, 0.028, C_BRASS_DK, 10)
	m.cone(Vector3(0.0, 1.40, -1.50), Vector3(0.0, 1.43, -1.50), 0.048, 0.042, C_BRASS_HI, 10)

	# Front grille, louvres and brass medallion facing -Z
	m.box(Vector3(0.0, 1.00, -1.665), Vector3(0.62, 0.62, 0.04), C_CREAM)
	m.box(Vector3(0.0, 0.99, -1.675), Vector3(0.50, 0.50, 0.03), C_SOOT)
	for g_idx: int in range(4):
		var gy: float = 0.81 + float(g_idx) * 0.11
		m.box(Vector3(0.0, gy, -1.688), Vector3(0.48, 0.032, 0.025), C_CREAM_DK)
	m.rod(Vector3(0.0, 0.75, -1.692), Vector3(0.0, 1.23, -1.692), 0.016, C_BRASS, 7)
	m.cone(Vector3(0.0, 1.24, -1.675), Vector3(0.0, 1.24, -1.705), 0.055, 0.045, C_BRASS_HI, 12)

	# Front axle at z = -1.25, y = 0.48 and steering linkage
	m.beam(Vector3(-0.74, 0.48, -1.25), Vector3(0.74, 0.48, -1.25), 0.09, C_IRON)
	m.rod(Vector3(-0.66, 0.55, -1.10), Vector3(0.66, 0.55, -1.10), 0.018, C_STEEL, 7)
	m.rod(Vector3(-0.68, 0.58, -1.22), Vector3(-0.30, 0.74, -0.18), 0.018, C_STEEL, 7)

	# Exhaust manifold, vertical silencer stack and tilted brass rain flapper
	m.box(Vector3(-0.27, 0.94, -0.76), Vector3(0.08, 0.09, 0.62), C_IRON)
	m.rod(Vector3(-0.29, 0.96, -0.82), Vector3(-0.40, 1.32, -0.82), 0.036, C_STEEL, 8)
	m.cone(Vector3(-0.40, 1.30, -0.82), Vector3(-0.40, 1.92, -0.82), 0.072, 0.072, C_SOOT, 12)
	m.rod(Vector3(-0.40, 1.90, -0.82), Vector3(-0.40, 2.30, -0.82), 0.036, C_STEEL, 8)
	m.cone(Vector3(-0.40, 2.30, -0.82), Vector3(-0.42, 2.34, -0.80), 0.052, 0.048, C_BRASS_HI, 10)

	# Rear ploughing work lamp on cab roof
	m.cone(Vector3(0.38, 2.25, 1.34), Vector3(0.38, 2.23, 1.42), 0.045, 0.068, C_BRASS, 10)
	m.cone(Vector3(0.38, 2.23, 1.42), Vector3(0.38, 2.22, 1.435), 0.060, 0.045, C_LAMP, 10)

	# Floorplate, left boarding step, dashboard cowl, steering wheel, lever and seat
	m.box(Vector3(0.0, 0.70, 0.46), Vector3(1.02, 0.06, 1.14), C_IRON)
	m.rod(Vector3(-0.50, 0.70, -0.06), Vector3(-0.54, 0.38, -0.06), 0.016, C_STEEL, 6)
	m.rod(Vector3(-0.50, 0.70, 0.14), Vector3(-0.54, 0.38, 0.14), 0.016, C_STEEL, 6)
	m.box(Vector3(-0.54, 0.38, 0.04), Vector3(0.12, 0.03, 0.24), C_STEEL)
	m.box(Vector3(0.0, 1.02, -0.02), Vector3(0.64, 0.58, 0.16), C_CHERRY_DK)
	m.cone(Vector3(-0.12, 1.24, 0.05), Vector3(-0.12, 1.27, 0.08), 0.048, 0.048, C_BRASS_HI, 10)
	m.cone(Vector3(0.12, 1.24, 0.05), Vector3(0.12, 1.27, 0.08), 0.048, 0.048, C_BRASS_HI, 10)
	m.cone(Vector3(0.0, 1.16, 0.02), Vector3(0.0, 1.45, 0.24), 0.038, 0.028, C_IRON, 10)
	m.cone(Vector3(0.0, 1.44, 0.23), Vector3(0.0, 1.48, 0.26), 0.045, 0.035, C_BRASS_HI, 10)
	m.rod(Vector3(-0.18, 1.46, 0.25), Vector3(0.18, 1.46, 0.25), 0.012, C_STEEL, 6)
	for sw_i: int in range(6):
		var a0: float = float(sw_i) * TAU / 6.0
		var a1: float = float(sw_i + 1) * TAU / 6.0
		var p0: Vector3 = Vector3(cos(a0) * 0.18, 1.46 + sin(a0) * 0.108, 0.25 - sin(a0) * 0.144)
		var p1: Vector3 = Vector3(cos(a1) * 0.18, 1.46 + sin(a1) * 0.108, 0.25 - sin(a1) * 0.144)
		m.rod(p0, p1, 0.018, C_LEATHER, 6)
	m.rod(Vector3(0.08, 0.73, 0.22), Vector3(0.14, 1.16, 0.34), 0.014, C_STEEL, 6)
	m.cone(Vector3(0.14, 1.15, 0.34), Vector3(0.15, 1.20, 0.35), 0.026, 0.022, C_BRASS_HI, 8)
	m.cone(Vector3(0.0, 0.73, 0.80), Vector3(0.0, 1.10, 0.76), 0.07, 0.05, C_IRON, 8)
	m.box(Vector3(0.0, 1.12, 0.74), Vector3(0.42, 0.08, 0.38), C_LEATHER)
	m.box(Vector3(0.0, 1.28, 0.92), Vector3(0.40, 0.24, 0.07), C_LEATHER)

	# Safety cab roof and crossbars
	m.rod(Vector3(-0.50, 1.36, -0.01), Vector3(0.50, 1.36, -0.01), 0.022, C_CHERRY, 7)
	m.rod(Vector3(-0.50, 1.68, 1.37), Vector3(0.50, 1.68, 1.37), 0.022, C_CHERRY, 7)
	m.box(Vector3(0.0, 2.35, 0.69), Vector3(1.06, 0.06, 1.34), C_CHERRY)
	m.box(Vector3(0.0, 2.40, 0.69), Vector3(1.00, 0.05, 1.26), C_CREAM)
	m.box(Vector3(0.0, 2.32, -0.02), Vector3(1.02, 0.04, 0.12), C_CHERRY_DK)

	# Friendly Yorkshire farmer driver seated facing -Z
	if occupied:
		m.box(Vector3(0.0, 1.41, 0.73), Vector3(0.36, 0.42, 0.24), C_TWEED)
		m.box(Vector3(0.0, 1.40, 0.605), Vector3(0.24, 0.36, 0.03), C_VEST)
		m.cone(Vector3(0.0, 1.63, 0.71), Vector3(0.0, 1.85, 0.69), 0.095, 0.105, C_SKIN, 12)
		m.cone(Vector3(0.0, 1.75, 0.60), Vector3(0.0, 1.74, 0.56), 0.026, 0.016, C_SKIN, 8)
		m.rod(Vector3(-0.055, 1.71, 0.585), Vector3(0.055, 1.71, 0.585), 0.020, C_HAIR, 7)
		m.cone(Vector3(0.0, 1.83, 0.70), Vector3(0.0, 1.90, 0.67), 0.122, 0.105, C_TWEED, 12)
		m.box(Vector3(0.0, 1.84, 0.57), Vector3(0.18, 0.025, 0.12), C_TWEED_DK)

	# Rear differential at z = 1.0, y = 0.78, PTO, drawbar and central top link
	m.box(Vector3(0.0, 0.78, 1.02), Vector3(0.46, 0.36, 0.42), C_IRON)
	m.box(Vector3(0.0, 0.71, 1.27), Vector3(0.16, 0.09, 0.12), C_BRASS_DK)
	m.cone(Vector3(0.0, 0.67, 1.23), Vector3(0.0, 0.67, 1.38), 0.036, 0.032, C_STEEL, 8)
	m.box(Vector3(0.0, 0.44, 1.42), Vector3(0.10, 0.04, 0.64), C_IRON)
	m.rod(Vector3(0.0, 0.39, 1.68), Vector3(0.0, 0.52, 1.68), 0.018, C_BRASS_HI, 7)
	m.rod(Vector3(0.0, 0.92, 1.22), Vector3(0.0, 0.82, 1.84), 0.022, C_STEEL, 7)
	m.cone(Vector3(0.0, 0.88, 1.44), Vector3(0.0, 0.85, 1.64), 0.036, 0.036, C_BRASS, 8)

	# Symmetric left and right components (width exact 2.00m, length exact 3.80m)
	for side_i: int in range(2):
		var sx: float = -1.0 if side_i == 0 else 1.0

		# Hood cream stripe and brass trim
		m.box(Vector3(sx * 0.335, 1.16, -0.87), Vector3(0.015, 0.08, 1.48), C_CREAM)
		m.rod(Vector3(sx * 0.345, 1.16, -1.60), Vector3(sx * 0.345, 1.16, -0.14), 0.012, C_BRASS, 6)

		# Front kingpins and steering arms
		m.cone(Vector3(sx * 0.70, 0.41, -1.25), Vector3(sx * 0.70, 0.61, -1.25), 0.05, 0.045, C_STEEL, 10)
		m.rod(Vector3(sx * 0.70, 0.55, -1.25), Vector3(sx * 0.66, 0.55, -1.10), 0.022, C_STEEL, 7)

		# Stalk headlights with brass bezels
		m.rod(Vector3(sx * 0.32, 1.02, -1.52), Vector3(sx * 0.46, 1.06, -1.52), 0.022, C_IRON, 7)
		m.cone(Vector3(sx * 0.46, 1.06, -1.46), Vector3(sx * 0.46, 1.06, -1.57), 0.055, 0.095, C_CHERRY, 12)
		m.cone(Vector3(sx * 0.46, 1.06, -1.57), Vector3(sx * 0.46, 1.06, -1.60), 0.098, 0.096, C_BRASS_HI, 12)
		m.cone(Vector3(sx * 0.46, 1.06, -1.60), Vector3(sx * 0.46, 1.06, -1.615), 0.086, 0.065, C_LAMP, 12)

		# Front mudguards clearing 0.48m front tyres
		m.rod(Vector3(sx * 0.59, 0.58, -1.25), Vector3(sx * 0.59, 1.02, -1.25), 0.018, C_IRON, 6)
		m.box(Vector3(sx * 0.76, 1.03, -1.25), Vector3(0.34, 0.04, 0.48), C_CHERRY)

		# Rear full-width mudguards clearing 0.78m rear tyres, grab handles and lamps
		m.box(Vector3(sx * 0.53, 1.18, 0.98), Vector3(0.04, 0.92, 1.32), C_CHERRY_DK)
		m.box(Vector3(sx * 0.77, 1.64, 1.00), Vector3(0.46, 0.05, 0.92), C_CHERRY_HI)
		m.beam(Vector3(sx * 0.66, 1.12, 0.12), Vector3(sx * 0.66, 1.63, 0.56), 0.22, C_CHERRY)
		m.beam(Vector3(sx * 0.88, 1.12, 0.12), Vector3(sx * 0.88, 1.63, 0.56), 0.22, C_CHERRY)
		m.beam(Vector3(sx * 0.66, 1.63, 1.44), Vector3(sx * 0.66, 1.14, 1.82), 0.22, C_CHERRY)
		m.beam(Vector3(sx * 0.88, 1.63, 1.44), Vector3(sx * 0.88, 1.14, 1.82), 0.22, C_CHERRY)
		m.rod(Vector3(sx * 0.78, 1.68, 0.72), Vector3(sx * 0.78, 1.68, 1.02), 0.018, C_BRASS_HI, 7)
		m.box(Vector3(sx * 0.80, 1.69, 0.58), Vector3(0.10, 0.06, 0.06), C_AMBER)
		m.box(Vector3(sx * 0.80, 1.40, 1.66), Vector3(0.11, 0.07, 0.06), C_RUBY)

		# Cab pillars, roof rails and wing mirrors
		m.beam(Vector3(sx * 0.50, 1.30, -0.02), Vector3(sx * 0.48, 2.32, 0.08), 0.055, C_CREAM)
		m.beam(Vector3(sx * 0.50, 1.65, 1.38), Vector3(sx * 0.48, 2.32, 1.30), 0.055, C_CREAM)
		m.beam(Vector3(sx * 0.48, 2.30, 0.08), Vector3(sx * 0.48, 2.30, 1.30), 0.05, C_CREAM)
		m.rod(Vector3(sx * 0.49, 1.94, 0.04), Vector3(sx * 0.67, 1.96, 0.00), 0.012, C_STEEL, 6)
		m.box(Vector3(sx * 0.68, 1.95, 0.00), Vector3(0.03, 0.16, 0.10), C_IRON)

		# Driver limbs and hands gripping steering wheel
		if occupied:
			m.box(Vector3(sx * 0.15, 0.78, 0.34), Vector3(0.11, 0.10, 0.22), C_LEATHER)
			m.rod(Vector3(sx * 0.15, 0.82, 0.38), Vector3(sx * 0.14, 1.12, 0.46), 0.062, C_TWEED_DK, 8)
			m.rod(Vector3(sx * 0.14, 1.12, 0.46), Vector3(sx * 0.12, 1.20, 0.73), 0.072, C_TWEED_DK, 8)
			m.rod(Vector3(sx * 0.20, 1.55, 0.71), Vector3(sx * 0.23, 1.41, 0.49), 0.055, C_TWEED, 8)
			m.rod(Vector3(sx * 0.23, 1.41, 0.49), Vector3(sx * 0.18, 1.45, 0.28), 0.048, C_TWEED, 8)
			m.cone(Vector3(sx * 0.18, 1.45, 0.28), Vector3(sx * 0.16, 1.46, 0.23), 0.042, 0.036, C_SKIN, 8)

		# Rear axle trumpets and three-point hitch arms reaching z = 1.90
		m.cone(Vector3(sx * 0.22, 0.78, 1.00), Vector3(sx * 0.76, 0.78, 1.00), 0.14, 0.095, C_IRON, 12)
		m.beam(Vector3(sx * 0.26, 0.56, 1.22), Vector3(sx * 0.36, 0.50, 1.86), 0.055, C_STEEL)
		m.cone(Vector3(sx * 0.36, 0.50, 1.83), Vector3(sx * 0.36, 0.50, 1.90), 0.042, 0.042, C_BRASS, 10)
		m.rod(Vector3(sx * 0.24, 1.02, 1.18), Vector3(sx * 0.30, 0.96, 1.50), 0.028, C_IRON, 7)
		m.rod(Vector3(sx * 0.30, 0.96, 1.50), Vector3(sx * 0.31, 0.53, 1.54), 0.020, C_BRASS_DK, 7)


static func wheel(m:Joinery, rear: bool) -> void:
	var half_w: float = 0.22 if rear else 0.16
	var x_core: float = 0.17 if rear else 0.12
	var r_carcass: float = 0.746 if rear else 0.458
	var r_sidewall: float = 0.675 if rear else 0.405
	var r_lug: float = 0.753 if rear else 0.461
	var lug_rad: float = 0.027 if rear else 0.019
	var x_lug_out: float = 0.193 if rear else 0.141
	var x_lug_in: float = 0.020 if rear else 0.016
	var lug_count: int = 8 if rear else 6
	var cyl_sides: int = 20 if rear else 18

	# Tyre carcass and rounded sidewalls spanning exact 0.44m rear / 0.32m front width
	m.cone(Vector3(-x_core, 0.0, 0.0), Vector3(x_core, 0.0, 0.0), r_carcass, r_carcass, C_TYRE, cyl_sides)
	for side_i: int in range(2):
		var sx: float = -1.0 if side_i == 0 else 1.0
		m.cone(Vector3(sx * x_core, 0.0, 0.0), Vector3(sx * half_w, 0.0, 0.0), r_carcass, r_sidewall, C_TYRE, cyl_sides)

		# Hub details on both +X and -X sides: cream rim, wheel disc, iron boss, brass cap and lug studs
		var r_rim_a: float = 0.49 if rear else 0.29
		var r_rim_b: float = 0.47 if rear else 0.275
		var r_disc_a: float = 0.42 if rear else 0.24
		var r_disc_b: float = 0.38 if rear else 0.21
		var r_boss_a: float = 0.14 if rear else 0.095
		var r_boss_b: float = 0.11 if rear else 0.075
		var r_cap_a: float = 0.075 if rear else 0.055
		var r_cap_b: float = 0.055 if rear else 0.040
		var r_bolt_circle: float = 0.21 if rear else 0.135
		var bolt_rad: float = 0.022 if rear else 0.016

		m.cone(Vector3(sx * half_w, 0.0, 0.0), Vector3(sx * (half_w + 0.006), 0.0, 0.0), r_rim_a, r_rim_b, C_CREAM, 16)
		m.cone(Vector3(sx * (half_w + 0.006), 0.0, 0.0), Vector3(sx * (half_w + 0.013), 0.0, 0.0), r_disc_a, r_disc_b, C_CREAM_DK, 16)
		m.cone(Vector3(sx * (half_w + 0.013), 0.0, 0.0), Vector3(sx * (half_w + 0.036), 0.0, 0.0), r_boss_a, r_boss_b, C_IRON, 12)
		m.cone(Vector3(sx * (half_w + 0.036), 0.0, 0.0), Vector3(sx * (half_w + 0.050), 0.0, 0.0), r_cap_a, r_cap_b, C_BRASS_HI, 10)

		for b_idx: int in range(4):
			var b_ang: float = float(b_idx) * TAU / 4.0 + 0.39
			var by: float = sin(b_ang) * r_bolt_circle
			var bz: float = cos(b_ang) * r_bolt_circle
			m.rod(Vector3(sx * (half_w + 0.011), by, bz), Vector3(sx * (half_w + 0.026), by, bz), bolt_rad, C_BRASS, 6)

	# Herringbone V-chevron tread blocks built from rods reaching exact 0.78m rear / 0.48m front radius
	for l_idx: int in range(lug_count):
		var ang_a: float = float(l_idx) * TAU / float(lug_count)
		var ang_b: float = ang_a + 0.16
		var ya: float = sin(ang_a) * r_lug
		var za: float = cos(ang_a) * r_lug
		var yb: float = sin(ang_b) * r_lug
		var zb: float = cos(ang_b) * r_lug
		m.rod(Vector3(-x_lug_out, ya, za), Vector3(-x_lug_in, yb, zb), lug_rad, C_TREAD, 7)
		m.rod(Vector3(x_lug_out, ya, za), Vector3(x_lug_in, yb, zb), lug_rad, C_TREAD, 7)


static func silo(m:Joinery, p: Vector3) -> void:
	# 6.0m ground apron and Yorkshire millstone grit plinth centred at p
	m.box(p + Vector3(0.0, 0.10, 0.0), Vector3(6.0, 0.20, 6.0), C_CONCRETE)
	m.cone(p + Vector3(0.0, 0.20, 0.0), p + Vector3(0.0, 1.40, 0.0), 2.45, 2.35, C_STONE, 14)
	m.cone(p + Vector3(0.0, 1.40, 0.0), p + Vector3(0.0, 1.52, 0.0), 2.42, 2.40, C_CONCRETE, 14)

	# Galvanized cylindrical silo tower courses and brass tension hoop bands
	m.cone(p + Vector3(0.0, 1.52, 0.0), p + Vector3(0.0, 3.80, 0.0), 2.25, 2.25, C_ZINC, 16)
	m.cone(p + Vector3(0.0, 3.80, 0.0), p + Vector3(0.0, 6.05, 0.0), 2.25, 2.25, C_ZINC_DK, 16)
	m.cone(p + Vector3(0.0, 6.05, 0.0), p + Vector3(0.0, 8.20, 0.0), 2.25, 2.25, C_ZINC, 16)
	for h_idx: int in range(4):
		var hy: float = 2.30 + float(h_idx) * 1.75
		m.cone(p + Vector3(0.0, hy, 0.0), p + Vector3(0.0, hy + 0.09, 0.0), 2.285, 2.285, C_BRASS_DK, 16)

	# Domed conical roof, brass ventilator cupola and lightning finial
	m.cone(p + Vector3(0.0, 8.20, 0.0), p + Vector3(0.0, 8.32, 0.0), 2.38, 2.32, C_ZINC_DK, 16)
	m.cone(p + Vector3(0.0, 8.32, 0.0), p + Vector3(0.0, 9.35, 0.0), 2.32, 1.35, C_ZINC_HI, 16)
	m.cone(p + Vector3(0.0, 9.35, 0.0), p + Vector3(0.0, 10.05, 0.0), 1.35, 0.40, C_ZINC, 16)
	m.cone(p + Vector3(0.0, 10.05, 0.0), p + Vector3(0.0, 10.42, 0.0), 0.36, 0.36, C_BRASS, 12)
	m.cone(p + Vector3(0.0, 10.42, 0.0), p + Vector3(0.0, 10.66, 0.0), 0.48, 0.03, C_BRASS_HI, 12)
	m.rod(p + Vector3(0.0, 10.60, 0.0), p + Vector3(0.0, 11.05, 0.0), 0.022, C_BRASS_HI, 7)

	# Front heritage-sage inspection door and brass latch bar
	m.box(p + Vector3(0.0, 1.12, -2.32), Vector3(1.04, 1.84, 0.24), C_OAK)
	m.box(p + Vector3(0.0, 1.10, -2.41), Vector3(0.86, 1.68, 0.08), C_SAGE)
	m.rod(p + Vector3(0.22, 1.12, -2.47), Vector3(0.36, 1.12, -2.47), 0.024, C_BRASS_HI, 7)

	# Side unloading chute, discharge hopper, auger pipe, feed bin and brass valve wheel
	m.box(p + Vector3(2.30, 4.95, 0.0), Vector3(0.52, 6.20, 0.58), C_ZINC_DK)
	m.box(p + Vector3(2.26, 8.22, 0.0), Vector3(0.60, 0.38, 0.62), C_ZINC_HI)
	m.cone(p + Vector3(2.30, 1.85, 0.0), p + Vector3(2.30, 1.25, 0.0), 0.32, 0.14, C_SAGE, 10)
	m.rod(p + Vector3(2.30, 1.32, 0.04), Vector3(2.25, 0.62, 1.05), 0.085, C_ZINC, 10)
	m.box(p + Vector3(2.25, 0.48, 1.08), Vector3(0.88, 0.56, 0.88), C_STONE)
	m.cone(p + Vector3(2.58, 1.56, 0.0), p + Vector3(2.65, 1.56, 0.0), 0.14, 0.13, C_BRASS_HI, 10)

	# External access ladder on -X face
	m.rod(p + Vector3(-2.36, 0.20, -0.22), p + Vector3(-2.36, 8.38, -0.22), 0.024, C_STEEL, 7)
	m.rod(p + Vector3(-2.36, 0.20, 0.22), p + Vector3(-2.36, 8.38, 0.22), 0.024, C_STEEL, 7)
	for r_idx: int in range(7):
		var ry: float = 0.95 + float(r_idx) * 1.05
		m.rod(p + Vector3(-2.36, ry, -0.22), p + Vector3(-2.36, ry, 0.22), 0.018, C_BRASS, 6)


static func shed(m:Joinery, p: Vector3) -> void:
	# 14.0m wide dairy concrete floor slab, stall standing platform and hay-filled feed manger
	m.box(p + Vector3(0.0, 0.09, 0.0), Vector3(14.0, 0.18, 8.20), C_CONCRETE)
	m.box(p + Vector3(-0.45, 0.23, 1.60), Vector3(11.6, 0.10, 3.60), C_CONCRETE)
	m.box(p + Vector3(-0.45, 0.36, -0.52), Vector3(11.4, 0.36, 0.72), C_OAK)
	m.box(p + Vector3(-0.45, 0.56, -0.52), Vector3(11.1, 0.10, 0.50), C_HAY)

	# Open-sided Yorkshire dry-stone dwarf walls and rear upper windbreak
	m.box(p + Vector3(0.0, 0.78, 3.84), Vector3(13.3, 1.20, 0.36), C_STONE)
	m.box(p + Vector3(0.0, 1.42, 3.84), Vector3(13.4, 0.08, 0.42), C_CONCRETE)
	m.box(p + Vector3(0.0, 2.30, 3.86), Vector3(13.1, 1.68, 0.08), C_ZINC_DK)
	for end_i: int in range(2):
		var ex: float = -6.58 if end_i == 0 else 6.58
		m.box(p + Vector3(ex, 0.72, 0.05), Vector3(0.36, 1.08, 7.64), C_STONE)
		m.box(p + Vector3(ex, 1.30, 0.05), Vector3(0.42, 0.08, 7.72), C_CONCRETE)

	# Five portal bays of oak posts, sloped roof rafters, collar ties and ridge purlin
	for bay_i: int in range(5):
		var post_x: float = -6.50 + float(bay_i) * 3.25
		m.box(p + Vector3(post_x, 1.82, -3.75), Vector3(0.22, 3.28, 0.22), C_OAK)
		m.box(p + Vector3(post_x, 1.82, 3.75), Vector3(0.22, 3.28, 0.22), C_OAK)
		m.beam(p + Vector3(post_x, 3.45, -3.75), p + Vector3(post_x, 4.02, 0.0), 0.12, C_OAK)
		m.beam(p + Vector3(post_x, 3.45, 3.75), p + Vector3(post_x, 4.02, 0.0), 0.12, C_OAK)
		if bay_i == 0 or bay_i == 2 or bay_i == 4:
			m.beam(p + Vector3(post_x, 3.50, -3.10), p + Vector3(post_x, 3.50, 3.10), 0.10, C_SAGE)
	m.rod(p + Vector3(-6.90, 4.04, 0.0), p + Vector3(6.90, 4.04, 0.0), 0.05, C_SAGE, 8)

	# Lapped 14.0m corrugated roof sheets with skylight band, sloped corrugation ribs and brass weathervane
	for slope_i: int in range(2):
		var sz_sign: float = -1.0 if slope_i == 0 else 1.0
		for course_i: int in range(5):
			var zc: float = sz_sign * (0.42 + float(course_i) * 0.80)
			var yc: float = 4.14 - float(course_i) * 0.13
			var sheet_col: String = C_ZINC if (course_i % 2 == 0) else C_ZINC_DK
			if course_i == 2:
				sheet_col = C_SKYLIGHT
			m.box(p + Vector3(0.0, yc, zc), Vector3(14.0, 0.14, 0.90), sheet_col)
		for rib_i: int in range(5):
			var rib_x: float = -6.40 + float(rib_i) * 3.20
			m.rod(p + Vector3(rib_x, 4.28, 0.0), p + Vector3(rib_x, 3.62, sz_sign * 4.07), 0.042, C_ZINC_HI, 6)
	m.box(p + Vector3(0.0, 4.27, 0.0), Vector3(14.0, 0.10, 0.42), C_ZINC_HI)
	m.rod(p + Vector3(0.0, 4.30, 0.0), p + Vector3(0.0, 5.02, 0.0), 0.022, C_BRASS, 7)
	m.rod(p + Vector3(-0.34, 4.86, 0.0), p + Vector3(0.34, 4.86, 0.0), 0.018, C_BRASS_HI, 6)
	m.cone(p + Vector3(0.30, 4.86, 0.0), p + Vector3(0.46, 4.86, 0.0), 0.055, 0.012, C_BRASS_HI, 8)

	# Five dairy cow stalls with sage tubular dividers, stanchions and neck headrails
	for div_i: int in range(6):
		var dx: float = -5.95 + float(div_i) * 2.20
		m.rod(p + Vector3(dx, 1.18, -0.18), p + Vector3(dx, 1.18, 2.85), 0.032, C_SAGE, 7)
		m.rod(p + Vector3(dx, 0.68, -0.18), p + Vector3(dx, 0.68, 2.85), 0.030, C_SAGE, 7)
		m.rod(p + Vector3(dx, 0.28, 2.85), p + Vector3(dx, 1.20, 2.85), 0.034, C_SAGE, 7)
	m.rod(p + Vector3(-6.05, 1.26, -0.18), p + Vector3(5.15, 1.26, -0.18), 0.034, C_SAGE, 7)
	m.rod(p + Vector3(-6.05, 1.56, -0.18), p + Vector3(5.15, 1.56, -0.18), 0.030, C_OAK, 7)
	for st_i: int in range(4):
		var st_x: float = -5.95 + float(st_i) * 3.66
		m.rod(p + Vector3(st_x, 0.28, -0.18), p + Vector3(st_x, 1.62, -0.18), 0.036, C_SAGE, 7)

	# Overhead brass dairy milk pipeline, brass regulator drum and vintage milk churns
	m.rod(p + Vector3(-6.05, 2.08, -0.16), p + Vector3(6.10, 2.08, -0.16), 0.026, C_BRASS_HI, 8)
	m.cone(p + Vector3(6.10, 1.96, -0.16), p + Vector3(6.10, 2.22, -0.16), 0.095, 0.085, C_BRASS, 10)
	for ch_i: int in range(2):
		var cx: float = 5.65 + float(ch_i) * 0.48
		var cz: float = -2.65 + float(ch_i) * 0.42
		m.cone(p + Vector3(cx, 0.18, cz), p + Vector3(cx, 0.74, cz), 0.20, 0.19, C_ZINC_HI, 12)
		m.cone(p + Vector3(cx, 0.74, cz), p + Vector3(cx, 0.98, cz), 0.19, 0.13, C_BRASS, 12)
