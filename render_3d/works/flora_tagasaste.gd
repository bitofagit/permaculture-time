extends "res://render_3d/joinery.gd"

func bark_tone(i: int) -> String:
    if i % 3 == 0:
        return "5C4334"
    if i % 3 == 1:
        return "6B4E3A"
    return "4A3428"

func twig_tone(i: int) -> String:
    if i % 2 == 0:
        return "6E5A42"
    return "7A684C"

func leaf_tone(i: int) -> String:
    if i % 5 == 0:
        return "8E9C7A"
    if i % 5 == 1:
        return "7C8D6E"
    if i % 5 == 2:
        return "9AAB86"
    if i % 5 == 3:
        return "6F8164"
    return "A3B18C"

func leaf_back(i: int) -> String:
    if i % 4 == 0:
        return "849472"
    if i % 4 == 1:
        return "738564"
    if i % 4 == 2:
        return "91A07E"
    return "68785C"

func petal_tone(i: int) -> String:
    if i % 3 == 0:
        return "F3F0E6"
    if i % 3 == 1:
        return "E7E2D4"
    return "F7F4EC"

func side_axis(axis: Vector3) -> Vector3:
    var n: Vector3 = axis.normalized()
    var hint: Vector3 = Vector3(0.0, 1.0, 0.0)
    if absf(n.y) > 0.9:
        hint = Vector3(1.0, 0.0, 0.0)
    return n.cross(hint).normalized()

func leaflet(base: Vector3, along: Vector3, across: Vector3, hex_a: String, hex_b: String) -> void:
    var tip: Vector3 = base + along
    var mid: Vector3 = base + along * 0.38
    tri(base, mid + across, tip, hex_a)
    tri(base, tip, mid - across, hex_b)

func trifoliate(origin: Vector3, axis: Vector3, tone: int) -> void:
    var n: Vector3 = axis.normalized()
    var side: Vector3 = side_axis(n)
    var lift: Vector3 = side.cross(n).normalized()
    var pet: Vector3 = origin + n * 0.028
    leaflet(pet, n * 0.072 + lift * 0.01, side * 0.017, leaf_tone(tone), leaf_back(tone))
    leaflet(pet, n * 0.046 + side * 0.052 + lift * 0.008, side * 0.015, leaf_tone(tone + 1), leaf_back(tone + 2))
    leaflet(pet, n * 0.046 - side * 0.052 + lift * 0.008, side * 0.015, leaf_tone(tone + 2), leaf_back(tone + 1))

func pea_flower(origin: Vector3, axis: Vector3, tone: int) -> void:
    var n: Vector3 = axis.normalized()
    var side: Vector3 = side_axis(n)
    var lift: Vector3 = side.cross(n).normalized()
    var hex: String = petal_tone(tone)
    cone(origin, origin + n * 0.042 + lift * 0.01, 0.016, 0.009, hex, 5)
    tri(origin, origin + lift * 0.03 + n * 0.012, origin + side * 0.02 + n * 0.01, hex)
    tri(origin, origin + lift * 0.03 + n * 0.012, origin - side * 0.02 + n * 0.01, petal_tone(tone + 1))
    tri(origin + n * 0.01, origin + n * 0.034 - lift * 0.012, origin + n * 0.02 + side * 0.008, "E4D7A8")

