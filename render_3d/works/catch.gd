extends "res://render_3d/joinery.gd"

func _pick(tones: Array[String], i: int) -> String:
    var n: int = tones.size()
    var k: int = i % n
    if k < 0:
        k += n
    return tones[k]

func _plinth() -> void:
    var stone: Array[String] = ["6B6759", "787466", "5A584E", "847E6C", "625F54", "716C5E"]
    var moss: Array[String] = ["546644", "4A5C3C", "5E704C", "4F6240"]
    box(Vector3(0.0, 0.07, 0.0), Vector3(1.42, 0.14, 1.42), "5C5A50")
    box(Vector3(0.01, 0.155, -0.01), Vector3(1.34, 0.03, 1.34), "6A665A")
    for ix: int in 8:
        var x: float = -0.72 + float(ix) * 0.205
        var wobble: float = float((ix * 5) % 3) * 0.012
        box(Vector3(x, 0.10 + wobble, 0.745), Vector3(0.20, 0.20 + wobble, 0.16), _pick(stone, ix))
        box(Vector3(x + 0.015, 0.098, -0.745), Vector3(0.19, 0.196, 0.16), _pick(stone, ix + 2))
        if ix % 2 == 0:
            box(Vector3(x, 0.212, 0.745), Vector3(0.12, 0.03, 0.10), _pick(moss, ix))
    for iz: int in 6:
        var z: float = -0.58 + float(iz) * 0.23
        box(Vector3(-0.745, 0.10, z), Vector3(0.16, 0.20, 0.21), _pick(stone, iz + 1))
        box(Vector3(0.745, 0.095, z + 0.015), Vector3(0.16, 0.19, 0.20), _pick(stone, iz + 4))
        if iz % 2 == 1:
            box(Vector3(-0.745, 0.212, z), Vector3(0.10, 0.03, 0.12), _pick(moss, iz))
    box(Vector3(0.50, 0.04, 0.56), Vector3(0.28, 0.08, 0.24), "6E6A5C")

func _tank() -> void:
    var teal: Array[String] = ["2A6A68", "1E5C5E", "347876", "246462", "3A807C", "2E7270"]
    var walnut: Array[String] = ["5C3A24", "6B4428", "4A2E1C", "7A5230"]
    box(Vector3(-0.04, 0.59, -0.02), Vector3(1.04, 0.80, 0.68), "1E5554")
    for s: int in 7:
        var x: float = -0.49 + float(s) * 0.15
        box(Vector3(x, 0.59, 0.345), Vector3(0.135, 0.76, 0.035), _pick(teal, s))
        box(Vector3(x - 0.01, 0.59, -0.385), Vector3(0.13, 0.76, 0.03), _pick(teal, s + 2))
    box(Vector3(-0.56, 0.61, 0.32), Vector3(0.07, 0.86, 0.07), _pick(walnut, 0))
    box(Vector3(0.48, 0.60, 0.31), Vector3(0.07, 0.84, 0.07), _pick(walnut, 1))
    box(Vector3(-0.55, 0.61, -0.36), Vector3(0.07, 0.86, 0.07), _pick(walnut, 2))
    box(Vector3(0.49, 0.62, -0.35), Vector3(0.07, 0.88, 0.07), _pick(walnut, 3))
    beam(Vector3(-0.56, 0.38, 0.36), Vector3(0.50, 0.38, 0.36), 0.045, "8A7A3A")
    beam(Vector3(-0.56, 0.80, 0.36), Vector3(0.50, 0.80, 0.36), 0.045, "7A6840")
    box(Vector3(-0.03, 1.015, -0.02), Vector3(1.12, 0.05, 0.76), "245E5C")
    box(Vector3(0.20, 1.05, 0.08), Vector3(0.26, 0.03, 0.20), "5C3A24")
    box(Vector3(-0.50, 1.22, -0.40), Vector3(0.07, 0.40, 0.07), "4A2E1C")
    box(Vector3(0.46, 1.21, -0.39), Vector3(0.07, 0.38, 0.07), "6B4428")

