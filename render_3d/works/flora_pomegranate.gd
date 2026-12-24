extends "res://render_3d/joinery.gd"

func add_leaf(origin: Vector3, along: Vector3, tone_hi: String, tone_lo: String) -> void:
    var dir: Vector3 = along.normalized()
    var ref: Vector3 = Vector3.UP
    if absf(dir.y) > 0.92:
        ref = Vector3.RIGHT
    var side: Vector3 = dir.cross(ref).normalized() * 0.034
    var lift: Vector3 = side.cross(dir).normalized() * 0.022
    var mid: Vector3 = origin + dir * 0.040
    var tip: Vector3 = origin + dir * 0.096
    tri(origin, mid + side, tip, tone_hi)
    tri(origin, tip, mid - side, tone_hi)
    tri(origin + lift, tip + lift, mid + side + lift, tone_lo)
    tri(origin + lift, mid - side + lift, tip + lift, tone_lo)

func add_fruit(attach: Vector3, ruby: bool, twist: float) -> void:
    var skin: String = "C17A2A"
    var blush: String = "D4923C"
    if ruby:
        skin = "9A2834"
        blush = "B4333C"
    var neck: Vector3 = attach + Vector3(0.018 * cos(twist), -0.090, 0.018 * sin(twist))
    rod(attach, neck, 0.020, "5A3A28", 5)
    var belly: Vector3 = neck + Vector3(0.000, -0.100, 0.000)
    var cup: Vector3 = belly + Vector3(0.000, -0.092, 0.000)
    cone(neck, belly, 0.040, 0.090, skin, 8)
    cone(belly, cup, 0.090, 0.044, blush, 8)
    for c: int in range(5):
        var a: float = twist + float(c) * 1.256637
        var root: Vector3 = cup + Vector3(cos(a) * 0.018, -0.016, sin(a) * 0.018)
        var tipc: Vector3 = cup + Vector3(cos(a) * 0.058, -0.078, sin(a) * 0.058)
        cone(root, tipc, 0.026, 0.020, "7A342C", 5)

func build() -> void:
    for s: int in range(5):
        var yaw: float = float(s) * 1.256637 + 0.270
        var lean: float = 0.340 + 0.080 * float(s % 3)
        var top_y: float = 2.280 + 0.120 * float((s + 2) % 3)
        var base: Vector3 = Vector3(cos(yaw) * 0.070, 0.000, sin(yaw) * 0.070)
        var mid: Vector3 = Vector3(cos(yaw) * lean * 0.420, top_y * 0.460, sin(yaw) * lean * 0.420)
        var tip: Vector3 = Vector3(cos(yaw + 0.140) * lean, top_y, sin(yaw + 0.140) * lean)
        var bark: String = "4E3224"
        if s % 2 == 1:
            bark = "5C3C2A"
        if s % 3 == 2:
            bark = "6A4632"
        cone(base, mid, 0.058, 0.034, bark, 7)
        cone(mid, tip, 0.034, 0.020, bark, 6)
        box(mid + Vector3(cos(yaw) * 0.050, -0.080, sin(yaw) * 0.050), Vector3(0.052, 0.036, 0.048), "4A5C36")
        for b: int in range(3):
            var byaw: float = yaw + 0.850 + float(b) * 1.720 + 0.110 * float(s)
            var reach: float = 0.520 + 0.070 * float(b) + 0.040 * float(s % 2)
            var start_b: Vector3 = mid.lerp(tip, 0.180 + 0.260 * float(b))
            var end_b: Vector3 = start_b + Vector3(cos(byaw) * reach, 0.120 + 0.040 * float((s + b) % 3), sin(byaw) * reach)
            var twig: String = "5A3A28"
            if b == 2:
                twig = "6B4630"
            cone(start_b, end_b, 0.024, 0.018, twig, 6)
            for lf: int in range(5):
                var t: float = 0.220 + 0.150 * float(lf)
                var lp: Vector3 = start_b.lerp(end_b, t)
                var swing: float = byaw + 0.900 * float(lf % 2) - 0.450
                var ldir: Vector3 = Vector3(cos(swing), 0.280 + 0.080 * float(lf % 3), sin(swing))
                var hi: String = "2A6234"
                var lo: String = "6A8F4A"
                if (s + b + lf) % 4 == 1:
                    hi = "34743C"
                    lo = "7A9A52"
                elif (s + b + lf) % 4 == 2:
                    hi = "3E8244"
                    lo = "88A85A"
                elif (s + b + lf) % 4 == 3:
                    hi = "245830"
                    lo = "5C8044"
                add_leaf(lp, ldir, hi, lo)
            if b == 1:
                var hang: Vector3 = start_b.lerp(end_b, 0.620)
                add_fruit(hang, s % 2 == 0, yaw)
        var tip_dir: Vector3 = (tip - mid).normalized() + Vector3(0.000, 0.350, 0.000)
        add_leaf(tip, tip_dir, "3E8244", "7A9A52")
    add_leaf(Vector3(0.030, 2.654, -0.016), Vector3(0.040, 1.000, 0.020), "3A7C40", "86A658")
