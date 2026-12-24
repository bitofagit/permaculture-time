extends "res://render_3d/joinery.gd"

func tone_at(palette: Array[String], i: int) -> String:
    return palette[i % palette.size()]

func bark_palette() -> Array[String]:
    return ["3A2A1C", "4A3424", "2C2118", "5C4030", "433224", "34261A"]

func moss_palette() -> Array[String]:
    return ["3D5A2A", "4A6B32", "2F4A22", "5C7A3A", "456338", "355028"]

func leaf_palette() -> Array[String]:
    return ["6B4A28", "8B5E32", "4A3820", "7A5A30", "5C4224", "946838"]

func honey_palette() -> Array[String]:
    return ["B87333", "C4843C", "A8682C", "D09448", "9A5C28", "C07838"]

func ring_palette() -> Array[String]:
    return ["C4A06A", "B08950", "D4B888", "A67C48", "E0C898"]

func bracket_palette() -> Array[String]:
    return ["8B5A3A", "A07048", "C4A070", "7A4E32", "B88858"]

func litter_leaf(px: float, pz: float, i: int) -> void:
    var hx: float = 0.08 + float(i % 3) * 0.018
    var hz: float = 0.05 + float(i % 4) * 0.012
    box(Vector3(px, 0.014, pz), Vector3(hx, 0.024, hz), tone_at(leaf_palette(), i))

func mushroom(px: float, pz: float, stem_h: float, cap_r: float, lean: float, i: int) -> void:
    var base: Vector3 = Vector3(px, 0.022, pz)
    var neck: Vector3 = Vector3(px + lean, stem_h, pz + lean * 0.35)
    rod(base, neck, 0.016 + float(i % 3) * 0.003, "E8DCC8", 6)
    cone(neck + Vector3(0.0, -0.014, 0.0), neck + Vector3(lean * 0.15, 0.01, 0.0), cap_r * 0.84, 0.022, "F0E4D0", 7)
    cone(neck, neck + Vector3(lean * 0.3, 0.058 + float(i % 2) * 0.012, lean * 0.12), cap_r, cap_r * 0.3, tone_at(honey_palette(), i), 7)
    box(Vector3(px + lean + 0.02, stem_h + 0.04, pz + 0.008), Vector3(0.024, 0.022, 0.024), "8A4E22")
    box(Vector3(px + lean - 0.018, stem_h + 0.032, pz - 0.014), Vector3(0.022, 0.022, 0.022), "6E3E1C")

func bracket(px: float, py: float, pz: float, reach: float, i: int) -> void:
    var root: Vector3 = Vector3(px, py, pz)
    var lip: Vector3 = Vector3(px + 0.018, py - 0.028, pz + reach)
    cone(root, lip, 0.058, reach * 0.58, tone_at(bracket_palette(), i), 7)
    cone(lip, lip + Vector3(0.0, -0.014, 0.022), reach * 0.52, reach * 0.24, "D8C4A0", 7)

