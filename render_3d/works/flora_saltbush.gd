extends "res://render_3d/joinery.gd"

func wood_hex(i: int) -> String:
    var k: int = i % 5
    if k == 0:
        return "5C4334"
    if k == 1:
        return "6B4E38"
    if k == 2:
        return "4E382C"
    if k == 3:
        return "634836"
    return "57402F"

func leaf_hex(i: int) -> String:
    var k: int = i % 8
    if k == 0:
        return "8E9C90"
    if k == 1:
        return "9AA89A"
    if k == 2:
        return "A7B3A6"
    if k == 3:
        return "7F8E82"
    if k == 4:
        return "B0B8AE"
    if k == 5:
        return "96A394"
    if k == 6:
        return "869486"
    return "A3AFA2"

func tip_hex(i: int) -> String:
    var k: int = i % 4
    if k == 0:
        return "C2C9C0"
    if k == 1:
        return "B7C0B6"
    if k == 2:
        return "CDD3CB"
    return "AEB8AE"

func add_leaf(origin: Vector3, facing: Vector3, length: float, width: float, tone_a: String, tone_b: String) -> void:
    var n: Vector3 = facing.normalized()
    var ref: Vector3 = Vector3(0.0, 1.0, 0.0)
    if absf(n.dot(ref)) > 0.92:
        ref = Vector3(1.0, 0.0, 0.0)
    var side: Vector3 = n.cross(ref).normalized()
    var lift: Vector3 = side.cross(n).normalized()
    var tip: Vector3 = origin + n * length
    var base: Vector3 = origin - n * (length * 0.18)
    var left: Vector3 = origin + side * width + lift * (width * 0.22)
    var right: Vector3 = origin - side * width + lift * (width * 0.22)
    tri(base, left, tip, tone_a)
    tri(base, tip, right, tone_b)

func build() -> void:
    rod(Vector3(0.0, 0.0, 0.0), Vector3(0.03, 0.40, -0.02), 0.085, wood_hex(0), 7)
    rod(Vector3(-0.04, 0.02, 0.03), Vector3(-0.16, 0.36, 0.10), 0.048, wood_hex(1), 6)
    rod(Vector3(0.05, 0.02, -0.03), Vector3(0.18, 0.34, -0.08), 0.044, wood_hex(2), 6)
    for s: int in range(6):
        var a: float = float(s) * TAU / 6.0 + 0.19
        var lean: float = 0.24 + 0.05 * float(s % 3)
        var top: Vector3 = Vector3(cos(a) * lean, 0.90 + 0.07 * float(s % 2), sin(a) * lean)
        var foot: Vector3 = Vector3(cos(a) * 0.06, 0.05, sin(a) * 0.06)
        rod(foot, top, 0.042, wood_hex(s + 1), 6)
        for b: int in range(3):
            var ba: float = a + float(b - 1) * 0.58 + 0.11 * float(s)
            var reach: float = 0.70 + 0.09 * float((s + b) % 3)
            var bh: float = 1.32 + 0.24 * float(b) + 0.07 * float(s % 2)
            var tip: Vector3 = Vector3(cos(ba) * reach, bh, sin(ba) * reach)
            rod(top, tip, 0.026, wood_hex(s + b + 3), 5)
            var spray: Vector3 = tip + Vector3(cos(ba) * 0.14, 0.09, sin(ba) * 0.14)
            cone(tip, spray, 0.024, 0.020, tip_hex(s + b), 6)
            for t: int in range(4):
                var ta: float = ba + float(t - 1) * 0.42
                var twig: Vector3 = tip + Vector3(cos(ta) * 0.16, 0.06 + 0.03 * float(t % 2), sin(ta) * 0.16)
                rod(tip, twig, 0.021, wood_hex(s + t + 2), 5)
                add_leaf(twig, Vector3(cos(ta), 0.35, sin(ta)), 0.09, 0.040, leaf_hex(s * 12 + b * 4 + t), leaf_hex(s * 12 + b * 4 + t + 3))
    for c: int in range(16):
        var ca: float = float(c) * 2.399963 + 0.37
        var layer: int = c % 4
        var ch: float = 0.70 + float(layer) * 0.46 + 0.05 * float(c % 3)
        var crad: float = 0.52 + 0.20 * float(layer) + 0.07 * sin(float(c) * 1.27)
        if layer == 3:
            crad = 0.40 + 0.09 * float(c % 3)
            ch = 2.22 + 0.07 * float(c % 2)
        var centre: Vector3 = Vector3(cos(ca) * crad, ch, sin(ca) * crad)
        for L: int in range(22):
            var la: float = ca + float(L) * 2.399963
            var elev: float = -0.32 + 0.64 * float(L % 7) / 6.0
            var lr: float = 0.15 + 0.09 * float(L % 5) / 4.0
            var pos: Vector3 = centre + Vector3(cos(la) * lr, elev * 0.20, sin(la) * lr)
            var facing: Vector3 = Vector3(cos(la), 0.22 + elev * 0.45, sin(la))
            add_leaf(pos, facing, 0.078 + 0.018 * float(L % 3), 0.036 + 0.007 * float(L % 2), leaf_hex(c * 22 + L), leaf_hex(c * 22 + L + 4))
    for k: int in range(28):
        var ka: float = float(k) * 2.399963 + 0.11
        var kr: float = 0.18 + 0.22 * float(k % 5) / 4.0
        var ky: float = 2.48 + 0.08 * float(k % 4) / 3.0
        var kpos: Vector3 = Vector3(cos(ka) * kr, ky, sin(ka) * kr)
        var kface: Vector3 = Vector3(cos(ka) * 0.55, 0.82, sin(ka) * 0.55)
        add_leaf(kpos, kface, 0.086, 0.038, leaf_hex(k + 2), tip_hex(k))
    for m: int in range(18):
        var ma: float = float(m) * 2.399963 + 1.05
        var mr: float = 0.28 + 0.16 * float(m % 4) / 3.0
        var my: float = 1.18 + 0.55 * float(m % 3)
        var mpos: Vector3 = Vector3(cos(ma) * mr, my, sin(ma) * mr)
        add_leaf(mpos, Vector3(cos(ma), 0.18, sin(ma)), 0.074, 0.034, leaf_hex(m + 5), leaf_hex(m + 1))
    add_leaf(Vector3(0.04, 2.66, -0.02), Vector3(0.08, 1.0, -0.04), 0.09, 0.036, tip_hex(1), leaf_hex(0))
    add_leaf(Vector3(-0.06, 2.64, 0.05), Vector3(-0.12, 0.96, 0.10), 0.088, 0.035, leaf_hex(3), tip_hex(2))
    add_leaf(Vector3(0.02, 2.67, 0.03), Vector3(0.02, 1.0, 0.06), 0.080, 0.034, tip_hex(0), leaf_hex(4))
