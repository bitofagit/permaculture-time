extends "res://render_3d/joinery.gd"

func build() -> void:
    _foot()
    _left_tor()
    _right_tor()
    _cleft()
    _slant_beds()
    _wind_carve()
    _lichen_patches()
    _cup_forms()
    _grass_clumps()
    _moss_and_tales()

func _foot() -> void:
    box(Vector3(-0.32, 0.16, 0.04), Vector3(3.62, 0.32, 2.62), "6E5E4C")
    box(Vector3(-0.92, 0.22, -0.38), Vector3(1.52, 0.28, 1.18), "7A6A58")
    box(Vector3(1.28, 0.18, 0.46), Vector3(1.28, 0.24, 1.08), "8C7A64")
    box(Vector3(0.12, 0.12, 1.18), Vector3(1.12, 0.18, 0.74), "9A8870")
    box(Vector3(-1.62, 0.14, 0.58), Vector3(0.74, 0.22, 0.62), "A89880")
    box(Vector3(1.72, 0.11, -0.72), Vector3(0.58, 0.16, 0.52), "7A6A58")
    beam(Vector3(-1.85, 0.10, -0.15), Vector3(-1.22, 0.18, 0.42), 0.22, "8C7A64")
    beam(Vector3(1.55, 0.09, 0.95), Vector3(2.05, 0.14, 0.48), 0.18, "9A8870")

func _left_tor() -> void:
    box(Vector3(-0.58, 0.64, -0.04), Vector3(1.82, 0.76, 1.78), "8C7A64")
    box(Vector3(-0.66, 1.30, -0.10), Vector3(1.62, 0.70, 1.62), "9A8870")
    box(Vector3(-0.52, 1.94, 0.00), Vector3(1.42, 0.68, 1.48), "7A6A58")
    box(Vector3(-0.62, 2.54, -0.08), Vector3(1.22, 0.60, 1.28), "A89880")
    box(Vector3(-0.55, 3.01, -0.02), Vector3(0.92, 0.34, 0.98), "C4B49A")
    box(Vector3(-0.78, 0.88, 0.62), Vector3(0.72, 0.38, 0.42), "B8A888")
    box(Vector3(-1.18, 1.52, -0.62), Vector3(0.48, 0.36, 0.52), "6E5E4C")
    box(Vector3(-0.28, 2.18, 0.52), Vector3(0.42, 0.32, 0.38), "9A8870")

func _right_tor() -> void:
    box(Vector3(1.18, 0.58, 0.10), Vector3(1.12, 0.68, 1.48), "7A6A58")
    box(Vector3(1.22, 1.22, 0.04), Vector3(0.98, 0.64, 1.32), "8C7A64")
    box(Vector3(1.12, 1.82, 0.08), Vector3(0.88, 0.60, 1.18), "9A8870")
    box(Vector3(1.18, 2.28, 0.02), Vector3(0.72, 0.46, 0.92), "A89880")
    box(Vector3(1.42, 0.92, 0.62), Vector3(0.48, 0.34, 0.42), "B8A888")
    box(Vector3(1.48, 1.58, -0.48), Vector3(0.38, 0.32, 0.46), "6E5E4C")
    box(Vector3(0.92, 2.08, 0.42), Vector3(0.32, 0.28, 0.36), "C4B49A")

func _cleft() -> void:
    box(Vector3(0.47, 1.18, -0.06), Vector3(0.12, 1.82, 0.88), "4A4038")
    box(Vector3(0.48, 0.52, 0.18), Vector3(0.14, 0.42, 0.62), "3E342C")
    box(Vector3(0.46, 2.02, -0.22), Vector3(0.10, 0.55, 0.48), "4A4038")
    beam(Vector3(0.38, 0.42, 0.55), Vector3(0.58, 1.05, 0.62), 0.10, "5A4A3C")
    tri(Vector3(0.34, 1.42, 0.38), Vector3(0.52, 1.68, 0.42), Vector3(0.40, 1.88, 0.28), "6E5E4C")
    tri(Vector3(0.58, 1.38, 0.32), Vector3(0.62, 1.72, 0.22), Vector3(0.54, 1.92, 0.36), "5A4A3C")

