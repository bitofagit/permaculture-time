extends RefCounted

const J := preload("res://render_3d/joinery.gd")


static func kite(m: J) -> void:
	var rust: String = "A84A28"
	var rust_dk: String = "7A341C"
	var rust_lt: String = "C46A38"
	var cream: String = "E4D4B4"
	var cream_dk: String = "C8B898"
	var slate: String = "4A4038"
	var ink: String = "2A221C"
	var horn: String = "C4A050"
	var horn_dk: String = "8A7030"
	var eye: String = "1C140C"
	var pale: String = "F0E4CC"
	var bar: String = "5A2818"
	var under: String = "D8A070"
	var under_dk: String = "B87848"
	var y0: float = 0.70
	m.cone(Vector3(0.0, y0, -0.18), Vector3(0.0, y0 + 0.04, 0.16), 0.052, 0.068, rust, 7)
	m.cone(Vector3(0.0, y0 + 0.02, 0.02), Vector3(0.0, y0 + 0.05, 0.18), 0.062, 0.058, rust_lt, 7)
	m.cone(Vector3(0.0, y0 - 0.03, -0.16), Vector3(0.0, y0 - 0.01, 0.12), 0.046, 0.050, under, 6)
	m.box(Vector3(0.0, y0 + 0.055, -0.02), Vector3(0.078, 0.028, 0.22), rust_dk)
	m.tri(Vector3(-0.04, y0 + 0.07, 0.08), Vector3(0.04, y0 + 0.07, 0.08), Vector3(0.0, y0 + 0.09, -0.10), rust_dk)
	m.tri(Vector3(-0.038, y0 + 0.068, 0.06), Vector3(0.0, y0 + 0.086, -0.08), Vector3(-0.02, y0 + 0.072, -0.12), rust)
	m.tri(Vector3(0.038, y0 + 0.068, 0.06), Vector3(0.02, y0 + 0.072, -0.12), Vector3(0.0, y0 + 0.086, -0.08), rust)
	m.cone(Vector3(0.0, y0 + 0.03, 0.14), Vector3(0.0, y0 + 0.07, 0.26), 0.058, 0.042, cream, 6)
	m.cone(Vector3(0.0, y0 + 0.05, 0.24), Vector3(0.0, y0 + 0.078, 0.33), 0.040, 0.028, cream_dk, 6)
	m.box(Vector3(0.0, y0 + 0.092, 0.22), Vector3(0.046, 0.018, 0.08), cream)
	m.tri(Vector3(-0.022, y0 + 0.086, 0.30), Vector3(0.022, y0 + 0.086, 0.30), Vector3(0.0, y0 + 0.098, 0.20), pale)
	m.cone(Vector3(0.0, y0 + 0.062, 0.32), Vector3(0.0, y0 + 0.048, 0.40), 0.014, 0.004, horn, 5)
	m.cone(Vector3(0.0, y0 + 0.050, 0.385), Vector3(0.0, y0 + 0.034, 0.412), 0.007, 0.002, horn_dk, 4)
	m.cone(Vector3(0.0, y0 + 0.070, 0.318), Vector3(0.0, y0 + 0.066, 0.338), 0.016, 0.012, horn, 5)
	m.box(Vector3(-0.028, y0 + 0.078, 0.292), Vector3(0.016, 0.012, 0.018), slate)
	m.box(Vector3(0.028, y0 + 0.078, 0.292), Vector3(0.016, 0.012, 0.018), slate)
	m.rod(Vector3(-0.026, y0 + 0.080, 0.300), Vector3(-0.026, y0 + 0.080, 0.308), 0.006, eye, 5)
	m.rod(Vector3(0.026, y0 + 0.080, 0.300), Vector3(0.026, y0 + 0.080, 0.308), 0.006, eye, 5)
	m.tri(Vector3(-0.018, y0 + 0.072, 0.318), Vector3(-0.008, y0 + 0.068, 0.328), Vector3(-0.014, y0 + 0.060, 0.318), cream_dk)
	m.tri(Vector3(0.018, y0 + 0.072, 0.318), Vector3(0.014, y0 + 0.060, 0.318), Vector3(0.008, y0 + 0.068, 0.328), cream_dk)
	m.rod(Vector3(-0.018, y0 - 0.04, 0.02), Vector3(-0.022, y0 - 0.10, -0.02), 0.008, horn, 5)
	m.rod(Vector3(0.018, y0 - 0.04, 0.02), Vector3(0.022, y0 - 0.10, -0.02), 0.008, horn, 5)
	m.cone(Vector3(-0.022, y0 - 0.10, -0.02), Vector3(-0.028, y0 - 0.12, 0.02), 0.007, 0.003, horn_dk, 4)
	m.cone(Vector3(0.022, y0 - 0.10, -0.02), Vector3(0.028, y0 - 0.12, 0.02), 0.007, 0.003, horn_dk, 4)
	_kite_wing(m, -1.0, y0, rust, rust_dk, rust_lt, ink, pale, under, under_dk, bar)
	_kite_wing(m, 1.0, y0, rust, rust_dk, rust_lt, ink, pale, under, under_dk, bar)
	_kite_tail(m, y0, rust, rust_dk, rust_lt, bar, cream, ink)


