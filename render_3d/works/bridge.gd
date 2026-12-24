extends "res://render_3d/joinery.gd"

func deck_y(x: float) -> float:
    var u: float = x / 4.6
    return 0.65 * (1.0 - u * u)

func tone(i: int) -> String:
    var tones: PackedStringArray = PackedStringArray(["8B8375", "7C766A", "958D7F", "6F6A5E", "847E72", "9A9284"])
    return tones[i % 6]

func moss_tone(i: int) -> String:
    var tones: PackedStringArray = PackedStringArray(["5A6844", "6B784C", "4E5C3A"])
    return tones[i % 3]

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, hex: String) -> void:
    tri(a, b, c, hex)
    tri(a, c, d, hex)

func arch_xy(ang: float, rad: float, cy_a: float) -> Vector2:
    return Vector2(cos(ang) * rad, cy_a + sin(ang) * rad)

func build()->void:
    var n_deck: int = 18
    var n_arch: int = 12
    var z_walk: float = 1.35
    var z_out: float = 1.57
    var thick: float = 0.11
    var half_a: float = 3.18
    var y_spring: float = -0.84
    var y_crown: float = 0.17
    var rise_a: float = y_crown - y_spring
    var rad: float = (half_a * half_a + rise_a * rise_a) / (2.0 * rise_a)
    var cy_a: float = y_crown - rad
    var ring: float = 0.26
    var ang_l: float = atan2(y_spring - cy_a, -half_a)
    var ang_r: float = atan2(y_spring - cy_a, half_a)
    var x_pier: float = 3.34
    box(Vector3(-5.25, -0.06, 0.0), Vector3(1.28, 0.12, 4.80), "6E5A48")
    box(Vector3(5.25, -0.06, 0.0), Vector3(1.28, 0.12, 4.80), "6A5646")
    box(Vector3(-4.05, -0.06, 2.08), Vector3(1.10, 0.12, 0.96), "655240")
    box(Vector3(-4.05, -0.06, -2.08), Vector3(1.10, 0.12, 0.96), "6B5644")
    box(Vector3(4.05, -0.06, 2.08), Vector3(1.10, 0.12, 0.96), "6A5542")
    box(Vector3(4.05, -0.06, -2.08), Vector3(1.10, 0.12, 0.96), "705848")
    box(Vector3(0.0, -1.05, 0.0), Vector3(5.10, 0.10, 4.70), "4E5650")
    quad(Vector3(-3.50, 0.0, -2.35), Vector3(-3.50, 0.0, 2.35), Vector3(-2.55, -1.0, 2.35), Vector3(-2.55, -1.0, -2.35), "5C4738")
    quad(Vector3(3.50, 0.0, 2.35), Vector3(3.50, 0.0, -2.35), Vector3(2.55, -1.0, -2.35), Vector3(2.55, -1.0, 2.35), "614C3C")
    quad(Vector3(-4.60, -1.0, z_out), Vector3(-x_pier, -1.0, z_out), Vector3(-x_pier, deck_y(-x_pier) - thick, z_out), Vector3(-4.60, deck_y(-4.60) - thick, z_out), "7E786C")
    quad(Vector3(-x_pier, -1.0, -z_out), Vector3(-4.60, -1.0, -z_out), Vector3(-4.60, deck_y(-4.60) - thick, -z_out), Vector3(-x_pier, deck_y(-x_pier) - thick, -z_out), "756F64")
    quad(Vector3(-4.60, -1.0, -z_out), Vector3(-4.60, -1.0, z_out), Vector3(-4.60, deck_y(-4.60) - thick, z_out), Vector3(-4.60, deck_y(-4.60) - thick, -z_out), "868074")
    quad(Vector3(-x_pier, -1.0, z_out), Vector3(-x_pier, -1.0, -z_out), Vector3(-x_pier, deck_y(-x_pier) - thick, -z_out), Vector3(-x_pier, deck_y(-x_pier) - thick, z_out), "6F6A5E")
    quad(Vector3(-4.60, -1.0, -z_out), Vector3(-x_pier, -1.0, -z_out), Vector3(-x_pier, -1.0, z_out), Vector3(-4.60, -1.0, z_out), "5E5A50")
    quad(Vector3(x_pier, -1.0, z_out), Vector3(4.60, -1.0, z_out), Vector3(4.60, deck_y(4.60) - thick, z_out), Vector3(x_pier, deck_y(x_pier) - thick, z_out), "847E72")
    quad(Vector3(4.60, -1.0, -z_out), Vector3(x_pier, -1.0, -z_out), Vector3(x_pier, deck_y(x_pier) - thick, -z_out), Vector3(4.60, deck_y(4.60) - thick, -z_out), "7A7468")
    quad(Vector3(4.60, -1.0, z_out), Vector3(4.60, -1.0, -z_out), Vector3(4.60, deck_y(4.60) - thick, -z_out), Vector3(4.60, deck_y(4.60) - thick, z_out), "8B8375")
    quad(Vector3(x_pier, -1.0, -z_out), Vector3(x_pier, -1.0, z_out), Vector3(x_pier, deck_y(x_pier) - thick, z_out), Vector3(x_pier, deck_y(x_pier) - thick, -z_out), "736E62")
    quad(Vector3(x_pier, -1.0, -z_out), Vector3(4.60, -1.0, -z_out), Vector3(4.60, -1.0, z_out), Vector3(x_pier, -1.0, z_out), "5A564C")
    box(Vector3(-4.22, -0.42, 1.62), Vector3(0.46, 0.28, 0.18), "6A784E")
    box(Vector3(4.18, -0.38, -1.62), Vector3(0.42, 0.26, 0.18), "5A6844")
    for i in range(n_arch):
        var t0: float = float(i) / float(n_arch)
        var t1: float = float(i + 1) / float(n_arch)
        var a0: float = ang_l + (ang_r - ang_l) * t0
        var a1: float = ang_l + (ang_r - ang_l) * t1
        var p0: Vector2 = arch_xy(a0, rad, cy_a)
        var p1: Vector2 = arch_xy(a1, rad, cy_a)
        var q0: Vector2 = arch_xy(a0, rad + ring, cy_a)
        var q1: Vector2 = arch_xy(a1, rad + ring, cy_a)
        var hex: String = tone(i + 1)
        var u0: float = deck_y(q0.x) - thick
        var u1: float = deck_y(q1.x) - thick
        if i == 5 or i == 6:
            hex = "A39888"
        quad(Vector3(p0.x, p0.y, -z_out), Vector3(p1.x, p1.y, -z_out), Vector3(p1.x, p1.y, z_out), Vector3(p0.x, p0.y, z_out), tone(i + 3))
        quad(Vector3(q0.x, q0.y, z_out), Vector3(q1.x, q1.y, z_out), Vector3(q1.x, q1.y, -z_out), Vector3(q0.x, q0.y, -z_out), tone(i + 4))
        quad(Vector3(p0.x, p0.y, z_out), Vector3(p1.x, p1.y, z_out), Vector3(q1.x, q1.y, z_out), Vector3(q0.x, q0.y, z_out), hex)
        quad(Vector3(p1.x, p1.y, -z_out), Vector3(p0.x, p0.y, -z_out), Vector3(q0.x, q0.y, -z_out), Vector3(q1.x, q1.y, -z_out), hex)
        quad(Vector3(q0.x, q0.y, z_out), Vector3(q1.x, q1.y, z_out), Vector3(q1.x, u1, z_out), Vector3(q0.x, u0, z_out), tone(i))
        quad(Vector3(q1.x, q1.y, -z_out), Vector3(q0.x, q0.y, -z_out), Vector3(q0.x, u0, -z_out), Vector3(q1.x, u1, -z_out), tone(i + 2))
        quad(Vector3(q0.x, u0, -z_walk), Vector3(q0.x, u0, z_walk), Vector3(q1.x, u1, z_walk), Vector3(q1.x, u1, -z_walk), tone(i + 5))
    var key_a0: float = ang_l + (ang_r - ang_l) * 5.0 / 12.0
    var key_a1: float = ang_l + (ang_r - ang_l) * 7.0 / 12.0
    var kp0: Vector2 = arch_xy(key_a0, rad - 0.02, cy_a)
    var kp1: Vector2 = arch_xy(key_a1, rad - 0.02, cy_a)
    var kq0: Vector2 = arch_xy(key_a0, rad + ring + 0.05, cy_a)
    var kq1: Vector2 = arch_xy(key_a1, rad + ring + 0.05, cy_a)
    quad(Vector3(kp0.x, kp0.y, z_out + 0.045), Vector3(kp1.x, kp1.y, z_out + 0.045), Vector3(kq1.x, kq1.y, z_out + 0.045), Vector3(kq0.x, kq0.y, z_out + 0.045), "B0A694")
    quad(Vector3(kp1.x, kp1.y, -z_out - 0.04), Vector3(kp0.x, kp0.y, -z_out - 0.04), Vector3(kq0.x, kq0.y, -z_out - 0.04), Vector3(kq1.x, kq1.y, -z_out - 0.04), "A89E8C")
    quad(Vector3(kp0.x, kp0.y, z_out), Vector3(kp0.x, kp0.y, z_out + 0.045), Vector3(kq0.x, kq0.y, z_out + 0.045), Vector3(kq0.x, kq0.y, z_out), "9A9284")
    quad(Vector3(kp1.x, kp1.y, z_out + 0.045), Vector3(kp1.x, kp1.y, z_out), Vector3(kq1.x, kq1.y, z_out), Vector3(kq1.x, kq1.y, z_out + 0.045), "958D7F")
    quad(Vector3(kp0.x, kp0.y, -z_out - 0.04), Vector3(kp0.x, kp0.y, -z_out), Vector3(kq0.x, kq0.y, -z_out), Vector3(kq0.x, kq0.y, -z_out - 0.04), "948C7E")
    quad(Vector3(kp1.x, kp1.y, -z_out), Vector3(kp1.x, kp1.y, -z_out - 0.04), Vector3(kq1.x, kq1.y, -z_out - 0.04), Vector3(kq1.x, kq1.y, -z_out), "8F877A")
    beam(Vector3(-1.15, 0.02, z_out + 0.01), Vector3(-0.72, 0.08, z_out + 0.01), 0.035, "8A7A4A")
    beam(Vector3(0.78, 0.07, z_out + 0.01), Vector3(1.22, 0.01, z_out + 0.01), 0.035, "6B6A42")
    for i in range(n_deck):
        var x0: float = -4.6 + 9.2 * float(i) / float(n_deck)
        var x1: float = -4.6 + 9.2 * float(i + 1) / float(n_deck)
        var y0: float = deck_y(x0)
        var y1: float = deck_y(x1)
        var b0: float = y0 - thick
        var b1: float = y1 - thick
        var hex_d: String = tone(i)
        quad(Vector3(x0, y0, -z_walk), Vector3(x0, y0, z_walk), Vector3(x1, y1, z_walk), Vector3(x1, y1, -z_walk), hex_d)
        quad(Vector3(x0, b0, z_out), Vector3(x0, b0, -z_out), Vector3(x1, b1, -z_out), Vector3(x1, b1, z_out), tone(i + 2))
        quad(Vector3(x0, b0, z_out), Vector3(x1, b1, z_out), Vector3(x1, y1, z_out), Vector3(x0, y0, z_out), tone(i + 1))
        quad(Vector3(x1, b1, -z_out), Vector3(x0, b0, -z_out), Vector3(x0, y0, -z_out), Vector3(x1, y1, -z_out), tone(i + 3))
    quad(Vector3(-4.60, deck_y(-4.60) - thick, -z_out), Vector3(-4.60, deck_y(-4.60) - thick, z_out), Vector3(-4.60, deck_y(-4.60), z_out), Vector3(-4.60, deck_y(-4.60), -z_out), "7C766A")
    quad(Vector3(4.60, deck_y(4.60) - thick, z_out), Vector3(4.60, deck_y(4.60) - thick, -z_out), Vector3(4.60, deck_y(4.60), -z_out), Vector3(4.60, deck_y(4.60), z_out), "847E72")
    for side in range(2):
        var sgn: float = -1.0 if side == 0 else 1.0
        var z_in: float = sgn * z_walk
        var z_ex: float = sgn * z_out
        for i in range(n_deck):
            var xa: float = -4.6 + 9.2 * float(i) / float(n_deck)
            var xb: float = -4.6 + 9.2 * float(i + 1) / float(n_deck)
            var ya: float = deck_y(xa)
            var yb: float = deck_y(xb)
            var ha: float = 0.39 + 0.025 * float((i + side * 2) % 4)
            var hb: float = 0.39 + 0.025 * float((i + 1 + side * 2) % 4)
            if side == 1 and i > 12:
                ha -= 0.03
                hb -= 0.03
            var hex_p: String = tone(i + side)
            if sgn < 0.0:
                quad(Vector3(xa, ya, z_in), Vector3(xb, yb, z_in), Vector3(xb, yb + hb, z_in), Vector3(xa, ya + ha, z_in), hex_p)
                quad(Vector3(xb, yb, z_ex), Vector3(xa, ya, z_ex), Vector3(xa, ya + ha, z_ex), Vector3(xb, yb + hb, z_ex), tone(i + 2))
            else:
                quad(Vector3(xb, yb, z_in), Vector3(xa, ya, z_in), Vector3(xa, ya + ha, z_in), Vector3(xb, yb + hb, z_in), hex_p)
                quad(Vector3(xa, ya, z_ex), Vector3(xb, yb, z_ex), Vector3(xb, yb + hb, z_ex), Vector3(xa, ya + ha, z_ex), tone(i + 2))
            quad(Vector3(xa, ya + ha, z_in), Vector3(xb, yb + hb, z_in), Vector3(xb, yb + hb + 0.07, z_in), Vector3(xa, ya + ha + 0.07, z_in), "9A9284")
            quad(Vector3(xa, ya + ha, z_ex), Vector3(xa, ya + ha + 0.08, z_ex), Vector3(xb, yb + hb + 0.08, z_ex), Vector3(xb, yb + hb, z_ex), "A39888")
            quad(Vector3(xa, ya + ha + 0.07, z_in), Vector3(xb, yb + hb + 0.07, z_in), Vector3(xb, yb + hb + 0.08, z_ex), Vector3(xa, ya + ha + 0.08, z_ex), tone(i + 4))
        quad(Vector3(-4.60, deck_y(-4.60), z_in), Vector3(-4.60, deck_y(-4.60), z_ex), Vector3(-4.60, deck_y(-4.60) + 0.46, z_ex), Vector3(-4.60, deck_y(-4.60) + 0.46, z_in), "868074")
        quad(Vector3(4.60, deck_y(4.60), z_ex), Vector3(4.60, deck_y(4.60), z_in), Vector3(4.60, deck_y(4.60) + 0.42, z_in), Vector3(4.60, deck_y(4.60) + 0.42, z_ex), "7E786C")
    box(Vector3(-2.10, deck_y(-2.10) + 0.22, -1.60), Vector3(0.28, 0.10, 0.05), moss_tone(0))
    box(Vector3(-0.40, deck_y(-0.40) + 0.18, -1.60), Vector3(0.34, 0.09, 0.05), moss_tone(1))
    box(Vector3(1.55, deck_y(1.55) + 0.20, -1.60), Vector3(0.26, 0.11, 0.05), moss_tone(2))
    box(Vector3(2.85, deck_y(2.85) + 0.16, -1.60), Vector3(0.22, 0.08, 0.05), moss_tone(0))
    box(Vector3(-3.20, deck_y(-3.20) + 0.14, 1.60), Vector3(0.20, 0.08, 0.05), moss_tone(1))
    box(Vector3(1.92, deck_y(1.92) + 0.24, 1.60), Vector3(0.16, 0.10, 0.045), "8A7A4A")
    box(Vector3(1.92, deck_y(1.92) + 0.24, 1.625), Vector3(0.12, 0.07, 0.025), "B5A36A")
    box(Vector3(-1.70, deck_y(-1.70) + 0.26, 1.60), Vector3(0.14, 0.09, 0.04), "3D6B58")
    box(Vector3(-1.70, deck_y(-1.70) + 0.26, 1.622), Vector3(0.09, 0.055, 0.022), "C45C3E")
    beam(Vector3(-3.90, deck_y(-3.90) + 0.18, -1.62), Vector3(-2.55, deck_y(-2.55) + 0.20, -1.62), 0.045, "5C4033")
    rod(Vector3(3.55, deck_y(3.55) + 0.44, 1.46), Vector3(3.55, deck_y(3.55) + 0.58, 1.46), 0.035, "6B4A38", 7)
    cone(Vector3(-4.48, 0.02, 1.72), Vector3(-4.48, 0.16, 1.72), 0.07, 0.04, "7A7568", 7)
    box(Vector3(4.42, 0.08, -1.74), Vector3(0.22, 0.16, 0.18), "736E62")
    box(Vector3(-3.72, -0.72, 0.85), Vector3(0.30, 0.18, 0.34), "5A6844")
    box(Vector3(3.68, -0.78, -0.70), Vector3(0.28, 0.16, 0.30), "6B784C")
