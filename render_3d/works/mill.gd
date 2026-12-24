extends "res://render_3d/joinery.gd"

func build() -> void:
    box(Vector3(0.0, 0.05, 0.0), Vector3(5.5, 0.1, 4.1), "5C564C")
    box(Vector3(0.0, 0.11, 0.04), Vector3(4.08, 0.06, 2.68), "1C1A18")
    _shell()
    _arches()
    _sluice()
    _floor()
    _ivy()
    _clutter()

func _grit(i: int) -> String:
    var t: Array[String] = ["8B8579", "9C968A", "78736A", "A49E92", "6C6860", "847F75", "938C80"]
    return t[i % t.size()]

func _moss(i: int) -> String:
    var t: Array[String] = ["4A6B3A", "5A7840", "3C5830", "6A8848"]
    return t[i % t.size()]

func _oak(i: int) -> String:
    var t: Array[String] = ["5A3824", "4A2C1A", "6A4430", "3E2616", "704830"]
    return t[i % t.size()]

func _shell() -> void:
    box(Vector3(-1.525, 1.12, 1.6), Vector3(1.95, 2.08, 0.4), _grit(1))
    box(Vector3(1.525, 1.12, 1.6), Vector3(1.95, 2.08, 0.4), _grit(2))
    box(Vector3(0.0, 2.18, 1.6), Vector3(1.22, 0.2, 0.44), _grit(3))
    box(Vector3(0.0, 2.4, 1.6), Vector3(5.0, 0.24, 0.4), _grit(4))
    box(Vector3(-2.2, 3.05, 1.6), Vector3(0.6, 1.06, 0.4), _grit(5))
    box(Vector3(0.0, 3.05, 1.6), Vector3(2.2, 1.06, 0.4), _grit(6))
    box(Vector3(2.2, 2.98, 1.6), Vector3(0.6, 0.92, 0.4), _grit(7))
    box(Vector3(-1.55, 4.28, 1.6), Vector3(1.9, 0.52, 0.4), _grit(8))
    box(Vector3(0.55, 4.16, 1.6), Vector3(1.7, 0.36, 0.4), _grit(9))
    box(Vector3(2.05, 3.86, 1.6), Vector3(0.9, 0.28, 0.4), _grit(10))
    box(Vector3(-1.55, 1.18, -1.6), Vector3(1.9, 2.2, 0.4), _grit(11))
    box(Vector3(1.55, 1.18, -1.6), Vector3(1.9, 2.2, 0.4), _grit(12))
    box(Vector3(0.0, 2.22, -1.6), Vector3(1.2, 0.16, 0.42), _grit(13))
    box(Vector3(-2.15, 3.2, -1.6), Vector3(0.7, 1.84, 0.4), _grit(14))
    box(Vector3(2.15, 3.2, -1.6), Vector3(0.7, 1.84, 0.4), _grit(15))
    box(Vector3(0.0, 2.42, -1.6), Vector3(3.6, 0.28, 0.4), _grit(16))
    box(Vector3(0.0, 4.22, -1.6), Vector3(5.0, 0.96, 0.4), _grit(17))
    box(Vector3(-2.3, 0.5, -0.78), Vector3(0.4, 0.84, 1.24), _grit(18))
    box(Vector3(-2.3, 0.5, 1.08), Vector3(0.4, 0.84, 0.64), _grit(19))
    box(Vector3(-2.3, 1.62, 0.0), Vector3(0.4, 1.4, 2.8), _grit(20))
    box(Vector3(-2.3, 3.12, -0.85), Vector3(0.4, 1.6, 1.1), _grit(21))
    box(Vector3(-2.3, 3.12, 0.95), Vector3(0.4, 1.6, 0.9), _grit(22))
    box(Vector3(-2.3, 2.42, 0.05), Vector3(0.4, 0.2, 0.9), _grit(23))
    box(Vector3(-2.3, 4.18, 0.0), Vector3(0.4, 0.52, 2.8), _grit(24))
    box(Vector3(2.3, 1.12, -0.72), Vector3(0.4, 2.08, 1.36), _grit(25))
    box(Vector3(2.3, 1.12, 0.92), Vector3(0.4, 2.08, 0.96), _grit(26))
    box(Vector3(2.3, 2.22, 0.1), Vector3(0.42, 0.16, 0.7), _grit(27))
    box(Vector3(2.3, 3.02, -0.85), Vector3(0.4, 1.44, 1.1), _grit(28))
    box(Vector3(2.3, 3.02, 0.95), Vector3(0.4, 1.44, 0.9), _grit(29))
    box(Vector3(2.3, 2.4, 0.05), Vector3(0.4, 0.2, 0.88), _grit(30))
    box(Vector3(2.3, 3.78, -0.7), Vector3(0.4, 0.36, 1.4), _grit(31))
    box(Vector3(2.3, 3.62, 1.05), Vector3(0.4, 0.22, 0.7), _grit(32))
    box(Vector3(-2.92, 0.22, 0.3), Vector3(0.84, 0.28, 0.18), "6E6A62")
    box(Vector3(-2.92, 0.22, -0.28), Vector3(0.84, 0.28, 0.18), "78736A")
    box(Vector3(-2.92, 0.08, 0.01), Vector3(0.84, 0.08, 0.42), "161412")
    box(Vector3(-2.18, 0.5, 0.3), Vector3(0.16, 0.78, 0.86), "12100E")
    _courses()
    _sills()

