extends "res://render_3d/joinery.gd"


func pick(index: int, palette: Array[String]) -> String:
    var n: int = palette.size()
    return palette[index % n]


func lance(base: Vector3, along: Vector3, across: Vector3, length: float, width: float, hex: String) -> void:
    var tip: Vector3 = base + along * length
    var mid: Vector3 = base + along * (length * 0.44)
    var left: Vector3 = mid + across * width
    var right: Vector3 = mid - across * (width * 0.88)
    tri(base, left, tip, hex)
    tri(base, tip, right, hex)


func build() -> void:
    var bark: Array[String] = ["5A4630", "6B5538", "4A3A28", "7A6240", "634E32"]
    var shoot_bark: Array[String] = ["7A8A42", "6E7C3A", "8A9448", "758440"]
    var leaf_col: Array[String] = ["6F8460", "7C9070", "647A58", "889878", "5E7454"]
    var stone: Array[String] = ["6E6C64", "7A7870", "5C5A54", "848078"]
    var moss: Array[String] = ["3F5C32", "4E6A3A", "567444"]
    var soil: String = "4A3824"
    var hemp: String = "C2B48A"
    var walnut: String = "5C4030"

    cone(Vector3(0.0, 0.0, 0.0), Vector3(0.02, 0.08, -0.01), 0.42, 0.36, soil, 8)

    for s: int in range(7):
        var sa: float = float(s) * 0.90 + 0.25
        var sr: float = 0.28 + float(s % 3) * 0.05
        var sc: Vector3 = Vector3(cos(sa) * sr, 0.035, sin(sa) * sr)
        box(sc, Vector3(0.16 + float(s % 2) * 0.04, 0.07, 0.12 + float(s % 3) * 0.02), pick(s, stone))
        box(sc + Vector3(0.02, 0.048, -0.01), Vector3(0.10, 0.03, 0.08), pick(s, moss))

    cone(Vector3(0.0, 0.04, 0.0), Vector3(0.03, 0.46, 0.02), 0.22, 0.18, pick(0, bark), 8)
    cone(Vector3(-0.06, 0.10, 0.04), Vector3(-0.04, 0.38, 0.05), 0.12, 0.10, pick(1, bark), 7)
    cone(Vector3(0.08, 0.08, -0.05), Vector3(0.10, 0.36, -0.03), 0.11, 0.09, pick(2, bark), 7)
    box(Vector3(-0.02, 0.22, 0.12), Vector3(0.14, 0.10, 0.08), pick(3, bark))
    box(Vector3(0.10, 0.18, 0.08), Vector3(0.08, 0.12, 0.10), pick(4, bark))

    for r: int in range(5):
        var ra: float = float(r) * 1.26 + 0.4
        var r0: Vector3 = Vector3(cos(ra) * 0.16, 0.10, sin(ra) * 0.16)
        var r1: Vector3 = Vector3(cos(ra) * 0.34, 0.03, sin(ra) * 0.34)
        beam(r0, r1, 0.05, pick(r, bark))

    for k: int in range(6):
        var ka: float = float(k) * 1.05 + 0.15
        var kx: float = cos(ka) * 0.10
        var kz: float = sin(ka) * 0.10
        var kh: float = 0.08 + float(k % 3) * 0.03
        cone(Vector3(kx, 0.42, kz), Vector3(kx * 1.1, 0.42 + kh, kz * 1.1), 0.035, 0.028, pick(k, bark), 6)

    box(Vector3(-0.08, 0.28, -0.10), Vector3(0.12, 0.06, 0.08), pick(1, moss))
    box(Vector3(0.06, 0.34, 0.10), Vector3(0.09, 0.04, 0.07), pick(2, moss))

    for i: int in range(9):
        var ang: float = float(i) * 0.70 + 0.22
        var spread: float = 0.05 + float(i % 3) * 0.025
        var p0: Vector3 = Vector3(cos(ang) * spread, 0.44, sin(ang) * spread)
        var lean: float = 0.10 + float(i % 4) * 0.035
        var h: float = 1.88 + float((i * 5) % 6) * 0.10
        var p1: Vector3 = p0 + Vector3(cos(ang) * lean * 0.45, h * 0.48, sin(ang) * lean * 0.40)
        var p2: Vector3 = p1 + Vector3(cos(ang + 0.3) * lean * 0.70, h * 0.52, sin(ang - 0.2) * lean * 0.55)
        var rad: float = 0.030 - float(i % 3) * 0.002
        cone(p0, p1, rad, rad * 0.74, pick(i, shoot_bark), 6)
        cone(p1, p2, rad * 0.74, 0.021, pick(i + 1, shoot_bark), 6)
        for leaf_i: int in range(6):
            var t: float = 0.38 + float(leaf_i) * 0.10
            var along_shoot: Vector3 = p0.lerp(p2, t)
            var yaw: float = ang + float(leaf_i) * 1.15 + float(i) * 0.2
            var along: Vector3 = Vector3(cos(yaw), 0.18 + float(leaf_i % 2) * 0.08, sin(yaw)).normalized()
            var across: Vector3 = Vector3(-sin(yaw), 0.0, cos(yaw)).normalized()
            var llen: float = 0.11 + float(leaf_i % 3) * 0.015
            lance(along_shoot, along, across, llen, 0.028, pick(i + leaf_i, leaf_col))

    var hurdle_x0: float = 0.58
    for v: int in range(8):
        var vx: float = hurdle_x0 + float(v) * 0.17
        var vz: float = -0.28 + float(v % 2) * 0.012
        var vh: float = 1.08 + float(v % 3) * 0.03
        rod(Vector3(vx, 0.0, vz), Vector3(vx + 0.015, vh, vz + 0.01), 0.022, pick(v, bark), 6)

    for w: int in range(11):
        var wy: float = 0.10 + float(w) * 0.085
        var over: float = 0.028 if w % 2 == 0 else -0.028
        var wa: Vector3 = Vector3(hurdle_x0 - 0.04, wy, -0.28 + over)
        var wb: Vector3 = Vector3(hurdle_x0 + 1.22, wy + 0.02 * float(w % 2), -0.27 - over)
        rod(wa, wb, 0.020, pick(w + 2, bark), 6)

    rod(Vector3(hurdle_x0 - 0.02, 1.10, -0.28), Vector3(hurdle_x0 + 1.20, 1.12, -0.27), 0.024, walnut, 6)

    for b: int in range(9):
        var row: int = b % 3
        var layer: int = b / 3
        var bx0: float = -1.18
        var bz: float = 0.28 + float(row) * 0.048
        var by: float = 0.05 + float(layer) * 0.046
        var tilt: float = 0.02 * float(b % 2)
        rod(Vector3(bx0, by, bz), Vector3(bx0 + 1.05 + tilt, by + 0.01, bz + 0.03), 0.022, pick(b, shoot_bark), 6)

    rod(Vector3(-0.92, 0.03, 0.26), Vector3(-0.92, 0.16, 0.42), 0.020, hemp, 6)
    rod(Vector3(-0.48, 0.03, 0.27), Vector3(-0.48, 0.16, 0.43), 0.020, hemp, 6)
    rod(Vector3(-1.22, 0.04, 0.50), Vector3(-0.20, 0.05, 0.54), 0.021, pick(3, shoot_bark), 6)

    for f: int in range(5):
        var fx: float = -0.20 + float(f) * 0.18
        var fz: float = 0.42 + float(f % 2) * 0.08
        var fall_along: Vector3 = Vector3(0.7, 0.0, 0.4).normalized()
        var fall_across: Vector3 = Vector3(-0.4, 0.0, 0.7).normalized()
        lance(Vector3(fx, 0.016, fz), fall_along, fall_across, 0.12, 0.026, pick(f, leaf_col))
