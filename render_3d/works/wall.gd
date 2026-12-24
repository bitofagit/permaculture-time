extends "res://render_3d/joinery.gd"

func _stone(i: int) -> String:
    var tones: Array[String] = ["8A8376", "7A746A", "969084", "6E6A62", "A39C90", "817A70", "8F887C", "736E66", "9A9184", "6A6660", "857E72"]
    var hex: String = tones[i % tones.size()]
    return hex

func _moss(i: int) -> String:
    var tones: Array[String] = ["4A6B38", "3D5C30", "5A7A42", "456434", "627A48", "3A5530"]
    var hex: String = tones[i % tones.size()]
    return hex

func _lichen(i: int) -> String:
    var tones: Array[String] = ["C4C48A", "A8B070", "D2C896", "8A9A5A", "B8B878", "9AAA68"]
    var hex: String = tones[i % tones.size()]
    return hex

func build() -> void:
    box(Vector3(-0.30, 0.50, 0.0), Vector3(3.08, 0.98, 0.40), "5C5850")
    _faces()
    _throughs()
    _copes()
    _snap()
    _hollow()
    _ground_moss()
    _foxgloves()
    _keepsakes()

func _faces() -> void:
    var ys: Array[float] = [0.11, 0.31, 0.51, 0.71, 0.90, 1.04]
    var hs: Array[float] = [0.22, 0.20, 0.20, 0.20, 0.18, 0.12]
    for face: int in range(2):
        var z_sign: float = 1.0 if face == 0 else -1.0
        for c: int in range(ys.size()):
            var y: float = ys[c]
            var h: float = hs[c]
            var batter: float = 0.012 * float(5 - c)
            var x_cursor: float = -2.00
            for s: int in range(8):
                var w: float = 0.40 + 0.05 * float((s * 3 + c + face) % 4)
                var x: float = x_cursor + w * 0.48
                var end_cut: float = 1.22 - 0.10 * float(c)
                if x > end_cut:
                    break
                var thick: float = 0.17 + 0.025 * float((s + c) % 2)
                var z: float = z_sign * (0.255 + batter + 0.01 * float(s % 2))
                var skip: bool = face == 0 and c == 0 and x > -0.74 and x < -0.38
                if not skip:
                    box(Vector3(x, y, z), Vector3(w - 0.018, h - 0.012, thick), _stone(s + c * 4 + face * 7))
                    var outer: float = z + z_sign * thick * 0.5
                    if (s + c + face) % 3 == 0:
                        box(Vector3(x + 0.04, y + 0.02, outer + z_sign * 0.022), Vector3(0.07, 0.05, 0.03), _lichen(s + c + face))
                    if c <= 1 and (s + face) % 2 == 0:
                        box(Vector3(x - 0.03, y - 0.03, outer + z_sign * 0.024), Vector3(0.10, 0.06, 0.035), _moss(s + c))
                x_cursor += w * 0.88
                if x_cursor > 1.30:
                    break

func _throughs() -> void:
    var xs: Array[float] = [-1.62, -0.95, -0.22, 0.48, 1.05]
    var ys: Array[float] = [0.42, 0.78, 0.46, 0.82, 0.50]
    for i: int in range(xs.size()):
        var x: float = xs[i]
        var y: float = ys[i]
        beam(Vector3(x, y, -0.44), Vector3(x + 0.02, y + 0.015, 0.44), 0.12, _stone(i + 2))

func _copes() -> void:
    for i: int in range(11):
        var x0: float = -1.94 + float(i) * 0.30
        var x1: float = x0 + 0.28
        if x0 > 1.16:
            break
        var lean: float = 0.0
        if i == 2 or i == 6 or i == 9:
            lean = 0.05 if i != 6 else -0.04
        var y0: float = 1.17 + 0.008 * float(i % 3)
        var y1: float = y0 + lean
        var z0: float = -0.04 + 0.03 * float(i % 2)
        var z1: float = 0.05 - 0.04 * float(i % 3)
        beam(Vector3(x0, y0, z0), Vector3(x1, y1, z1), 0.16 + 0.02 * float(i % 2), _stone(i + 1))