static func lapwing(m: J) -> void:
	var green: String = "2A4A28"
	var green_lt: String = "3A6A38"
	var green_dk: String = "1A301C"
	var sheen: String = "3A5A48"
	var ink: String = "141210"
	var white: String = "EDE6D6"
	var cream: String = "D8D0C0"
	var cheek: String = "F2EEE4"
	var rust: String = "8A3A28"
	var leg: String = "C45A48"
	var beak: String = "2A2018"
	var eye: String = "0C0A08"
	var under: String = "F4F0E6"
	var under_dk: String = "C8C0B0"
	var y0: float = 0.52
	m.cone(Vector3(0.0, y0, -0.10), Vector3(0.0, y0 + 0.03, 0.10), 0.048, 0.058, green, 7)
	m.cone(Vector3(0.0, y0 + 0.02, -0.02), Vector3(0.0, y0 + 0.045, 0.08), 0.052, 0.046, green_lt, 6)
	m.cone(Vector3(0.0, y0 - 0.028, -0.08), Vector3(0.0, y0 - 0.01, 0.08), 0.044, 0.050, white, 6)
	m.box(Vector3(0.0, y0 + 0.048, -0.01), Vector3(0.070, 0.022, 0.16), sheen)
	m.tri(Vector3(-0.036, y0 + 0.058, 0.04), Vector3(0.036, y0 + 0.058, 0.04), Vector3(0.0, y0 + 0.070, -0.08), green_dk)
	m.tri(Vector3(-0.030, y0 + 0.056, 0.02), Vector3(0.0, y0 + 0.068, -0.06), Vector3(-0.018, y0 + 0.054, -0.09), green)
	m.tri(Vector3(0.030, y0 + 0.056, 0.02), Vector3(0.018, y0 + 0.054, -0.09), Vector3(0.0, y0 + 0.068, -0.06), green)
	m.cone(Vector3(0.0, y0 + 0.02, 0.08), Vector3(0.0, y0 + 0.05, 0.16), 0.050, 0.040, ink, 6)
	m.box(Vector3(0.0, y0 + 0.012, 0.10), Vector3(0.072, 0.036, 0.06), ink)
	m.cone(Vector3(0.0, y0 + 0.04, 0.14), Vector3(0.0, y0 + 0.055, 0.20), 0.036, 0.022, ink, 6)
	m.tri(Vector3(-0.028, y0 + 0.038, 0.16), Vector3(-0.010, y0 + 0.030, 0.19), Vector3(-0.022, y0 + 0.018, 0.15), cheek)
	m.tri(Vector3(0.028, y0 + 0.038, 0.16), Vector3(0.022, y0 + 0.018, 0.15), Vector3(0.010, y0 + 0.030, 0.19), cheek)
	m.tri(Vector3(-0.016, y0 + 0.048, 0.175), Vector3(0.016, y0 + 0.048, 0.175), Vector3(0.0, y0 + 0.058, 0.155), white)
	m.box(Vector3(0.0, y0 - 0.006, 0.09), Vector3(0.078, 0.028, 0.05), ink)
	m.cone(Vector3(0.0, y0 + 0.042, 0.198), Vector3(0.0, y0 + 0.038, 0.248), 0.008, 0.003, beak, 5)
	m.rod(Vector3(-0.018, y0 + 0.046, 0.188), Vector3(-0.018, y0 + 0.046, 0.196), 0.005, eye, 5)
	m.rod(Vector3(0.018, y0 + 0.046, 0.188), Vector3(0.018, y0 + 0.046, 0.196), 0.005, eye, 5)
	m.cone(Vector3(0.0, y0 + 0.062, 0.12), Vector3(0.004, y0 + 0.118, -0.02), 0.006, 0.002, ink, 4)
	m.cone(Vector3(0.002, y0 + 0.100, 0.04), Vector3(0.006, y0 + 0.128, -0.04), 0.004, 0.0015, ink, 4)
	m.rod(Vector3(-0.016, y0 - 0.03, 0.00), Vector3(-0.020, y0 - 0.09, -0.02), 0.006, leg, 5)
	m.rod(Vector3(0.016, y0 - 0.03, 0.00), Vector3(0.020, y0 - 0.09, -0.02), 0.006, leg, 5)
	m.cone(Vector3(-0.020, y0 - 0.09, -0.02), Vector3(-0.024, y0 - 0.11, 0.01), 0.005, 0.002, rust, 4)
	m.cone(Vector3(0.020, y0 - 0.09, -0.02), Vector3(0.024, y0 - 0.11, 0.01), 0.005, 0.002, rust, 4)
	m.cone(Vector3(0.0, y0 - 0.01, -0.10), Vector3(0.0, y0 - 0.02, -0.20), 0.036, 0.028, ink, 6)
	m.tri(Vector3(-0.030, y0 - 0.012, -0.18), Vector3(0.030, y0 - 0.012, -0.18), Vector3(0.0, y0 - 0.028, -0.22), cream)
	m.tri(Vector3(-0.026, y0 - 0.018, -0.19), Vector3(0.0, y0 - 0.032, -0.23), Vector3(-0.010, y0 - 0.022, -0.21), white)
	m.tri(Vector3(0.026, y0 - 0.018, -0.19), Vector3(0.010, y0 - 0.022, -0.21), Vector3(0.0, y0 - 0.032, -0.23), white)
	_lapwing_wing(m, -1.0, y0, ink, green, green_lt, white, under, under_dk, cream)
	_lapwing_wing(m, 1.0, y0, ink, green, green_lt, white, under, under_dk, cream)


