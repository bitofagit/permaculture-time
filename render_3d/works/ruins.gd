extends "res://render_3d/joinery.gd"

func build() -> void:
    _hill()
    _kiln_wall()
    _inner_pot()
    _draw_arch()
    _buttress(-1.58, 0.12, 1.05, 1)
    _buttress(1.54, -0.08, 0.88, 2)
    _buttress(-1.28, -1.02, 0.70, 3)
    _sill_and_moss()
    _bracken()
    _scatter()
    _relics()

func _tone(i: int) -> String:
    var tones: Array[String] = ["8A8478", "9A9084", "746E64", "A09078", "B89A70", "6A665C", "C4A878", "948878", "7E786C", "A89880"]
    return tones[absi(i) % tones.size()]

func _hill() -> void:
    box(Vector3(0.0, 0.05, 0.10), Vector3(2.70, 0.10, 2.50), "4E4638")
    box(Vector3(0.05, 0.07, -0.88), Vector3(3.30, 0.14, 1.35), "6A5A40")
    box(Vector3(-0.35, 0.12, -1.18), Vector3(2.40, 0.20, 0.58), "5C4C36")
    box(Vector3(0.72, 0.08, 0.98), Vector3(1.55, 0.12, 0.62), "5A4E38")
    box(Vector3(-1.10, 0.09, -0.55), Vector3(0.85, 0.14, 0.70), "62543C")

func _kiln_wall() -> void:
    var n: int = 12
    for c: int in range(9):
        var y: float = 0.19 + float(c) * 0.36
        var r: float = 1.22 - float(c) * 0.014
        for s: int in range(n):
            if _skip_wall(c, s):
                continue
            var a0: float = (float(s) + 0.06) * TAU / float(n)
            var a1: float = (float(s) + 0.94) * TAU / float(n)
            var p0: Vector3 = Vector3(cos(a0) * r, y, sin(a0) * r - 0.10)
            var p1: Vector3 = Vector3(cos(a1) * r, y + float((s + c) % 3) * 0.008, sin(a1) * r - 0.10)
            var hex: String = _tone(c * 5 + s * 3)
            if (c * 3 + s) % 7 == 0:
                hex = "C9A56A"
            beam(p0, p1, 0.34, hex)
            if c >= 7 and (s + c) % 2 == 0:
                var cap: Vector3 = Vector3((p0.x + p1.x) * 0.5, y + 0.22, (p0.z + p1.z) * 0.5)
                box(cap, Vector3(0.28, 0.14, 0.24), _tone(s + 11))
            if c < 4 and (s + c) % 3 == 0:
                _wall_moss(p0, p1, y)

func _skip_wall(c: int, s: int) -> bool:
    if c <= 2 and s == 3:
        return true
    if c == 0 and (s == 2 or s == 4):
        return true
    if c == 8 and (s == 1 or s == 4 or s == 8 or s == 10):
        return true
    if c == 7 and (s == 2 or s == 9):
        return true
    if c >= 6 and s == 4:
        return true
    if c == 5 and s == 1:
        return true
    return false

func _wall_moss(p0: Vector3, p1: Vector3, y: float) -> void:
    var mx: float = (p0.x + p1.x) * 0.5
    var mz: float = (p0.z + p1.z) * 0.5
    var nx: float = mx
    var nz: float = mz + 0.10
    var nl: float = sqrt(nx * nx + nz * nz)
    if nl < 0.02:
        return
    var ox: float = mx + nx / nl * 0.20
    var oz: float = mz + nz / nl * 0.20
    box(Vector3(ox, y - 0.05, oz), Vector3(0.18, 0.08, 0.12), "4A6A38")

func _inner_pot() -> void:
    cone(Vector3(0.0, 0.10, -0.10), Vector3(0.0, 2.92, -0.10), 0.90, 0.76, "1C1814", 10)
    cone(Vector3(0.0, 0.12, -0.10), Vector3(0.0, 0.26, -0.10), 0.86, 0.84, "2A241C", 10)
    box(Vector3(0.0, 0.55, 0.62), Vector3(0.58, 0.92, 0.42), "141210")

func _draw_arch() -> void:
    box(Vector3(-0.44, 0.54, 1.02), Vector3(0.30, 1.04, 0.34), "8A8070")
    box(Vector3(0.46, 0.50, 1.00), Vector3(0.28, 0.96, 0.32), "9A9080")
    box(Vector3(-0.46, 1.12, 1.04), Vector3(0.26, 0.22, 0.30), "A09078")
    beam(Vector3(-0.40, 1.10, 1.10), Vector3(-0.16, 1.30, 1.12), 0.16, "A09078")
    beam(Vector3(-0.16, 1.30, 1.12), Vector3(0.14, 1.32, 1.10), 0.16, "C4A878")
    beam(Vector3(0.14, 1.32, 1.10), Vector3(0.42, 1.04, 1.08), 0.16, "8C8478")
    box(Vector3(0.38, 1.18, 1.06), Vector3(0.18, 0.16, 0.22), "7A7468")
    beam(Vector3(-0.58, 1.24, 1.06), Vector3(0.18, 1.16, 1.18), 0.10, "5C4030")
    beam(Vector3(0.22, 1.08, 1.16), Vector3(0.52, 0.92, 1.22), 0.09, "4A3428")