func build() -> void:
    var bark: Array[String] = bark_palette()
    var moss: Array[String] = moss_palette()
    for i: int in range(18):
        var lx: float = -1.18 + float(i % 9) * 0.28
        var lz: float = 0.34 + float(i / 9) * 0.24 + float(i % 3) * 0.035
        litter_leaf(lx, lz, i)
    for i: int in range(10):
        litter_leaf(-0.95 + float(i) * 0.21, -0.34 - float(i % 2) * 0.07, i + 4)
    for i: int in range(8):
        litter_leaf(-0.55 + float(i) * 0.16, 0.52 + float(i % 2) * 0.08, i + 2)
    for s: int in range(7):
        var t0: float = float(s) / 7.0
        var t1: float = float(s + 1) / 7.0
        var x0: float = -1.22 + t0 * 2.42
        var x1: float = -1.22 + t1 * 2.42
        var y0: float = 0.26 - 0.028 * sin(t0 * 3.14)
        var y1: float = 0.26 - 0.028 * sin(t1 * 3.14)
        var z0: float = 0.045 * sin(t0 * 2.2)
        var z1: float = 0.045 * sin(t1 * 2.2)
        var r0: float = 0.248 - t0 * 0.038
        var r1: float = 0.248 - t1 * 0.038
        cone(Vector3(x0, y0, z0), Vector3(x1, y1, z1), r0, r1, tone_at(bark, s), 8)
        beam(Vector3(x0, y0 + r0 * 0.58, z0), Vector3(x1, y1 + r1 * 0.58, z1), 0.048, tone_at(bark, s + 2))
        beam(Vector3(x0, y0 + 0.02, z0 + r0 * 0.74), Vector3(x1, y1 + 0.02, z1 + r1 * 0.74), 0.042, tone_at(bark, s + 1))
        beam(Vector3(x0, y0 + 0.01, z0 - r0 * 0.74), Vector3(x1, y1 + 0.01, z1 - r1 * 0.74), 0.04, tone_at(bark, s + 3))
        beam(Vector3(x0, y0 - r0 * 0.42, z0 + r0 * 0.28), Vector3(x1, y1 - r1 * 0.42, z1 + r1 * 0.28), 0.036, tone_at(bark, s + 4))
    rod(Vector3(-1.28, 0.26, 0.0), Vector3(-1.18, 0.26, 0.0), 0.236, "2C2118", 8)
    for k: int in range(5):
        var rk: float = 0.198 - float(k) * 0.032
        var xk: float = 1.205 + float(k) * 0.014
        rod(Vector3(xk, 0.228, -0.028), Vector3(xk + 0.022, 0.228, -0.028), rk, tone_at(ring_palette(), k), 8)
    rod(Vector3(0.24, 0.43, -0.02), Vector3(0.5, 0.8, -0.3), 0.058, "3A2A1C", 7)
    rod(Vector3(0.5, 0.8, -0.3), Vector3(0.64, 0.94, -0.22), 0.044, "4A3424", 7)
    cone(Vector3(0.64, 0.94, -0.22), Vector3(0.72, 1.02, -0.17), 0.042, 0.02, "C4A06A", 7)
    beam(Vector3(-0.18, 0.48, 0.02), Vector3(0.12, 0.46, 0.04), 0.03, "2C2118")
    for m: int in range(10):
        var mx: float = -1.02 + float(m) * 0.23
        var my: float = 0.505 + float(m % 2) * 0.018
        box(Vector3(mx, my, 0.01 + float(m % 3) * 0.028), Vector3(0.17, 0.052, 0.13), tone_at(moss, m))
    box(Vector3(-0.42, 0.37, 0.19), Vector3(0.24, 0.058, 0.11), "4A6B32")
    box(Vector3(0.58, 0.35, -0.17), Vector3(0.2, 0.054, 0.12), "3D5A2A")
    box(Vector3(-0.78, 0.33, -0.16), Vector3(0.16, 0.05, 0.1), "456338")
    box(Vector3(0.08, 0.31, 0.2), Vector3(0.14, 0.048, 0.09), "2F4A22")
    for b: int in range(7):
        bracket(0.12 + float(b) * 0.145, 0.39 - float(b) * 0.036, 0.23, 0.11 + float(b % 3) * 0.018, b)
    for i: int in range(9):
        var px: float = -0.2 + float(i % 5) * 0.092 + float(i / 5) * 0.038
        var pz: float = 0.62 + float(i / 5) * 0.17 + float(i % 3) * 0.048
        var stem_h: float = 0.082 + float(i % 4) * 0.016
        var cap_r: float = 0.044 + float(i % 3) * 0.008
        var lean: float = -0.012 + float(i % 5) * 0.006
        mushroom(px, pz, stem_h, cap_r, lean, i)
    box(Vector3(-1.08, 0.032, 0.2), Vector3(0.09, 0.052, 0.07), "5A5348")
    box(Vector3(0.94, 0.028, 0.44), Vector3(0.08, 0.046, 0.065), "4E4840")
    box(Vector3(0.36, 0.026, -0.42), Vector3(0.07, 0.042, 0.06), "534C44")