static func fisher(m: J) -> void:
	var blue: String = "1A6A9A"
	var blue_lt: String = "2A8AB8"
	var blue_dk: String = "145078"
	var cyan: String = "3AA8C4"
	var orange: String = "C45A28"
	var orange_lt: String = "D46A30"
	var orange_dk: String = "A04420"
	var white: String = "E8E0C8"
	var cream: String = "F0E8D4"
	var ink: String = "1A1810"
	var bill: String = "2A2418"
	var bill_lt: String = "4A4030"
	var foot: String = "C45A38"
	var eye: String = "0C0A08"
	var y0: float = 0.40
	m.cone(Vector3(0.0, y0, -0.06), Vector3(0.0, y0 + 0.02, 0.05), 0.028, 0.034, blue, 7)
	m.cone(Vector3(0.0, y0 + 0.012, -0.02), Vector3(0.0, y0 + 0.028, 0.04), 0.030, 0.026, cyan, 6)
	m.cone(Vector3(0.0, y0 - 0.018, -0.05), Vector3(0.0, y0 - 0.006, 0.04), 0.026, 0.030, orange, 6)
	m.box(Vector3(0.0, y0 + 0.030, -0.01), Vector3(0.038, 0.014, 0.09), blue_lt)
	m.tri(Vector3(-0.018, y0 + 0.036, 0.02), Vector3(0.018, y0 + 0.036, 0.02), Vector3(0.0, y0 + 0.044, -0.05), blue_dk)
	m.tri(Vector3(-0.016, y0 + 0.034, 0.00), Vector3(0.0, y0 + 0.042, -0.04), Vector3(-0.010, y0 + 0.032, -0.055), cyan)
	m.tri(Vector3(0.016, y0 + 0.034, 0.00), Vector3(0.010, y0 + 0.032, -0.055), Vector3(0.0, y0 + 0.042, -0.04), cyan)
	m.cone(Vector3(0.0, y0 + 0.01, 0.04), Vector3(0.0, y0 + 0.03, 0.09), 0.032, 0.028, blue, 6)
	m.cone(Vector3(0.0, y0 + 0.02, 0.08), Vector3(0.0, y0 + 0.032, 0.12), 0.026, 0.018, blue_dk, 6)
	m.box(Vector3(0.0, y0 + 0.038, 0.08), Vector3(0.034, 0.014, 0.05), blue_lt)
	m.tri(Vector3(-0.016, y0 + 0.018, 0.09), Vector3(-0.006, y0 + 0.012, 0.11), Vector3(-0.014, y0 + 0.006, 0.08), white)
	m.tri(Vector3(0.016, y0 + 0.018, 0.09), Vector3(0.014, y0 + 0.006, 0.08), Vector3(0.006, y0 + 0.012, 0.11), white)
	m.tri(Vector3(-0.012, y0 + 0.004, 0.07), Vector3(0.012, y0 + 0.004, 0.07), Vector3(0.0, y0 - 0.008, 0.10), cream)
	m.cone(Vector3(0.0, y0 + 0.022, 0.118), Vector3(0.0, y0 + 0.018, 0.168), 0.007, 0.002, bill, 5)
	m.cone(Vector3(0.0, y0 + 0.018, 0.118), Vector3(0.0, y0 + 0.014, 0.164), 0.005, 0.0015, bill_lt, 4)
	m.rod(Vector3(-0.014, y0 + 0.028, 0.108), Vector3(-0.014, y0 + 0.028, 0.114), 0.004, eye, 5)
	m.rod(Vector3(0.014, y0 + 0.028, 0.108), Vector3(0.014, y0 + 0.028, 0.114), 0.004, eye, 5)
	m.box(Vector3(0.0, y0 - 0.012, 0.02), Vector3(0.036, 0.016, 0.05), orange_lt)
	m.tri(Vector3(-0.016, y0 - 0.016, 0.00), Vector3(0.016, y0 - 0.016, 0.00), Vector3(0.0, y0 - 0.022, 0.04), orange_dk)
	m.rod(Vector3(-0.010, y0 - 0.02, 0.00), Vector3(-0.012, y0 - 0.05, -0.01), 0.004, foot, 4)
	m.rod(Vector3(0.010, y0 - 0.02, 0.00), Vector3(0.012, y0 - 0.05, -0.01), 0.004, foot, 4)
	m.cone(Vector3(0.0, y0 - 0.004, -0.055), Vector3(0.0, y0 - 0.010, -0.10), 0.016, 0.012, blue_dk, 5)
	m.tri(Vector3(-0.014, y0 - 0.006, -0.09), Vector3(0.014, y0 - 0.006, -0.09), Vector3(0.0, y0 - 0.014, -0.112), blue)
	m.tri(Vector3(-0.010, y0 - 0.010, -0.095), Vector3(0.0, y0 - 0.016, -0.114), Vector3(0.010, y0 - 0.010, -0.095), cyan)
	_fisher_wing(m, -1.0, y0, blue, blue_lt, blue_dk, cyan, ink, orange, white)
	_fisher_wing(m, 1.0, y0, blue, blue_lt, blue_dk, cyan, ink, orange, white)