func _buttress(x: float, z: float, h: float, seed: int) -> void:
    var lean: float = 0.10 if x > 0.0 else -0.10
    box(Vector3(x, 0.22, z), Vector3(0.72, 0.44, 0.86), _tone(seed * 4))
    box(Vector3(x + lean * 0.6, 0.22 + h * 0.30, z - 0.04), Vector3(0.54, h * 0.52, 0.64), _tone(seed * 7 + 2))
    box(Vector3(x + lean * 1.1, 0.20 + h * 0.64, z + 0.05), Vector3(0.38, h * 0.36, 0.44), "B89A70")
    box(Vector3(x + lean * 1.6, 0.16 + h * 0.80, z + 0.10), Vector3(0.24, 0.16, 0.22), _tone(seed + 9))
    box(Vector3(x + lean * 0.4, 0.10, z + 0.28), Vector3(0.20, 0.10, 0.16), "3E5C32")
    if seed == 2:
        box(Vector3(x + 0.28, 0.12, z + 0.22), Vector3(0.22, 0.14, 0.18), "8A8478")

func _sill_and_moss() -> void:
    box(Vector3(-0.24, 0.08, 1.20), Vector3(0.40, 0.12, 0.28), "8A8478")
    beam(Vector3(0.10, 0.07, 1.18), Vector3(0.42, 0.05, 1.32), 0.12, "7A7468")
    box(Vector3(0.06, 0.05, 1.16), Vector3(0.20, 0.06, 0.16), "4A6A38")
    box(Vector3(-0.92, 0.38, 0.52), Vector3(0.20, 0.10, 0.22), "3E5C32")
    box(Vector3(0.88, 0.28, 0.48), Vector3(0.18, 0.08, 0.20), "4A6A38")
    box(Vector3(-0.20, 0.22, -1.22), Vector3(0.28, 0.10, 0.16), "3D5A32")
    box(Vector3(0.55, 0.46, -1.18), Vector3(0.22, 0.08, 0.14), "4E6A3A")
    box(Vector3(-1.18, 0.18, 0.08), Vector3(0.16, 0.08, 0.24), "456434")

func _bracken() -> void:
    for i: int in range(13):
        var a: float = float(i) * 0.48 + 0.55
        var rad: float = 1.48 + float(i % 3) * 0.10
        var x: float = cos(a) * rad
        var z: float = sin(a) * rad * 0.70 - 0.08
        if z > 0.95 and absf(x) < 0.62:
            continue
        _fern(x, z, 0.40 + float(i % 4) * 0.05, i)

func _fern(x: float, z: float, h: float, i: int) -> void:
    var top: Vector3 = Vector3(x + 0.04, h, z - 0.03)
    rod(Vector3(x, 0.05, z), top, 0.025, "5A4A28", 6)
    var col: String = "6B5A28"
    if i % 2 == 0:
        col = "4E5A30"
    tri(top, Vector3(x - 0.22, h * 0.55, z + 0.08), Vector3(x - 0.06, h * 0.72, z - 0.16), col)
    tri(top, Vector3(x + 0.20, h * 0.50, z + 0.10), Vector3(x + 0.08, h * 0.70, z - 0.14), "7A6230")
    tri(top, Vector3(x + 0.04, h * 0.62, z + 0.22), Vector3(x - 0.10, h * 0.48, z + 0.16), "5A4E28")

func _scatter() -> void:
    box(Vector3(-0.88, 0.09, 1.26), Vector3(0.28, 0.16, 0.22), "8C8478")
    box(Vector3(0.98, 0.08, 1.16), Vector3(0.24, 0.14, 0.26), "A09078")
    box(Vector3(1.32, 0.07, 0.52), Vector3(0.22, 0.12, 0.18), "C4A878")
    box(Vector3(-1.42, 0.08, 0.82), Vector3(0.26, 0.14, 0.20), "746E64")
    box(Vector3(0.52, 0.10, -1.32), Vector3(0.30, 0.16, 0.22), "9A9084")
    box(Vector3(-0.38, 0.07, 1.36), Vector3(0.18, 0.12, 0.16), "7E786C")
    beam(Vector3(-1.12, 0.12, 1.12), Vector3(-0.90, 0.10, 1.30), 0.12, "8A8070")
    box(Vector3(1.18, 0.08, -0.72), Vector3(0.20, 0.12, 0.24), "B89A70")

func _relics() -> void:
    rod(Vector3(0.64, 0.16, 1.20), Vector3(0.80, 0.20, 1.32), 0.025, "7A6A40", 6)
    box(Vector3(-1.12, 0.10, 1.02), Vector3(0.16, 0.14, 0.16), "3A6868")
    box(Vector3(-1.12, 0.18, 1.02), Vector3(0.14, 0.04, 0.14), "D8D0C4")
    box(Vector3(0.72, 2.05, 0.78), Vector3(0.12, 0.08, 0.10), "8A7A48")
