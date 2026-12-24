extends "res://render_3d/joinery.gd"

func build()->void:
    _yard_stones()
    _roots_and_trunk()
    _weathered_bark()
    _low_limb()
    _crown_spike()
    _hollow_slot()
    _old_bat_box()
    _bark_roost()
    _shelf_fungus()
    _fern_clumps()

func _yard_stones()->void:
    var xs: Array[float] = [-0.46, 0.40, -0.14, 0.54, -0.58, 0.10, 0.30, -0.34, 0.18]
    var zs: Array[float] = [0.24, 0.20, -0.40, -0.10, -0.06, 0.46, -0.38, 0.40, -0.22]
    var wx: Array[float] = [0.24, 0.18, 0.16, 0.15, 0.22, 0.14, 0.17, 0.13, 0.12]
    var hy: Array[float] = [0.11, 0.08, 0.09, 0.07, 0.12, 0.08, 0.09, 0.07, 0.06]
    var wz: Array[float] = [0.17, 0.15, 0.19, 0.13, 0.16, 0.14, 0.15, 0.12, 0.11]
    var tone: Array[String] = ["8A8478", "7A7468", "9A9488", "6E6A60", "847E72", "918B80", "787268", "8C867A", "807A70"]
    for i: int in range(9):
        box(Vector3(xs[i], hy[i] * 0.5, zs[i]), Vector3(wx[i], hy[i], wz[i]), tone[i])
        if (i % 3) != 1:
            box(Vector3(xs[i] + 0.015, hy[i] + 0.016, zs[i] - 0.012), Vector3(wx[i] * 0.52, 0.032, wz[i] * 0.48), "4A6B3A")
    beam(Vector3(-0.28, 0.045, 0.52), Vector3(0.14, 0.038, 0.64), 0.028, "5A4638")

func _roots_and_trunk()->void:
    var ang: float = 0.0
    var y: float = 0.18
    var x: float = 0.0
    var z: float = 0.0
    var r_lo: float = 0.0
    var r_hi: float = 0.0
    var wood: Array[String] = ["4A3A2E", "5A4638", "6B5344", "5C4A3A", "4E4034", "7A6554", "5A4638", "6A5648", "4A3A2E"]
    cone(Vector3(0.0, 0.0, 0.0), Vector3(0.02, 0.24, -0.01), 0.36, 0.28, "4A3A2E", 8)
    for i: int in range(6):
        ang = float(i) * 1.047 + 0.18
        beam(Vector3(0.0, 0.08, 0.0), Vector3(cos(ang) * 0.42, 0.03, sin(ang) * 0.38), 0.07, "5A4638")
    for i: int in range(9):
        r_lo = 0.275 - float(i) * 0.018
        r_hi = r_lo - 0.016
        x = sin(float(i) * 0.62) * 0.045
        z = cos(float(i) * 0.48) * 0.028 - float(i) * 0.014
        cone(Vector3(x, y, z), Vector3(x + 0.008, y + 0.34, z - 0.012), r_lo, r_hi, wood[i], 8)
        if i == 2 or i == 5 or i == 7:
            box(Vector3(x - r_lo - 0.012, y + 0.16, z + 0.02), Vector3(0.045, 0.16, 0.11), "3D5A32")
        y += 0.32

func _weathered_bark()->void:
    var ang: float = 0.0
    var y0: float = 0.0
    var y1: float = 0.0
    var r: float = 0.0
    var cols: Array[String] = ["6B5344", "5A4638", "7A6554", "4A3A2E", "6A5648", "5C4A3A"]
    for i: int in range(6):
        ang = 0.4 + float(i) * 0.95
        y0 = 0.35 + float(i) * 0.28
        y1 = y0 + 0.55 + float(i % 2) * 0.12
        r = 0.26 - float(i) * 0.018
        beam(Vector3(cos(ang) * r, y0, sin(ang) * r), Vector3(cos(ang + 0.12) * (r - 0.04), y1, sin(ang + 0.12) * (r - 0.04)), 0.035, cols[i])

func _low_limb()->void:
    cone(Vector3(0.10, 1.40, 0.03), Vector3(0.62, 1.54, 0.16), 0.09, 0.07, "5A4638", 7)
    cone(Vector3(0.62, 1.54, 0.16), Vector3(1.12, 1.44, 0.06), 0.07, 0.05, "6B5344", 7)
    cone(Vector3(1.12, 1.44, 0.06), Vector3(1.46, 1.30, -0.08), 0.05, 0.028, "4A3A2E", 7)
    cone(Vector3(0.70, 1.52, 0.14), Vector3(0.92, 1.70, 0.34), 0.038, 0.022, "5C4A3A", 6)
    cone(Vector3(1.08, 1.46, 0.08), Vector3(1.22, 1.28, 0.26), 0.032, 0.02, "6A5648", 6)
    box(Vector3(0.78, 1.58, 0.18), Vector3(0.10, 0.03, 0.08), "4A6B3A")

