extends "res://render_3d/joinery.gd"

func roof_y(x: float) -> float:
    var hw: float = 1.94
    var rise: float = 0.90
    var rad: float = (hw * hw + rise * rise) / (2.0 * rise)
    var xx: float = clampf(x, -hw, hw)
    return 3.00 - rad + sqrt(maxf(rad * rad - xx * xx, 0.0))

func iron_wheel(cx: float, cz: float, side: float) -> void:
    var r: float = 0.26
    rod(Vector3(cx - 0.042, r, cz), Vector3(cx + 0.042, r, cz), r, "353432", 12)
    rod(Vector3(cx - 0.052, r, cz), Vector3(cx + 0.052, r, cz), 0.072, "5C5346", 8)
    var fx: float = cx + side * 0.050
    for k: int in range(8):
        var a: float = TAU * float(k) / 8.0
        var yy: float = r + cos(a) * 0.214
        var zz: float = cz + sin(a) * 0.214
        beam(Vector3(fx, r, cz), Vector3(fx, yy, zz), 0.026, "4A4742")
    rod(Vector3(fx - side * 0.014, r, cz), Vector3(fx + side * 0.014, r, cz), 0.042, "8A7040", 7)

func add_window(cx: float, cy: float, z: float, pane: String) -> void:
    box(Vector3(cx, cy - 0.05, z), Vector3(0.36, 0.40, 0.028), pane)
    beam(Vector3(cx - 0.21, cy - 0.28, z + 0.018), Vector3(cx - 0.21, cy + 0.14, z + 0.018), 0.034, "6B4530")
    beam(Vector3(cx + 0.21, cy - 0.28, z + 0.018), Vector3(cx + 0.21, cy + 0.14, z + 0.018), 0.034, "6B4530")
    beam(Vector3(cx - 0.23, cy - 0.28, z + 0.018), Vector3(cx + 0.23, cy - 0.28, z + 0.018), 0.036, "5C3A24")
    beam(Vector3(cx - 0.23, cy + 0.14, z + 0.018), Vector3(cx + 0.23, cy + 0.14, z + 0.018), 0.030, "5C3A24")
    for i: int in range(6):
        var a0: float = PI * float(i) / 6.0
        var a1: float = PI * float(i + 1) / 6.0
        var x0: float = cx + cos(a0) * 0.21
        var y0: float = cy + 0.14 + sin(a0) * 0.21
        var x1: float = cx + cos(a1) * 0.21
        var y1: float = cy + 0.14 + sin(a1) * 0.21
        beam(Vector3(x0, y0, z + 0.018), Vector3(x1, y1, z + 0.018), 0.030, "6B4530")
        tri(Vector3(cx, cy + 0.14, z), Vector3(x0, y0, z), Vector3(x1, y1, z), pane)

func add_side_window(x: float, cy: float, cz: float, side: float) -> void:
    var px: float = x + side * 0.018
    box(Vector3(px, cy - 0.05, cz), Vector3(0.028, 0.40, 0.36), "D4963A")
    beam(Vector3(px + side * 0.016, cy - 0.28, cz - 0.21), Vector3(px + side * 0.016, cy + 0.14, cz - 0.21), 0.034, "6B4530")
    beam(Vector3(px + side * 0.016, cy - 0.28, cz + 0.21), Vector3(px + side * 0.016, cy + 0.14, cz + 0.21), 0.034, "6B4530")
    beam(Vector3(px + side * 0.016, cy - 0.28, cz - 0.23), Vector3(px + side * 0.016, cy - 0.28, cz + 0.23), 0.036, "5C3A24")
    beam(Vector3(px + side * 0.016, cy + 0.14, cz - 0.23), Vector3(px + side * 0.016, cy + 0.14, cz + 0.23), 0.030, "5C3A24")
    for i: int in range(6):
        var a0: float = PI * float(i) / 6.0
        var a1: float = PI * float(i + 1) / 6.0
        var z0: float = cz + cos(a0) * 0.21
        var y0: float = cy + 0.14 + sin(a0) * 0.21
        var z1: float = cz + cos(a1) * 0.21
        var y1: float = cy + 0.14 + sin(a1) * 0.21
        beam(Vector3(px + side * 0.016, y0, z0), Vector3(px + side * 0.016, y1, z1), 0.030, "6B4530")
        tri(Vector3(px, cy + 0.14, cz), Vector3(px, y0, z0), Vector3(px, y1, z1), "E0A84A")