func _slant_beds() -> void:
    var ys: Array[float] = [1.00, 1.64, 2.26, 2.82]
    var hexes: Array[String] = ["B8A888", "A89880", "C4B49A", "B0A090"]
    for i: int in range(4):
        var y0: float = ys[i]
        var y1: float = y0 - 0.16
        var z0: float = -0.64 + float(i) * 0.05
        beam(Vector3(-1.32, y0, z0), Vector3(0.10, y1, z0 + 0.98), 0.11, hexes[i])
        beam(Vector3(-1.18, y0 + 0.05, z0 + 0.24), Vector3(0.04, y1 + 0.04, z0 + 1.14), 0.09, "9A8870")
    var rys: Array[float] = [0.90, 1.52, 2.10]
    for j: int in range(3):
        var ry0: float = rys[j]
        var ry1: float = ry0 - 0.12
        beam(Vector3(0.72, ry0, -0.52), Vector3(1.62, ry1, 0.58), 0.10, "B8A888")
        beam(Vector3(0.78, ry0 + 0.04, -0.18), Vector3(1.58, ry1 + 0.03, 0.72), 0.08, "A89880")
    beam(Vector3(-0.98, 3.16, -0.42), Vector3(-0.12, 3.04, 0.38), 0.10, "C4B49A")
    beam(Vector3(0.86, 2.50, -0.38), Vector3(1.50, 2.40, 0.36), 0.09, "B0A090")

func _wind_carve() -> void:
    box(Vector3(-1.46, 1.12, 0.24), Vector3(0.36, 0.44, 0.58), "9A8870")
    box(Vector3(-1.32, 1.78, -0.38), Vector3(0.34, 0.38, 0.50), "7A6A58")
    box(Vector3(-1.22, 2.42, 0.18), Vector3(0.30, 0.34, 0.46), "A89880")
    box(Vector3(-1.08, 2.88, -0.22), Vector3(0.28, 0.26, 0.40), "C4B49A")
    cone(Vector3(-1.38, 0.72, -0.55), Vector3(-1.18, 1.08, -0.42), 0.16, 0.10, "8C7A64", 7)
    cone(Vector3(-1.28, 2.05, 0.48), Vector3(-1.08, 2.38, 0.38), 0.14, 0.08, "9A8870", 7)
    beam(Vector3(-1.52, 0.48, 0.08), Vector3(-1.18, 0.92, 0.22), 0.16, "6E5E4C")
    box(Vector3(1.68, 1.08, 0.28), Vector3(0.28, 0.36, 0.48), "8C7A64")
    box(Vector3(1.62, 1.72, -0.32), Vector3(0.26, 0.32, 0.42), "7A6A58")
    tri(Vector3(-1.22, 2.62, 0.42), Vector3(-0.92, 2.78, 0.48), Vector3(-1.08, 2.96, 0.32), "B8A888")
    tri(Vector3(1.52, 2.18, 0.38), Vector3(1.38, 2.42, 0.28), Vector3(1.58, 2.36, 0.18), "A89880")

