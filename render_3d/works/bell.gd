extends "res://render_3d/joinery.gd"

func stone_tone(i: int) -> String:
    var tones: Array[String] = ["6A6658", "777364", "5B594D", "847F6E", "4E5B41", "6F6B5B", "596148"]
    return tones[i % 7]


func oak_tone(i: int) -> String:
    var tones: Array[String] = ["5B391F", "6B4527", "492D17", "795131", "614125"]
    return tones[i % 5]


func moss_tone(i: int) -> String:
    var tones: Array[String] = ["3D512F", "4D6137", "59693B", "465A34"]
    return tones[i % 4]


func brass_tone(i: int) -> String:
    var tones: Array[String] = ["8A7340", "9A8450", "6E6840", "7A7044"]
    return tones[i % 4]


func build() -> void:
    build_scatter()
    build_wall()
    build_steps()
    build_marker()
    build_carved_face()
    build_lintel()
    build_hoop_bell()
    build_details()


func build_scatter() -> void:
    box(Vector3(-0.72, 0.05, 0.62), Vector3(0.22, 0.10, 0.16), stone_tone(2))
    box(Vector3(0.18, 0.04, -0.58), Vector3(0.18, 0.08, 0.14), stone_tone(5))
    box(Vector3(1.02, 0.045, 0.22), Vector3(0.16, 0.09, 0.18), stone_tone(1))
    box(Vector3(-0.38, 0.03, -0.70), Vector3(0.28, 0.06, 0.12), moss_tone(1))
    box(Vector3(0.88, 0.03, -0.48), Vector3(0.20, 0.06, 0.14), moss_tone(2))
    box(Vector3(-1.05, 0.035, 0.18), Vector3(0.14, 0.07, 0.12), stone_tone(4))


func build_wall() -> void:
    for layer: int in range(6):
        var y: float = 0.08 + float(layer) * 0.145
        var count: int = 5
        if layer > 3:
            count = 4
        for k: int in range(count):
            var stagger: float = 0.07 * float(layer % 2)
            var x: float = -0.86 + stagger + float(k) * 0.27
            var z: float = 0.015 * float((k + layer) % 3) - 0.015
            var w: float = 0.30 + 0.03 * float((k + layer) % 3)
            var h: float = 0.15 + 0.015 * float((k * 2 + layer) % 3)
            var d: float = 0.34 + 0.025 * float((k + 2 * layer) % 3)
            box(Vector3(x, y, z), Vector3(w, h, d), stone_tone(k + layer * 2))
            if (k + layer) % 4 == 0:
                var mz: float = z + d * 0.5 + 0.02
                box(Vector3(x + 0.04, y + h * 0.28, mz), Vector3(w * 0.42, 0.03, 0.04), moss_tone(k + layer))


func build_steps() -> void:
    box(Vector3(-0.28, 0.28, 0.40), Vector3(0.46, 0.11, 0.38), stone_tone(1))
    box(Vector3(-0.34, 0.48, 0.54), Vector3(0.42, 0.10, 0.34), stone_tone(4))
    box(Vector3(-0.22, 0.68, 0.36), Vector3(0.48, 0.11, 0.32), stone_tone(0))
    box(Vector3(-0.30, 0.30, -0.40), Vector3(0.44, 0.11, 0.36), stone_tone(3))
    box(Vector3(-0.24, 0.50, -0.54), Vector3(0.40, 0.10, 0.32), stone_tone(6))
    box(Vector3(-0.32, 0.70, -0.34), Vector3(0.46, 0.11, 0.30), stone_tone(2))
    box(Vector3(-0.26, 0.86, 0.02), Vector3(0.50, 0.10, 0.40), stone_tone(5))
    box(Vector3(-0.18, 0.345, 0.40), Vector3(0.16, 0.03, 0.22), moss_tone(0))
    box(Vector3(-0.40, 0.545, 0.54), Vector3(0.14, 0.03, 0.18), moss_tone(2))


func build_marker() -> void:
    box(Vector3(0.66, 0.24, -0.10), Vector3(0.62, 0.48, 0.54), stone_tone(0))
    box(Vector3(0.64, 0.68, -0.12), Vector3(0.56, 0.42, 0.50), stone_tone(3))
    box(Vector3(0.68, 1.08, -0.08), Vector3(0.54, 0.40, 0.48), stone_tone(1))
    box(Vector3(0.63, 1.46, -0.11), Vector3(0.50, 0.38, 0.46), stone_tone(5))
    box(Vector3(0.67, 1.82, -0.09), Vector3(0.48, 0.36, 0.44), stone_tone(2))
    box(Vector3(0.65, 2.16, -0.10), Vector3(0.44, 0.34, 0.40), stone_tone(4))
    box(Vector3(0.66, 2.42, -0.08), Vector3(0.40, 0.26, 0.36), stone_tone(6))
    beam(Vector3(0.38, 0.90, -0.28), Vector3(0.46, 1.42, -0.20), 0.14, stone_tone(1))
    beam(Vector3(0.92, 1.20, 0.08), Vector3(0.86, 1.70, 0.02), 0.13, stone_tone(3))
    beam(Vector3(0.50, 1.90, -0.26), Vector3(0.58, 2.38, -0.16), 0.12, stone_tone(0))
    beam(Vector3(0.84, 0.40, 0.14), Vector3(0.90, 0.88, 0.08), 0.15, stone_tone(5))
    box(Vector3(0.42, 1.55, 0.12), Vector3(0.08, 0.22, 0.10), moss_tone(1))
    box(Vector3(0.86, 0.95, -0.30), Vector3(0.10, 0.18, 0.08), moss_tone(3))
    box(Vector3(0.58, 2.30, 0.12), Vector3(0.16, 0.04, 0.08), moss_tone(0))
    box(Vector3(0.70, 0.08, 0.18), Vector3(0.36, 0.10, 0.16), stone_tone(2))