func _courses() -> void:
    for i: int in range(8):
        var x: float = -2.15 + float(i) * 0.58
        box(Vector3(x, 0.42, 1.84), Vector3(0.5, 0.28, 0.1), _grit(i + 3))
        box(Vector3(x + 0.12, 1.18, 1.84), Vector3(0.46, 0.26, 0.1), _grit(i + 8))
        box(Vector3(x - 0.08, 4.42, -1.84), Vector3(0.48, 0.22, 0.1), _grit(i + 14))
    for j: int in range(6):
        var z: float = -1.15 + float(j) * 0.46
        box(Vector3(-2.54, 1.55, z), Vector3(0.1, 0.26, 0.4), _grit(j + 4))
        box(Vector3(2.54, 1.48, z + 0.08), Vector3(0.1, 0.24, 0.38), _grit(j + 11))
    for k: int in range(5):
        box(Vector3(-2.2 + float(k) * 1.05, 4.56, 1.6), Vector3(0.7, 0.08, 0.36), _moss(k))
        box(Vector3(-2.1 + float(k) * 1.0, 4.74, -1.6), Vector3(0.66, 0.08, 0.36), _moss(k + 2))

func _sills() -> void:
    box(Vector3(-1.5, 2.5, 1.84), Vector3(0.86, 0.1, 0.12), _grit(21))
    box(Vector3(1.5, 2.5, 1.84), Vector3(0.86, 0.1, 0.12), _grit(22))
    box(Vector3(0.0, 2.28, -1.84), Vector3(1.05, 0.1, 0.12), _grit(23))
    box(Vector3(-2.54, 2.5, 0.05), Vector3(0.12, 0.1, 0.86), _grit(24))
    box(Vector3(2.54, 2.48, 0.05), Vector3(0.12, 0.1, 0.84), _grit(25))
    box(Vector3(1.5, 0.92, 1.84), Vector3(0.78, 0.1, 0.12), _grit(26))
    box(Vector3(1.5, 1.42, 1.62), Vector3(0.62, 0.78, 0.12), "1A1814")
    box(Vector3(-1.5, 3.04, 1.62), Vector3(0.7, 0.96, 0.12), "161412")
    box(Vector3(1.5, 2.98, 1.62), Vector3(0.7, 0.86, 0.12), "141210")
    box(Vector3(0.0, 3.18, -1.62), Vector3(0.92, 1.12, 0.12), "12100E")
    box(Vector3(-2.32, 3.04, 0.05), Vector3(0.12, 0.96, 0.78), "161412")
    box(Vector3(2.32, 3.0, 0.05), Vector3(0.12, 0.9, 0.76), "141210")

func _arches() -> void:
    _arch_z(-1.5, 3.52, 1.6, 0.4, 0.18, 1)
    _arch_z(1.5, 3.46, 1.6, 0.38, 0.16, 4)
    _arch_z(0.0, 3.72, -1.6, 0.46, 0.18, 8)
    _arch_x(-2.3, 3.52, 0.05, 0.4, 0.18, 12)
    _arch_x(2.3, 3.46, 0.05, 0.38, 0.16, 16)
    beam(Vector3(-1.5, 3.92, 1.6), Vector3(-1.5, 4.12, 1.6), 0.2, _grit(2))
    beam(Vector3(0.0, 4.18, -1.6), Vector3(0.0, 4.4, -1.6), 0.22, _grit(5))
    box(Vector3(1.72, 3.78, 1.6), Vector3(0.22, 0.16, 0.38), _grit(19))
    box(Vector3(2.3, 3.7, 0.28), Vector3(0.38, 0.14, 0.2), _grit(20))

func _arch_z(cx: float, cy: float, cz: float, radius: float, thick: float, seed: int) -> void:
    for i: int in range(7):
        var am: float = PI * (float(i) + 0.5) / 7.0
        var p0: Vector3 = Vector3(cx + cos(am) * radius, cy + sin(am) * radius, cz)
        var p1: Vector3 = Vector3(cx + cos(am) * (radius + thick), cy + sin(am) * (radius + thick), cz)
        beam(p0, p1, 0.2, _grit(seed + i))

func _arch_x(cx: float, cy: float, cz: float, radius: float, thick: float, seed: int) -> void:
    for i: int in range(7):
        var am: float = PI * (float(i) + 0.5) / 7.0
        var p0: Vector3 = Vector3(cx, cy + sin(am) * radius, cz + cos(am) * radius)
        var p1: Vector3 = Vector3(cx, cy + sin(am) * (radius + thick), cz + cos(am) * (radius + thick))
        beam(p0, p1, 0.2, _grit(seed + i))