static func hare(m: J) -> void:
	var tawny: String = "8A6A48"
	var tawny_lt: String = "9A7A52"
	var tawny_dk: String = "6A4A32"
	var umber: String = "5A3C28"
	var belly: String = "C8B090"
	var cream: String = "D8C8A8"
	var white: String = "E8DCC8"
	var ear_in: String = "C4A090"
	var ink: String = "2A1C14"
	var nose: String = "4A3028"
	var eye: String = "3A2818"
	var pad: String = "6A5040"
	m.cone(Vector3(0.0, 0.10, -0.16), Vector3(0.0, 0.14, 0.02), 0.078, 0.070, tawny, 7)
	m.cone(Vector3(0.0, 0.12, -0.04), Vector3(0.0, 0.16, 0.10), 0.068, 0.058, tawny_lt, 7)
	m.cone(Vector3(0.0, 0.07, -0.12), Vector3(0.0, 0.08, 0.08), 0.060, 0.052, belly, 6)
	m.box(Vector3(0.0, 0.175, -0.04), Vector3(0.090, 0.028, 0.20), tawny_dk)
	m.tri(Vector3(-0.05, 0.18, 0.04), Vector3(0.05, 0.18, 0.04), Vector3(0.0, 0.20, -0.12), umber)
	m.tri(Vector3(-0.046, 0.178, 0.02), Vector3(0.0, 0.198, -0.10), Vector3(-0.028, 0.176, -0.14), tawny)
	m.tri(Vector3(0.046, 0.178, 0.02), Vector3(0.028, 0.176, -0.14), Vector3(0.0, 0.198, -0.10), tawny)
	m.tri(Vector3(-0.055, 0.14, -0.18), Vector3(-0.02, 0.19, -0.16), Vector3(-0.06, 0.16, -0.08), tawny_dk)
	m.tri(Vector3(0.055, 0.14, -0.18), Vector3(0.06, 0.16, -0.08), Vector3(0.02, 0.19, -0.16), tawny_dk)
	m.cone(Vector3(-0.055, 0.09, -0.14), Vector3(-0.048, 0.16, -0.10), 0.048, 0.038, tawny, 6)
	m.cone(Vector3(0.055, 0.09, -0.14), Vector3(0.048, 0.16, -0.10), 0.048, 0.038, tawny, 6)
	m.tri(Vector3(-0.078, 0.10, -0.16), Vector3(-0.070, 0.17, -0.12), Vector3(-0.050, 0.12, -0.20), umber)
	m.tri(Vector3(0.078, 0.10, -0.16), Vector3(0.050, 0.12, -0.20), Vector3(0.070, 0.17, -0.12), umber)
	m.box(Vector3(-0.062, 0.035, -0.18), Vector3(0.036, 0.028, 0.10), tawny_dk)
	m.box(Vector3(0.062, 0.035, -0.18), Vector3(0.036, 0.028, 0.10), tawny_dk)
	m.cone(Vector3(-0.062, 0.04, -0.14), Vector3(-0.070, 0.03, -0.24), 0.016, 0.012, tawny, 5)
	m.cone(Vector3(0.062, 0.04, -0.14), Vector3(0.070, 0.03, -0.24), 0.016, 0.012, tawny, 5)
	m.box(Vector3(-0.072, 0.012, -0.26), Vector3(0.028, 0.018, 0.055), pad)
	m.box(Vector3(0.072, 0.012, -0.26), Vector3(0.028, 0.018, 0.055), pad)
	m.tri(Vector3(-0.084, 0.022, -0.28), Vector3(-0.060, 0.022, -0.28), Vector3(-0.072, 0.018, -0.30), umber)
	m.tri(Vector3(0.084, 0.022, -0.28), Vector3(0.072, 0.018, -0.30), Vector3(0.060, 0.022, -0.28), umber)
	m.cone(Vector3(-0.038, 0.08, 0.08), Vector3(-0.034, 0.04, 0.14), 0.016, 0.012, tawny_lt, 5)
	m.cone(Vector3(0.038, 0.08, 0.08), Vector3(0.034, 0.04, 0.14), 0.016, 0.012, tawny_lt, 5)
	m.box(Vector3(-0.034, 0.014, 0.16), Vector3(0.022, 0.016, 0.040), pad)
	m.box(Vector3(0.034, 0.014, 0.16), Vector3(0.022, 0.016, 0.040), pad)
	m.cone(Vector3(0.0, 0.14, 0.10), Vector3(0.0, 0.18, 0.18), 0.046, 0.040, tawny, 6)
	m.cone(Vector3(0.0, 0.17, 0.16), Vector3(0.0, 0.175, 0.24), 0.038, 0.026, tawny_lt, 6)
	m.cone(Vector3(0.0, 0.168, 0.22), Vector3(0.0, 0.162, 0.28), 0.022, 0.012, cream, 5)
	m.box(Vector3(0.0, 0.158, 0.275), Vector3(0.016, 0.012, 0.012), nose)
	m.tri(Vector3(-0.008, 0.162, 0.278), Vector3(0.008, 0.162, 0.278), Vector3(0.0, 0.154, 0.286), ink)
	m.rod(Vector3(-0.022, 0.178, 0.22), Vector3(-0.022, 0.178, 0.228), 0.007, eye, 5)
	m.rod(Vector3(0.022, 0.178, 0.22), Vector3(0.022, 0.178, 0.228), 0.007, eye, 5)
	m.box(Vector3(-0.024, 0.180, 0.214), Vector3(0.014, 0.010, 0.012), umber)
	m.box(Vector3(0.024, 0.180, 0.214), Vector3(0.014, 0.010, 0.012), umber)
	m.tri(Vector3(-0.030, 0.168, 0.20), Vector3(-0.018, 0.160, 0.24), Vector3(-0.028, 0.150, 0.20), tawny_dk)
	m.tri(Vector3(0.030, 0.168, 0.20), Vector3(0.028, 0.150, 0.20), Vector3(0.018, 0.160, 0.24), tawny_dk)
	m.rod(Vector3(-0.012, 0.160, 0.27), Vector3(-0.048, 0.158, 0.30), 0.0015, cream, 3)
	m.rod(Vector3(0.012, 0.160, 0.27), Vector3(0.048, 0.158, 0.30), 0.0015, cream, 3)
	m.rod(Vector3(-0.010, 0.156, 0.268), Vector3(-0.042, 0.148, 0.29), 0.0014, cream, 3)
	m.rod(Vector3(0.010, 0.156, 0.268), Vector3(0.042, 0.148, 0.29), 0.0014, cream, 3)
	_hare_ear(m, -1.0, tawny, tawny_dk, ear_in, ink)
	_hare_ear(m, 1.0, tawny, tawny_dk, ear_in, ink)
	m.cone(Vector3(0.0, 0.12, -0.20), Vector3(0.0, 0.13, -0.26), 0.022, 0.018, white, 5)
	m.tri(Vector3(-0.016, 0.128, -0.25), Vector3(0.016, 0.128, -0.25), Vector3(0.0, 0.136, -0.275), cream)
	m.tri(Vector3(-0.012, 0.122, -0.255), Vector3(0.0, 0.118, -0.278), Vector3(0.012, 0.122, -0.255), white)
	m.tri(Vector3(-0.040, 0.155, -0.02), Vector3(-0.018, 0.168, 0.04), Vector3(-0.036, 0.148, 0.06), tawny_lt)
	m.tri(Vector3(0.040, 0.155, -0.02), Vector3(0.036, 0.148, 0.06), Vector3(0.018, 0.168, 0.04), tawny_lt)
	m.tri(Vector3(-0.048, 0.100, -0.06), Vector3(-0.030, 0.078, 0.02), Vector3(-0.052, 0.088, 0.04), belly)
	m.tri(Vector3(0.048, 0.100, -0.06), Vector3(0.052, 0.088, 0.04), Vector3(0.030, 0.078, 0.02), belly)