func _roof() -> void:
    var tile: Array[String] = ["5C5A52", "6A675E", "4E4C46", "736F64", "58564E", "646158"]
    var moss: Array[String] = ["546644", "4A5C3C", "5E704C"]
    tri(Vector3(-0.80, 1.66, -0.46), Vector3(0.80, 1.66, -0.46), Vector3(0.80, 1.08, 0.40), "3E3830")
    tri(Vector3(-0.80, 1.66, -0.46), Vector3(0.80, 1.08, 0.40), Vector3(-0.80, 1.08, 0.40), "3E3830")
    tri(Vector3(-0.80, 1.66, -0.46), Vector3(-0.80, 1.08, 0.40), Vector3(-0.80, 1.06, -0.46), "5C3A24")
    tri(Vector3(0.80, 1.66, -0.46), Vector3(0.80, 1.06, -0.46), Vector3(0.80, 1.08, 0.40), "6B4428")
    box(Vector3(0.0, 1.60, -0.48), Vector3(1.64, 0.10, 0.08), "5C3A24")
    beam(Vector3(-0.78, 1.64, -0.44), Vector3(-0.78, 1.10, 0.42), 0.05, "4A2E1C")
    beam(Vector3(0.78, 1.63, -0.44), Vector3(0.78, 1.09, 0.42), 0.05, "6B4428")
    beam(Vector3(-0.58, 1.63, -0.42), Vector3(-0.58, 1.12, 0.36), 0.045, "5C3A24")
    beam(Vector3(0.54, 1.62, -0.42), Vector3(0.56, 1.11, 0.36), 0.045, "4A2E1C")
    for course: int in 8:
        var t: float = float(course) / 7.0
        var z: float = lerpf(-0.40, 0.34, t)
        var y: float = lerpf(1.64, 1.12, t)
        for col: int in 7:
            var x: float = -0.66 + float(col) * 0.22
            var slip: float = 0.0
            if course == 5 and col == 4:
                slip = 0.028
            var z0: float = z - 0.055
            var z1: float = z + 0.055
            var y0: float = y + 0.040 + slip
            var y1: float = y - 0.038 + slip
            beam(Vector3(x, y0, z0), Vector3(x + 0.018, y1, z1), 0.072, _pick(tile, course + col * 2))
        if course == 2 or course == 6:
            box(Vector3(-0.38 + float(course) * 0.07, y + 0.055, z), Vector3(0.16, 0.03, 0.10), _pick(moss, course))

func _fittings() -> void:
    beam(Vector3(-0.82, 1.06, 0.46), Vector3(0.82, 1.05, 0.47), 0.07, "C4A04A")
    box(Vector3(-0.84, 1.06, 0.46), Vector3(0.04, 0.08, 0.08), "B8923E")
    box(Vector3(0.84, 1.05, 0.47), Vector3(0.04, 0.08, 0.08), "D4B45A")
    rod(Vector3(0.68, 1.04, 0.46), Vector3(0.68, 0.46, 0.34), 0.028, "C4A04A", 7)
    rod(Vector3(0.68, 0.46, 0.34), Vector3(0.42, 1.03, 0.18), 0.026, "B8923E", 7)
    box(Vector3(-0.34, 0.60, 0.385), Vector3(0.07, 0.56, 0.03), "6B4428")
    box(Vector3(-0.34, 0.54, 0.405), Vector3(0.032, 0.38, 0.025), "3A8A92")
    rod(Vector3(-0.34, 0.86, 0.40), Vector3(-0.34, 0.90, 0.40), 0.022, "8A7A3A", 6)
    rod(Vector3(-0.34, 0.32, 0.40), Vector3(-0.34, 0.36, 0.40), 0.022, "7A6840", 6)
    rod(Vector3(0.16, 0.38, 0.36), Vector3(0.16, 0.38, 0.50), 0.022, "8A7A3A", 7)
    cone(Vector3(0.16, 0.38, 0.50), Vector3(0.16, 0.34, 0.56), 0.022, 0.016, "A09050", 7)
    rod(Vector3(0.16, 0.34, 0.54), Vector3(0.16, 0.26, 0.54), 0.012, "4A8A9A", 6)
    cone(Vector3(0.20, 0.20, 0.56), Vector3(0.20, 0.34, 0.56), 0.09, 0.11, "3A5A4C", 8)
    rod(Vector3(0.20, 0.34, 0.56), Vector3(0.20, 0.355, 0.56), 0.10, "4A8A9A", 8)
    cone(Vector3(0.28, 0.33, 0.60), Vector3(0.30, 0.22, 0.64), 0.025, 0.018, "3A7A8A", 6)
    box(Vector3(-0.60, 0.20, 0.58), Vector3(0.18, 0.04, 0.12), "5C5A52")
    beam(Vector3(-0.68, 0.22, 0.54), Vector3(-0.52, 0.28, 0.66), 0.05, "6A675E")

func build() -> void:
    _plinth()
    _tank()
    _roof()
    _fittings()
