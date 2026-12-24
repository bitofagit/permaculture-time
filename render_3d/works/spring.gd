extends "res://render_3d/joinery.gd"


func stone_hex(i: int) -> String:
    var pal: Array[String] = ["8A8373", "7C7668", "948C7C", "6E685C", "9A9280", "736C60", "857E70"]
    return pal[posmod(i, pal.size())]


func moss_hex(i: int) -> String:
    var pal: Array[String] = ["4A6836", "3C582C", "5A7640", "456232", "52703A"]
    return pal[posmod(i, pal.size())]


func course_x(x0: float, x1: float, y: float, z: float, h: float, d: float, seed: int) -> void:
    var x: float = x0
    var n: int = 0
    while x < x1 - 0.055:
        var w: float = 0.19 + float(posmod(seed + n * 5, 6)) * 0.032
        if x + w > x1:
            w = x1 - x
        var lift: float = float(posmod(seed + n * 2, 3)) * 0.005
        box(Vector3(x + w * 0.5, y + h * 0.5 + lift, z), Vector3(maxf(w - 0.016, 0.08), h - 0.014, d), stone_hex(seed + n * 3))
        if posmod(seed + n, 5) == 1 and w > 0.14:
            box(Vector3(x + w * 0.48, y + h + 0.008, z + d * 0.22), Vector3(w * 0.62, 0.026, d * 0.48), moss_hex(seed + n))
        x += w
        n += 1


func course_z(z0: float, z1: float, y: float, x: float, h: float, sx: float, seed: int) -> void:
    var z: float = z0
    var n: int = 0
    var mx: float = x + 0.09
    if x < 0.0:
        mx = x - 0.09
    while z < z1 - 0.055:
        var d: float = 0.19 + float(posmod(seed + n * 4, 5)) * 0.036
        if z + d > z1:
            d = z1 - z
        box(Vector3(x, y + h * 0.5, z + d * 0.5), Vector3(sx, h - 0.014, maxf(d - 0.016, 0.08)), stone_hex(seed + n * 2 + 1))
        if posmod(seed + n, 4) == 0:
            box(Vector3(mx, y + h + 0.006, z + d * 0.5), Vector3(sx * 0.55, 0.024, d * 0.5), moss_hex(seed + n + 2))
        z += d
        n += 1


