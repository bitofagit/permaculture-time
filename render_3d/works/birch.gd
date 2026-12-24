extends "res://render_3d/joinery.gd"


func build() -> void:
    _birch(Vector3(-0.62, 0.0, 0.18), 3.86, 0.16, -0.08, 0.35)
    _birch(Vector3(0.58, 0.0, -0.24), 3.24, -0.12, 0.10, 1.85)
    _ground_life()


func _birch(base: Vector3, height: float, lean_x: float, lean_z: float, twist: float) -> void:
    cone(base, base + Vector3(lean_x * 0.03, 0.18, lean_z * 0.03), 0.118, 0.076, "D4CCBE", 7)
    var segs: int = 8
    for i: int in range(segs):
        var t0: float = (0.18 + (height - 0.18) * float(i) / float(segs)) / height
        var t1: float = (0.18 + (height - 0.18) * float(i + 1) / float(segs)) / height
        var p0: Vector3 = _trunk_pt(base, height, lean_x, lean_z, t0)
        var p1: Vector3 = _trunk_pt(base, height, lean_x, lean_z, t1)
        var r0: float = lerpf(0.076, 0.026, t0)
        var r1: float = lerpf(0.076, 0.026, t1)
        cone(p0, p1, r0, r1, _bark_hex(i), 7)
        if i > 0 and i < segs - 1:
            var mid: Vector3 = (p0 + p1) * 0.5
            var scar_r: float = (r0 + r1) * 0.5
            box(mid + Vector3(0.0, 0.0, scar_r + 0.012), Vector3(scar_r * 1.7, 0.026, 0.024), _scar_hex(i))
            if i % 2 == 0:
                box(mid + Vector3(scar_r + 0.012, 0.03, 0.0), Vector3(0.024, 0.052, scar_r * 1.2), "3A3228")
            if i == 3:
                box(mid + Vector3(-scar_r - 0.010, -0.02, 0.01), Vector3(0.022, 0.044, 0.036), "2C261F")
    _branches(base, height, lean_x, lean_z, twist)
    _crown(base, height, lean_x, lean_z, twist)


func _trunk_pt(base: Vector3, height: float, lean_x: float, lean_z: float, t: float) -> Vector3:
    return base + Vector3(lean_x * t * t, height * t, lean_z * t)


func _branches(base: Vector3, height: float, lean_x: float, lean_z: float, twist: float) -> void:
    var n: int = 7
    for b: int in range(n):
        var t: float = 0.40 + 0.07 * float(b)
        var trunk_p: Vector3 = _trunk_pt(base, height, lean_x, lean_z, t)
        var ang: float = twist + float(b) * 2.18
        var reach: float = 0.34 + 0.07 * float(b % 3)
        var rise: float = 0.10 + 0.05 * float((b + 1) % 3)
        var tip: Vector3 = trunk_p + Vector3(cos(ang) * reach, rise, sin(ang) * reach * 0.92)
        var mid: Vector3 = trunk_p.lerp(tip, 0.55) + Vector3(0.0, 0.04, 0.0)
        rod(trunk_p, mid, 0.024, "E4DCCE", 6)
        rod(mid, tip, 0.022, "D8D0C2", 6)
        _leaf_cluster(tip, 0.11, 5, b + int(twist * 3.0))
        if b % 2 == 1:
            var twig: Vector3 = mid + Vector3(cos(ang + 0.7) * 0.16, 0.08, sin(ang + 0.7) * 0.14)
            rod(mid, twig, 0.022, "E8E0D2", 6)
            _leaf_cluster(twig, 0.09, 4, b + 11)


func _crown(base: Vector3, height: float, lean_x: float, lean_z: float, twist: float) -> void:
    var top: Vector3 = _trunk_pt(base, height, lean_x, lean_z, 1.0)
    for k: int in range(5):
        var ang: float = twist + float(k) * 1.26
        var tip: Vector3 = top + Vector3(cos(ang) * 0.22, 0.08 + 0.03 * float(k % 2), sin(ang) * 0.20)
        rod(top, tip, 0.022, "EFE8DA", 6)
        _leaf_cluster(tip, 0.10, 4, k + 20)


