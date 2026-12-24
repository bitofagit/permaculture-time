extends "res://render_3d/joinery.gd"


func straw_tone(i: int) -> String:
    var k: int = i % 5
    if k == 0:
        return "C6A45C"
    if k == 1:
        return "D2B36A"
    if k == 2:
        return "B8924A"
    if k == 3:
        return "CDB56E"
    return "BE9A52"


func wicker_tone(i: int) -> String:
    var k: int = i % 3
    if k == 0:
        return "A67C52"
    if k == 1:
        return "8F6840"
    return "B8895C"


func rim_point(angle: float, radius: float, z: float) -> Vector3:
    return Vector3(cos(angle) * radius, 1.35 + sin(angle) * radius, z)


func paint_band(r_outer: float, r_inner: float, z: float, hex: String, segs: int) -> void:
    for i: int in range(segs):
        var a0: float = TAU * float(i) / float(segs)
        var a1: float = TAU * float(i + 1) / float(segs)
        var o0: Vector3 = rim_point(a0, r_outer, z)
        var o1: Vector3 = rim_point(a1, r_outer, z)
        if r_inner <= 0.001:
            tri(Vector3(0.0, 1.35, z), o0, o1, hex)
        else:
            var n0: Vector3 = rim_point(a0, r_inner, z)
            var n1: Vector3 = rim_point(a1, r_inner, z)
            tri(o0, o1, n1, hex)
            tri(o0, n1, n0, hex)


func build() -> void:
    beam(Vector3(-0.62, 0.03, 0.46), Vector3(-0.18, 1.18, -0.04), 0.07, "5C3A21")
    beam(Vector3(0.66, 0.03, 0.40), Vector3(0.20, 1.16, -0.03), 0.068, "6B4423")
    beam(Vector3(0.05, 0.03, -0.68), Vector3(0.02, 1.20, -0.12), 0.072, "4A2F1A")
    beam(Vector3(-0.50, 0.28, 0.34), Vector3(-0.40, 0.54, 0.22), 0.05, "7A5230")
    beam(Vector3(-0.48, 0.42, 0.28), Vector3(0.50, 0.40, 0.24), 0.045, "7A5230")
    beam(Vector3(-0.28, 0.78, 0.06), Vector3(0.04, 0.52, -0.48), 0.04, "5C3A21")
    beam(Vector3(0.30, 0.76, 0.05), Vector3(0.04, 0.50, -0.50), 0.04, "6B4423")
    beam(Vector3(-0.16, 1.14, -0.06), Vector3(0.18, 1.15, -0.05), 0.05, "4A2F1A")
    beam(Vector3(-0.12, 1.22, -0.10), Vector3(0.10, 1.08, -0.08), 0.036, "5C3A21")
    box(Vector3(-0.62, 0.035, 0.46), Vector3(0.16, 0.07, 0.14), "5A4632")
    box(Vector3(0.66, 0.032, 0.40), Vector3(0.15, 0.064, 0.13), "4E3C2A")
    box(Vector3(0.05, 0.03, -0.68), Vector3(0.14, 0.06, 0.15), "53402C")
    box(Vector3(-0.78, 0.04, 0.52), Vector3(0.14, 0.08, 0.11), "6B7A4A")
    box(Vector3(0.80, 0.035, 0.28), Vector3(0.12, 0.07, 0.13), "5A6840")
    box(Vector3(-0.18, 0.03, -0.78), Vector3(0.11, 0.06, 0.10), "7A7B58")
    box(Vector3(0.22, 0.028, -0.58), Vector3(0.09, 0.056, 0.08), "6A7048")
    rod(Vector3(-0.22, 1.05, -0.02), Vector3(-0.10, 1.22, -0.08), 0.018, "C4B48A", 6)
    rod(Vector3(0.24, 1.04, -0.02), Vector3(0.10, 1.22, -0.08), 0.018, "B8A67A", 6)
    rod(Vector3(0.02, 1.18, -0.12), Vector3(0.03, 1.30, -0.09), 0.016, "8A7A3A", 6)
    rod(Vector3(0.42, 0.0, -0.22), Vector3(0.46, 0.30, -0.18), 0.018, "5C3A21", 6)
    cone(Vector3(0.46, 0.30, -0.18), Vector3(0.47, 0.38, -0.17), 0.022, 0.012, "6B4423", 6)
    cone(Vector3(0.0, 1.35, -0.08), Vector3(0.0, 1.35, 0.06), 0.838, 0.828, "C6A45C", 18)
    rod(Vector3(0.0, 1.35, 0.055), Vector3(0.0, 1.35, 0.07), 0.83, "EFE8D8", 18)
    paint_band(0.83, 0.664, 0.09, "F3EEE4", 20)
    paint_band(0.664, 0.498, 0.09, "1B365D", 20)
    paint_band(0.498, 0.332, 0.09, "C23B32", 20)
    paint_band(0.332, 0.166, 0.09, "D4A017", 20)
    paint_band(0.166, 0.0, 0.09, "E8C547", 20)
    for i: int in range(18):
        var a0: float = TAU * float(i) / 18.0
        var a1: float = TAU * float(i + 1) / 18.0 + 0.03
        var wobble: float = 0.012 * float((i % 3) - 1)
        rod(rim_point(a0, 0.848, -0.02 + wobble), rim_point(a1, 0.852, 0.03), 0.022, wicker_tone(i), 6)
    for i: int in range(16):
        var b0: float = TAU * float(i) / 16.0 + 0.19
        var b1: float = TAU * float(i + 1) / 16.0 + 0.22
        rod(rim_point(b0, 0.836, -0.055), rim_point(b1, 0.844, -0.018), 0.02, wicker_tone(i + 1), 5)
    for i: int in range(14):
        var a: float = TAU * float(i) / 14.0 + 0.11
        var lean: float = 0.04 * float((i % 3) - 1)
        var reach: float = 0.875 + 0.018 * float(i % 2)
        var p0: Vector3 = rim_point(a, 0.78, -0.07)
        var p1: Vector3 = rim_point(a + lean, reach, 0.045)
        rod(p0, p1, 0.016, straw_tone(i), 5)
    for i: int in range(8):
        var c: float = TAU * float(i) / 8.0 + 0.4
        var q0: Vector3 = rim_point(c, 0.80, -0.075)
        var q1: Vector3 = rim_point(c - 0.05, 0.86, -0.11)
        rod(q0, q1, 0.015, straw_tone(i + 2), 5)
    rod(rim_point(0.7, 0.84, 0.01), rim_point(1.15, 0.84, 0.02), 0.02, "8A7A3A", 6)
    rod(Vector3(-0.08, 1.18, -0.09), Vector3(0.06, 1.18, -0.09), 0.014, "6B8F71", 6)