func _snap() -> void:
    box(Vector3(1.38, 0.42, 0.04), Vector3(0.28, 0.78, 0.46), "6E6A62")
    box(Vector3(1.48, 0.22, -0.06), Vector3(0.22, 0.40, 0.38), "7A746A")
    box(Vector3(1.34, 0.62, 0.02), Vector3(0.16, 0.22, 0.20), "5A564E")
    beam(Vector3(1.30, 0.92, -0.10), Vector3(1.52, 1.06, 0.12), 0.16, "8A8376")
    beam(Vector3(1.34, 1.10, 0.08), Vector3(1.58, 0.98, -0.06), 0.14, "969084")
    var tumble_x: Array[float] = [1.62, 1.78, 1.90, 1.70, 1.84, 1.96, 1.58]
    var tumble_z: Array[float] = [0.18, -0.22, 0.08, 0.36, -0.38, 0.28, -0.12]
    var tumble_s: Array[float] = [0.22, 0.18, 0.26, 0.16, 0.20, 0.14, 0.24]
    for i: int in range(tumble_x.size()):
        var s: float = tumble_s[i]
        box(Vector3(tumble_x[i], s * 0.48, tumble_z[i]), Vector3(s * 1.15, s * 0.85, s), _stone(i + 3))
    beam(Vector3(1.66, 0.10, 0.30), Vector3(1.88, 0.16, 0.42), 0.12, "817A70")
    beam(Vector3(1.74, 0.08, -0.30), Vector3(1.98, 0.14, -0.18), 0.12, "736E66")
    tri(Vector3(1.42, 0.70, 0.24), Vector3(1.58, 0.86, 0.18), Vector3(1.50, 0.62, 0.30), "8F887C")
    tri(Vector3(1.44, 0.68, -0.22), Vector3(1.60, 0.80, -0.16), Vector3(1.52, 0.58, -0.28), "7A746A")

func _hollow() -> void:
    box(Vector3(-0.56, 0.09, 0.18), Vector3(0.20, 0.16, 0.22), "1C1A16")
    box(Vector3(-0.56, 0.09, 0.02), Vector3(0.16, 0.14, 0.16), "141210")
    box(Vector3(-0.56, 0.20, 0.30), Vector3(0.26, 0.08, 0.16), _stone(4))
    box(Vector3(-0.70, 0.10, 0.32), Vector3(0.10, 0.18, 0.14), _stone(1))
    box(Vector3(-0.42, 0.10, 0.32), Vector3(0.10, 0.18, 0.14), _stone(6))
    box(Vector3(-0.56, 0.04, 0.36), Vector3(0.14, 0.06, 0.08), _moss(1))

func _ground_moss() -> void:
    for i: int in range(14):
        var x: float = -1.86 + float(i) * 0.26
        var z: float = 0.50 if i % 2 == 0 else -0.50
        if x > 1.18:
            break
        box(Vector3(x, 0.04, z), Vector3(0.18, 0.08, 0.12), _moss(i))
    box(Vector3(-1.10, 0.64, 0.42), Vector3(0.10, 0.06, 0.03), "C9B46A")
    box(Vector3(0.35, 0.90, -0.42), Vector3(0.09, 0.05, 0.03), "B7A45C")

func _foxgloves() -> void:
    var xs: Array[float] = [-1.35, -0.88, 0.22, 0.78]
    var zs: Array[float] = [0.56, 0.60, 0.57, 0.54]
    var hs: Array[float] = [0.58, 0.70, 0.52, 0.64]
    for i: int in range(xs.size()):
        var x: float = xs[i]
        var z: float = zs[i]
        var h: float = hs[i]
        rod(Vector3(x, 0.0, z), Vector3(x + 0.03, h, z + 0.02), 0.020, "3E5C34", 6)
        box(Vector3(x - 0.04, 0.08, z + 0.03), Vector3(0.10, 0.04, 0.06), "4A6B38")
        box(Vector3(x + 0.05, 0.16, z - 0.02), Vector3(0.09, 0.04, 0.06), "3D5C30")
        for f: int in range(4):
            var fy: float = h * 0.42 + float(f) * 0.08
            var side: float = 1.0 if f % 2 == 0 else -1.0
            var petal: String = "B43A48" if f != 1 else "C44A52"
            cone(Vector3(x + 0.02, fy + 0.03, z), Vector3(x + 0.02 + side * 0.07, fy - 0.04, z + 0.05), 0.022, 0.032, petal, 6)

func _keepsakes() -> void:
    rod(Vector3(-1.88, 0.0, 0.54), Vector3(-1.72, 0.92, 0.46), 0.020, "5C4030", 6)
    rod(Vector3(-1.72, 0.92, 0.46), Vector3(-1.60, 0.84, 0.42), 0.020, "6B4A32", 6)
    rod(Vector3(-0.22, 0.46, 0.44), Vector3(-0.22, 0.46, 0.52), 0.020, "8A7A48", 6)
    box(Vector3(-0.22, 0.42, 0.53), Vector3(0.06, 0.06, 0.04), "7A6A3A")
    box(Vector3(1.52, 0.04, 0.50), Vector3(0.10, 0.06, 0.08), "3A6A8A")
    box(Vector3(1.52, 0.08, 0.50), Vector3(0.08, 0.04, 0.06), "D8D2C4")