func build() -> void:
    box(Vector3(0.0, 0.035, -0.06), Vector3(2.44, 0.07, 2.12), "5A5346")
    box(Vector3(0.02, 0.52, -0.96), Vector3(2.30, 1.04, 0.40), "4E4636")
    box(Vector3(-0.10, 1.06, -0.92), Vector3(2.08, 0.08, 0.34), moss_hex(1))
    box(Vector3(0.22, 1.14, -0.98), Vector3(1.36, 0.07, 0.26), moss_hex(3))
    var c: int = 0
    while c < 6:
        var y: float = 0.08 + float(c) * 0.23
        course_x(-1.12, 1.12, y, -0.62, 0.23, 0.22, 11 + c * 7)
        course_z(-0.58, 0.36, y, -1.02, 0.23, 0.22, 19 + c * 5)
        course_z(-0.58, 0.36, y, 1.04, 0.23, 0.22, 23 + c * 5)
        course_x(-1.12, -0.52, y, 0.40, 0.23, 0.22, 31 + c * 4)
        course_x(0.54, 1.12, y, 0.40, 0.23, 0.22, 37 + c * 4)
        c += 1
    course_x(-1.12, 1.12, 1.46, 0.40, 0.16, 0.22, 47)
    box(Vector3(0.01, 0.70, -0.06), Vector3(0.78, 1.16, 0.70), "161410")
    box(Vector3(0.00, 0.11, 0.16), Vector3(0.88, 0.08, 0.40), "6A6458")
    var k: int = 0
    while k < 9:
        var t0: float = PI * float(k) / 9.0
        var t1: float = PI * float(k + 1) / 9.0
        var r: float = 0.50
        var p0: Vector3 = Vector3(-cos(t0) * r, 1.02 + sin(t0) * r, 0.47)
        var p1: Vector3 = Vector3(-cos(t1) * r, 1.02 + sin(t1) * r, 0.47)
        beam(p0, p1, 0.15, stone_hex(50 + k))
        k += 1
    box(Vector3(0.00, 1.54, 0.47), Vector3(0.22, 0.16, 0.18), "9A9280")
    box(Vector3(-0.58, 1.50, 0.50), Vector3(0.16, 0.05, 0.08), moss_hex(1))
    box(Vector3(0.00, 1.62, -0.08), Vector3(2.38, 0.12, 1.30), "7C7668")
    box(Vector3(0.03, 1.74, -0.10), Vector3(2.12, 0.12, 1.14), "8A8373")
    box(Vector3(-0.02, 1.86, -0.09), Vector3(1.84, 0.12, 0.98), "736C60")
    box(Vector3(0.04, 1.98, -0.08), Vector3(1.42, 0.10, 0.78), "948C7C")
    box(Vector3(0.02, 2.06, -0.07), Vector3(0.78, 0.08, 0.46), "8A8373")
    box(Vector3(-0.08, 2.10, -0.05), Vector3(0.46, 0.04, 0.28), moss_hex(2))
    box(Vector3(0.28, 1.80, 0.22), Vector3(0.34, 0.03, 0.22), moss_hex(4))
    box(Vector3(-0.02, 0.24, 0.84), Vector3(1.22, 0.36, 0.48), "7A7466")
    box(Vector3(-0.02, 0.26, 0.84), Vector3(1.02, 0.28, 0.30), "2A2822")
    box(Vector3(-0.02, 0.30, 0.84), Vector3(0.98, 0.04, 0.26), "3E5C64")
    box(Vector3(-0.02, 0.44, 0.84), Vector3(1.24, 0.06, 0.50), "8A8373")
    box(Vector3(0.24, 0.45, 0.84), Vector3(0.34, 0.03, 0.20), moss_hex(4))
    rod(Vector3(0.04, 0.78, 0.50), Vector3(0.04, 0.76, 0.78), 0.032, "8A4E2A", 8)
    rod(Vector3(0.04, 0.76, 0.70), Vector3(0.04, 0.76, 0.80), 0.038, "5A6A48", 8)
    cone(Vector3(0.04, 0.74, 0.80), Vector3(0.04, 0.70, 0.82), 0.030, 0.022, "6B4A28", 7)
    rod(Vector3(0.04, 0.70, 0.81), Vector3(0.05, 0.34, 0.82), 0.014, "4A6E76", 6)
    box(Vector3(0.04, 0.32, 0.80), Vector3(0.16, 0.03, 0.12), "4A6A72")
    box(Vector3(0.62, 0.30, 0.40), Vector3(0.12, 0.22, 0.05), "5A6A48")
    box(Vector3(-0.92, 0.10, 0.62), Vector3(0.42, 0.10, 0.36), "7C7668")
    box(Vector3(-0.98, 0.20, 0.78), Vector3(0.40, 0.10, 0.34), "8A8373")
    box(Vector3(-1.04, 0.30, 0.94), Vector3(0.38, 0.10, 0.32), "736C60")
    box(Vector3(-0.96, 0.22, 0.80), Vector3(0.22, 0.03, 0.18), moss_hex(0))
    box(Vector3(-0.68, 0.06, 0.98), Vector3(0.55, 0.06, 0.40), "6E685C")
    box(Vector3(0.56, 0.06, 1.00), Vector3(0.62, 0.06, 0.36), "7A7466")
    box(Vector3(0.90, 0.08, 0.70), Vector3(0.28, 0.08, 0.22), "6A6458")
    rod(Vector3(0.40, 0.47, 0.98), Vector3(0.40, 0.58, 0.98), 0.046, "3A5C68", 8)
    rod(Vector3(0.40, 0.565, 0.98), Vector3(0.40, 0.595, 0.98), 0.050, "C4BCA4", 8)
    beam(Vector3(-0.38, 0.47, 0.72), Vector3(-0.12, 0.88, 0.54), 0.030, "5A3824")
    cone(Vector3(-0.14, 0.86, 0.55), Vector3(-0.08, 0.92, 0.52), 0.038, 0.022, "4A3020", 7)
    rod(Vector3(0.52, 0.94, 0.51), Vector3(0.52, 0.80, 0.51), 0.014, "8A7040", 6)
    box(Vector3(0.52, 0.76, 0.51), Vector3(0.08, 0.06, 0.04), "6B5A32")
    cone(Vector3(-1.08, 0.08, 0.28), Vector3(-1.16, 0.36, 0.34), 0.05, 0.022, "3E5A30", 6)
    cone(Vector3(-1.02, 0.08, 0.22), Vector3(-0.94, 0.30, 0.18), 0.04, 0.020, "4A6836", 6)
    cone(Vector3(1.10, 0.08, 0.18), Vector3(1.18, 0.32, 0.24), 0.045, 0.020, "3C582C", 6)
    box(Vector3(0.72, 0.08, -0.18), Vector3(0.22, 0.08, 0.16), "736C60")