func _leaf_cluster(centre: Vector3, spread: float, count: int, seed_i: int) -> void:
    for k: int in range(count):
        var a: float = float(k) * 1.73 + float(seed_i) * 0.81
        var ox: float = cos(a) * spread * (0.42 + 0.10 * float(k % 3))
        var oz: float = sin(a * 1.27) * spread * 0.86
        var oy: float = 0.028 * float((k + seed_i) % 4) - 0.02
        var p: Vector3 = centre + Vector3(ox, oy, oz)
        var s: float = 0.072 + 0.012 * float(k % 3)
        var hex: String = _leaf_hex(k + seed_i)
        tri(p, p + Vector3(s, 0.018, s * 0.28), p + Vector3(s * 0.22, -0.012, s * 0.92), hex)
        tri(p + Vector3(-s * 0.38, 0.010, 0.02), p + Vector3(s * 0.12, 0.024, -s * 0.46), p + Vector3(-0.02, -0.016, s * 0.40), hex)


func _ground_life() -> void:
    _toadstool(Vector3(-0.28, 0.0, 0.42), 0.11, 0.078, 0.03)
    _toadstool(Vector3(-0.18, 0.0, 0.50), 0.08, 0.058, -0.02)
    _toadstool(Vector3(-0.36, 0.0, 0.34), 0.09, 0.066, 0.01)
    _toadstool(Vector3(0.34, 0.0, 0.08), 0.12, 0.082, -0.03)
    _toadstool(Vector3(0.46, 0.0, 0.02), 0.07, 0.054, 0.02)
    _toadstool(Vector3(0.22, 0.0, -0.46), 0.10, 0.070, 0.015)
    _toadstool(Vector3(-0.08, 0.0, -0.38), 0.085, 0.060, -0.01)
    box(Vector3(-0.92, 0.045, 0.08), Vector3(0.22, 0.09, 0.16), "6E6A5C")
    box(Vector3(-0.90, 0.078, 0.10), Vector3(0.16, 0.04, 0.12), "5A6B32")
    box(Vector3(0.96, 0.038, -0.36), Vector3(0.18, 0.076, 0.14), "7A7568")
    box(Vector3(0.94, 0.068, -0.34), Vector3(0.12, 0.032, 0.10), "6B7A3A")
    box(Vector3(0.08, 0.028, 0.62), Vector3(0.20, 0.056, 0.14), "6A6658")
    beam(Vector3(-0.40, 0.03, -0.12), Vector3(-0.18, 0.03, -0.28), 0.028, "5C3A22")
    for i: int in range(14):
        var a: float = float(i) * 0.97
        var r: float = 0.28 + 0.07 * float(i % 5)
        var p: Vector3 = Vector3(cos(a) * r * 1.15, 0.022 + 0.004 * float(i % 3), sin(a) * r * 0.95)
        var s: float = 0.058 + 0.010 * float(i % 3)
        var hex: String = _amber_hex(i)
        tri(p, p + Vector3(s, 0.006, s * 0.22), p + Vector3(s * 0.30, 0.004, s * 0.88), hex)


func _toadstool(pos: Vector3, stem_h: float, cap_r: float, tilt: float) -> void:
    var top: Vector3 = pos + Vector3(tilt, stem_h, tilt * 0.45)
    rod(pos + Vector3(0.0, 0.012, 0.0), top, 0.026, "EDE4D0", 6)
    cone(top + Vector3(0.0, -0.008, 0.0), top + Vector3(tilt * 0.3, 0.058, tilt * 0.2), cap_r, cap_r * 0.28, "8B4A2A", 7)
    cone(top + Vector3(0.0, 0.018, 0.0), top + Vector3(tilt * 0.2, 0.050, 0.0), cap_r * 0.72, cap_r * 0.18, "9C5530", 7)
    box(top + Vector3(cap_r * 0.22, 0.028, cap_r * 0.10), Vector3(0.024, 0.020, 0.024), "C4A070")


func _bark_hex(i: int) -> String:
    match i % 5:
        0:
            return "F4F0E6"
        1:
            return "E8E2D4"
        2:
            return "F7F3EA"
        3:
            return "DDD6C8"
        _:
            return "EFE8DA"


func _scar_hex(i: int) -> String:
    if i % 3 == 0:
        return "2E2820"
    if i % 3 == 1:
        return "3A3228"
    return "4A4036"


func _leaf_hex(i: int) -> String:
    match i % 5:
        0:
            return "E8C84A"
        1:
            return "F0D45C"
        2:
            return "D4B03A"
        3:
            return "F5DC6A"
        _:
            return "C9A832"


func _amber_hex(i: int) -> String:
    match i % 4:
        0:
            return "C4782A"
        1:
            return "D4893A"
        2:
            return "B86A22"
        _:
            return "C98438"
