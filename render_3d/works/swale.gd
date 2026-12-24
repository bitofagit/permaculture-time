extends "res://render_3d/joinery.gd"

func build() -> void:
    _soil()
    _pond()
    _bund()
    _level()
    _growth()

func _soil() -> void:
    box(Vector3(0.0, -0.07, 0.02), Vector3(5.5, 0.14, 4.05), "6B5340")
    box(Vector3(0.06, 0.016, 1.08), Vector3(4.9, 0.032, 1.58), "5A7836")
    box(Vector3(-1.62, 0.02, 0.98), Vector3(1.35, 0.024, 0.72), "4E6C30")
    box(Vector3(1.74, 0.018, 1.22), Vector3(1.15, 0.022, 0.62), "62843C")
    box(Vector3(-0.15, 0.014, -1.58), Vector3(4.5, 0.026, 0.52), "5C4A34")
    box(Vector3(2.15, 0.04, -0.35), Vector3(0.55, 0.08, 0.7), "6A5A42")
    box(Vector3(-2.2, 0.035, 0.15), Vector3(0.48, 0.07, 0.62), "5E4E38")

func _pond() -> void:
    box(Vector3(-0.04, 0.022, -0.8), Vector3(3.9, 0.044, 1.24), "4A4034")
    box(Vector3(-0.06, 0.04, -0.84), Vector3(3.52, 0.03, 1.0), "2C6660")
    box(Vector3(-0.08, 0.058, -0.86), Vector3(3.18, 0.01, 0.78), "3A7A70")
    box(Vector3(-1.55, 0.03, -0.28), Vector3(0.7, 0.05, 0.28), "4E4436")
    box(Vector3(1.62, 0.028, -0.32), Vector3(0.62, 0.046, 0.26), "564838")
    for i in range(8):
        var t: float = float(i) / 7.0
        var x: float = -1.72 + t * 3.42
        var z: float = -1.4 + 0.05 * sin(t * 4.6 + 0.4)
        var mud: String = "5A4A38"
        if i % 2 == 0:
            mud = "514232"
        box(Vector3(x, 0.048, z), Vector3(0.4, 0.07, 0.16), mud)

func _bund() -> void:
    var n: int = 11
    var prev_crest: Vector3 = Vector3.ZERO
    for i in range(n):
        var t: float = float(i) / float(n - 1)
        var x: float = -2.0 + t * 4.0
        var zc: float = 0.16 + 0.24 * sin(t * PI)
        var h: float = 0.4 + 0.05 * sin(t * PI * 2.0 + 0.7)
        var w: float = 0.62 + 0.06 * sin(t * 5.1)
        var earth: String = "6A5340"
        if i % 3 == 0:
            earth = "5E4A38"
        elif i % 3 == 1:
            earth = "725844"
        box(Vector3(x, h * 0.42, zc), Vector3(0.42, h * 0.84, w), earth)
        var grass: String = "5A7A38"
        if i % 2 == 0:
            grass = "4E6E32"
        box(Vector3(x, h * 0.86, zc - 0.02), Vector3(0.4, 0.1, w * 0.78), grass)
        var crest: Vector3 = Vector3(x, h + 0.02, zc + 0.02)
        if i > 0:
            beam(prev_crest, crest, 0.16, "62843C")
        prev_crest = crest
        _stone_face(x, zc + w * 0.48, h, i)
    box(Vector3(-2.12, 0.16, 0.18), Vector3(0.28, 0.32, 0.5), "7A756C")
    box(Vector3(2.1, 0.15, 0.2), Vector3(0.26, 0.3, 0.46), "8A8478")
    box(Vector3(-2.08, 0.34, 0.16), Vector3(0.22, 0.08, 0.28), "4A6B3A")

func _stone_face(x: float, z: float, h: float, i: int) -> void:
    var s0: String = "8A8478"
    var s1: String = "7A756C"
    var s2: String = "9A9488"
    if i % 2 == 0:
        s0 = "7E7A70"
        s1 = "908A80"
    box(Vector3(x - 0.08, 0.1, z), Vector3(0.2, 0.16, 0.14), s0)
    box(Vector3(x + 0.1, 0.12, z + 0.02), Vector3(0.18, 0.18, 0.13), s1)
    if h > 0.38:
        box(Vector3(x + 0.01, 0.26, z - 0.01), Vector3(0.22, 0.14, 0.12), s2)
    if i % 3 == 1:
        box(Vector3(x - 0.04, 0.2, z + 0.04), Vector3(0.12, 0.06, 0.08), "4A6B3A")
    if i == 4:
        box(Vector3(x + 0.06, 0.08, z + 0.08), Vector3(0.16, 0.1, 0.1), "6E6A62")

