extends "res://render_3d/joinery.gd"

func build() -> void:
    _cairn()
    _trig_pillar()
    _waymark()
    _scatter()

func _grit(i: int) -> String:
    var tones: PackedStringArray = PackedStringArray(["6F6A60", "7C776C", "8A8478", "5E5A52", "948E82", "6A655C", "817B70", "736E64"])
    var idx: int = i % 8
    var hex: String = tones[idx]
    return hex

func _moss(i: int) -> String:
    var tones: PackedStringArray = PackedStringArray(["3E4C30", "4A5A38", "354428", "556444", "2F3A24"])
    var idx: int = i % 5
    var hex: String = tones[idx]
    return hex

func _lichen(i: int) -> String:
    var tones: PackedStringArray = PackedStringArray(["A8A070", "B8B080", "9A9468", "C4BC90"])
    var idx: int = i % 4
    var hex: String = tones[idx]
    return hex

func _cairn() -> void:
    var heights: PackedFloat32Array = PackedFloat32Array([0.00, 0.22, 0.46, 0.72, 1.00, 1.30, 1.62, 1.94, 2.22])
    var radii: PackedFloat32Array = PackedFloat32Array([1.02, 0.90, 0.78, 0.66, 0.54, 0.42, 0.32, 0.22, 0.13])
    var counts: PackedInt32Array = PackedInt32Array([9, 8, 8, 7, 7, 6, 5, 4, 3])
    var widths: PackedFloat32Array = PackedFloat32Array([0.62, 0.56, 0.50, 0.46, 0.40, 0.36, 0.30, 0.26, 0.22])
    var thicks: PackedFloat32Array = PackedFloat32Array([0.26, 0.26, 0.26, 0.28, 0.28, 0.28, 0.30, 0.28, 0.26])
    for r: int in range(9):
        var y0: float = heights[r]
        var rad: float = radii[r]
        var n: int = counts[r]
        var sw: float = widths[r]
        var sh: float = thicks[r]
        var lean: float = y0 * 0.038
        for i: int in range(n):
            var ang: float = float(i) * TAU / float(n) + float(r) * 0.27 + float(i % 3) * 0.08
            var wob: float = 0.05 * float((i * 3 + r) % 5) - 0.10
            var cx: float = -0.32 + lean + cos(ang) * (rad + wob)
            var cz: float = 0.02 + sin(ang) * (rad + wob * 0.6)
            var ww: float = sw * (0.88 + 0.05 * float((i + r) % 4))
            var dd: float = sw * 0.72 * (0.90 + 0.04 * float((i * 2 + r) % 3))
            var hh: float = sh * (0.92 + 0.05 * float(i % 3))
            box(Vector3(cx, y0 + hh * 0.5, cz), Vector3(ww, hh, dd), _grit(i + r * 3))
            if r < 5 and i % 2 == 0:
                var mx: float = cx - 0.06 + cos(ang) * 0.05
                var mz: float = cz + sin(ang) * 0.05
                box(Vector3(mx, y0 + hh + 0.01, mz), Vector3(ww * 0.42, 0.04, dd * 0.38), _moss(i + r))
            if r < 6 and i % 3 == 1:
                box(Vector3(cx + 0.04, y0 + hh * 0.62, cz + dd * 0.28), Vector3(0.10, 0.04, 0.08), _lichen(i + r))
        box(Vector3(-0.32 + lean, y0 + sh * 0.45, 0.02), Vector3(rad * 0.82, sh * 0.82, rad * 0.78), _grit(r + 4))
    box(Vector3(-0.24, 2.36, 0.03), Vector3(0.24, 0.16, 0.20), "736E64")
    cone(Vector3(-0.22, 2.30, 0.04), Vector3(-0.17, 2.50, 0.06), 0.15, 0.04, "8A8478", 6)
    beam(Vector3(-1.22, 0.16, -0.58), Vector3(-0.78, 0.40, -0.24), 0.16, "6A655C")
    beam(Vector3(0.48, 0.14, 0.66), Vector3(0.16, 0.36, 0.30), 0.14, "7C776C")
    beam(Vector3(-0.92, 0.12, 0.78), Vector3(-0.58, 0.34, 0.48), 0.13, "5E5A52")