static func _kite_wing(m: J, s: float, y0: float, rust: String, rust_dk: String, rust_lt: String, ink: String, pale: String, under: String, under_dk: String, bar: String) -> void:
	var sh_le: Vector3 = Vector3(0.07 * s, y0 + 0.055, 0.11)
	var sh_te: Vector3 = Vector3(0.07 * s, y0 + 0.028, -0.08)
	var sh_md: Vector3 = Vector3(0.08 * s, y0 + 0.068, 0.02)
	var el_le: Vector3 = Vector3(0.30 * s, y0 + 0.078, 0.13)
	var el_te: Vector3 = Vector3(0.32 * s, y0 + 0.038, -0.15)
	var el_md: Vector3 = Vector3(0.31 * s, y0 + 0.090, -0.01)
	var wr_le: Vector3 = Vector3(0.54 * s, y0 + 0.092, 0.09)
	var wr_te: Vector3 = Vector3(0.56 * s, y0 + 0.050, -0.13)
	var wr_md: Vector3 = Vector3(0.55 * s, y0 + 0.104, -0.02)
	var tp_le: Vector3 = Vector3(0.70 * s, y0 + 0.100, 0.03)
	var tp_te: Vector3 = Vector3(0.68 * s, y0 + 0.062, -0.08)
	var tp_md: Vector3 = Vector3(0.69 * s, y0 + 0.112, -0.02)
	m.tri(sh_le, el_le, sh_md, rust_lt)
	m.tri(sh_md, el_le, el_md, rust)
	m.tri(sh_md, el_md, sh_te, rust_dk)
	m.tri(sh_te, el_md, el_te, rust)
	m.tri(el_le, wr_le, el_md, rust)
	m.tri(el_md, wr_le, wr_md, rust_lt)
	m.tri(el_md, wr_md, el_te, rust_dk)
	m.tri(el_te, wr_md, wr_te, rust)
	m.tri(wr_le, tp_le, wr_md, rust_dk)
	m.tri(wr_md, tp_le, tp_md, rust)
	m.tri(wr_md, tp_md, wr_te, bar)
	m.tri(wr_te, tp_md, tp_te, rust_dk)
	var u: float = 0.014
	var sh_leu: Vector3 = Vector3(sh_le.x, sh_le.y - u, sh_le.z)
	var sh_teu: Vector3 = Vector3(sh_te.x, sh_te.y - u, sh_te.z)
	var sh_mdu: Vector3 = Vector3(sh_md.x, sh_md.y - u, sh_md.z)
	var el_leu: Vector3 = Vector3(el_le.x, el_le.y - u, el_le.z)
	var el_teu: Vector3 = Vector3(el_te.x, el_te.y - u, el_te.z)
	var el_mdu: Vector3 = Vector3(el_md.x, el_md.y - u, el_md.z)
	var wr_leu: Vector3 = Vector3(wr_le.x, wr_le.y - u, wr_le.z)
	var wr_teu: Vector3 = Vector3(wr_te.x, wr_te.y - u, wr_te.z)
	var wr_mdu: Vector3 = Vector3(wr_md.x, wr_md.y - u, wr_md.z)
	var tp_leu: Vector3 = Vector3(tp_le.x, tp_le.y - u, tp_le.z)
	var tp_teu: Vector3 = Vector3(tp_te.x, tp_te.y - u, tp_te.z)
	var tp_mdu: Vector3 = Vector3(tp_md.x, tp_md.y - u, tp_md.z)
	m.tri(sh_leu, sh_mdu, el_leu, under)
	m.tri(sh_mdu, el_mdu, el_leu, under)
	m.tri(sh_mdu, sh_teu, el_mdu, under_dk)
	m.tri(sh_teu, el_teu, el_mdu, under)
	m.tri(el_leu, el_mdu, wr_leu, under)
	m.tri(el_mdu, wr_mdu, wr_leu, pale)
	m.tri(el_mdu, el_teu, wr_mdu, under_dk)
	m.tri(el_teu, wr_teu, wr_mdu, under)
	m.tri(wr_leu, wr_mdu, tp_leu, pale)
	m.tri(wr_mdu, tp_mdu, tp_leu, under)
	m.tri(wr_mdu, wr_teu, tp_mdu, under_dk)
	m.tri(wr_teu, tp_teu, tp_mdu, under)
	for i:int in range(6):
		var t: float = float(i) / 5.0
		var root: Vector3 = sh_te.lerp(el_te, t)
		var tip: Vector3 = root + Vector3(0.02 * s, -0.012, -0.055 - 0.01 * t)
		var hw: Vector3 = Vector3(0.018 * s, 0.004, 0.0)
		var col: String = rust_dk
		if i % 2 == 0:
			col = bar
		m.tri(root, root + hw, tip, col)
		m.tri(root, tip, root - hw, rust)
	for i:int in range(5):
		var t2: float = float(i) / 4.0
		var root2: Vector3 = el_te.lerp(wr_te, t2)
		var tip2: Vector3 = root2 + Vector3(0.03 * s, -0.010, -0.048)
		var hw2: Vector3 = Vector3(0.016 * s, 0.003, 0.0)
		var col2: String = rust
		if i % 2 == 1:
			col2 = rust_dk
		m.tri(root2, root2 + hw2, tip2, col2)
		m.tri(root2, tip2, root2 - hw2, bar)
	_kite_primary(m, wr_md, Vector3(0.94 * s, y0 + 0.118, 0.12), Vector3(0.018 * s, 0.006, 0.01), ink, pale, 0.004)
	_kite_primary(m, wr_md, Vector3(0.98 * s, y0 + 0.108, 0.04), Vector3(0.016 * s, 0.005, 0.008), ink, pale, 0.002)
	_kite_primary(m, wr_md, Vector3(0.97 * s, y0 + 0.098, -0.04), Vector3(0.016 * s, 0.005, -0.006), ink, pale, 0.000)
	_kite_primary(m, wr_md, Vector3(0.92 * s, y0 + 0.088, -0.11), Vector3(0.015 * s, 0.004, -0.008), ink, pale, -0.002)
	_kite_primary(m, wr_md, Vector3(0.84 * s, y0 + 0.078, -0.16), Vector3(0.014 * s, 0.004, -0.010), ink, pale, -0.004)
	_kite_primary(m, wr_md, Vector3(0.76 * s, y0 + 0.070, -0.18), Vector3(0.012 * s, 0.003, -0.008), bar, pale, -0.006)
	m.beam(sh_le, wr_le, 0.016, rust_dk)
	m.rod(sh_md, wr_md, 0.010, rust, 5)


