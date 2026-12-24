extends "res://render_3d/joinery.gd"

func build()->void:
    var ochre: Array[String] = ["C4A06A", "B8956A", "D4B07A", "A67C52", "C9A36E", "BE9860", "B08858"]
    var lime: Array[String] = ["E8E0D0", "F0E8D8", "DDD4C4", "E4DCC8"]
    var turf: Array[String] = ["4A6B3A", "3D5C32", "5A7A42", "456838", "527440"]
    var bloom: Array[String] = ["7A9A4A", "6B8A3E", "8B9A42", "A07048", "C45A4A", "5A8A3A"]
    var stone: Array[String] = ["8A8478", "7A756C", "9A9488", "6A655C", "847E72"]
    var moss: Array[String] = ["4A6A38", "3D5A30", "567844"]
    var walnut: Array[String] = ["5C3A22", "6B4428", "4A2E1A", "734C2C"]
    var brass: Array[String] = ["B08A3A", "8A7040", "6A5A38", "9A7A42"]
    var straw: Array[String] = ["D4C48A", "C4B070", "E0D09A"]
    box(Vector3(0.0, 0.07, -0.02), Vector3(3.42, 0.14, 2.42), "6E6A62")
    box(Vector3(0.02, 0.15, 0.02), Vector3(2.48, 0.04, 1.68), "8A7048")
    for i: int in range(16):
        var side: int = i % 4
        var k: int = i / 4
        var px: float = 0.0
        var pz: float = 0.0
        if side == 0:
            px = -1.52 + float(k) * 1.00
            pz = -1.26
        elif side == 1:
            px = 1.68
            pz = -0.82 + float(k) * 0.60
        elif side == 2:
            px = 1.44 - float(k) * 1.00
            pz = 1.18
        else:
            px = -1.70
            pz = 0.74 - float(k) * 0.60
        var sw: float = 0.42 + float(i % 3) * 0.05
        var sh: float = 0.16 + float(i % 2) * 0.04
        box(Vector3(px, sh * 0.5, pz), Vector3(sw, sh, 0.28 + float(i % 2) * 0.04), stone[i % 5])
        if i % 3 == 0:
            box(Vector3(px + 0.04, sh + 0.02, pz), Vector3(0.18, 0.05, 0.16), moss[i % 3])
    box(Vector3(0.0, 1.22, -1.14), Vector3(3.16, 2.12, 0.44), ochre[0])
    box(Vector3(-1.58, 1.22, -0.08), Vector3(0.44, 2.12, 2.22), ochre[2])
    box(Vector3(1.60, 1.20, -0.10), Vector3(0.44, 2.08, 2.16), ochre[1])
    box(Vector3(-1.14, 1.18, 1.08), Vector3(0.90, 2.04, 0.40), ochre[3])
    box(Vector3(1.18, 1.16, 1.06), Vector3(0.86, 2.00, 0.40), ochre[4])
    for i: int in range(18):
        var face: int = i % 3
        var u: float = float(i / 3) * 0.46 - 1.12
        var v: float = 0.42 + float(i % 5) * 0.36
        var bump: float = 0.06 + float(i % 3) * 0.02
        if face == 0:
            box(Vector3(u, v, -1.38 - bump * 0.3), Vector3(0.38, 0.28, 0.10 + bump), ochre[(i + 2) % 7])
        elif face == 1:
            box(Vector3(-1.82 - bump * 0.2, v, u * 0.7), Vector3(0.10 + bump, 0.26, 0.36), ochre[(i + 1) % 7])
        else:
            box(Vector3(1.84 + bump * 0.2, v + 0.04, u * 0.65), Vector3(0.10 + bump, 0.24, 0.34), ochre[(i + 3) % 7])
    box(Vector3(-0.70, 1.35, -1.39), Vector3(0.85, 0.72, 0.05), lime[0])
    box(Vector3(0.86, 0.95, -1.39), Vector3(0.62, 0.55, 0.05), lime[1])
    box(Vector3(-1.84, 1.55, 0.20), Vector3(0.05, 0.68, 0.70), lime[2])
    box(Vector3(1.86, 0.88, -0.32), Vector3(0.05, 0.50, 0.58), lime[3])
    box(Vector3(-0.32, 1.70, -0.90), Vector3(0.70, 0.48, 0.05), lime[1])
    box(Vector3(0.52, 1.15, -0.90), Vector3(0.52, 0.40, 0.05), lime[0])
    box(Vector3(-1.14, 1.42, 1.30), Vector3(0.48, 0.44, 0.05), lime[2])
    box(Vector3(1.16, 0.92, 1.28), Vector3(0.42, 0.38, 0.05), lime[3])
    for i: int in range(7):
        var sx: float = -1.18 + float(i) * 0.38
        var sy: float = 0.55 + float(i % 3) * 0.40
        beam(Vector3(sx, sy, -1.38), Vector3(sx + 0.08, sy + 0.07, -1.45), 0.03, straw[i % 3])
    for i: int in range(5):
        var gy: float = 2.28 + float(i) * 0.12
        var gw: float = 3.04 - float(i) * 0.50
        box(Vector3(0.0, gy, -1.14), Vector3(gw, 0.13, 0.40), ochre[i % 7])
        box(Vector3(0.0, gy, 1.04), Vector3(gw - 0.14, 0.13, 0.36), ochre[(i + 2) % 7])
    tri(Vector3(-1.52, 2.26, -1.36), Vector3(1.52, 2.26, -1.36), Vector3(0.0, 2.94, -1.36), ochre[5])
    tri(Vector3(-1.48, 2.26, 1.24), Vector3(1.48, 2.26, 1.24), Vector3(0.0, 2.94, 1.24), ochre[6])
    beam(Vector3(-1.12, 2.22, 1.14), Vector3(-1.12, 0.18, 1.14), 0.14, walnut[0])
    beam(Vector3(1.14, 2.22, 1.12), Vector3(1.14, 0.18, 1.12), 0.14, walnut[1])
    beam(Vector3(-1.24, 2.24, 1.16), Vector3(1.26, 2.26, 1.14), 0.12, walnut[2])
    beam(Vector3(0.0, 2.92, -1.42), Vector3(0.0, 2.94, 1.44), 0.12, walnut[0])
    for i: int in range(15):
        var z: float = -1.40 + float(i) * 0.20
        beam(Vector3(0.0, 2.92, z), Vector3(-1.92, 2.36, z + 0.02), 0.22, turf[i % 5])
        beam(Vector3(0.0, 2.92, z + 0.03), Vector3(1.90, 2.34, z), 0.22, turf[(i + 2) % 5])
    beam(Vector3(-1.94, 2.34, -1.42), Vector3(-1.92, 2.36, 1.44), 0.08, walnut[1])
    beam(Vector3(1.92, 2.32, -1.40), Vector3(1.94, 2.34, 1.42), 0.08, walnut[2])
    box(Vector3(0.02, 3.00, -0.04), Vector3(0.28, 0.08, 2.55), turf[1])
    for i: int in range(16):
        var side_s: float = -1.0 if i < 8 else 1.0
        var t: float = 0.22 + float(i % 8) * 0.20
        var rx: float = side_s * t * 1.55
        var ry: float = 2.94 - absf(rx) / 1.92 * 0.56 + 0.12
        var rz: float = -1.18 + float((i * 3) % 8) * 0.32
        var rh: float = 0.08 + float(i % 3) * 0.02
        cone(Vector3(rx, ry, rz), Vector3(rx + side_s * 0.02, ry + rh, rz + 0.01), 0.07, 0.0, bloom[i % 6], 6)
    box(Vector3(0.04, 0.48, -0.70), Vector3(1.82, 0.08, 0.38), walnut[0])
    box(Vector3(0.02, 0.78, -0.90), Vector3(1.78, 0.42, 0.07), walnut[1])
    beam(Vector3(-0.80, 0.46, -0.56), Vector3(-0.80, 0.18, -0.56), 0.07, walnut[2])
    beam(Vector3(0.84, 0.46, -0.54), Vector3(0.84, 0.18, -0.54), 0.07, walnut[3])
    beam(Vector3(-0.78, 0.46, -0.84), Vector3(-0.78, 0.18, -0.84), 0.07, walnut[0])
    beam(Vector3(0.82, 0.46, -0.86), Vector3(0.82, 0.18, -0.86), 0.07, walnut[1])
    box(Vector3(-0.40, 0.56, -0.66), Vector3(0.12, 0.08, 0.12), "E8D8C0")
    rod(Vector3(-0.40, 0.60, -0.66), Vector3(-0.40, 0.64, -0.66), 0.055, "3A5A7A", 6)
    box(Vector3(0.48, 0.55, -0.64), Vector3(0.22, 0.06, 0.16), "C45A4A")
    beam(Vector3(1.02, 0.18, 0.70), Vector3(1.10, 1.35, 0.52), 0.035, walnut[2])
    box(Vector3(-0.55, 0.22, 0.42), Vector3(0.28, 0.14, 0.22), walnut[3])
    box(Vector3(2.18, 0.05, 0.88), Vector3(0.72, 0.10, 0.72), stone[2])
    var chain_x: float = 1.98
    var chain_z: float = 0.88
    for i: int in range(11):
        var cy: float = 2.28 - float(i) * 0.175
        cone(Vector3(chain_x, cy, chain_z), Vector3(chain_x + 0.01, cy - 0.07, chain_z), 0.048, 0.030, brass[i % 4], 6)
        if i < 10:
            rod(Vector3(chain_x, cy - 0.07, chain_z), Vector3(chain_x, cy - 0.175, chain_z), 0.016, brass[(i + 1) % 4], 5)
    cone(Vector3(2.18, 0.08, 0.88), Vector3(2.18, 0.50, 0.88), 0.30, 0.34, walnut[0], 8)
    cone(Vector3(2.18, 0.44, 0.88), Vector3(2.18, 0.48, 0.88), 0.30, 0.30, "3A4A52", 8)
    for h: int in range(2):
        var hy: float = 0.18 + float(h) * 0.20
        for s: int in range(6):
            var a0: float = float(s) * 1.0472
            var a1: float = float(s + 1) * 1.0472
            var rr: float = 0.33 + float(h) * 0.01
            rod(Vector3(2.18 + cos(a0) * rr, hy, 0.88 + sin(a0) * rr), Vector3(2.18 + cos(a1) * rr, hy, 0.88 + sin(a1) * rr), 0.018, "4A4540", 5)
    box(Vector3(-1.32, 0.22, 0.92), Vector3(0.22, 0.10, 0.16), moss[1])
    cone(Vector3(-0.92, 0.16, 1.02), Vector3(-0.90, 0.28, 1.04), 0.08, 0.0, bloom[0], 6)
    box(Vector3(1.28, 0.20, -0.95), Vector3(0.16, 0.08, 0.14), moss[0])