func _level() -> void:
    var foot_l: Vector3 = Vector3(-0.38, 0.03, 1.32)
    var foot_r: Vector3 = Vector3(0.42, 0.03, 1.44)
    var apex: Vector3 = Vector3(0.03, 1.18, 1.37)
    box(Vector3(-0.38, 0.025, 1.32), Vector3(0.16, 0.05, 0.14), "4A2E1A")
    box(Vector3(0.42, 0.025, 1.44), Vector3(0.15, 0.05, 0.13), "5C3A22")
    beam(foot_l, apex, 0.07, "5C3A22")
    beam(foot_r, apex, 0.068, "6B4428")
    beam(Vector3(-0.24, 0.56, 1.34), Vector3(0.27, 0.58, 1.41), 0.055, "5C3A22")
    rod(apex + Vector3(0.0, 0.02, 0.0), apex + Vector3(0.0, 0.08, 0.0), 0.028, "8A7A48", 7)
    box(Vector3(0.03, 1.2, 1.37), Vector3(0.08, 0.05, 0.07), "C4A35A")
    rod(Vector3(0.03, 1.16, 1.37), Vector3(0.04, 0.22, 1.38), 0.012, "C4B89A", 6)
    cone(Vector3(0.04, 0.22, 1.38), Vector3(0.04, 0.1, 1.38), 0.034, 0.014, "C4782A", 7)
    box(Vector3(0.04, 0.57, 1.375), Vector3(0.05, 0.04, 0.04), "B86A22")
    rod(Vector3(-0.55, 0.02, 1.18), Vector3(-0.52, 0.28, 1.16), 0.018, "6B4428", 6)
    box(Vector3(-0.52, 0.3, 1.16), Vector3(0.07, 0.05, 0.07), "3D6A58")

func _growth() -> void:
    _seedling(Vector3(-1.35, 0.03, 1.15), 0.22, "3D7A38")
    _seedling(Vector3(-1.12, 0.03, 1.28), 0.18, "4A8A40")
    _seedling(Vector3(1.28, 0.03, 1.05), 0.2, "3A7234")
    _seedling(Vector3(1.52, 0.03, 1.22), 0.16, "4A8440")
    _seedling(Vector3(-0.85, 0.03, -0.22), 0.14, "3D7A38")
    _seedling(Vector3(0.95, 0.03, -0.18), 0.15, "46803A")
    for i in range(14):
        var t: float = float(i) / 13.0
        var x: float = -2.15 + t * 4.3
        var z: float = 0.72 + 0.18 * sin(t * 6.2 + 0.3)
        if i == 6 or i == 7:
            z = 1.62
        _tuft(Vector3(x, 0.03, z), 0.11 + 0.03 * sin(float(i) * 1.7), i)
    for i in range(6):
        var u: float = float(i) / 5.0
        var gx: float = -1.9 + u * 3.8
        var gz: float = 0.18 + 0.22 * sin(u * PI) - 0.28
        _tuft(Vector3(gx, 0.42 + 0.04 * sin(u * PI), gz), 0.09, i + 3)
    box(Vector3(1.85, 0.07, 1.48), Vector3(0.16, 0.1, 0.14), "3D6A58")
    cone(Vector3(1.85, 0.12, 1.48), Vector3(1.85, 0.2, 1.48), 0.07, 0.05, "C8C2A8", 7)

func _seedling(p: Vector3, h: float, leaf: String) -> void:
    rod(p, p + Vector3(0.01, h, 0.0), 0.014, "4A6B32", 6)
    var top: Vector3 = p + Vector3(0.01, h, 0.0)
    tri(top, top + Vector3(0.09, 0.03, 0.02), top + Vector3(0.03, 0.07, 0.07), leaf)
    tri(top, top + Vector3(-0.08, 0.025, 0.03), top + Vector3(-0.02, 0.065, -0.06), leaf)
    tri(top, top + Vector3(0.02, 0.04, -0.08), top + Vector3(-0.05, 0.06, -0.03), "4E8A3C")

func _tuft(p: Vector3, h: float, i: int) -> void:
    var g: String = "5A7A38"
    if i % 3 == 0:
        g = "4A6B32"
    elif i % 3 == 1:
        g = "6B8F42"
    cone(p, p + Vector3(0.01, h, 0.0), 0.045, 0.012, g, 6)
    cone(p + Vector3(0.04, 0.0, 0.02), p + Vector3(0.05, h * 0.78, 0.01), 0.032, 0.012, "62843C", 5)
    cone(p + Vector3(-0.035, 0.0, -0.015), p + Vector3(-0.04, h * 0.7, -0.02), 0.03, 0.012, "4E6E32", 5)