func _lichen_patches() -> void:
    var cols: Array[String] = ["D4621C", "8E8E78", "6A7A3C", "E07828", "A0A08A", "7A8A48", "C45414", "9A9A88"]
    for i: int in range(10):
        var u: float = float(i)
        var px: float = -0.88 + fmod(u * 0.19, 0.62)
        var pz: float = -0.38 + fmod(u * 0.15, 0.68)
        var hex: String = cols[i % 8]
        var rad: float = 0.08 + fmod(u, 3.0) * 0.025
        rod(Vector3(px, 3.185, pz), Vector3(px, 3.215, pz), rad, hex, 7)
    for k: int in range(8):
        var v: float = float(k)
        var rx: float = 0.92 + fmod(v * 0.16, 0.48)
        var rz: float = -0.28 + fmod(v * 0.13, 0.52)
        var rhex: String = cols[(k + 2) % 8]
        rod(Vector3(rx, 2.515, rz), Vector3(rx, 2.545, rz), 0.075 + fmod(v, 3.0) * 0.02, rhex, 7)
    for m: int in range(6):
        var w: float = float(m)
        var fx: float = -1.05 + fmod(w * 0.22, 0.85)
        var fy: float = 1.12 + fmod(w * 0.18, 0.42)
        var fhex: String = cols[(m + 1) % 8]
        rod(Vector3(fx, fy, 0.86), Vector3(fx, fy, 0.89), 0.07 + fmod(w, 2.0) * 0.025, fhex, 7)
    for n: int in range(5):
        var t: float = float(n)
        var sx: float = 1.05 + fmod(t * 0.14, 0.42)
        var sy: float = 0.78 + fmod(t * 0.21, 0.55)
        rod(Vector3(sx, sy, 0.84), Vector3(sx, sy, 0.87), 0.065 + fmod(t, 2.0) * 0.02, cols[(n + 4) % 8], 7)
    rod(Vector3(-1.28, 1.48, -0.18), Vector3(-1.31, 1.48, -0.18), 0.11, "6A7A3C", 7)
    rod(Vector3(-1.26, 2.22, 0.08), Vector3(-1.29, 2.22, 0.08), 0.09, "8E8E78", 7)
    rod(Vector3(-0.42, 1.68, -0.92), Vector3(-0.42, 1.68, -0.95), 0.10, "7A8A48", 7)
    rod(Vector3(1.22, 1.42, -0.64), Vector3(1.22, 1.42, -0.67), 0.09, "A0A08A", 7)
    rod(Vector3(-0.72, 2.56, 0.58), Vector3(-0.72, 2.56, 0.61), 0.08, "D4621C", 7)
    rod(Vector3(0.18, 1.22, 0.72), Vector3(0.18, 1.22, 0.75), 0.085, "E07828", 7)
    rod(Vector3(-0.95, 0.72, 0.86), Vector3(-0.95, 0.72, 0.89), 0.10, "C45414", 7)
    rod(Vector3(1.48, 0.68, 0.78), Vector3(1.48, 0.68, 0.81), 0.08, "6A7A3C", 7)

func _cup_forms() -> void:
    var cups: Array[Vector3] = [
        Vector3(-0.72, 3.185, 0.08),
        Vector3(-0.48, 3.185, -0.18),
        Vector3(-0.62, 3.185, 0.22),
        Vector3(-0.38, 2.84, 0.12),
        Vector3(-0.82, 2.84, -0.22),
        Vector3(1.12, 2.515, 0.06),
        Vector3(1.28, 2.515, -0.16),
        Vector3(1.02, 2.12, 0.18),
        Vector3(-0.55, 1.66, 0.22),
        Vector3(1.18, 1.54, -0.08)
    ]
    var cup_hex: Array[String] = ["8E8E78", "6A7A3C", "A0A08A", "7A8A48", "9A9A88", "8E8E78", "6A7A3C", "A0A08A", "7A8A48", "9A9A88"]
    for i: int in range(cups.size()):
        var p: Vector3 = cups[i]
        var r_in: float = 0.028 + fmod(float(i), 3.0) * 0.006
        var r_out: float = 0.052 + fmod(float(i), 2.0) * 0.008
        cone(p, p + Vector3(0.0, 0.052, 0.0), r_in, r_out, cup_hex[i], 8)
        cone(p + Vector3(0.0, 0.018, 0.0), p + Vector3(0.0, 0.048, 0.0), 0.018, 0.032, "5A4A3C", 7)

