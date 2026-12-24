extends "res://render_3d/joinery.gd"

func tone(i: int) -> String:
    match posmod(i, 10):
        0:
            return "7A7468"
        1:
            return "6A645A"
        2:
            return "8A8478"
        3:
            return "5C564C"
        4:
            return "918B80"
        5:
            return "726C62"
        6:
            return "4E5A3A"
        7:
            return "645E54"
        8:
            return "3E4A32"
        _:
            return "847E72"

func wall(cx: float, cy: float, cz: float, sx: float, sy: float, sz: float, i: int) -> void:
    box(Vector3(cx, cy, cz), Vector3(sx, sy, sz), tone(i))

func moss_patch(cx: float, cy: float, cz: float, sx: float, sy: float, sz: float, i: int) -> void:
    box(Vector3(cx, cy, cz), Vector3(sx, sy, sz), tone(6 + posmod(i, 3)))

func sill(cx: float, cy: float, cz: float, w: float) -> void:
    box(Vector3(cx, cy, cz), Vector3(w, 0.09, 0.22), tone(2))

func mullion_window(cx: float, cy: float, cz: float, w: float, h: float) -> void:
    box(Vector3(cx, cy, cz - 0.22), Vector3(w - 0.06, h - 0.06, 0.10), "1A1816")
    sill(cx, cy - h * 0.5 - 0.05, cz + 0.06, w + 0.18)
    beam(Vector3(cx, cy - h * 0.5 + 0.02, cz + 0.01), Vector3(cx, cy + h * 0.5 - 0.02, cz + 0.01), 0.055, "4A2E1C")
    beam(Vector3(cx - w * 0.5 + 0.02, cy + 0.04, cz + 0.01), Vector3(cx + w * 0.5 - 0.02, cy + 0.04, cz + 0.01), 0.048, "4A2E1C")
    box(Vector3(cx - w * 0.5 - 0.04, cy, cz + 0.02), Vector3(0.08, h + 0.06, 0.10), tone(3))
    box(Vector3(cx + w * 0.5 + 0.04, cy, cz + 0.02), Vector3(0.08, h + 0.06, 0.10), tone(1))

func rubble(x: float, z: float, s: float, i: int) -> void:
    box(Vector3(x, s * 0.42, z), Vector3(s * 1.25, s * 0.84, s * 0.95), tone(i))

