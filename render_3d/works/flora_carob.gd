extends "res://render_3d/joinery.gd"


func build() -> void:
    cone(Vector3(0.00, 0.00, 0.00), Vector3(0.06, 0.36, 0.02), 0.25, 0.18, "5A4032", 8)
    cone(Vector3(0.06, 0.36, 0.02), Vector3(-0.04, 0.70, -0.05), 0.18, 0.14, "6B4C36", 8)
    cone(Vector3(-0.04, 0.70, -0.05), Vector3(0.03, 1.00, 0.03), 0.14, 0.10, "4A3428", 8)
    beam(Vector3(-0.12, 0.14, 0.10), Vector3(-0.24, 0.03, 0.18), 0.07, "4E382C")
    beam(Vector3(0.14, 0.12, -0.08), Vector3(0.26, 0.03, -0.16), 0.065, "5C4030")
    beam(Vector3(0.04, 0.16, -0.14), Vector3(-0.04, 0.03, -0.26), 0.055, "463228")
    for b: int in 8:
        var yaw: float = float(b) * 0.785398 + 0.19
        var reach: float = 0.78 + float((b * 3) % 5) * 0.045
        var lift: float = 1.18 + float(b % 3) * 0.09
        var limb_start: Vector3 = Vector3(0.03 + cos(yaw) * 0.04, 0.94, 0.02 + sin(yaw) * 0.04)
        var limb_end: Vector3 = Vector3(cos(yaw) * reach, lift, sin(yaw) * reach)
        cone(limb_start, limb_end, 0.068, 0.030, "5A3E2C", 6)
        for t: int in 2:
            var along_t: float = 0.48 + float(t) * 0.32
            var twig_base: Vector3 = limb_start.lerp(limb_end, along_t)
            var twig_yaw: float = yaw + (float(t) * 2.0 - 1.0) * 0.58 + float((b + t) % 3) * 0.07
            var twig_len: float = 0.26 + float((b + t * 2) % 4) * 0.03
            var twig_end: Vector3 = twig_base + Vector3(cos(twig_yaw) * twig_len, 0.07 + float(t) * 0.06, sin(twig_yaw) * twig_len)
            beam(twig_base, twig_end, 0.026, "4A3428")
            spray(twig_end, twig_yaw, b * 2 + t)
            if t == 0 and b % 2 == 0:
                pod(twig_base + Vector3(0.01, -0.02, -0.01), twig_yaw + 0.25, b)
    cone(Vector3(0.03, 1.00, 0.03), Vector3(-0.03, 1.42, 0.05), 0.085, 0.038, "6A4A34", 6)
    beam(Vector3(-0.03, 1.42, 0.05), Vector3(0.05, 1.86, -0.03), 0.030, "4E382C")
    spray(Vector3(0.05, 1.86, -0.03), 0.65, 40)
    spray(Vector3(-0.10, 2.12, 0.08), 2.15, 41)
    spray(Vector3(0.09, 2.22, -0.06), 4.05, 42)
    leaflet(Vector3(0.00, 2.60, 0.00), Vector3(0.0, 1.0, 0.0), 0.15, 0.048, "2C4A32")
    pod(Vector3(-0.08, 1.28, 0.10), 1.4, 9)


func spray(origin: Vector3, yaw: float, seed: int) -> void:
    for k: int in 2:
        var a: float = yaw + float(k) * 1.22 - 0.48
        var rachis: Vector3 = origin + Vector3(cos(a) * 0.17, -0.025 + float(k) * 0.018, sin(a) * 0.17)
        beam(origin, rachis, 0.022, "3C4A2C")
        var axis: Vector3 = (rachis - origin).normalized()
        var side: Vector3 = axis.cross(Vector3.UP)
        if side.length() < 0.05:
            side = Vector3.RIGHT
        side = side.normalized()
        for p: int in 3:
            var node: Vector3 = origin.lerp(rachis, 0.22 + float(p) * 0.26)
            var llen: float = 0.105 + float((seed + p + k) % 3) * 0.012
            var tone_a: String = "1E3626"
            var tone_b: String = "2E4C34"
            if (seed + p) % 3 == 1:
                tone_a = "274430"
                tone_b = "36583C"
            elif (seed + k + p) % 2 == 0:
                tone_a = "243C2A"
                tone_b = "1A3022"
            leaflet(node, side + axis * 0.28, llen, 0.044, tone_a)
            leaflet(node, side * -1.0 + axis * 0.28, llen, 0.044, tone_b)


func leaflet(base: Vector3, out_dir: Vector3, length: float, width: float, hex: String) -> void:
    var dir: Vector3 = out_dir.normalized()
    var across: Vector3 = dir.cross(Vector3.UP)
    if across.length() < 0.02:
        across = dir.cross(Vector3.RIGHT)
    across = across.normalized() * width
    var mid: Vector3 = base + dir * (length * 0.46)
    var tip: Vector3 = base + dir * length
    tri(base, mid + across, tip, hex)
    tri(base, tip, mid - across, hex)


func pod(origin: Vector3, yaw: float, seed: int) -> void:
    var bend: float = 0.07 + float(seed % 3) * 0.018
    var p0: Vector3 = origin
    var p1: Vector3 = origin + Vector3(cos(yaw) * 0.025, -0.11, sin(yaw) * 0.025)
    var p2: Vector3 = origin + Vector3(cos(yaw) * bend, -0.23, sin(yaw) * bend)
    var p3: Vector3 = origin + Vector3(cos(yaw) * (bend - 0.045), -0.34, sin(yaw) * (bend - 0.045))
    var hide: String = "3A2216"
    if seed % 3 == 1:
        hide = "4C301E"
    elif seed % 3 == 2:
        hide = "2C1A12"
    cone(p0, p1, 0.018, 0.024, hide, 6)
    cone(p1, p2, 0.024, 0.023, hide, 6)
    cone(p2, p3, 0.023, 0.016, "2A1810", 6)