static func _kite_primary(m: J, root: Vector3, tip: Vector3, half_w: Vector3, shaft: String, window: String, y_off: float) -> void:
	var r: Vector3 = Vector3(root.x, root.y + y_off, root.z)
	var t: Vector3 = Vector3(tip.x, tip.y + y_off, tip.z)
	var mid: Vector3 = r.lerp(t, 0.62)
	var left: Vector3 = mid + half_w
	var right: Vector3 = mid - half_w
	m.tri(r, left, t, shaft)
	m.tri(r, t, right, shaft)
	var win_a: Vector3 = r.lerp(t, 0.48) + half_w * 0.45 + Vector3(0.0, 0.003, 0.0)
	var win_b: Vector3 = r.lerp(t, 0.48) - half_w * 0.45 + Vector3(0.0, 0.003, 0.0)
	var win_c: Vector3 = r.lerp(t, 0.78) + Vector3(0.0, 0.003, 0.0)
	m.tri(win_a, win_c, win_b, window)


static func _kite_tail(m: J, y0: float, rust: String, rust_dk: String, rust_lt: String, bar: String, cream: String, ink: String) -> void:
	var base_l: Vector3 = Vector3(-0.04, y0 + 0.02, -0.18)
	var base_r: Vector3 = Vector3(0.04, y0 + 0.02, -0.18)
	var base_m: Vector3 = Vector3(0.0, y0 + 0.03, -0.20)
	var notch: Vector3 = Vector3(0.0, y0 + 0.01, -0.40)
	var lobe_l: Vector3 = Vector3(-0.13, y0 - 0.02, -0.58)
	var lobe_r: Vector3 = Vector3(0.13, y0 - 0.02, -0.58)
	var inner_l: Vector3 = Vector3(-0.035, y0 + 0.00, -0.54)
	var inner_r: Vector3 = Vector3(0.035, y0 + 0.00, -0.54)
	var mid_l: Vector3 = Vector3(-0.08, y0 + 0.01, -0.38)
	var mid_r: Vector3 = Vector3(0.08, y0 + 0.01, -0.38)
	m.tri(base_l, mid_l, base_m, rust)
	m.tri(base_m, mid_r, base_r, rust)
	m.tri(base_l, lobe_l, mid_l, rust_lt)
	m.tri(mid_l, lobe_l, inner_l, rust)
	m.tri(mid_l, inner_l, notch, rust_dk)
	m.tri(base_m, notch, mid_l, bar)
	m.tri(base_r, mid_r, lobe_r, rust_lt)
	m.tri(mid_r, inner_r, lobe_r, rust)
	m.tri(mid_r, notch, inner_r, rust_dk)
	m.tri(base_m, mid_r, notch, bar)
	m.tri(lobe_l, Vector3(-0.10, y0 - 0.01, -0.50), inner_l, cream)
	m.tri(lobe_r, inner_r, Vector3(0.10, y0 - 0.01, -0.50), cream)
	m.tri(Vector3(-0.09, y0 + 0.006, -0.32), Vector3(-0.05, y0 + 0.004, -0.36), Vector3(-0.07, y0 + 0.012, -0.28), bar)
	m.tri(Vector3(0.09, y0 + 0.006, -0.32), Vector3(0.07, y0 + 0.012, -0.28), Vector3(0.05, y0 + 0.004, -0.36), bar)
	m.tri(Vector3(-0.11, y0 - 0.004, -0.44), Vector3(-0.06, y0 - 0.006, -0.48), Vector3(-0.08, y0 + 0.002, -0.40), ink)
	m.tri(Vector3(0.11, y0 - 0.004, -0.44), Vector3(0.08, y0 + 0.002, -0.40), Vector3(0.06, y0 - 0.006, -0.48), ink)
	var d: float = 0.010
	m.tri(Vector3(base_l.x, base_l.y - d, base_l.z), Vector3(base_m.x, base_m.y - d, base_m.z), Vector3(mid_l.x, mid_l.y - d, mid_l.z), rust_dk)
	m.tri(Vector3(base_r.x, base_r.y - d, base_r.z), Vector3(mid_r.x, mid_r.y - d, mid_r.z), Vector3(base_m.x, base_m.y - d, base_m.z), rust_dk)
	m.tri(Vector3(mid_l.x, mid_l.y - d, mid_l.z), Vector3(notch.x, notch.y - d, notch.z), Vector3(lobe_l.x, lobe_l.y - d, lobe_l.z), rust)
	m.tri(Vector3(mid_r.x, mid_r.y - d, mid_r.z), Vector3(lobe_r.x, lobe_r.y - d, lobe_r.z), Vector3(notch.x, notch.y - d, notch.z), rust)


