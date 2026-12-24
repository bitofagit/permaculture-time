extends "res://render_3d/joinery.gd"

func build() -> void:
    _trunk()
    _roots()
    _limbs()
    _twigs()
    _thorns()
    _leaves()
    _fruit()
    _moss()

func _bark(i: int) -> String:
    if i % 4 == 0:
        return "4A3426"
    if i % 4 == 1:
        return "5C4330"
    if i % 4 == 2:
        return "6B4E38"
    return "3E2C22"

func _leaf_hex(i: int) -> String:
    if i % 5 == 0:
        return "4A5C2C"
    if i % 5 == 1:
        return "5C7034"
    if i % 5 == 2:
        return "6B7C3A"
    if i % 5 == 3:
        return "3E5226"
    return "748444"

func _trunk() -> void:
    for i: int in range(5):
        var y0: float = float(i) * 0.22
        var y1: float = float(i + 1) * 0.22
        var x0: float = sin(float(i) * 1.15) * 0.055
        var x1: float = sin(float(i + 1) * 1.15) * 0.055
        var z0: float = sin(float(i) * 0.92) * 0.04
        var z1: float = sin(float(i + 1) * 0.92) * 0.04
        var r0: float = 0.155 - float(i) * 0.014
        var r1: float = 0.155 - float(i + 1) * 0.014
        cone(Vector3(x0, y0, z0), Vector3(x1, y1, z1), r0, r1, _bark(i), 8)
    rod(Vector3(0.02, 1.08, 0.01), Vector3(-0.05, 2.38, 0.05), 0.03, "5C4330", 6)
    rod(Vector3(-0.04, 1.12, -0.02), Vector3(-0.42, 1.86, -0.28), 0.034, "4A3426", 6)

func _roots() -> void:
    for i: int in range(4):
        var ang: float = float(i) * 1.5708 + 0.38
        cone(Vector3(0.0, 0.09, 0.0), Vector3(cos(ang) * 0.17, 0.0, sin(ang) * 0.17), 0.072, 0.038, _bark(i + 1), 6)

func _limbs() -> void:
    for i: int in range(8):
        var ang: float = float(i) * 0.7854 + 0.16
        var wind: float = 0.14 if cos(ang) > -0.15 else 0.04
        var reach: float = 0.88 + float(i % 3) * 0.14 + wind
        var y_end: float = 1.58 + float(i % 4) * 0.12
        var start: Vector3 = Vector3(0.03, 1.04, 0.0)
        var mid: Vector3 = Vector3(cos(ang) * reach * 0.46 + wind * 0.35, 1.32 + float(i % 3) * 0.04, sin(ang) * reach * 0.4)
        var tip: Vector3 = Vector3(cos(ang) * reach + wind, y_end, sin(ang) * reach * 0.9)
        rod(start, mid, 0.052, _bark(i), 7)
        rod(mid, tip, 0.034, _bark(i + 2), 6)

func _twigs() -> void:
    for i: int in range(16):
        var ang: float = float(i) * 0.3927 + 0.22
        var wind: float = 0.12 if cos(ang) > -0.1 else 0.03
        var reach: float = 0.7 + float(i % 4) * 0.12
        var y0: float = 1.42 + float(i % 5) * 0.1
        var y1: float = y0 + 0.22 + float(i % 3) * 0.05
        var a: Vector3 = Vector3(cos(ang) * reach * 0.55 + wind, y0, sin(ang) * reach * 0.5)
        var b: Vector3 = Vector3(cos(ang) * (reach + 0.28) + wind, y1, sin(ang) * (reach + 0.22))
        beam(a, b, 0.028, _bark(i + 1))

func _thorns() -> void:
    for i: int in range(28):
        var ang: float = float(i) * 0.73 + 0.09
        var y: float = 1.22 + float(i % 7) * 0.15
        var rad: float = 0.32 + float(i % 5) * 0.16
        var base: Vector3 = Vector3(cos(ang) * rad + 0.08, y, sin(ang) * rad)
        var tip: Vector3 = base + Vector3(cos(ang + 0.7) * 0.058, 0.018, sin(ang + 0.7) * 0.058)
        var hex: String = "C2B080" if i % 2 == 0 else "B8A46E"
        cone(base, tip, 0.014, 0.006, hex, 4)

func _leaves() -> void:
    for i: int in range(18):
        var ang: float = float(i) * 0.349 + 0.11
        var rad: float = 0.5 + float(i % 6) * 0.13
        var hy: float = 1.58 + float(i % 5) * 0.15
        if i == 17:
            hy = 2.56
            rad = 0.18
        for k: int in range(4):
            var la: float = ang + float(k) * 1.5708
            var base: Vector3 = Vector3(cos(ang) * rad + 0.09 + cos(la) * 0.035, hy + float(k) * 0.022, sin(ang) * rad + sin(la) * 0.035)
            var tip: Vector3 = Vector3(base.x + cos(la) * 0.072, base.y + 0.052, base.z + sin(la) * 0.072)
            if i == 17 and k == 0:
                tip = Vector3(-0.02, 2.75, 0.04)
            var side: Vector3 = Vector3(-sin(la) * 0.026, 0.008, cos(la) * 0.026)
            tri(base, tip, base + side, _leaf_hex(i + k))
            tri(base, base - side, tip, _leaf_hex(i + k + 2))

func _fruit() -> void:
    for i: int in range(10):
        var ang: float = float(i) * 0.92 + 0.41
        var rad: float = 0.46 + float(i % 4) * 0.15
        var y: float = 1.46 + float(i % 3) * 0.13
        var p: Vector3 = Vector3(cos(ang) * rad + 0.09, y, sin(ang) * rad - 0.03)
        var hex: String = "6E7C3C" if i % 2 == 0 else "7C8844"
        cone(p + Vector3(0.0, 0.034, 0.0), p, 0.012, 0.028, hex, 5)
        cone(p, p + Vector3(0.01, -0.038, 0.008), 0.028, 0.014, "5A6832", 5)

func _moss() -> void:
    for i: int in range(5):
        var y: float = 0.2 + float(i) * 0.15
        var hex: String = "4E5C36" if i % 2 == 0 else "5A6840"
        box(Vector3(0.09, y, 0.07), Vector3(0.07, 0.05, 0.04), hex)