func _sluice() -> void:
    for i: int in range(4):
        var z: float = -0.08 + float(i) * 0.18
        var lean: float = 0.04 * float(i % 2)
        beam(Vector3(-2.56, 0.14, z), Vector3(-2.52 + lean, 0.78 - 0.06 * float(i), z + 0.02), 0.12, _oak(i))
    beam(Vector3(-2.58, 0.42, -0.12), Vector3(-2.58, 0.42, 0.7), 0.06, "6B3828")
    beam(Vector3(-2.58, 0.68, -0.1), Vector3(-2.58, 0.62, 0.68), 0.05, "8B4A32")
    rod(Vector3(-2.62, 0.86, 0.3), Vector3(-2.08, 0.86, 0.3), 0.045, "7A4030", 7)
    rod(Vector3(-2.7, 0.86, 0.3), Vector3(-2.62, 0.86, 0.3), 0.07, "8A7A42", 7)
    box(Vector3(-2.54, 0.92, -0.18), Vector3(0.08, 0.16, 0.1), "6B6A38")
    box(Vector3(-2.54, 0.92, 0.78), Vector3(0.08, 0.16, 0.1), "8A7A42")
    beam(Vector3(-0.48, 0.16, 1.86), Vector3(-0.42, 1.92, 1.9), 0.1, _oak(2))
    beam(Vector3(0.38, 0.18, 1.84), Vector3(0.46, 1.55, 1.92), 0.09, _oak(4))
    box(Vector3(0.0, 2.08, 1.86), Vector3(1.18, 0.12, 0.14), _oak(1))

func _floor() -> void:
    for i: int in range(6):
        var x: float = -1.7 + float(i) * 0.68
        beam(Vector3(x, 2.32, -1.32), Vector3(x, 2.32, 1.32), 0.12, _oak(i))
    for j: int in range(5):
        var z: float = -1.05 + float(j) * 0.38
        box(Vector3(-0.55, 2.42, z), Vector3(2.3, 0.06, 0.32), _oak(j + 1))
    box(Vector3(1.15, 2.42, -0.7), Vector3(1.15, 0.06, 0.3), _oak(3))
    beam(Vector3(1.35, 2.28, 0.55), Vector3(1.85, 1.15, 1.15), 0.1, _oak(5))
    beam(Vector3(-0.2, 2.36, 1.2), Vector3(0.55, 0.22, 1.55), 0.11, _oak(0))
    box(Vector3(-1.55, 2.42, 0.85), Vector3(0.7, 0.06, 0.28), _oak(2))

func _ivy() -> void:
    for i: int in range(8):
        var x: float = -1.7 + float(i) * 0.46
        var y1: float = 1.55 + 0.28 * float(i % 4)
        rod(Vector3(x, 0.18, -1.86), Vector3(x + 0.1, y1, -1.9), 0.028, "2A3E24", 6)
        cone(Vector3(x + 0.1, y1, -1.9), Vector3(x + 0.16, y1 + 0.2, -1.96), 0.1, 0.03, "3A5C32", 6)
        cone(Vector3(x - 0.04, y1 * 0.62, -1.88), Vector3(x + 0.08, y1 * 0.62 + 0.16, -1.94), 0.09, 0.025, "4A6B38", 6)
    for k: int in range(6):
        var z: float = -0.9 + float(k) * 0.38
        var y2: float = 1.2 + 0.32 * float(k % 3)
        rod(Vector3(2.54, 0.2, z), Vector3(2.58, y2, z + 0.08), 0.026, "243820", 6)
        cone(Vector3(2.58, y2, z + 0.08), Vector3(2.64, y2 + 0.18, z + 0.12), 0.09, 0.025, "3D5C32", 6)

func _clutter() -> void:
    box(Vector3(-1.85, 0.22, 2.12), Vector3(0.42, 0.24, 0.32), _grit(6))
    box(Vector3(1.95, 0.18, 2.18), Vector3(0.36, 0.18, 0.28), _grit(9))
    box(Vector3(-2.15, 0.16, -2.05), Vector3(0.38, 0.16, 0.3), _moss(1))
    box(Vector3(0.85, 0.2, 2.22), Vector3(0.22, 0.2, 0.22), "C4B89A")
    box(Vector3(0.85, 0.32, 2.22), Vector3(0.24, 0.06, 0.24), "3A6B5C")
    rod(Vector3(0.96, 0.28, 2.22), Vector3(1.08, 0.28, 2.22), 0.025, "2A4A42", 6)
    beam(Vector3(-1.2, 0.16, 2.28), Vector3(-0.35, 0.18, 2.05), 0.1, _oak(3))
    box(Vector3(2.05, 0.28, -1.95), Vector3(0.28, 0.36, 0.22), _grit(15))
    tri(Vector3(-2.48, 0.12, 1.95), Vector3(-2.12, 0.12, 2.18), Vector3(-2.28, 0.34, 2.02), _moss(0))
    box(Vector3(-0.15, 0.2, -0.4), Vector3(0.55, 0.08, 0.18), _oak(4))
    rod(Vector3(2.18, 1.05, 1.82), Vector3(2.18, 1.42, 1.82), 0.03, "8B4A32", 6)
