extends "res://render_3d/joinery.gd"

func polar(x: float, radius: float, angle: float) -> Vector3:
    return Vector3(x, cos(angle) * radius, sin(angle) * radius)

func tangent(angle: float) -> Vector3:
    return Vector3(0.0, -sin(angle), cos(angle))

func walnut(i: int) -> String:
    var k: int = i % 5
    if k == 0:
        return "6B4423"
    if k == 1:
        return "5A381C"
    if k == 2:
        return "7A5230"
    if k == 3:
        return "4E3016"
    return "8A5A34"

func iron_tone(i: int) -> String:
    if i % 2 == 0:
        return "3A3A3C"
    return "4C4944"

func build() -> void:
    rod(Vector3(-0.85, 0.0, 0.0), Vector3(0.85, 0.0, 0.0), 0.062, "3A3A3C", 7)
    rod(Vector3(-0.85, 0.0, 0.0), Vector3(-0.73, 0.0, 0.0), 0.080, "8A7A4A", 7)
    rod(Vector3(0.73, 0.0, 0.0), Vector3(0.85, 0.0, 0.0), 0.080, "6E7A52", 7)
    cone(Vector3(-0.85, 0.0, 0.0), Vector3(-0.79, 0.0, 0.0), 0.048, 0.080, "9A8B5A", 7)
    cone(Vector3(0.79, 0.0, 0.0), Vector3(0.85, 0.0, 0.0), 0.080, 0.048, "8A7A4A", 7)
    rod(Vector3(-0.50, 0.0, 0.0), Vector3(-0.18, 0.0, 0.0), 0.168, "5A381C", 8)
    rod(Vector3(0.18, 0.0, 0.0), Vector3(0.50, 0.0, 0.0), 0.172, "6B4423", 8)
    rod(Vector3(-0.52, 0.0, 0.0), Vector3(-0.45, 0.0, 0.0), 0.188, "3A3A3C", 7)
    rod(Vector3(-0.23, 0.0, 0.0), Vector3(-0.16, 0.0, 0.0), 0.188, "3A3A3C", 7)
    rod(Vector3(0.16, 0.0, 0.0), Vector3(0.23, 0.0, 0.0), 0.190, "3A3A3C", 7)
    rod(Vector3(0.45, 0.0, 0.0), Vector3(0.52, 0.0, 0.0), 0.190, "4C4944", 7)
    rod(Vector3(-0.36, 0.0, 0.0), Vector3(-0.31, 0.0, 0.0), 0.176, "2F5A4A", 8)
    rod(Vector3(0.31, 0.0, 0.0), Vector3(0.36, 0.0, 0.0), 0.180, "8B3A2A", 8)
    rod(Vector3(-0.56, 0.11, 0.07), Vector3(-0.50, 0.11, 0.07), 0.028, "8A7A4A", 6)
    rod(Vector3(0.50, -0.10, 0.09), Vector3(0.56, -0.10, 0.09), 0.026, "6E7A52", 6)
    var segs: int = 12
    var spokes: int = 8
    for side: int in range(2):
        var x: float = -0.34
        if side == 1:
            x = 0.34
        var x_out: float = x - 0.058
        var x_in: float = x + 0.058
        if side == 1:
            x_out = x + 0.058
            x_in = x - 0.058
        for i: int in range(segs):
            var a0: float = TAU * float(i) / float(segs)
            var a1: float = TAU * float(i + 1) / float(segs)
            var rim_hex: String = walnut(i + side)
            if i == 3 and side == 0:
                rim_hex = "4A6B3A"
            if i == 8 and side == 1:
                rim_hex = "3E5C32"
            beam(polar(x, 1.172, a0), polar(x, 1.172, a1), 0.086, rim_hex)
            beam(polar(x, 1.032, a0), polar(x, 1.032, a1), 0.070, walnut(i + 2))
            beam(polar(x, 1.032, a0), polar(x, 1.172, a0), 0.056, walnut(i + 1))
            rod(polar(x_out, 1.102, a0), polar(x_in, 1.102, a0), 0.016, iron_tone(i + side), 5)
        for k: int in range(spokes):
            var sa: float = TAU * float(k) / float(spokes) + 0.032 * float(side)
            var spoke_w: float = 0.068
            if k == 2 and side == 1:
                spoke_w = 0.078
            beam(polar(x, 0.152, sa), polar(x, 1.038, sa), spoke_w, walnut(k + side * 2))
            var ba: float = sa + 0.205
            if k % 2 == 1:
                ba = sa - 0.205
            if k == 5 and side == 0:
                ba = sa + 0.24
            beam(polar(x, 0.50, sa), polar(x, 1.038, ba), 0.042, walnut(k + 3))
            rod(polar(x - 0.042, 0.205, sa), polar(x + 0.042, 0.205, sa), 0.017, "8A7A4A", 5)
    for i: int in range(segs):
        var ja: float = TAU * float(i) / float(segs)
        beam(polar(-0.34, 1.098, ja), polar(0.34, 1.098, ja), 0.046, walnut(i + 4))
        var mid_a: float = TAU * (float(i) + 0.5) / float(segs)
        beam(polar(-0.33, 1.012, mid_a), polar(0.33, 1.012, mid_a), 0.038, walnut(i + 1))
    for p: int in range(segs):
        var pa: float = TAU * (float(p) + 0.5) / float(segs)
        var r_in: float = 1.198
        var r_out: float = 1.312
        var paddle_hex: String = walnut(p)
        if p == 7:
            paddle_hex = "7A5230"
        if p == 1:
            paddle_hex = "4E5A32"
        beam(polar(-0.445, r_in, pa), polar(0.445, r_in, pa), 0.046, paddle_hex)
        beam(polar(-0.445, r_out, pa), polar(0.445, r_out, pa), 0.050, walnut(p + 1))
        beam(polar(-0.445, r_in, pa), polar(-0.445, r_out, pa), 0.042, walnut(p + 2))
        beam(polar(0.445, r_in, pa), polar(0.445, r_out, pa), 0.042, walnut(p + 2))
        var face_off: Vector3 = tangent(pa) * 0.027
        var back_off: Vector3 = tangent(pa) * -0.027
        var c0: Vector3 = polar(-0.432, r_in, pa) + face_off
        var c1: Vector3 = polar(0.432, r_in, pa) + face_off
        var c2: Vector3 = polar(0.432, r_out, pa) + face_off
        var c3: Vector3 = polar(-0.432, r_out, pa) + face_off
        tri(c0, c1, c2, paddle_hex)
        tri(c0, c2, c3, paddle_hex)
        tri(polar(-0.432, r_in, pa) + back_off, polar(0.432, r_out, pa) + back_off, polar(0.432, r_in, pa) + back_off, walnut(p + 3))
        tri(polar(-0.432, r_in, pa) + back_off, polar(-0.432, r_out, pa) + back_off, polar(0.432, r_out, pa) + back_off, walnut(p + 3))
        if p == 7:
            rod(polar(-0.22, 1.252, pa) + face_off, polar(0.22, 1.252, pa) + face_off, 0.014, "4C4944", 5)
        if p == 1 or p == 4 or p == 9:
            cone(polar(0.10, 1.214, pa) + face_off, polar(0.10, 1.258, pa) + face_off, 0.036, 0.016, "3E5C32", 6)
        if p == 6:
            cone(polar(-0.14, 1.220, pa) + back_off, polar(-0.14, 1.262, pa) + back_off, 0.034, 0.015, "4A6B3A", 6)
