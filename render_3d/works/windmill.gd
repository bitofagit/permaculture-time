extends "res://render_3d/joinery.gd"

func build() -> void:
    _stone_pads()
    _lattice_tower()
    _ladder()
    _drop_pipe()
    _platform_and_head()
    _rotor()
    _tail()
    _trough()
    _yard_bits()

func _tone(i: int, a: String, b: String, c: String) -> String:
    var k: int = i % 3
    if k == 0:
        return a
    if k == 1:
        return b
    return c

func _corner(ix: int, iz: int, level: int) -> Vector3:
    var t: float = float(level) / 5.0
    var half: float = lerpf(0.56, 0.28, t)
    var sx: float = -1.0
    var sz: float = -1.0
    if ix == 1:
        sx = 1.0
    if iz == 1:
        sz = 1.0
    return Vector3(sx * half, 0.16 + t * 3.78, sz * half)

func _stone_pads() -> void:
    for ix: int in range(2):
        for iz: int in range(2):
            var p: Vector3 = _corner(ix, iz, 0)
            box(Vector3(p.x, 0.07, p.z), Vector3(0.34, 0.14, 0.34), _tone(ix + iz * 2, "7C776A", "6E6A5E", "868174"))
            box(Vector3(p.x + 0.05, 0.148, p.z - 0.04), Vector3(0.16, 0.04, 0.14), _tone(ix + iz, "5C6A46", "536240", "68764E"))

func _lattice_tower() -> void:
    for ix: int in range(2):
        for iz: int in range(2):
            beam(_corner(ix, iz, 0), _corner(ix, iz, 5), 0.055, "9AA19B")
    for level: int in range(6):
        var zinc: String = _tone(level, "B6BCB6", "A8AFA9", "C4C9C3")
        beam(_corner(0, 0, level), _corner(1, 0, level), 0.038, zinc)
        beam(_corner(0, 1, level), _corner(1, 1, level), 0.038, zinc)
        beam(_corner(0, 0, level), _corner(0, 1, level), 0.038, zinc)
        beam(_corner(1, 0, level), _corner(1, 1, level), 0.038, zinc)
        if level < 5:
            var brace: String = _tone(level + 1, "8F9690", "9BA29C", "868D87")
            beam(_corner(0, 0, level), _corner(1, 0, level + 1), 0.028, brace)
            beam(_corner(1, 0, level), _corner(0, 0, level + 1), 0.028, brace)
            beam(_corner(0, 1, level), _corner(1, 1, level + 1), 0.028, brace)
            beam(_corner(1, 1, level), _corner(0, 1, level + 1), 0.028, brace)
            beam(_corner(0, 0, level), _corner(0, 1, level + 1), 0.028, brace)
            beam(_corner(0, 1, level), _corner(0, 0, level + 1), 0.028, brace)
            beam(_corner(1, 0, level), _corner(1, 1, level + 1), 0.028, brace)
            beam(_corner(1, 1, level), _corner(1, 0, level + 1), 0.028, brace)

func _ladder() -> void:
    rod(Vector3(0.64, 0.18, 0.10), Vector3(0.36, 3.90, 0.10), 0.022, "8A908A", 6)
    rod(Vector3(0.64, 0.18, -0.16), Vector3(0.36, 3.90, -0.16), 0.022, "7E847E", 6)
    for i: int in range(11):
        var t: float = float(i) / 10.0
        var y: float = lerpf(0.34, 3.74, t)
        var x: float = lerpf(0.62, 0.38, t)
        beam(Vector3(x, y, 0.10), Vector3(x, y, -0.16), 0.026, _tone(i, "A7ADA7", "969C96", "B4BAB4"))

func _drop_pipe() -> void:
    rod(Vector3(0.0, 0.22, 0.0), Vector3(0.0, 3.94, 0.0), 0.028, "8E9690", 6)
    rod(Vector3(0.0, 0.46, 0.0), Vector3(1.18, 0.46, 0.18), 0.024, "7A8450", 6)
    cone(Vector3(1.18, 0.46, 0.18), Vector3(1.28, 0.40, 0.20), 0.034, 0.026, "B8923A", 6)

func _platform_and_head() -> void:
    box(Vector3(0.0, 4.00, 0.0), Vector3(0.78, 0.07, 0.78), "6A4A32")
    box(Vector3(0.0, 4.18, -0.04), Vector3(0.42, 0.28, 0.50), "3F6B64")
    box(Vector3(0.0, 4.34, -0.04), Vector3(0.36, 0.08, 0.44), "8E9690")
    box(Vector3(0.0, 4.18, 0.22), Vector3(0.28, 0.10, 0.04), "C4A24A")
    box(Vector3(0.14, 4.12, 0.18), Vector3(0.08, 0.08, 0.06), "8A6E2C")
    rod(Vector3(0.0, 4.18, 0.18), Vector3(0.0, 4.18, 0.46), 0.055, "B8923A", 8)
    cone(Vector3(0.0, 4.18, 0.46), Vector3(0.0, 4.18, 0.58), 0.07, 0.024, "C4A24A", 8)
    box(Vector3(-0.16, 4.08, 0.08), Vector3(0.08, 0.10, 0.08), "7A8450")
    box(Vector3(0.22, 4.04, -0.22), Vector3(0.10, 0.06, 0.10), "5A3A24")

