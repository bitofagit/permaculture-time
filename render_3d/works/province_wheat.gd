extends "res://render_3d/joinery.gd"


func build() -> void:
    plinth()
    terrain()
    wheat()
    saltbush()
    eucalyptus()
    windpump()
    snag()
    shed()
    straw()


func plinth() -> void:
    box(Vector3(0.0, -0.350, 0.0), Vector3(7.00, 0.060, 7.00), "2A2218")
    box(Vector3(0.0, -0.275, 0.0), Vector3(6.94, 0.100, 6.94), "8C3F2A")
    box(Vector3(0.0, -0.185, 0.0), Vector3(6.88, 0.090, 6.88), "B56836")
    box(Vector3(0.0, -0.100, 0.0), Vector3(6.82, 0.080, 6.82), "C8A45C")
    box(Vector3(0.0, -0.046, 0.0), Vector3(7.00, 0.032, 7.00), "8A7344")
    box(Vector3(0.0, -0.014, 0.0), Vector3(6.76, 0.028, 6.76), "A35432")


func terrain() -> void:
    box(Vector3(0.15, 0.022, 0.10), Vector3(5.70, 0.032, 4.10), "C9A24A")
    box(Vector3(0.35, 0.030, -0.50), Vector3(4.50, 0.028, 2.30), "D4B056")
    box(Vector3(2.55, 0.018, 1.85), Vector3(1.15, 0.026, 1.45), "A35432")
    box(Vector3(-1.70, 0.040, 1.78), Vector3(2.45, 0.028, 2.05), "D9D3C6")
    box(Vector3(-1.32, 0.046, 2.18), Vector3(1.35, 0.024, 1.05), "E4DDD0")
    box(Vector3(-0.55, 0.095, -2.55), Vector3(5.20, 0.160, 1.45), "B56A38")
    box(Vector3(-1.15, 0.195, -2.72), Vector3(3.10, 0.140, 1.05), "C48442")
    box(Vector3(1.55, 0.135, -2.42), Vector3(1.90, 0.120, 1.15), "A85A32")
    box(Vector3(2.20, 0.045, -2.20), Vector3(1.50, 0.050, 1.40), "9A4A30")
    tri(Vector3(-3.10, 0.03, -1.80), Vector3(-1.40, 0.03, -1.80), Vector3(-2.20, 0.28, -2.40), "A85A32")
    tri(Vector3(0.80, 0.03, -1.70), Vector3(2.40, 0.03, -1.70), Vector3(1.70, 0.26, -2.35), "B56A38")
    beam(Vector3(-0.40, 0.05, -1.85), Vector3(-1.20, 0.04, 0.40), 0.10, "8C3F2A")
    beam(Vector3(-1.20, 0.04, 0.40), Vector3(-1.70, 0.04, 1.35), 0.12, "7A3824")
    beam(Vector3(-1.55, 0.045, 0.90), Vector3(-2.10, 0.04, 1.50), 0.08, "9A4A30")


func wheat() -> void:
    for r: int in range(6):
        for c: int in range(8):
            var x: float = -2.15 + float(c) * 0.58 + float(r % 2) * 0.16
            var z: float = -1.15 + float(r) * 0.42
            var h: float = 0.20 + float((r * 3 + c) % 4) * 0.035
            var hex: String = "D4A83A"
            if (r + c) % 3 == 0:
                hex = "E2BC4A"
            if (r + c) % 3 == 1:
                hex = "C49632"
            if z < 1.45 and not (x < -1.05 and z > 1.15):
                beam(Vector3(x, 0.05, z), Vector3(x + 0.04, 0.05 + h, z + 0.03), 0.028, hex)
                beam(Vector3(x, 0.05, z), Vector3(x - 0.05, 0.05 + h * 0.82, z - 0.04), 0.026, hex)


func saltbush() -> void:
    for i: int in range(8):
        var x: float = -2.70 + float(i % 4) * 1.55 + float(i % 3) * 0.12
        var z: float = 0.55 + float(i / 4) * 1.65 + float(i % 2) * 0.18
        var s: float = 0.26 + float(i % 3) * 0.05
        box(Vector3(x, 0.05 + s * 0.45, z), Vector3(s * 1.50, s * 0.90, s * 1.15), "6A7A64")
        box(Vector3(x + 0.14, 0.06 + s * 0.55, z - 0.10), Vector3(s * 1.05, s * 0.80, s * 0.95), "7C8C74")
        box(Vector3(x - 0.12, 0.05 + s * 0.40, z + 0.12), Vector3(s * 0.95, s * 0.70, s * 1.05), "5A6A56")


