extends "res://render_3d/joinery.gd"


func build() -> void:
    _torso()
    _haunch_rounds()
    _belly_and_back()
    _neck_socket()
    _leg_joins()
    _markings()
    _creases()
    _tail()
    _bristle_ridge()
    _farm_mud()
    _skin_folds()


func _torso() -> void:
    var z0: Array[float] = [-0.59, -0.50, -0.34, -0.16, 0.04, 0.24, 0.42]
    var z1: Array[float] = [-0.46, -0.30, -0.12, 0.08, 0.28, 0.46, 0.59]
    var xx: Array[float] = [0.012, -0.010, -0.016, 0.008, 0.004, 0.010, 0.000]
    var yy: Array[float] = [0.55, 0.54, 0.53, 0.52, 0.53, 0.53, 0.53]
    var r0: Array[float] = [0.15, 0.26, 0.31, 0.30, 0.29, 0.25, 0.16]
    var r1: Array[float] = [0.26, 0.31, 0.31, 0.29, 0.26, 0.17, 0.12]
    var cols: Array[String] = ["C98478", "E8A898", "F0B8A8", "E8A898", "F0B8A8", "E4A090", "D49284"]
    for i: int in range(z0.size()):
        var za: float = z0[i]
        var zb: float = z1[i]
        var x: float = xx[i]
        var y: float = yy[i]
        var ra: float = r0[i]
        var rb: float = r1[i]
        var hex: String = cols[i]
        cone(Vector3(x, y, za), Vector3(x * 0.4, y, zb), ra, rb, hex, 8)


func _haunch_rounds() -> void:
    cone(Vector3(-0.06, 0.50, -0.38), Vector3(-0.24, 0.47, -0.36), 0.22, 0.12, "F0B8A8", 8)
    cone(Vector3(0.05, 0.51, -0.40), Vector3(0.21, 0.49, -0.37), 0.20, 0.11, "E8A898", 8)
    cone(Vector3(-0.04, 0.48, 0.28), Vector3(-0.18, 0.46, 0.31), 0.16, 0.09, "E4A090", 8)
    cone(Vector3(0.04, 0.49, 0.26), Vector3(0.17, 0.47, 0.29), 0.15, 0.08, "F0B8A8", 8)
    cone(Vector3(-0.02, 0.56, -0.50), Vector3(0.01, 0.58, -0.42), 0.18, 0.22, "D49284", 8)


func _belly_and_back() -> void:
    cone(Vector3(0.00, 0.40, -0.34), Vector3(0.01, 0.39, 0.28), 0.19, 0.18, "F4C8B8", 8)
    cone(Vector3(-0.01, 0.66, -0.38), Vector3(0.01, 0.67, 0.26), 0.18, 0.16, "F0B8A8", 8)
    beam(Vector3(0.00, 0.84, -0.40), Vector3(0.01, 0.85, 0.28), 0.04, "D49284")
    cone(Vector3(0.00, 0.36, -0.22), Vector3(0.00, 0.34, 0.16), 0.12, 0.11, "F8D4C8", 7)


func _neck_socket() -> void:
    cone(Vector3(0.00, 0.53, 0.40), Vector3(0.00, 0.53, 0.48), 0.20, 0.15, "C98478", 8)
    cone(Vector3(0.00, 0.53, 0.48), Vector3(0.00, 0.525, 0.56), 0.14, 0.11, "B87868", 8)
    rod(Vector3(0.00, 0.53, 0.47), Vector3(0.00, 0.53, 0.50), 0.125, "A86A5C", 8)
    cone(Vector3(0.00, 0.58, 0.36), Vector3(0.00, 0.57, 0.46), 0.12, 0.10, "E8A898", 7)


func _leg_joins() -> void:
    var xs: Array[float] = [-0.155, 0.155]
    var zs: Array[float] = [-0.37, 0.37]
    for x: float in xs:
        for z: float in zs:
            var hex: String = "D49284"
            var rise: float = 0.43
            if z < 0.0:
                hex = "C98478"
                rise = 0.44
            cone(Vector3(x * 0.52, rise, z), Vector3(x, 0.36, z), 0.11, 0.08, hex, 7)
            cone(Vector3(x * 0.70, 0.40, z + 0.01), Vector3(x * 1.05, 0.35, z), 0.07, 0.05, "B87868", 6)