func _crown_spike()->void:
    cone(Vector3(0.05, 3.02, -0.10), Vector3(0.09, 3.58, -0.05), 0.11, 0.055, "6B5344", 7)
    cone(Vector3(0.09, 3.56, -0.05), Vector3(0.03, 4.00, 0.01), 0.055, 0.02, "7A6554", 6)
    beam(Vector3(0.08, 3.52, -0.04), Vector3(0.22, 3.78, 0.02), 0.03, "5A4638")
    beam(Vector3(0.06, 3.48, -0.08), Vector3(-0.06, 3.70, -0.16), 0.028, "4A3A2E")
    tri(Vector3(0.02, 3.96, 0.00), Vector3(0.08, 3.88, 0.04), Vector3(-0.02, 3.90, -0.03), "8A7560")

func _hollow_slot()->void:
    box(Vector3(0.01, 0.26, 0.31), Vector3(0.13, 0.30, 0.05), "12100E")
    box(Vector3(0.01, 0.12, 0.315), Vector3(0.16, 0.04, 0.05), "3A2A22")

func _old_bat_box()->void:
    box(Vector3(0.04, 2.04, 0.18), Vector3(0.26, 0.40, 0.16), "5C3A28")
    box(Vector3(0.05, 2.26, 0.19), Vector3(0.30, 0.05, 0.20), "6B8A6A")
    box(Vector3(0.04, 1.88, 0.27), Vector3(0.11, 0.045, 0.03), "12100E")
    box(Vector3(-0.07, 2.18, 0.27), Vector3(0.032, 0.032, 0.024), "8A7A4A")
    box(Vector3(0.15, 2.17, 0.27), Vector3(0.032, 0.032, 0.024), "6B6A3A")
    rod(Vector3(0.04, 2.28, 0.12), Vector3(0.03, 2.46, 0.04), 0.012, "8A7A4A", 6)

func _bark_roost()->void:
    beam(Vector3(-0.15, 2.46, 0.03), Vector3(-0.24, 1.86, 0.07), 0.05, "6B5344")
    beam(Vector3(-0.19, 2.40, -0.05), Vector3(-0.30, 1.90, 0.01), 0.042, "5A4638")
    _little_bat(Vector3(-0.27, 2.24, 0.05), 1.0)
    _little_bat(Vector3(-0.32, 2.10, -0.03), 0.90)

func _little_bat(p: Vector3, s: float)->void:
    rod(p, Vector3(p.x, p.y - 0.11 * s, p.z), 0.034 * s, "3A2A28", 6)
    cone(Vector3(p.x, p.y - 0.11 * s, p.z), Vector3(p.x, p.y - 0.175 * s, p.z + 0.02), 0.030 * s, 0.014, "2A1E1C", 6)
    tri(Vector3(p.x, p.y - 0.04 * s, p.z), Vector3(p.x - 0.10 * s, p.y - 0.09 * s, p.z + 0.025), Vector3(p.x - 0.03 * s, p.y - 0.13 * s, p.z), "4A3830")
    tri(Vector3(p.x, p.y - 0.04 * s, p.z), Vector3(p.x + 0.10 * s, p.y - 0.09 * s, p.z + 0.025), Vector3(p.x + 0.03 * s, p.y - 0.13 * s, p.z), "3A2A28")
    cone(Vector3(p.x - 0.018, p.y - 0.155 * s, p.z + 0.01), Vector3(p.x - 0.028, p.y - 0.195 * s, p.z + 0.02), 0.012, 0.01, "2A1E1C", 5)
    cone(Vector3(p.x + 0.018, p.y - 0.155 * s, p.z + 0.01), Vector3(p.x + 0.028, p.y - 0.195 * s, p.z + 0.02), 0.012, 0.01, "2A1E1C", 5)

func _shelf_fungus()->void:
    cone(Vector3(0.20, 1.10, -0.07), Vector3(0.40, 1.08, -0.10), 0.04, 0.12, "8A6A48", 8)
    cone(Vector3(0.22, 1.17, -0.07), Vector3(0.42, 1.16, -0.10), 0.035, 0.11, "C4A878", 8)
    cone(Vector3(0.23, 1.24, -0.06), Vector3(0.39, 1.23, -0.09), 0.03, 0.09, "E8D4A8", 8)

func _fern_clumps()->void:
    var ox: float = 0.0
    var oz: float = 0.0
    var ang: float = 0.0
    var bx: Array[float] = [-0.50, 0.48, -0.24, 0.36]
    var bz: Array[float] = [0.40, 0.34, -0.48, -0.44]
    for i: int in range(4):
        ox = bx[i]
        oz = bz[i]
        rod(Vector3(ox, 0.02, oz), Vector3(ox + 0.02, 0.30, oz + 0.01), 0.016, "3D5A32", 5)
        for j: int in range(5):
            ang = float(j) * 1.18 + float(i) * 0.37
            _frond(Vector3(ox, 0.10 + float(j) * 0.035, oz), ang, 0.18)

func _frond(base: Vector3, ang: float, length: float)->void:
    var tip: Vector3 = base + Vector3(cos(ang) * length, 0.07, sin(ang) * length)
    var side: Vector3 = Vector3(-sin(ang) * 0.045, 0.0, cos(ang) * 0.045)
    tri(base, tip, base + side + Vector3(0.0, 0.03, 0.0), "3A5A32")
    tri(base, tip, base - side + Vector3(0.0, 0.02, 0.0), "4C7040")