func _rotor() -> void:
    var hub: Vector3 = Vector3(0.0, 4.18, 0.50)
    rod(hub + Vector3(0.0, 0.0, -0.05), hub + Vector3(0.0, 0.0, 0.07), 0.11, "A67C32", 8)
    for i: int in range(16):
        var a: float = float(i) * TAU / 16.0
        var ca: float = cos(a)
        var sa: float = sin(a)
        var inner: Vector3 = hub + Vector3(ca * 0.14, sa * 0.14, 0.02)
        var outer: Vector3 = hub + Vector3(ca * 0.84, sa * 0.84, 0.07)
        beam(inner, outer, 0.048, _tone(i, "C5CAC4", "AEB4AE", "B8BEB8"))
        var a2: float = float(i + 1) * TAU / 16.0
        var tip_a: Vector3 = hub + Vector3(ca * 0.80, sa * 0.80, 0.066)
        var tip_b: Vector3 = hub + Vector3(cos(a2) * 0.80, sin(a2) * 0.80, 0.066)
        beam(tip_a, tip_b, 0.024, "9AA19B")

func _tail() -> void:
    beam(Vector3(0.0, 4.20, -0.28), Vector3(0.03, 4.22, -1.16), 0.04, "8E9690")
    rod(Vector3(0.0, 4.18, -0.22), Vector3(0.02, 4.22, -0.36), 0.032, "B8923A", 6)
    box(Vector3(0.03, 4.28, -1.22), Vector3(0.042, 0.54, 0.48), "C43A28")
    box(Vector3(0.03, 4.08, -1.22), Vector3(0.05, 0.08, 0.50), "9A2C1E")
    box(Vector3(0.03, 4.48, -1.08), Vector3(0.048, 0.12, 0.18), "D44832")
    box(Vector3(0.03, 4.28, -1.44), Vector3(0.046, 0.22, 0.08), "A83224")

func _trough() -> void:
    var cx: float = 1.50
    var cz: float = 0.18
    box(Vector3(cx, 0.16, cz), Vector3(1.48, 0.06, 0.46), "4E321E")
    box(Vector3(cx, 0.34, cz), Vector3(1.34, 0.04, 0.32), "3E5C60")
    for s: int in range(4):
        var y: float = 0.23 + float(s) * 0.09
        box(Vector3(cx, y, cz + 0.26), Vector3(1.54, 0.075, 0.055), _tone(s, "6B4530", "5A3A24", "745038"))
        box(Vector3(cx, y, cz - 0.26), Vector3(1.54, 0.075, 0.055), _tone(s + 1, "6B4530", "5A3A24", "745038"))
    box(Vector3(cx - 0.76, 0.36, cz), Vector3(0.06, 0.40, 0.52), "5C3A24")
    box(Vector3(cx + 0.76, 0.36, cz), Vector3(0.06, 0.40, 0.52), "6B4530")
    box(Vector3(cx - 0.38, 0.36, cz), Vector3(0.05, 0.42, 0.58), "4A4E4C")
    box(Vector3(cx + 0.40, 0.36, cz), Vector3(0.05, 0.42, 0.58), "3E4240")
    box(Vector3(cx - 0.62, 0.08, cz - 0.16), Vector3(0.10, 0.16, 0.10), "5A3A24")
    box(Vector3(cx - 0.62, 0.08, cz + 0.16), Vector3(0.10, 0.16, 0.10), "5A3A24")
    box(Vector3(cx + 0.62, 0.08, cz - 0.16), Vector3(0.10, 0.16, 0.10), "6B4530")
    box(Vector3(cx + 0.62, 0.08, cz + 0.16), Vector3(0.10, 0.16, 0.10), "6B4530")
    box(Vector3(cx + 0.18, 0.54, cz + 0.26), Vector3(0.22, 0.05, 0.06), "745038")

func _yard_bits() -> void:
    cone(Vector3(2.22, 0.04, 0.64), Vector3(2.22, 0.28, 0.64), 0.11, 0.13, "6B4530", 7)
    box(Vector3(2.22, 0.30, 0.64), Vector3(0.24, 0.04, 0.24), "5A3A24")
    rod(Vector3(2.12, 0.30, 0.64), Vector3(2.32, 0.30, 0.64), 0.022, "8A6E2C", 6)
    box(Vector3(-1.16, 0.08, 0.58), Vector3(0.40, 0.16, 0.30), "6E6A5E")
    box(Vector3(-1.10, 0.175, 0.54), Vector3(0.20, 0.05, 0.16), "5C6A46")
    box(Vector3(-0.92, 0.06, -0.72), Vector3(0.28, 0.12, 0.22), "7C776A")
    box(Vector3(-0.88, 0.13, -0.70), Vector3(0.14, 0.04, 0.12), "536240")