func _markings() -> void:
    var pos: Array[Vector3] = [
        Vector3(-0.24, 0.60, 0.10),
        Vector3(-0.22, 0.52, 0.18),
        Vector3(-0.18, 0.66, 0.04),
        Vector3(0.26, 0.58, -0.30),
        Vector3(0.22, 0.50, -0.22),
        Vector3(0.08, 0.80, -0.06),
        Vector3(-0.10, 0.78, 0.16),
        Vector3(-0.20, 0.48, -0.44),
        Vector3(0.18, 0.46, 0.24),
        Vector3(-0.14, 0.34, -0.08),
        Vector3(0.12, 0.72, -0.42),
        Vector3(0.04, 0.70, -0.54)
    ]
    var nrm: Array[Vector3] = [
        Vector3(-0.05, 0.01, 0.00),
        Vector3(-0.05, -0.01, 0.01),
        Vector3(-0.04, 0.02, 0.00),
        Vector3(0.05, 0.01, 0.00),
        Vector3(0.05, -0.01, 0.00),
        Vector3(0.01, 0.05, 0.00),
        Vector3(-0.01, 0.05, 0.01),
        Vector3(-0.04, -0.01, -0.03),
        Vector3(0.04, -0.01, 0.02),
        Vector3(-0.02, -0.05, 0.00),
        Vector3(0.02, 0.03, -0.03),
        Vector3(0.01, 0.02, -0.04)
    ]
    var rad: Array[float] = [0.11, 0.08, 0.07, 0.09, 0.06, 0.07, 0.05, 0.07, 0.06, 0.05, 0.05, 0.04]
    var hexes: Array[String] = ["2C2622", "3A332E", "241F1C", "241F1C", "3A332E", "2C2622", "4A4038", "241F1C", "2C2622", "3A332E", "2C2622", "3A332E"]
    for i: int in range(pos.size()):
        var p: Vector3 = pos[i]
        var n: Vector3 = nrm[i]
        var r: float = rad[i]
        var hex: String = hexes[i]
        cone(p, p + n, r, r * 0.70, hex, 7)


func _creases() -> void:
    cone(Vector3(0.00, 0.53, 0.32), Vector3(0.00, 0.53, 0.37), 0.265, 0.255, "C98478", 8)
    cone(Vector3(-0.01, 0.52, -0.10), Vector3(0.01, 0.52, -0.05), 0.305, 0.300, "D49284", 8)
    cone(Vector3(0.00, 0.53, 0.18), Vector3(0.01, 0.53, 0.22), 0.292, 0.288, "E4A090", 8)
    rod(Vector3(-0.16, 0.46, 0.34), Vector3(-0.18, 0.42, 0.36), 0.018, "C98478", 6)
    rod(Vector3(0.15, 0.47, 0.33), Vector3(0.17, 0.43, 0.35), 0.016, "D49284", 6)


func _tail() -> void:
    cone(Vector3(0.01, 0.60, -0.54), Vector3(0.02, 0.64, -0.58), 0.05, 0.03, "E8A898", 7)
    var pts: Array[Vector3] = [
        Vector3(0.02, 0.63, -0.55),
        Vector3(0.05, 0.71, -0.64),
        Vector3(0.03, 0.77, -0.57),
        Vector3(-0.02, 0.74, -0.51),
        Vector3(-0.01, 0.68, -0.55),
        Vector3(0.02, 0.71, -0.59)
    ]
    var rads: Array[float] = [0.028, 0.024, 0.022, 0.020, 0.018]
    var cols: Array[String] = ["E8A898", "F0B8A8", "E4A090", "D49284", "C98478"]
    for i: int in range(rads.size()):
        var a: Vector3 = pts[i]
        var b: Vector3 = pts[i + 1]
        var r: float = rads[i]
        var hex: String = cols[i]
        rod(a, b, r, hex, 6)


func _bristle_ridge() -> void:
    var zs: Array[float] = [-0.42, -0.30, -0.18, -0.06, 0.06, 0.18, 0.28]
    for i: int in range(zs.size()):
        var z: float = zs[i]
        var x: float = 0.012 * float((i % 3) - 1)
        var h: float = 0.028 + 0.004 * float(i % 2)
        var hex: String = "7A5C48"
        if i % 2 == 0:
            hex = "8A6A58"
        rod(Vector3(x, 0.83, z), Vector3(x * 1.3, 0.83 + h, z - 0.012), 0.011, hex, 5)


func _farm_mud() -> void:
    cone(Vector3(-0.08, 0.24, -0.12), Vector3(-0.08, 0.21, -0.10), 0.07, 0.05, "6A5644", 6)
    cone(Vector3(0.10, 0.25, 0.08), Vector3(0.11, 0.22, 0.10), 0.06, 0.04, "7A6450", 6)
    cone(Vector3(-0.04, 0.23, 0.22), Vector3(-0.03, 0.20, 0.24), 0.05, 0.035, "5C4A3A", 6)
    cone(Vector3(0.06, 0.24, -0.28), Vector3(0.07, 0.21, -0.26), 0.055, 0.038, "6A5644", 6)
    box(Vector3(-0.02, 0.22, 0.02), Vector3(0.08, 0.03, 0.06), "5C4A3A")


func _skin_folds() -> void:
    tri(Vector3(-0.10, 0.30, -0.04), Vector3(0.08, 0.29, -0.02), Vector3(-0.01, 0.26, 0.06), "E4A090")
    tri(Vector3(-0.12, 0.48, 0.40), Vector3(-0.06, 0.42, 0.46), Vector3(-0.14, 0.44, 0.48), "C98478")
    tri(Vector3(0.11, 0.49, 0.39), Vector3(0.07, 0.43, 0.45), Vector3(0.13, 0.45, 0.47), "D49284")
    beam(Vector3(-0.20, 0.40, -0.34), Vector3(-0.22, 0.36, -0.30), 0.03, "C98478")
    beam(Vector3(0.19, 0.41, -0.35), Vector3(0.21, 0.37, -0.31), 0.028, "D49284")
