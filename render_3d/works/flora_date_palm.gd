extends "res://render_3d/joinery.gd"


func build() -> void:
    build_trunk()
    build_crown()
    build_fronds()
    build_spear()
    build_dates()


func build_trunk() -> void:
    cone(Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.16, 0.0), 0.22, 0.188, "6A4524", 8)
    for i: int in range(6):
        var y0: float = 0.14 + float(i) * 0.20
        var y1: float = y0 + 0.21
        var radius: float = 0.186 - float(i) * 0.005
        var bark: String = "7C542C"
        if i % 2 == 1:
            bark = "8C6234"
        if i % 3 == 2:
            bark = "6E4A28"
        cone(Vector3(0.0, y0, 0.0), Vector3(0.012 * sin(float(i)), y1, 0.01 * cos(float(i))), radius, radius - 0.005, bark, 8)
    for ring: int in range(3):
        var y: float = 0.30 + float(ring) * 0.32
        var rad: float = 0.168
        for k: int in range(6):
            var ang: float = float(k) * 1.047198 + float(ring) * 0.52
            var stub: String = "5A3C20"
            if (k + ring) % 2 == 0:
                stub = "9A7040"
            if (k + ring) % 5 == 0:
                stub = "4E6034"
            var inner: Vector3 = Vector3(sin(ang) * rad, y, cos(ang) * rad)
            var outer: Vector3 = Vector3(sin(ang) * (rad + 0.07), y - 0.015, cos(ang) * (rad + 0.07))
            rod(inner, outer, 0.026, stub, 4)


func build_crown() -> void:
    cone(Vector3(0.0, 1.32, 0.0), Vector3(0.0, 1.52, 0.0), 0.16, 0.12, "6B5330", 8)
    for i: int in range(8):
        var ang: float = float(i) * 0.785398 + 0.2
        var fibre: String = "8A6A40"
        if i % 2 == 0:
            fibre = "5C4A2C"
        beam(Vector3(sin(ang) * 0.08, 1.36, cos(ang) * 0.08), Vector3(sin(ang) * 0.16, 1.50, cos(ang) * 0.16), 0.028, fibre)


func build_fronds() -> void:
    for f: int in range(12):
        var yaw: float = float(f) * 0.523599 + 0.09 * sin(float(f) * 1.9)
        var reach: float = 1.22 + 0.14 * sin(float(f) * 2.1)
        var peak: float = 2.42 + 0.16 * cos(float(f) * 1.3)
        var tip_y: float = 1.18 + 0.16 * sin(float(f) * 1.6)
        var tone_a: String = "2F6A2C"
        var tone_b: String = "4A8A3C"
        if f % 3 == 1:
            tone_a = "245828"
            tone_b = "3A7A34"
        if f % 3 == 2:
            tone_a = "3E7430"
            tone_b = "568F40"
        add_frond(yaw, reach, peak, tip_y, tone_a, tone_b, f)


func add_frond(yaw: float, reach: float, peak: float, tip_y: float, tone_a: String, tone_b: String, f: int) -> void:
    var ox: float = sin(yaw)
    var oz: float = cos(yaw)
    var p0: Vector3 = Vector3(ox * 0.10, 1.48, oz * 0.10)
    var p1: Vector3 = Vector3(ox * 0.28, 1.48 + (peak - 1.48) * 0.72, oz * 0.28)
    var p2: Vector3 = Vector3(ox * reach * 0.62, peak, oz * reach * 0.62)
    var p3: Vector3 = Vector3(ox * reach, tip_y, oz * reach)
    var rachis: String = "6A8A38"
    if f % 2 == 0:
        rachis = "5A7A30"
    beam(p0, p1, 0.034, rachis)
    beam(p1, p2, 0.028, rachis)
    beam(p2, p3, 0.022, "7A9A42")
    for n: int in range(8):
        var t: float = 0.12 + float(n) * 0.11
        var root: Vector3 = frond_point(p0, p1, p2, p3, t)
        var nxt: Vector3 = frond_point(p0, p1, p2, p3, minf(t + 0.08, 1.0))
        var along: Vector3 = (nxt - root).normalized()
        var side: Vector3 = along.cross(Vector3(0.0, 1.0, 0.0))
        if side.length() < 0.001:
            side = Vector3(oz, 0.0, -ox)
        side = side.normalized()
        var llen: float = 0.22 + 0.10 * sin(t * 3.141593) - float(n) * 0.008
        var hex_l: String = tone_a
        var hex_r: String = tone_b
        if n % 2 == 0:
            hex_l = tone_b
            hex_r = tone_a
        blade(root + side * 0.02, along, side, llen, hex_l, hex_r)
        blade(root - side * 0.02, along, -side, llen * 0.96, hex_r, hex_l)


func frond_point(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
    if t < 0.34:
        return p0.lerp(p1, t / 0.34)
    if t < 0.67:
        return p1.lerp(p2, (t - 0.34) / 0.33)
    return p2.lerp(p3, (t - 0.67) / 0.33)


func blade(root: Vector3, along: Vector3, side: Vector3, length: float, hex_a: String, hex_b: String) -> void:
    var tip: Vector3 = root + side * length + along * (length * 0.42) + Vector3(0.0, -0.025, 0.0)
    var lead: Vector3 = root + along * 0.055 + side * (length * 0.18)
    var trail: Vector3 = root - along * 0.035 + side * (length * 0.12)
    tri(root, lead, tip, hex_a)
    tri(root, tip, trail, hex_b)


func build_spear() -> void:
    rod(Vector3(0.0, 1.50, 0.0), Vector3(0.015, 2.62, 0.01), 0.016, "6A8A38", 6)
    cone(Vector3(0.01, 2.58, 0.008), Vector3(0.02, 2.75, 0.012), 0.028, 0.008, "3A7A34", 6)
    for i: int in range(5):
        var ang: float = float(i) * 1.256637
        var hex: String = "4A8A3C"
        if i % 2 == 0:
            hex = "2F6A2C"
        tri(Vector3(0.0, 2.20, 0.0), Vector3(sin(ang) * 0.07, 2.48, cos(ang) * 0.07), Vector3(0.01, 2.70, 0.008), hex)


func build_dates() -> void:
    hang_bunch(0.42, 0.92, 1.0)
    hang_bunch(-0.55, 0.86, 0.92)


func hang_bunch(yaw: float, drop: float, scale: float) -> void:
    var ox: float = sin(yaw)
    var oz: float = cos(yaw)
    var top: Vector3 = Vector3(ox * 0.12, 1.40, oz * 0.12)
    var mid: Vector3 = Vector3(ox * 0.22, 1.40 - drop * 0.28, oz * 0.22)
    var low: Vector3 = Vector3(ox * 0.26, 1.40 - drop * 0.52, oz * 0.26)
    beam(top, mid, 0.028, "8A6A32")
    beam(mid, low, 0.024, "7A5A28")
    for i: int in range(7):
        var spin: float = float(i) * 0.897598 + yaw
        var rad: float = 0.048 * scale + 0.012 * float(i % 3)
        var y: float = low.y - 0.02 - float(i) * 0.038 * scale
        var pos: Vector3 = Vector3(low.x + sin(spin) * rad, y, low.z + cos(spin) * rad)
        var amber: String = "C99212"
        if i % 3 == 1:
            amber = "D4A01A"
        if i % 3 == 2:
            amber = "B87A0C"
        if i == 6:
            amber = "E0B43A"
        cone(pos, pos + Vector3(0.0, -0.050 * scale, 0.0), 0.018 * scale, 0.013 * scale, amber, 5)