func build() -> void:
    var greens: PackedStringArray = PackedStringArray(["3D5C45", "456850", "2F4A38", "52725A", "3A5640"])
    var roofs: PackedStringArray = PackedStringArray(["355844", "3E624C", "2C4A38", "4A6E54"])
    iron_wheel(-1.78, 0.80, -1.0)
    iron_wheel(1.78, 0.80, 1.0)
    iron_wheel(-1.78, -0.80, -1.0)
    iron_wheel(1.78, -0.80, 1.0)
    rod(Vector3(-1.84, 0.26, 0.80), Vector3(1.84, 0.26, 0.80), 0.034, "3A3936", 8)
    rod(Vector3(-1.84, 0.26, -0.80), Vector3(1.84, 0.26, -0.80), 0.034, "3A3936", 8)
    beam(Vector3(-1.68, 0.42, -0.96), Vector3(-1.68, 0.42, 0.96), 0.078, "4A2E1C")
    beam(Vector3(1.68, 0.42, -0.96), Vector3(1.68, 0.42, 0.96), 0.078, "5C3A24")
    beam(Vector3(-1.68, 0.42, -0.96), Vector3(1.68, 0.42, -0.96), 0.070, "4A2E1C")
    beam(Vector3(-1.68, 0.42, 0.96), Vector3(1.68, 0.42, 0.96), 0.070, "5C3A24")
    box(Vector3(0.0, 0.54, 0.0), Vector3(3.72, 0.08, 2.12), "5C3A24")
    box(Vector3(-1.86, 1.32, 0.0), Vector3(0.08, 1.56, 2.16), "3D5C45")
    box(Vector3(1.86, 1.32, 0.0), Vector3(0.08, 1.56, 2.16), "456850")
    box(Vector3(0.0, 1.32, -1.06), Vector3(3.80, 1.56, 0.08), "2F4A38")
    box(Vector3(0.0, 1.32, 1.06), Vector3(3.80, 1.56, 0.08), "3D5C45")
    beam(Vector3(-1.90, 0.58, 1.10), Vector3(-1.90, 2.10, 1.10), 0.070, "5C3A24")
    beam(Vector3(1.90, 0.58, 1.10), Vector3(1.90, 2.10, 1.10), 0.070, "6B4530")
    beam(Vector3(-1.90, 0.58, -1.10), Vector3(-1.90, 2.10, -1.10), 0.070, "4A2E1C")
    beam(Vector3(1.90, 0.58, -1.10), Vector3(1.90, 2.10, -1.10), 0.070, "5C3A24")
    for i: int in range(14):
        var zf: float = lerpf(-0.96, 0.96, (float(i) + 0.5) / 14.0)
        var hex_l: String = greens[i % greens.size()]
        beam(Vector3(-1.918, 0.62, zf), Vector3(-1.918, 2.06, zf), 0.026, hex_l)
        beam(Vector3(1.918, 0.62, zf), Vector3(1.918, 2.06, zf), 0.026, greens[(i + 2) % greens.size()])
    for i: int in range(16):
        var xf: float = lerpf(-1.72, 1.72, (float(i) + 0.5) / 16.0)
        if absf(xf + 0.08) > 0.52:
            beam(Vector3(xf, 0.62, 1.118), Vector3(xf, 2.06, 1.118), 0.026, greens[i % greens.size()])
        beam(Vector3(xf, 0.62, -1.118), Vector3(xf, 2.06, -1.118), 0.026, greens[(i + 1) % greens.size()])
    var n: int = 12
    var z0: float = -1.22
    var z1: float = 1.22
    var ye: float = 2.10
    for i: int in range(n):
        var x0: float = lerpf(-1.94, 1.94, float(i) / float(n))
        var x1: float = lerpf(-1.94, 1.94, float(i + 1) / float(n))
        var y0: float = roof_y(x0)
        var y1: float = roof_y(x1)
        var rh: String = roofs[i % roofs.size()]
        tri(Vector3(x0, y0, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), rh)
        tri(Vector3(x0, y0, z0), Vector3(x1, y1, z1), Vector3(x0, y0, z1), rh)
        beam(Vector3(x0, y0 + 0.028, z0), Vector3(x0, y0 + 0.028, z1), 0.030, "2A4034")
        beam(Vector3(x0, y0, 1.22), Vector3(x1, y1, 1.22), 0.040, "5C3A24")
        beam(Vector3(x0, y0, -1.22), Vector3(x1, y1, -1.22), 0.040, "4A2E1C")
        tri(Vector3(x0, ye, 1.125), Vector3(x1, ye, 1.125), Vector3(x1, y1, 1.125), "3D5C45")
        tri(Vector3(x0, ye, 1.125), Vector3(x1, y1, 1.125), Vector3(x0, y0, 1.125), "456850")
        tri(Vector3(x0, ye, -1.125), Vector3(x1, y1, -1.125), Vector3(x1, ye, -1.125), "2F4A38")
        tri(Vector3(x0, ye, -1.125), Vector3(x0, y0, -1.125), Vector3(x1, y1, -1.125), "3A5640")
    beam(Vector3(1.94, roof_y(1.94) + 0.028, z0), Vector3(1.94, roof_y(1.94) + 0.028, z1), 0.030, "2A4034")
    box(Vector3(-0.08, 1.40, 1.132), Vector3(0.78, 1.70, 0.050), "C4923A")
    box(Vector3(-0.08, 1.40, 1.160), Vector3(0.70, 1.62, 0.022), "D4A84A")
    box(Vector3(-0.08, 1.78, 1.176), Vector3(0.22, 0.18, 0.024), "C9842A")
    beam(Vector3(-0.50, 0.56, 1.168), Vector3(-0.50, 2.26, 1.168), 0.046, "5C3A24")
    beam(Vector3(0.34, 0.56, 1.168), Vector3(0.34, 2.26, 1.168), 0.046, "6B4530")
    beam(Vector3(-0.52, 2.26, 1.168), Vector3(0.36, 2.26, 1.168), 0.046, "5C3A24")
    box(Vector3(-0.50, 1.92, 1.178), Vector3(0.08, 0.10, 0.036), "3A3936")
    box(Vector3(-0.50, 0.92, 1.178), Vector3(0.08, 0.10, 0.036), "3A3936")
    rod(Vector3(-0.50, 0.86, 1.196), Vector3(-0.50, 1.98, 1.196), 0.016, "4A4844", 6)
    rod(Vector3(0.22, 1.36, 1.176), Vector3(0.22, 1.36, 1.214), 0.022, "8A7040", 7)
    box(Vector3(0.22, 1.36, 1.222), Vector3(0.046, 0.046, 0.028), "A88848")
    box(Vector3(-0.08, 0.16, 1.52), Vector3(0.96, 0.16, 0.28), "6B4530")
    box(Vector3(-0.08, 0.30, 1.34), Vector3(0.92, 0.16, 0.26), "5C3A24")
    box(Vector3(-0.08, 0.44, 1.18), Vector3(0.88, 0.16, 0.24), "6B4530")
    beam(Vector3(-0.50, 0.08, 1.64), Vector3(-0.50, 0.50, 1.10), 0.040, "4A2E1C")
    beam(Vector3(0.34, 0.08, 1.64), Vector3(0.34, 0.50, 1.10), 0.040, "4A2E1C")
    add_window(-1.18, 1.42, 1.128, "C9842A")
    add_window(1.22, 1.46, 1.128, "D4963A")
    add_side_window(1.90, 1.44, -0.18, 1.0)
    var chy: float = roof_y(1.08)
    box(Vector3(1.08, chy + 0.28, -0.38), Vector3(0.24, 0.62, 0.24), "3D3834")
    box(Vector3(1.08, chy + 0.04, -0.38), Vector3(0.30, 0.08, 0.30), "4A4844")
    cone(Vector3(1.08, chy + 0.58, -0.38), Vector3(1.08, chy + 0.74, -0.38), 0.15, 0.11, "2C2C2A", 8)
    rod(Vector3(1.08, chy + 0.72, -0.38), Vector3(1.08, chy + 0.80, -0.38), 0.12, "3A3936", 8)
    box(Vector3(-1.42, 2.16, 1.18), Vector3(0.16, 0.05, 0.12), "4A6B38")
    box(Vector3(1.56, 2.14, -1.16), Vector3(0.14, 0.05, 0.11), "3D5A30")
    box(Vector3(-0.62, 0.50, -1.12), Vector3(0.18, 0.06, 0.10), "4A6B38")
    box(Vector3(1.70, 0.58, 1.04), Vector3(0.10, 0.08, 0.08), "6B5A38")
    cone(Vector3(-1.62, 0.58, 1.08), Vector3(-1.62, 0.78, 1.08), 0.07, 0.05, "C45A3A", 7)
    rod(Vector3(-1.62, 0.78, 1.08), Vector3(-1.62, 0.84, 1.08), 0.028, "8A7040", 6)