func build_carved_face() -> void:
    var cx: float = 0.65
    var cy: float = 1.46
    var cz: float = 0.145
    rod(Vector3(cx, cy, cz), Vector3(cx, cy, cz + 0.035), 0.23, "4A463C", 12)
    rod(Vector3(cx, cy, cz + 0.02), Vector3(cx, cy, cz + 0.055), 0.185, "7C7768", 12)
    rod(Vector3(cx - 0.07, cy + 0.05, cz + 0.05), Vector3(cx - 0.07, cy + 0.05, cz + 0.08), 0.038, "3C3830", 8)
    rod(Vector3(cx + 0.07, cy + 0.045, cz + 0.05), Vector3(cx + 0.07, cy + 0.045, cz + 0.08), 0.036, "3C3830", 8)
    beam(Vector3(cx, cy + 0.02, cz + 0.055), Vector3(cx + 0.01, cy - 0.05, cz + 0.07), 0.04, "5C584C")
    beam(Vector3(cx - 0.08, cy - 0.09, cz + 0.055), Vector3(cx + 0.07, cy - 0.10, cz + 0.055), 0.035, "4A463C")
    for i: int in range(8):
        var ang: float = float(i) * TAU / 8.0
        var rx: float = cx + cos(ang) * 0.205
        var ry: float = cy + sin(ang) * 0.205
        box(Vector3(rx, ry, cz + 0.028), Vector3(0.05, 0.05, 0.03), stone_tone(i))


func build_lintel() -> void:
    box(Vector3(0.66, 2.22, 0.32), Vector3(0.18, 0.16, 0.86), oak_tone(0))
    box(Vector3(0.66, 2.22, -0.28), Vector3(0.20, 0.18, 0.28), oak_tone(2))
    beam(Vector3(0.66, 1.92, 0.02), Vector3(0.66, 2.16, 0.42), 0.08, oak_tone(3))
    rod(Vector3(0.66, 2.30, 0.62), Vector3(0.66, 2.36, 0.62), 0.025, brass_tone(1), 7)
    box(Vector3(0.66, 2.14, 0.70), Vector3(0.06, 0.08, 0.06), brass_tone(0))
    box(Vector3(0.58, 2.30, 0.18), Vector3(0.04, 0.03, 0.22), moss_tone(2))


func build_hoop_bell() -> void:
    var hx: float = 0.66
    var hy: float = 2.02
    var hz: float = 0.70
    for i: int in range(10):
        var a0: float = float(i) * TAU / 10.0
        var a1: float = float(i + 1) * TAU / 10.0
        var p0: Vector3 = Vector3(hx + cos(a0) * 0.09, hy + sin(a0) * 0.09, hz)
        var p1: Vector3 = Vector3(hx + cos(a1) * 0.09, hy + sin(a1) * 0.09, hz)
        rod(p0, p1, 0.016, brass_tone(i), 6)
    rod(Vector3(hx, 2.14, hz), Vector3(hx, 2.11, hz), 0.018, "C4B48A", 7)
    cone(Vector3(hx, 1.96, hz), Vector3(hx, 1.74, hz), 0.07, 0.125, brass_tone(0), 10)
    cone(Vector3(hx, 1.74, hz), Vector3(hx, 1.70, hz), 0.125, 0.132, brass_tone(2), 10)
    rod(Vector3(hx, 1.88, hz), Vector3(hx, 1.68, hz), 0.016, brass_tone(3), 6)
    rod(Vector3(hx, 2.14, hz), Vector3(hx, 2.02, hz), 0.014, "6A5A38", 6)
    rod(Vector3(hx + 0.03, 2.14, hz + 0.02), Vector3(hx + 0.05, 1.12, hz + 0.04), 0.014, "8A7048", 6)
    box(Vector3(hx + 0.05, 1.08, hz + 0.04), Vector3(0.05, 0.06, 0.05), oak_tone(4))
    rod(Vector3(hx, 1.96, hz), Vector3(hx, 2.00, hz), 0.03, brass_tone(1), 7)


func build_details() -> void:
    box(Vector3(0.50, 1.20, 0.155), Vector3(0.10, 0.08, 0.03), "3E5A78")
    box(Vector3(0.50, 1.20, 0.175), Vector3(0.07, 0.05, 0.02), "D8C8A0")
    box(Vector3(-0.70, 0.78, 0.16), Vector3(0.12, 0.04, 0.08), moss_tone(1))
    box(Vector3(0.10, 0.90, -0.16), Vector3(0.14, 0.04, 0.10), moss_tone(3))
    beam(Vector3(0.92, 2.10, -0.04), Vector3(0.98, 2.28, 0.02), 0.07, stone_tone(4))
    rod(Vector3(-0.92, 0.78, 0.04), Vector3(-0.92, 0.92, 0.04), 0.03, stone_tone(1), 6)
