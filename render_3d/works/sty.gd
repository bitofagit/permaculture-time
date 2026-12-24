extends "res://render_3d/joinery.gd"

func tone_at(n: int, a: String, b: String, c: String, d: String) -> String:
    var k: int = n % 4
    if k == 0:
        return a
    if k == 1:
        return b
    if k == 2:
        return c
    return d

func stone_tone(n: int) -> String:
    return tone_at(n, "6C685A", "7A7568", "5A564C", "847E70")

func moss_tone(n: int) -> String:
    return tone_at(n, "4A5834", "566440", "3E4C2C", "627048")

func iron_tone(n: int) -> String:
    return tone_at(n, "5C605C", "6A6E68", "4E524E", "747870")

func straw_tone(n: int) -> String:
    return tone_at(n, "C4B062", "D2C070", "B8A454", "CDB86A")

func walnut_tone(n: int) -> String:
    return tone_at(n, "5A3820", "6A4426", "4A2C18", "744C2C")

func build() -> void:
    box(Vector3(0.0, 0.035, 0.0), Vector3(2.50, 0.07, 1.40), "4A3826")
    box(Vector3(0.02, 0.078, 0.01), Vector3(2.22, 0.04, 1.12), "3C2C1E")
    box(Vector3(-0.08, 0.10, -0.04), Vector3(1.86, 0.03, 0.86), "2A2218")
    for course: int in range(4):
        var y: float = 0.16 + float(course) * 0.16
        for i: int in range(9):
            var x: float = -1.10 + float(i) * 0.275 + float((course + i) % 3) * 0.018
            var w: float = 0.24 + float((i + course) % 3) * 0.028
            var h: float = 0.145 + float((i + course) % 2) * 0.018
            var zoff: float = float((i + course) % 2) * 0.012
            box(Vector3(x, y, -0.63 - zoff), Vector3(w, h, 0.16), stone_tone(i + course * 3))
            if course == 3 and i % 2 == 0:
                box(Vector3(x + 0.02, y + 0.09, -0.64), Vector3(w * 0.72, 0.05, 0.12), moss_tone(i))
        for i: int in range(5):
            var z: float = -0.48 + float(i) * 0.24 + float((course + i) % 2) * 0.02
            var d: float = 0.20 + float((i + course) % 3) * 0.024
            var h: float = 0.145 + float(i % 2) * 0.016
            box(Vector3(-1.18, y, z), Vector3(0.16, h, d), stone_tone(i + course * 2 + 1))
            box(Vector3(1.18, y, z + 0.01), Vector3(0.16, h, d), stone_tone(i + course * 2 + 4))
            if course >= 2 and i % 2 == 1:
                box(Vector3(-1.20, y + 0.08, z), Vector3(0.10, 0.045, d * 0.7), moss_tone(i + course))
                box(Vector3(1.20, y + 0.07, z), Vector3(0.10, 0.04, d * 0.65), moss_tone(i + 2))
    for course: int in range(4):
        var y: float = 0.16 + float(course) * 0.16
        for i: int in range(3):
            var xl: float = -1.08 + float(i) * 0.22
            var xr: float = 0.64 + float(i) * 0.22
            var w: float = 0.20 + float((i + course) % 2) * 0.03
            var h: float = 0.145 + float((i + course) % 2) * 0.016
            box(Vector3(xl, y, 0.63), Vector3(w, h, 0.16), stone_tone(i + course + 2))
            box(Vector3(xr, y, 0.63), Vector3(w, h, 0.16), stone_tone(i + course + 5))
        if course == 3:
            box(Vector3(-0.92, y + 0.09, 0.64), Vector3(0.28, 0.05, 0.12), moss_tone(1))
            box(Vector3(0.98, y + 0.085, 0.64), Vector3(0.26, 0.048, 0.11), moss_tone(3))
    box(Vector3(0.0, 0.34, 0.50), Vector3(0.96, 0.52, 0.08), "1C1814")
    box(Vector3(0.0, 0.22, 0.56), Vector3(1.02, 0.08, 0.18), "3A2A1C")
    box(Vector3(-0.54, 0.40, 0.70), Vector3(0.10, 0.64, 0.10), walnut_tone(0))
    box(Vector3(0.54, 0.40, 0.70), Vector3(0.10, 0.64, 0.10), walnut_tone(2))
    beam(Vector3(-0.62, 0.74, 0.70), Vector3(0.62, 0.76, 0.71), 0.10, walnut_tone(1))
    box(Vector3(0.0, 0.70, 0.68), Vector3(1.08, 0.08, 0.12), walnut_tone(3))
    for p: int in range(4):
        var px: float = -1.12 + float(p % 2) * 2.24
        var pz: float = -0.58 + float(p / 2) * 1.16
        beam(Vector3(px, 0.08, pz), Vector3(px + float(p % 2) * 0.02 - 0.01, 0.86, pz), 0.11, walnut_tone(p))
    beam(Vector3(-1.16, 0.84, -0.58), Vector3(1.16, 0.85, -0.57), 0.09, walnut_tone(0))
    beam(Vector3(-1.16, 0.84, 0.58), Vector3(1.16, 0.83, 0.59), 0.09, walnut_tone(2))
    beam(Vector3(-1.14, 0.84, -0.56), Vector3(-1.15, 0.85, 0.56), 0.08, walnut_tone(1))
    beam(Vector3(1.14, 0.84, -0.56), Vector3(1.15, 0.85, 0.56), 0.08, walnut_tone(3))
    beam(Vector3(-0.02, 0.10, -0.20), Vector3(0.04, 0.92, -0.18), 0.09, walnut_tone(1))
    for s: int in range(11):
        var t: float = float(s) / 10.0
        var ang: float = PI * (1.0 - t)
        var x: float = cos(ang) * 1.28
        var y: float = 0.86 + sin(ang) * 0.30
        var hex: String = iron_tone(s)
        if s == 2 or s == 3:
            hex = "C4A034"
        if s == 7:
            hex = "B8922C"
        if s == 8:
            hex = "6A4A32"
        beam(Vector3(x, y, -0.84), Vector3(x + 0.01, y + 0.008, 0.84), 0.20, hex)
        rod(Vector3(x, y + 0.09, -0.82), Vector3(x, y + 0.096, 0.82), 0.028, iron_tone(s + 1), 6)
    box(Vector3(-0.62, 1.16, 0.18), Vector3(0.34, 0.04, 0.42), "C8A43A")
    box(Vector3(0.48, 1.12, -0.22), Vector3(0.28, 0.038, 0.36), "B89028")
    box(Vector3(-0.18, 1.18, -0.36), Vector3(0.22, 0.036, 0.26), "D0B044")
    beam(Vector3(-1.22, 0.90, -0.80), Vector3(-1.22, 0.90, 0.80), 0.06, "5A4A38")
    beam(Vector3(1.22, 0.90, -0.80), Vector3(1.23, 0.91, 0.80), 0.06, "4E4030")
    for g: int in range(7):
        var t: float = float(g) / 6.0
        var ang: float = PI * (1.0 - t)
        var x: float = cos(ang) * 1.12
        var y: float = 0.84 + sin(ang) * 0.26
        var gh: float = y - 0.80
        if gh > 0.06:
            box(Vector3(x, 0.80 + gh * 0.5, 0.66), Vector3(0.20, gh, 0.07), walnut_tone(g))
            box(Vector3(x, 0.80 + gh * 0.5, -0.66), Vector3(0.20, gh, 0.07), walnut_tone(g + 1))
    beam(Vector3(-1.04, 0.22, 0.72), Vector3(-0.78, 0.68, 0.74), 0.07, "C4A034")
    beam(Vector3(-0.70, 0.20, 0.73), Vector3(-0.58, 0.62, 0.71), 0.065, "B8922C")
    box(Vector3(-0.86, 0.18, 0.73), Vector3(0.42, 0.05, 0.05), walnut_tone(0))
    for c: int in range(8):
        var sx: float = -0.78 + float(c) * 0.22 + float(c % 3) * 0.03
        var sz: float = -0.28 + float(c % 4) * 0.16 - float(c % 2) * 0.08
        var sy: float = 0.14 + float(c % 3) * 0.025
        box(Vector3(sx, sy, sz), Vector3(0.28, 0.08, 0.20), straw_tone(c))
        beam(Vector3(sx - 0.08, sy + 0.05, sz), Vector3(sx + 0.10, sy + 0.07, sz + 0.06), 0.035, straw_tone(c + 1))
    box(Vector3(0.10, 0.13, 0.42), Vector3(0.36, 0.06, 0.18), straw_tone(2))
    beam(Vector3(-0.12, 0.12, 0.58), Vector3(0.18, 0.11, 0.78), 0.04, straw_tone(0))
    beam(Vector3(0.22, 0.11, 0.54), Vector3(0.08, 0.10, 0.76), 0.035, straw_tone(3))
    box(Vector3(0.86, 0.10, 0.92), Vector3(0.46, 0.16, 0.28), "8A6A38")
    box(Vector3(0.86, 0.16, 0.92), Vector3(0.38, 0.06, 0.20), "2C2820")
    box(Vector3(0.86, 0.19, 0.92), Vector3(0.40, 0.03, 0.22), "6E542C")
    rod(Vector3(0.64, 0.18, 0.80), Vector3(1.08, 0.18, 0.80), 0.018, "A07840", 6)
    rod(Vector3(0.64, 0.18, 1.04), Vector3(1.08, 0.18, 1.04), 0.018, "7A5A2C", 6)
    box(Vector3(0.62, 0.08, 0.92), Vector3(0.08, 0.12, 0.22), "6E542C")
    box(Vector3(1.10, 0.08, 0.92), Vector3(0.08, 0.12, 0.22), "8A6A38")
    box(Vector3(1.18, 0.07, 0.78), Vector3(0.12, 0.08, 0.12), "D8D0C0")
    box(Vector3(1.18, 0.10, 0.78), Vector3(0.08, 0.04, 0.08), "3A3830")
    box(Vector3(-1.22, 0.06, 0.52), Vector3(0.18, 0.10, 0.16), stone_tone(7))
    box(Vector3(1.20, 0.055, -0.48), Vector3(0.16, 0.09, 0.18), stone_tone(2))
    box(Vector3(-0.40, 0.05, -0.72), Vector3(0.22, 0.08, 0.12), moss_tone(0))
    beam(Vector3(0.92, 0.78, 0.62), Vector3(1.10, 0.80, 0.78), 0.045, "8A7A48")
    box(Vector3(-1.08, 0.48, 0.70), Vector3(0.08, 0.06, 0.04), "8A7A48")
    box(Vector3(0.36, 0.92, 0.70), Vector3(0.16, 0.05, 0.05), "6A4A32")