static func _lapwing_wing(m: J, s: float, y0: float, ink: String, green: String, green_lt: String, white: String, under: String, under_dk: String, cream: String) -> void:
	var sh_le: Vector3 = Vector3(0.06 * s, y0 + 0.04, 0.08)
	var sh_te: Vector3 = Vector3(0.06 * s, y0 + 0.02, -0.06)
	var sh_md: Vector3 = Vector3(0.07 * s, y0 + 0.055, 0.01)
	var el_le: Vector3 = Vector3(0.22 * s, y0 + 0.07, 0.12)
	var el_te: Vector3 = Vector3(0.24 * s, y0 + 0.03, -0.12)
	var el_md: Vector3 = Vector3(0.23 * s, y0 + 0.085, 0.00)
	var wr_le: Vector3 = Vector3(0.36 * s, y0 + 0.08, 0.10)
	var wr_te: Vector3 = Vector3(0.38 * s, y0 + 0.035, -0.10)
	var wr_md: Vector3 = Vector3(0.37 * s, y0 + 0.095, 0.00)
	var tp: Vector3 = Vector3(0.46 * s, y0 + 0.06, 0.00)
	var tp_le: Vector3 = Vector3(0.44 * s, y0 + 0.07, 0.06)
	var tp_te: Vector3 = Vector3(0.44 * s, y0 + 0.04, -0.06)
	m.tri(sh_le, el_le, sh_md, green_lt)
	m.tri(sh_md, el_le, el_md, green)
	m.tri(sh_md, el_md, sh_te, ink)
	m.tri(sh_te, el_md, el_te, ink)
	m.tri(el_le, wr_le, el_md, green)
	m.tri(el_md, wr_le, wr_md, green_lt)
	m.tri(el_md, wr_md, el_te, ink)
	m.tri(el_te, wr_md, wr_te, ink)
	m.tri(wr_le, tp_le, wr_md, ink)
	m.tri(wr_md, tp_le, tp, ink)
	m.tri(wr_md, tp, wr_te, ink)
	m.tri(wr_te, tp, tp_te, ink)
	m.tri(tp_le, tp_te, tp, ink)
	var u: float = 0.012
	m.tri(Vector3(sh_le.x, sh_le.y - u, sh_le.z), Vector3(sh_md.x, sh_md.y - u, sh_md.z), Vector3(el_le.x, el_le.y - u, el_le.z), under)
	m.tri(Vector3(sh_md.x, sh_md.y - u, sh_md.z), Vector3(el_md.x, el_md.y - u, el_md.z), Vector3(el_le.x, el_le.y - u, el_le.z), under)
	m.tri(Vector3(sh_md.x, sh_md.y - u, sh_md.z), Vector3(sh_te.x, sh_te.y - u, sh_te.z), Vector3(el_md.x, el_md.y - u, el_md.z), under_dk)
	m.tri(Vector3(sh_te.x, sh_te.y - u, sh_te.z), Vector3(el_te.x, el_te.y - u, el_te.z), Vector3(el_md.x, el_md.y - u, el_md.z), under)
	m.tri(Vector3(el_le.x, el_le.y - u, el_le.z), Vector3(el_md.x, el_md.y - u, el_md.z), Vector3(wr_le.x, wr_le.y - u, wr_le.z), under)
	m.tri(Vector3(el_md.x, el_md.y - u, el_md.z), Vector3(wr_md.x, wr_md.y - u, wr_md.z), Vector3(wr_le.x, wr_le.y - u, wr_le.z), cream)
	m.tri(Vector3(el_md.x, el_md.y - u, el_md.z), Vector3(el_te.x, el_te.y - u, el_te.z), Vector3(wr_md.x, wr_md.y - u, wr_md.z), under_dk)
	m.tri(Vector3(el_te.x, el_te.y - u, el_te.z), Vector3(wr_te.x, wr_te.y - u, wr_te.z), Vector3(wr_md.x, wr_md.y - u, wr_md.z), under)
	m.tri(Vector3(wr_le.x, wr_le.y - u, wr_le.z), Vector3(wr_md.x, wr_md.y - u, wr_md.z), Vector3(tp.x, tp.y - u, tp.z), under)
	m.tri(Vector3(wr_md.x, wr_md.y - u, wr_md.z), Vector3(wr_te.x, wr_te.y - u, wr_te.z), Vector3(tp.x, tp.y - u, tp.z), cream)
	for i:int in range(5):
		var t: float = float(i) / 4.0
		var root: Vector3 = sh_te.lerp(wr_te, t)
		var tip: Vector3 = root + Vector3(0.015 * s, -0.008, -0.038)
		var hw: Vector3 = Vector3(0.014 * s, 0.003, 0.0)
		var col: String = ink
		if i % 2 == 0:
			col = white
		m.tri(root, root + hw, tip, col)
		m.tri(root, tip, root - hw, ink)
	_round_primary(m, wr_md, Vector3(0.48 * s, y0 + 0.078, 0.08), Vector3(0.012 * s, 0.004, 0.006), ink, white, 0.003)
	_round_primary(m, wr_md, Vector3(0.50 * s, y0 + 0.068, 0.02), Vector3(0.012 * s, 0.004, 0.004), ink, white, 0.001)
	_round_primary(m, wr_md, Vector3(0.49 * s, y0 + 0.058, -0.04), Vector3(0.011 * s, 0.003, -0.004), ink, white, -0.001)
	_round_primary(m, wr_md, Vector3(0.46 * s, y0 + 0.050, -0.09), Vector3(0.010 * s, 0.003, -0.006), ink, cream, -0.003)
	m.beam(sh_le, wr_le, 0.012, green)
	m.tri(Vector3(0.18 * s, y0 + 0.078, 0.04), Vector3(0.26 * s, y0 + 0.082, 0.02), Vector3(0.22 * s, y0 + 0.070, -0.02), green_lt)
	m.tri(Vector3(0.28 * s, y0 + 0.086, 0.03), Vector3(0.34 * s, y0 + 0.088, 0.00), Vector3(0.30 * s, y0 + 0.076, -0.03), green)


static func _round_primary(m: J, root: Vector3, tip: Vector3, half_w: Vector3, shaft: String, tip_col: String, y_off: float) -> void:
	var r: Vector3 = Vector3(root.x, root.y + y_off, root.z)
	var t: Vector3 = Vector3(tip.x, tip.y + y_off, tip.z)
	var mid: Vector3 = r.lerp(t, 0.58)
	m.tri(r, mid + half_w, t, shaft)
	m.tri(r, t, mid - half_w, shaft)
	var tip_a: Vector3 = r.lerp(t, 0.72) + half_w * 0.35 + Vector3(0.0, 0.0025, 0.0)
	var tip_b: Vector3 = r.lerp(t, 0.72) - half_w * 0.35 + Vector3(0.0, 0.0025, 0.0)
	var tip_c: Vector3 = t + Vector3(0.0, 0.0025, 0.0)
	m.tri(tip_a, tip_c, tip_b, tip_col)