func _grass_clumps() -> void:
    _clump(Vector3(-1.55, 0.02, 0.72), Vector3(-0.06, 0.0, 0.04), 6, "5A6E32")
    _clump(Vector3(-0.22, 0.02, 1.22), Vector3(0.04, 0.0, 0.05), 7, "6B7C3A")
    _clump(Vector3(1.62, 0.02, 0.88), Vector3(0.05, 0.0, -0.03), 6, "4A5C28")
    _clump(Vector3(0.55, 0.02, -1.12), Vector3(-0.03, 0.0, -0.05), 5, "5A6E32")
    _clump(Vector3(-1.42, 0.02, -0.82), Vector3(-0.04, 0.0, -0.04), 6, "6B7C3A")
    _clump(Vector3(1.85, 0.02, -0.42), Vector3(0.04, 0.0, 0.03), 5, "4A5C28")
    _clump(Vector3(-0.88, 1.66, 0.42), Vector3(-0.03, 0.0, 0.02), 4, "5A6E32")
    _clump(Vector3(1.05, 1.54, 0.38), Vector3(0.03, 0.0, 0.02), 4, "6B7C3A")
    _clump(Vector3(-0.42, 2.84, 0.18), Vector3(-0.02, 0.0, 0.03), 4, "7A6A38")
    _clump(Vector3(1.22, 2.515, -0.12), Vector3(0.02, 0.0, -0.02), 3, "5A6E32")

func _clump(base: Vector3, lean: Vector3, n: int, hex: String) -> void:
    for i: int in range(n):
        var t: float = float(i)
        var ox: float = (t - float(n) * 0.5) * 0.048
        var oz: float = fmod(t * 0.09, 0.14) - 0.07
        var h: float = 0.24 + fmod(t * 0.06, 0.14)
        var tip: Vector3 = base + Vector3(ox, 0.0, oz) + lean + Vector3(0.0, h, 0.0)
        rod(base + Vector3(ox, 0.0, oz), tip, 0.022, hex, 5)
        rod(tip, tip + Vector3(lean.x * 0.4, 0.06, lean.z * 0.4), 0.016, "7A6A38", 5)

func _moss_and_tales() -> void:
    box(Vector3(-1.22, 0.36, -0.55), Vector3(0.42, 0.08, 0.38), "4F6A38")
    box(Vector3(-0.18, 0.34, 0.78), Vector3(0.48, 0.07, 0.32), "3E542C")
    box(Vector3(1.05, 0.34, -0.58), Vector3(0.38, 0.07, 0.34), "5C7340")
    box(Vector3(-0.72, 1.04, -0.72), Vector3(0.36, 0.06, 0.22), "4F6A38")
    box(Vector3(-0.88, 1.68, 0.48), Vector3(0.32, 0.06, 0.24), "3E542C")
    box(Vector3(1.28, 0.96, 0.52), Vector3(0.28, 0.06, 0.22), "5C7340")
    box(Vector3(0.46, 1.42, 0.42), Vector3(0.10, 0.08, 0.14), "D9D2C4")
    box(Vector3(0.50, 1.52, 0.38), Vector3(0.08, 0.06, 0.10), "E4DDD0")
    rod(Vector3(-0.55, 3.185, -0.02), Vector3(-0.55, 3.205, -0.02), 0.045, "8A7A3A", 7)
    rod(Vector3(-0.55, 3.205, -0.02), Vector3(-0.55, 3.218, -0.02), 0.028, "6A7A48", 7)
    beam(Vector3(-1.72, 0.04, 0.22), Vector3(-1.58, 0.42, 0.18), 0.05, "5C4033")
    beam(Vector3(1.92, 0.04, 0.12), Vector3(1.82, 0.38, 0.22), 0.045, "6B4A32")
    box(Vector3(-1.68, 0.08, -0.95), Vector3(0.22, 0.10, 0.18), "3A6A8A")
    box(Vector3(-1.68, 0.14, -0.95), Vector3(0.16, 0.04, 0.12), "D8D0C0")
    rod(Vector3(0.22, 0.32, -0.95), Vector3(0.28, 0.58, -0.88), 0.024, "5C4033", 6)
    rod(Vector3(-0.95, 2.28, 0.62), Vector3(-0.88, 2.52, 0.58), 0.022, "6B4A32", 6)