func eucalyptus() -> void:
    rod(Vector3(-1.25, 0.26, -2.62), Vector3(-1.05, 2.55, -2.48), 0.09, "C8B8A4", 7)
    rod(Vector3(-1.05, 2.55, -2.48), Vector3(-0.92, 2.95, -2.40), 0.06, "D4C8B4", 7)
    beam(Vector3(-1.08, 1.85, -2.50), Vector3(-1.62, 2.35, -2.28), 0.05, "B8A894")
    beam(Vector3(-1.02, 2.05, -2.46), Vector3(-0.42, 2.48, -2.62), 0.05, "C0B09C")
    beam(Vector3(-1.00, 2.25, -2.44), Vector3(-1.28, 2.72, -2.78), 0.04, "B0A090")
    box(Vector3(-1.58, 2.42, -2.22), Vector3(0.55, 0.22, 0.38), "5A6B48")
    box(Vector3(-0.38, 2.55, -2.58), Vector3(0.62, 0.20, 0.34), "4E5E3E")
    box(Vector3(-1.22, 2.78, -2.72), Vector3(0.48, 0.18, 0.32), "6A7A52")
    box(Vector3(-0.88, 2.92, -2.36), Vector3(0.42, 0.16, 0.28), "546444")
    box(Vector3(-1.48, 2.28, -2.55), Vector3(0.36, 0.16, 0.26), "62724C")


func windpump() -> void:
    beam(Vector3(2.08, 0.06, -2.48), Vector3(2.28, 2.18, -2.28), 0.055, "8B3A28")
    beam(Vector3(2.62, 0.06, -2.48), Vector3(2.42, 2.18, -2.28), 0.055, "7A3222")
    beam(Vector3(2.08, 0.06, -1.98), Vector3(2.28, 2.18, -2.18), 0.055, "8B3A28")
    beam(Vector3(2.62, 0.06, -1.98), Vector3(2.42, 2.18, -2.18), 0.055, "6E2E20")
    beam(Vector3(2.12, 0.70, -2.42), Vector3(2.56, 0.70, -2.04), 0.035, "A04430")
    beam(Vector3(2.56, 0.70, -2.42), Vector3(2.12, 0.70, -2.04), 0.035, "8B3A28")
    beam(Vector3(2.18, 1.40, -2.36), Vector3(2.50, 1.40, -2.10), 0.032, "A04430")
    beam(Vector3(2.50, 1.40, -2.36), Vector3(2.18, 1.40, -2.10), 0.032, "7A3222")
    box(Vector3(2.35, 2.20, -2.23), Vector3(0.28, 0.06, 0.28), "6E2E20")
    rod(Vector3(2.35, 2.28, -2.18), Vector3(2.35, 2.28, -2.08), 0.055, "5A2818", 7)
    for i: int in range(8):
        var a: float = float(i) * 0.785398
        var dx: float = cos(a) * 0.40
        var dy: float = sin(a) * 0.40
        beam(Vector3(2.35, 2.28, -2.10), Vector3(2.35 + dx, 2.28 + dy, -2.10), 0.028, "A04430")
    box(Vector3(2.35, 2.28, -2.42), Vector3(0.08, 0.22, 0.28), "8B3A28")
    rod(Vector3(2.85, 0.06, -1.55), Vector3(2.85, 0.72, -1.55), 0.22, "D8D0C0", 8)
    cone(Vector3(2.85, 0.72, -1.55), Vector3(2.85, 0.88, -1.55), 0.22, 0.06, "C4B8A4", 8)
    beam(Vector3(2.42, 1.55, -2.18), Vector3(2.85, 0.78, -1.55), 0.03, "6E5A32")


func snag() -> void:
    rod(Vector3(-1.95, 0.05, 1.92), Vector3(-1.82, 1.55, 1.84), 0.07, "8A8074", 7)
    beam(Vector3(-1.86, 1.05, 1.86), Vector3(-2.28, 1.42, 1.70), 0.04, "7A7064")
    beam(Vector3(-1.84, 1.22, 1.85), Vector3(-1.48, 1.58, 1.98), 0.035, "6A6058")
    beam(Vector3(-1.83, 1.48, 1.84), Vector3(-1.92, 1.78, 1.72), 0.03, "8A8074")
    box(Vector3(-2.15, 0.06, 2.25), Vector3(0.42, 0.05, 0.18), "C8B070")


func shed() -> void:
    box(Vector3(1.42, 0.74, -2.58), Vector3(1.15, 1.40, 0.82), "C8B89A")
    box(Vector3(1.42, 1.48, -2.58), Vector3(1.28, 0.08, 0.94), "7A8A62")
    box(Vector3(1.42, 0.44, -2.16), Vector3(0.32, 0.78, 0.04), "5A3A28")
    box(Vector3(1.78, 0.96, -2.16), Vector3(0.22, 0.22, 0.04), "8A9AAA")
    beam(Vector3(1.05, 0.05, -2.05), Vector3(1.05, 0.55, -2.05), 0.05, "5A3A28")
    beam(Vector3(1.85, 0.05, -2.05), Vector3(1.85, 0.48, -2.05), 0.05, "4A3020")


func straw() -> void:
    for i: int in range(9):
        var x: float = -2.40 + float(i) * 0.55 + float(i % 2) * 0.12
        var z: float = 2.35 - float(i % 3) * 0.28
        beam(Vector3(x, 0.04, z), Vector3(x + 0.22, 0.045, z + 0.08), 0.03, "D4BC78")