static func _fisher_wing(m: J, s: float, y0: float, blue: String, blue_lt: String, blue_dk: String, cyan: String, ink: String, orange: String, white: String) -> void:
	var sh_le: Vector3 = Vector3(0.03 * s, y0 + 0.022, 0.04)
	var sh_te: Vector3 = Vector3(0.03 * s, y0 + 0.010, -0.03)
	var sh_md: Vector3 = Vector3(0.035 * s, y0 + 0.032, 0.005)
	var el_le: Vector3 = Vector3(0.08 * s, y0 + 0.038, 0.05)
	var el_te: Vector3 = Vector3(0.085 * s, y0 + 0.016, -0.05)
	var el_md: Vector3 = Vector3(0.082 * s, y0 + 0.046, 0.00)
	var wr_le: Vector3 = Vector3(0.12 * s, y0 + 0.042, 0.035)
	var wr_te: Vector3 = Vector3(0.125 * s, y0 + 0.020, -0.04)
	var wr_md: Vector3 = Vector3(0.122 * s, y0 + 0.050, 0.00)
	var tp: Vector3 = Vector3(0.155 * s, y0 + 0.034, 0.00)
	var tp_le: Vector3 = Vector3(0.148 * s, y0 + 0.038, 0.022)
	var tp_te: Vector3 = Vector3(0.148 * s, y0 + 0.026, -0.022)
	m.tri(sh_le, el_le, sh_md, blue_lt)
	m.tri(sh_md, el_le, el_md, cyan)
	m.tri(sh_md, el_md, sh_te, blue)
	m.tri(sh_te, el_md, el_te, blue_dk)
	m.tri(el_le, wr_le, el_md, blue)
	m.tri(el_md, wr_le, wr_md, blue_lt)
	m.tri(el_md, wr_md, el_te, blue_dk)
	m.tri(el_te, wr_md, wr_te, blue)
	m.tri(wr_le, tp_le, wr_md, blue_dk)
	m.tri(wr_md, tp_le, tp, ink)
	m.tri(wr_md, tp, wr_te, blue_dk)
	m.tri(wr_te, tp, tp_te, ink)
	m.tri(tp_le, tp_te, tp, ink)
	var u: float = 0.008
	m.tri(Vector3(sh_le.x, sh_le.y - u, sh_le.z), Vector3(sh_md.x, sh_md.y - u, sh_md.z), Vector3(el_le.x, el_le.y - u, el_le.z), orange)
	m.tri(Vector3(sh_md.x, sh_md.y - u, sh_md.z), Vector3(el_md.x, el_md.y - u, el_md.z), Vector3(el_le.x, el_le.y - u, el_le.z), white)
	m.tri(Vector3(el_md.x, el_md.y - u, el_md.z), Vector3(wr_md.x, wr_md.y - u, wr_md.z), Vector3(wr_le.x, wr_le.y - u, wr_le.z), blue)
	m.tri(Vector3(wr_md.x, wr_md.y - u, wr_md.z), Vector3(tp.x, tp.y - u, tp.z), Vector3(wr_le.x, wr_le.y - u, wr_le.z), blue_dk)
	m.tri(Vector3(sh_te.x, sh_te.y - u, sh_te.z), Vector3(el_te.x, el_te.y - u, el_te.z), Vector3(el_md.x, el_md.y - u, el_md.z), orange)
	m.tri(Vector3(el_te.x, el_te.y - u, el_te.z), Vector3(wr_te.x, wr_te.y - u, wr_te.z), Vector3(wr_md.x, wr_md.y - u, wr_md.z), blue)
	m.tri(Vector3(wr_te.x, wr_te.y - u, wr_te.z), Vector3(tp.x, tp.y - u, tp.z), Vector3(wr_md.x, wr_md.y - u, wr_md.z), ink)
	for i:int in range(4):
		var t: float = float(i) / 3.0
		var root: Vector3 = sh_te.lerp(wr_te, t)
		var tip: Vector3 = root + Vector3(0.008 * s, -0.005, -0.018)
		var hw: Vector3 = Vector3(0.007 * s, 0.002, 0.0)
		var col: String = blue_dk
		if i % 2 == 0:
			col = cyan
		m.tri(root, root + hw, tip, col)
		m.tri(root, tip, root - hw, blue)
	_round_primary(m, wr_md, Vector3(0.162 * s, y0 + 0.040, 0.028), Vector3(0.006 * s, 0.002, 0.003), ink, cyan, 0.002)
	_round_primary(m, wr_md, Vector3(0.168 * s, y0 + 0.034, 0.008), Vector3(0.006 * s, 0.002, 0.002), ink, blue_lt, 0.001)
	_round_primary(m, wr_md, Vector3(0.164 * s, y0 + 0.028, -0.012), Vector3(0.0055 * s, 0.002, -0.002), ink, blue, 0.000)
	_round_primary(m, wr_md, Vector3(0.154 * s, y0 + 0.024, -0.028), Vector3(0.005 * s, 0.0015, -0.003), blue_dk, cyan, -0.001)
	m.beam(sh_le, wr_le, 0.007, blue_dk)
	m.tri(Vector3(0.06 * s, y0 + 0.042, 0.02), Vector3(0.09 * s, y0 + 0.044, 0.01), Vector3(0.07 * s, y0 + 0.036, -0.01), cyan)
	m.tri(Vector3(0.10 * s, y0 + 0.046, 0.015), Vector3(0.12 * s, y0 + 0.046, 0.00), Vector3(0.105 * s, y0 + 0.038, -0.012), blue_lt)


static func _hare_ear(m: J, s: float, tawny: String, tawny_dk: String, ear_in: String, ink: String) -> void:
	var base_o: Vector3 = Vector3(0.028 * s, 0.20, 0.16)
	var base_i: Vector3 = Vector3(0.012 * s, 0.20, 0.17)
	var mid_o: Vector3 = Vector3(0.038 * s, 0.30, 0.15)
	var mid_i: Vector3 = Vector3(0.016 * s, 0.30, 0.165)
	var tip: Vector3 = Vector3(0.030 * s, 0.40, 0.145)
	var tip_i: Vector3 = Vector3(0.022 * s, 0.385, 0.155)
	m.tri(base_o, mid_o, tip, tawny)
	m.tri(base_o, tip, base_i, tawny_dk)
	m.tri(base_i, tip, mid_i, tawny)
	m.tri(mid_o, tip, mid_i, tawny_dk)
	var inset: float = 0.004 * s
	m.tri(Vector3(base_i.x + inset, 0.215, 0.168), Vector3(mid_i.x + inset, 0.295, 0.162), Vector3(tip_i.x, 0.360, 0.154), ear_in)
	m.tri(Vector3(base_o.x - inset, 0.218, 0.162), Vector3(tip_i.x, 0.360, 0.154), Vector3(mid_o.x - inset, 0.292, 0.152), ear_in)
	m.tri(Vector3(0.026 * s, 0.368, 0.148), tip, Vector3(0.020 * s, 0.372, 0.152), ink)
	m.cone(Vector3(0.022 * s, 0.20, 0.165), Vector3(0.030 * s, 0.39, 0.146), 0.010, 0.004, tawny, 5)
	m.cone(tip, Vector3(0.030 * s, 0.412, 0.142), 0.006, 0.002, ink, 4)