func build() -> void:
    wall(0.0, 0.05, 0.05, 7.35, 0.10, 5.35, 3)
    wall(-2.95, 1.18, 2.28, 1.10, 2.20, 0.44, 0)
    wall(-1.18, 1.18, 2.28, 1.18, 2.20, 0.44, 2)
    wall(1.22, 1.20, 2.28, 1.22, 2.24, 0.44, 1)
    wall(3.05, 1.05, 2.28, 0.90, 1.94, 0.44, 4)
    wall(-2.20, 0.48, 2.28, 1.22, 0.80, 0.44, 5)
    wall(2.22, 0.50, 2.28, 1.18, 0.84, 0.44, 0)
    wall(0.00, 2.22, 2.28, 1.18, 0.28, 0.44, 7)
    wall(-3.22, 3.22, 2.28, 0.56, 1.88, 0.44, 1)
    wall(-1.18, 3.28, 2.28, 1.18, 1.96, 0.44, 4)
    wall(1.18, 3.18, 2.28, 1.22, 1.76, 0.44, 2)
    wall(3.12, 2.95, 2.28, 0.76, 1.42, 0.44, 5)
    wall(-2.12, 2.48, 2.28, 1.28, 0.28, 0.44, 0)
    wall(2.18, 2.46, 2.28, 1.22, 0.26, 0.44, 3)
    wall(-2.12, 4.08, 2.28, 1.28, 0.22, 0.44, 7)
    wall(2.18, 3.92, 2.28, 1.22, 0.20, 0.44, 1)
    wall(0.00, 3.28, 2.28, 0.92, 1.96, 0.44, 4)
    wall(-3.28, 1.55, 0.00, 0.44, 2.94, 4.12, 2)
    wall(-3.28, 3.55, -0.35, 0.44, 1.10, 3.20, 0)
    wall(3.28, 1.22, 0.15, 0.44, 2.28, 3.70, 5)
    wall(3.28, 2.55, -1.15, 0.44, 0.72, 1.55, 1)
    wall(-1.85, 1.35, -2.28, 3.20, 2.54, 0.44, 3)
    wall(1.55, 0.95, -2.28, 2.55, 1.74, 0.44, 0)
    wall(0.15, 2.35, -2.28, 1.40, 0.55, 0.44, 4)
    wall(-3.05, 0.42, -2.05, 0.70, 0.68, 0.62, 7)
    wall(2.85, 0.38, -2.10, 0.78, 0.60, 0.70, 2)
    for step: int in range(9):
        var t: float = float(step) / 9.0
        var gy: float = 4.22 + t * 1.92
        var half: float = 3.42 * (1.0 - t) - 0.04
        var gh: float = 0.22
        if step < 7:
            wall(-half * 0.52, gy, 2.28, half * 0.92, gh, 0.42, step)
        if step < 5:
            wall(half * 0.50, gy - 0.03, 2.28, half * 0.78, gh - 0.02, 0.42, step + 3)
        if step == 3:
            wall(0.0, gy, 2.28, 0.88, gh, 0.42, 1)
    wall(0.00, 5.05, 2.28, 0.92, 0.22, 0.42, 5)
    tri(Vector3(-0.42, 4.48, 2.50), Vector3(0.42, 4.48, 2.50), Vector3(0.00, 5.42, 2.50), "1A1816")
    sill(0.00, 4.42, 2.56, 1.02)
    beam(Vector3(0.00, 4.52, 2.50), Vector3(0.00, 5.28, 2.50), 0.05, "4A2E1C")
    mullion_window(-2.20, 1.48, 2.50, 1.18, 1.12)
    mullion_window(2.22, 1.52, 2.50, 1.12, 1.10)
    mullion_window(-2.12, 3.32, 2.50, 1.10, 1.08)
    mullion_window(2.16, 3.22, 2.50, 1.08, 1.02)
    box(Vector3(0.00, 1.08, 2.22), Vector3(1.08, 2.00, 0.12), "161412")
    box(Vector3(0.00, 0.12, 2.58), Vector3(1.28, 0.12, 0.28), tone(2))
    box(Vector3(-0.62, 1.10, 2.50), Vector3(0.12, 2.08, 0.14), tone(3))
    box(Vector3(0.62, 1.10, 2.50), Vector3(0.12, 2.08, 0.14), tone(1))
    box(Vector3(0.00, 2.16, 2.50), Vector3(1.36, 0.14, 0.16), tone(4))
    for q: int in range(8):
        var qy: float = 0.28 + float(q) * 0.48
        wall(-3.42, qy, 2.42, 0.28, 0.22, 0.22, q)
        if q < 6:
            wall(3.42, qy - 0.04, 2.42, 0.26, 0.20, 0.20, q + 2)
        if q < 5:
            wall(-3.42, qy, -2.42, 0.26, 0.20, 0.22, q + 1)
    moss_patch(-3.18, 0.55, 2.52, 0.42, 0.28, 0.06, 0)
    moss_patch(2.95, 0.48, 2.52, 0.36, 0.22, 0.06, 1)
    moss_patch(-3.50, 1.85, 0.85, 0.06, 0.55, 0.70, 2)
    moss_patch(-1.40, 0.42, -2.52, 0.80, 0.24, 0.06, 0)
    moss_patch(3.50, 1.15, -0.40, 0.06, 0.40, 0.55, 1)
    for c: int in range(10):
        var cy: float = 3.55 + float(c) * 0.28
        var cx: float = -3.18 - float(c) * 0.055
        var cz: float = -1.55 - float(c) * 0.018
        wall(cx, cy, cz, 0.70, 0.26, 0.58, c + 1)
        if c == 4 or c == 8:
            moss_patch(cx - 0.36, cy, cz, 0.06, 0.18, 0.32, c)
    wall(-3.68, 6.28, -1.72, 0.62, 0.16, 0.52, 3)
    cone(Vector3(-3.68, 6.34, -1.72), Vector3(-3.74, 6.52, -1.74), 0.16, 0.12, "3A342E", 7)
    wall(-1.55, 0.95, -2.02, 1.35, 1.70, 0.18, 3)
    box(Vector3(-1.55, 0.92, -1.90), Vector3(0.92, 1.22, 0.10), "2A2420")
    wall(-1.55, 0.88, -1.86, 0.78, 1.05, 0.12, 5)
    wall(-1.55, 0.22, -1.72, 1.22, 0.16, 0.42, 2)
    box(Vector3(-1.55, 1.58, -1.92), Vector3(1.18, 0.14, 0.22), tone(4))
    moss_patch(-1.55, 0.38, -1.78, 0.55, 0.14, 0.08, 2)
    beam(Vector3(-3.05, 2.42, -2.05), Vector3(2.85, 2.36, 2.05), 0.15, "5A3824")
    beam(Vector3(-2.90, 2.40, 0.15), Vector3(0.40, 2.18, 0.55), 0.13, "4A2E1C")
    beam(Vector3(-3.10, 4.18, -2.00), Vector3(-0.35, 5.55, 0.10), 0.12, "5A3824")
    beam(Vector3(-3.05, 4.16, 1.85), Vector3(-0.20, 5.48, 1.70), 0.11, "4A2E1C")
    beam(Vector3(0.55, 4.05, -1.40), Vector3(2.40, 3.15, -0.20), 0.12, "5A3824")
    beam(Vector3(-1.80, 0.28, 0.40), Vector3(1.10, 0.22, 1.55), 0.14, "4A2E1C")
    beam(Vector3(1.40, 0.26, -0.80), Vector3(2.70, 0.55, 0.35), 0.11, "5A3824")
    wall(-2.40, 4.28, 0.85, 1.55, 0.08, 1.10, 7)
    wall(-1.55, 4.55, -0.40, 1.20, 0.08, 0.95, 1)
    wall(1.85, 3.55, -0.70, 1.10, 0.08, 0.80, 5)
    rod(Vector3(3.38, 0.18, 2.62), Vector3(3.38, 1.92, 2.62), 0.055, "6A5830", 7)
    rod(Vector3(3.38, 1.55, 2.62), Vector3(3.52, 1.48, 2.78), 0.028, "8A7044", 6)
    beam(Vector3(3.40, 1.72, 2.64), Vector3(4.55, 1.42, 3.35), 0.07, "5A3824")
    beam(Vector3(3.40, 0.42, 2.64), Vector3(4.52, 0.22, 3.32), 0.07, "4A2E1C")
    beam(Vector3(3.42, 1.08, 2.64), Vector3(4.54, 0.82, 3.34), 0.055, "5A3824")
    beam(Vector3(4.52, 0.24, 3.32), Vector3(4.55, 1.44, 3.35), 0.065, "4A2E1C")
    beam(Vector3(3.95, 0.34, 2.98), Vector3(3.98, 1.56, 3.00), 0.05, "5A3824")
    beam(Vector3(3.38, 0.16, 2.62), Vector3(3.38, 2.05, 2.62), 0.10, "6A645A")
    rubble(-4.05, 2.15, 0.28, 0)
    rubble(-3.70, 2.85, 0.22, 2)
    rubble(3.85, 2.55, 0.26, 4)
    rubble(4.15, 1.40, 0.20, 1)
    rubble(-2.40, -2.85, 0.24, 3)
    rubble(1.10, -2.90, 0.30, 5)
    rubble(0.35, 2.95, 0.18, 7)
    rubble(-0.85, 3.05, 0.21, 2)
    rubble(2.55, -2.70, 0.19, 0)
    rubble(-4.20, -0.40, 0.25, 4)
    rubble(3.95, -2.20, 0.23, 1)
    box(Vector3(-2.85, 0.18, 1.55), Vector3(0.42, 0.16, 0.34), "3A4A52")
    rod(Vector3(-2.85, 0.26, 1.55), Vector3(-2.85, 0.38, 1.55), 0.05, "8A7044", 6)
    wall(0.00, 0.11, 0.00, 6.40, 0.06, 4.40, 5)
