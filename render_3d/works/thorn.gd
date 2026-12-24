extends "res://render_3d/joinery.gd"

func bark_hex(i: int) -> String:
    var k: int = i % 5
    if k == 0:
        return "3E2A1C"
    if k == 1:
        return "4A3322"
    if k == 2:
        return "543828"
    if k == 3:
        return "5E4030"
    return "6A4A34"

func leaf_hex(i: int) -> String:
    var k: int = i % 4
    if k == 0:
        return "2F4A28"
    if k == 1:
        return "3C5C32"
    if k == 2:
        return "4A6B38"
    return "567A40"

func moss_hex(i: int) -> String:
    var k: int = i % 3
    if k == 0:
        return "3E5630"
    if k == 1:
        return "4F6A3A"
    return "5C7344"

func berry_hex(i: int) -> String:
    var k: int = i % 3
    if k == 0:
        return "8C1C28"
    if k == 1:
        return "A02430"
    return "6E1420"

func curved_limb(origin: Vector3, dir: Vector3, length: float, r0: float, segs: int, hex: String, lift: float) -> Vector3:
    var p: Vector3 = origin
    var d: Vector3 = dir.normalized()
    var r: float = r0
    var step: float = length / float(segs)
    for s: int in range(segs):
        var t: float = float(s + 1) / float(segs)
        d = (d + Vector3(0.42, lift, 0.0)).normalized()
        var q: Vector3 = p + d * step
        var r2: float = maxf(0.016, r0 * (1.0 - t * 0.7))
        cone(p, q, r, r2, hex, 6)
        p = q
        r = r2
    return p

func leaf_clump(c: Vector3, sc: float, tone: int) -> void:
    box(c, Vector3(0.3 * sc, 0.14 * sc, 0.24 * sc), leaf_hex(tone))
    box(c + Vector3(0.09 * sc, 0.05 * sc, -0.04 * sc), Vector3(0.2 * sc, 0.12 * sc, 0.18 * sc), leaf_hex(tone + 1))
    cone(c + Vector3(-0.04 * sc, -0.02 * sc, 0.02 * sc), c + Vector3(0.14 * sc, 0.1 * sc, 0.03 * sc), 0.09 * sc, 0.03 * sc, leaf_hex(tone + 2), 6)

func berry_dot(p: Vector3, i: int) -> void:
    rod(p, p + Vector3(0.012, -0.028, 0.008), 0.022, berry_hex(i), 6)

func build() -> void:
    cone(Vector3(0.0, 0.0, 0.0), Vector3(0.05, 0.24, 0.01), 0.34, 0.22, "4A3322", 8)
    var prev: Vector3 = Vector3(0.05, 0.24, 0.01)
    var prev_r: float = 0.22
    for s: int in range(6):
        var t: float = float(s + 1) / 6.0
        var twist: float = t * 2.1
        var lean: float = 0.05 + t * t * 0.46
        var next: Vector3 = Vector3(lean + sin(twist) * 0.055, 0.24 + t * 1.22, cos(twist) * 0.048)
        var next_r: float = 0.22 - t * 0.1
        cone(prev, next, prev_r, next_r, bark_hex(s), 8)
        prev = next
        prev_r = next_r
    var trunk_top: Vector3 = prev
    for i: int in range(7):
        var ang: float = float(i) * TAU / 7.0 + 0.18
        var reach: float = 0.36 + float(i % 3) * 0.07
        if cos(ang) > 0.0:
            reach += 0.14
        var mid: Vector3 = Vector3(cos(ang) * 0.16, 0.13, sin(ang) * 0.16)
        var tip: Vector3 = Vector3(cos(ang) * reach, 0.028, sin(ang) * reach)
        cone(Vector3(0.02, 0.16, 0.0), mid, 0.11, 0.07, bark_hex(i), 6)
        cone(mid, tip, 0.07, 0.028, bark_hex(i + 2), 6)
    box(Vector3(-0.08, 0.42, 0.06), Vector3(0.08, 0.22, 0.1), moss_hex(0))
    box(Vector3(-0.05, 0.78, -0.07), Vector3(0.07, 0.18, 0.09), moss_hex(1))
    box(Vector3(0.02, 1.08, 0.08), Vector3(0.09, 0.14, 0.08), moss_hex(2))
    cone(Vector3(-0.12, 0.92, 0.04), Vector3(-0.28, 1.18, 0.1), 0.05, 0.024, "5A4030", 5)
    cone(Vector3(-0.06, 1.28, -0.08), Vector3(-0.22, 1.52, -0.16), 0.046, 0.022, "4A3322", 5)
    var tips: Array[Vector3] = []
    for b: int in range(8):
        var u: float = float(b) / 7.0
        var ang_b: float = -1.05 + u * 2.1
        var start: Vector3 = trunk_top + Vector3(-0.04, -0.18 + float(b % 3) * 0.08, 0.0)
        var dir: Vector3 = Vector3(0.72, 0.28 + float(b % 2) * 0.12, sin(ang_b) * 0.55)
        var length: float = 1.55 + float(b % 3) * 0.28
        var tip_b: Vector3 = curved_limb(start, dir, length, 0.07 - float(b % 3) * 0.008, 4, bark_hex(b), 0.08)
        tips.append(tip_b)
        var knot: Vector3 = start.lerp(tip_b, 0.42)
        cone(knot, knot + Vector3(0.06, 0.05, 0.03), 0.04, 0.02, bark_hex(b + 1), 5)
        var twig_dir: Vector3 = Vector3(0.55, 0.18, cos(ang_b) * 0.4)
        var twig_tip: Vector3 = curved_limb(knot, twig_dir, 0.72, 0.032, 2, bark_hex(b + 2), 0.04)
        if b % 2 == 0:
            leaf_clump(twig_tip + Vector3(0.12, 0.04, 0.02), 0.92, b)
            berry_dot(twig_tip + Vector3(0.08, -0.02, 0.04), b)
        else:
            leaf_clump(tip_b + Vector3(0.14, 0.06, -0.03), 1.05, b + 1)
            berry_dot(tip_b + Vector3(0.1, -0.03, -0.02), b + 3)
    var crown: Vector3 = trunk_top + Vector3(0.08, 0.12, 0.0)
    for c: int in range(4):
        var zoff: float = -0.42 + float(c) * 0.28
        var up_dir: Vector3 = Vector3(0.62, 0.55, zoff)
        var up_tip: Vector3 = curved_limb(crown, up_dir, 1.35, 0.055, 3, bark_hex(c + 3), 0.12)
        leaf_clump(up_tip + Vector3(0.1, 0.05, 0.0), 0.88, c + 2)
        berry_dot(up_tip + Vector3(0.06, -0.01, 0.03), c + 5)
    leaf_clump(Vector3(3.55, 2.15, 0.18), 1.12, 0)
    leaf_clump(Vector3(3.72, 2.48, -0.22), 0.96, 1)
    leaf_clump(Vector3(2.95, 3.22, 0.08), 0.9, 2)
    leaf_clump(Vector3(3.28, 1.72, 0.46), 0.84, 3)
    berry_dot(Vector3(3.62, 2.08, 0.22), 1)
    berry_dot(Vector3(3.4, 2.4, -0.18), 2)
    berry_dot(Vector3(3.05, 3.12, 0.1), 4)
