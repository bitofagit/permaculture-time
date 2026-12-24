extends "res://render_3d/joinery.gd"

func wood(i: int) -> String:
    var pal: PackedStringArray = PackedStringArray(["5C3A21", "6B4423", "4A2F1A", "7A4E2D", "54361C", "734828", "62401E", "4E341C"])
    return pal[i % pal.size()]

var frame_only:=false

func build() -> void:
    var xs: PackedFloat32Array = PackedFloat32Array([-1.14, -1.14, 0.0, 0.0, 1.14, 1.14])
    var zs: PackedFloat32Array = PackedFloat32Array([-0.50, 0.50, -0.50, 0.50, -0.50, 0.50])
    var hs: PackedFloat32Array = PackedFloat32Array([1.40, 1.36, 1.38, 1.34, 1.32, 1.28])
    for i: int in range(6):
        var x: float = xs[i]
        var z: float = zs[i]
        var h: float = hs[i]
        box(Vector3(x, 0.05, z), Vector3(0.24, 0.10, 0.24), "8C867A")
        box(Vector3(x - 0.04, 0.12, z + 0.03), Vector3(0.09, 0.04, 0.07), "6E685C")
        box(Vector3(x, 0.10 + h * 0.5, z), Vector3(0.12, h, 0.12), wood(i))
        box(Vector3(x, 0.125 + h, z), Vector3(0.15, 0.05, 0.15), wood(i + 3))
        box(Vector3(x + 0.05, 0.30 + float(i % 3) * 0.04, z + 0.055), Vector3(0.04, 0.08, 0.04), "4A5C34")
    beam(Vector3(-1.14, 1.22, -0.50), Vector3(1.14, 1.16, -0.50), 0.06, wood(2))
    beam(Vector3(-1.14, 0.34, -0.50), Vector3(0.0, 1.12, -0.50), 0.05, wood(5))
    beam(Vector3(1.14, 0.32, -0.50), Vector3(0.0, 1.08, -0.50), 0.05, wood(1))
    for row: int in range(7):
        var y: float = 0.19 + float(row) * 0.14
        box(Vector3(-1.208, y, 0.0), Vector3(0.046, 0.05, 0.96), wood(row))
        box(Vector3(1.208, y - 0.018, 0.01), Vector3(0.046, 0.05, 0.94), wood(row + 2))
        box(Vector3(0.0, y + 0.012, 0.0), Vector3(0.046, 0.05, 0.90), wood(row + 4))
        box(Vector3(-0.57, y, -0.548), Vector3(1.02, 0.05, 0.046), wood(row + 1))
        box(Vector3(0.57, y - 0.01, -0.548), Vector3(1.00, 0.05, 0.046), wood(row + 3))
        if row < 3:
            box(Vector3(-0.57, y, 0.548), Vector3(1.02, 0.05, 0.046), wood(row + 5))
            box(Vector3(0.57, y - 0.008, 0.548), Vector3(1.00, 0.05, 0.046), wood(row))
        box(Vector3(-1.20, y, -0.46), Vector3(0.03, 0.03, 0.03), "8C7542")
        box(Vector3(1.20, y, 0.46), Vector3(0.03, 0.03, 0.03), "7A6840")
        box(Vector3(-0.52, y, -0.56), Vector3(0.03, 0.03, 0.03), "8C7542")
        box(Vector3(0.52, y, -0.56), Vector3(0.03, 0.03, 0.03), "9A8450")
    box(Vector3(-0.57, 0.52, 0.57), Vector3(0.10, 0.06, 0.03), "2F5A48")
    box(Vector3(0.57, 0.50, 0.57), Vector3(0.10, 0.06, 0.03), "2A5242")
    if frame_only:
        for n:int in 8:
            box(Vector3(0,.058,n*.121-.424),Vector3(2.24,.066,.11),wood(n))
        return
    for layer: int in range(6):
        var t: float = float(layer)
        var yL: float = 0.12 + t * 0.15
        var yR: float = 0.11 + t * 0.10
        var dL: float = 0.84 - t * 0.06
        var dR: float = 0.80 - t * 0.05
        var zL: float = -0.04 - t * 0.035
        var zR: float = -0.02 - t * 0.03
        var left_hex: String = "2A2218"
        var right_hex: String = "1E1812"
        if layer == 1:
            left_hex = "3A2C1C"
            right_hex = "2A2218"
        elif layer == 2:
            left_hex = "6B4423"
            right_hex = "3A2E22"
        elif layer == 3:
            left_hex = "3D6B2A"
            right_hex = "4A3A28"
        elif layer == 4:
            left_hex = "C4A85A"
            right_hex = "3A3228"
        elif layer == 5:
            left_hex = "4A7A32"
            right_hex = "2A241C"
        box(Vector3(-0.57, yL, zL), Vector3(0.94, 0.16, dL), left_hex)
        if layer < 5:
            box(Vector3(0.57, yR, zR), Vector3(0.92, 0.12, dR), right_hex)
    box(Vector3(-0.78, 0.42, 0.28), Vector3(0.28, 0.10, 0.18), "5A8A3A")
    box(Vector3(-0.40, 0.58, 0.22), Vector3(0.22, 0.08, 0.16), "C4A85A")
    box(Vector3(0.72, 0.28, 0.24), Vector3(0.26, 0.08, 0.16), "3A2E22")
    for k: int in range(8):
        var ox: float = -0.90 + float(k) * 0.09
        var oz: float = 0.16 + float(k % 3) * 0.05
        box(Vector3(ox, 0.98 + float(k % 2) * 0.03, oz), Vector3(0.08, 0.05, 0.07), "3F742C")
        box(Vector3(ox + 0.04, 1.02, oz - 0.10), Vector3(0.18, 0.03, 0.04), "C8AE62")
        cone(Vector3(0.30 + float(k) * 0.07, 0.52, -0.10 + float(k % 4) * 0.05), Vector3(0.32 + float(k) * 0.07, 0.62, -0.08), 0.06, 0.03, "3A2E22", 7)
    for n: int in range(5):
        var lx: float = -0.86 + float(n) * 0.14
        tri(Vector3(lx, 1.00, 0.22), Vector3(lx + 0.10, 1.04, 0.18), Vector3(lx + 0.04, 0.98, 0.30), "8B5A2B")
        tri(Vector3(0.40 + float(n) * 0.10, 0.56, 0.16), Vector3(0.48 + float(n) * 0.10, 0.60, 0.12), Vector3(0.44 + float(n) * 0.10, 0.54, 0.24), "6B4423")
    rod(Vector3(-0.90, 0.05, 0.74), Vector3(-1.24, 1.26, 0.38), 0.02, "6B4423", 7)
    rod(Vector3(-1.20, 1.10, 0.44), Vector3(-1.26, 1.28, 0.36), 0.024, "2F5A48", 7)
    box(Vector3(-0.92, 0.12, 0.72), Vector3(0.12, 0.04, 0.05), "8C7542")
    rod(Vector3(-0.96, 0.10, 0.74), Vector3(-0.98, 0.04, 0.82), 0.012, "9A8450", 6)
    rod(Vector3(-0.92, 0.10, 0.73), Vector3(-0.93, 0.04, 0.82), 0.012, "8C7542", 6)
    rod(Vector3(-0.88, 0.10, 0.72), Vector3(-0.88, 0.04, 0.81), 0.012, "9A8450", 6)
    rod(Vector3(-0.84, 0.10, 0.71), Vector3(-0.83, 0.04, 0.80), 0.012, "8C7542", 6)
    box(Vector3(-1.02, 0.04, 0.62), Vector3(0.16, 0.06, 0.12), "7A7468")
    box(Vector3(0.92, 0.04, -0.28), Vector3(0.14, 0.06, 0.10), "8C867A")
    box(Vector3(-0.20, 0.03, 0.62), Vector3(0.10, 0.05, 0.08), "4A5C34")