func _trig_pillar() -> void:
    var px: float = 1.40
    var pz: float = 0.16
    box(Vector3(px, 0.07, pz), Vector3(0.64, 0.14, 0.64), "C4BEB2")
    cone(Vector3(px, 0.12, pz), Vector3(px + 0.025, 1.20, pz - 0.012), 0.34, 0.23, "D8D2C6", 4)
    box(Vector3(px + 0.025, 1.24, pz - 0.012), Vector3(0.38, 0.08, 0.38), "CFC9BD")
    rod(Vector3(px + 0.025, 1.232, pz - 0.012), Vector3(px + 0.025, 1.258, pz - 0.012), 0.085, "B08A3E", 8)
    rod(Vector3(px + 0.025, 1.248, pz - 0.012), Vector3(px + 0.025, 1.272, pz - 0.012), 0.028, "6B5A32", 6)
    box(Vector3(px + 0.02, 0.70, pz + 0.22), Vector3(0.10, 0.16, 0.03), "8A7340")
    box(Vector3(px - 0.16, 0.48, pz + 0.20), Vector3(0.08, 0.20, 0.04), "4A5A38")
    box(Vector3(px + 0.14, 0.92, pz + 0.18), Vector3(0.07, 0.12, 0.03), "B8B2A6")
    box(Vector3(px - 0.10, 0.34, pz - 0.20), Vector3(0.09, 0.14, 0.03), "C8C2B6")
    for k: int in range(3):
        var stain_y: float = 0.28 + 0.16 * float(k)
        box(Vector3(px - 0.12 + 0.05 * float(k), stain_y, pz + 0.19), Vector3(0.06, 0.08, 0.03), "B0AAA0")

func _waymark() -> void:
    var mx: float = 1.76
    var mz: float = -0.28
    rod(Vector3(mx, 0.00, mz), Vector3(mx + 0.018, 0.64, mz + 0.01), 0.036, "5A4030", 6)
    box(Vector3(mx + 0.03, 0.58, mz + 0.03), Vector3(0.24, 0.16, 0.04), "A04828")
    box(Vector3(mx + 0.03, 0.58, mz + 0.055), Vector3(0.14, 0.04, 0.025), "C45A32")
    cone(Vector3(mx + 0.13, 0.58, mz + 0.03), Vector3(mx + 0.24, 0.58, mz + 0.03), 0.07, 0.025, "8B3A22", 5)
    box(Vector3(mx - 0.10, 0.05, mz + 0.08), Vector3(0.20, 0.10, 0.16), "6F6A60")
    box(Vector3(mx - 0.06, 0.11, mz + 0.06), Vector3(0.10, 0.04, 0.08), "3E4C30")

func _scatter() -> void:
    for i: int in range(8):
        var a: float = float(i) * 0.78 + 0.35
        var px: float = -0.32 + cos(a) * (1.38 + 0.07 * float(i % 3))
        var pz: float = 0.02 + sin(a) * (1.26 + 0.05 * float(i % 2))
        var sw: float = 0.26 + 0.04 * float(i % 3)
        var sd: float = 0.20 + 0.03 * float(i % 2)
        box(Vector3(px, 0.05, pz), Vector3(sw, 0.10, sd), _grit(i + 1))
        if i % 2 == 0:
            box(Vector3(px + 0.03, 0.11, pz - 0.02), Vector3(0.14, 0.04, 0.10), _moss(i))
    box(Vector3(0.92, 0.06, -0.72), Vector3(0.34, 0.12, 0.26), "7C776C")
    box(Vector3(1.08, 0.05, 0.62), Vector3(0.22, 0.10, 0.18), "6A655C")
    rod(Vector3(-1.18, 0.00, 0.42), Vector3(-1.16, 0.18, 0.44), 0.04, "6B5A32", 6)
    box(Vector3(-1.16, 0.20, 0.44), Vector3(0.08, 0.04, 0.08), "8A7340")