func build() -> void:
    cone(Vector3(0.0, 0.0, 0.0), Vector3(0.025, 0.5, 0.012), 0.092, 0.064, "5A4032", 8)
    cone(Vector3(0.025, 0.5, 0.012), Vector3(0.008, 1.02, -0.018), 0.064, 0.04, "6B4F3C", 8)
    rod(Vector3(-0.05, 0.04, 0.04), Vector3(-0.02, 0.2, 0.02), 0.026, "4A3428", 6)
    rod(Vector3(0.045, 0.03, -0.035), Vector3(0.02, 0.18, -0.015), 0.024, "5C4334", 6)
    beam(Vector3(0.008, 1.0, -0.018), Vector3(0.016, 2.56, 0.01), 0.028, "5A4032")
    trifoliate(Vector3(0.016, 2.58, 0.01), Vector3(0.04, 1.0, 0.02), 3)
    leaflet(Vector3(0.012, 2.68, 0.008), Vector3(0.0, 0.07, 0.0), Vector3(0.018, 0.0, 0.004), "9AAB86", "7C8D6E")
    for b: int in range(8):
        var ang: float = float(b) * 0.785398 + 0.19 * float(b % 2)
        var lean: float = 0.46 + 0.08 * float(b % 3)
        var y_base: float = 0.64 + 0.055 * float(b % 4)
        var y_top: float = 1.28 + 0.08 * float((b + 1) % 3)
        var root: Vector3 = Vector3(0.018, y_base, -0.012)
        var elbow: Vector3 = Vector3(cos(ang) * lean * 0.52, y_base + 0.3, sin(ang) * lean * 0.52)
        var crown: Vector3 = Vector3(cos(ang) * lean, y_top, sin(ang) * lean)
        beam(root, elbow, 0.046, bark_tone(b))
        beam(elbow, crown, 0.034, bark_tone(b + 1))
        trifoliate(elbow.lerp(crown, 0.55), Vector3(cos(ang), 0.15, sin(ang)), b + 4)
        for t: int in range(3):
            var spread: float = ang + (float(t) - 1.0) * 0.28
            var hang: float = 0.62 + 0.09 * float((b + t) % 3)
            var out_r: float = 0.9 + 0.11 * float(b % 3) + 0.08 * float(t)
            var joint: Vector3 = crown.lerp(elbow, 0.12 * float(t))
            var mid: Vector3 = Vector3(cos(spread) * out_r, joint.y - 0.2 - 0.03 * float(t), sin(spread) * out_r)
            var tip: Vector3 = Vector3(cos(spread) * (out_r + 0.16), maxf(0.16, mid.y - hang), sin(spread) * (out_r + 0.16))
            beam(joint, mid, 0.022, twig_tone(b + t))
            beam(mid, tip, 0.02, twig_tone(b + t + 1))
            trifoliate(mid, Vector3(cos(spread) * 0.35, -0.55, sin(spread) * 0.35), b * 3 + t)
            trifoliate(mid.lerp(tip, 0.48), Vector3(cos(spread) * 0.25, -0.7, sin(spread) * 0.25), b * 3 + t + 5)
            trifoliate(tip, Vector3(cos(spread) * 0.2, -0.85, sin(spread) * 0.2), b * 3 + t + 9)
            if (b + t) % 2 == 0:
                pea_flower(mid + Vector3(0.0, -0.034, 0.0), Vector3(cos(spread), -0.25, sin(spread)), b + t)
                pea_flower(mid.lerp(tip, 0.32), Vector3(-sin(spread), -0.18, cos(spread)), b + t + 2)
    for k: int in range(6):
        var a2: float = float(k) * 1.047198 + 0.37
        var rise: float = 2.28 + 0.07 * float(k % 3)
        var top_end: Vector3 = Vector3(cos(a2) * 0.32, rise, sin(a2) * 0.32)
        var tip2: Vector3 = Vector3(cos(a2) * 0.58, rise - 0.42 - 0.06 * float(k % 2), sin(a2) * 0.58)
        beam(Vector3(0.01, 1.02, -0.016), top_end, 0.03, bark_tone(k + 2))
        beam(top_end, tip2, 0.021, twig_tone(k))
        trifoliate(top_end, Vector3(cos(a2), 0.35, sin(a2)), k + 12)
        trifoliate(tip2, Vector3(cos(a2) * 0.3, -0.6, sin(a2) * 0.3), k + 18)
        trifoliate(top_end.lerp(tip2, 0.5), Vector3(-sin(a2), -0.4, cos(a2)), k + 21)
        pea_flower(top_end + Vector3(0.0, -0.036, 0.0), Vector3(cos(a2), 0.05, sin(a2)), k + 1)
