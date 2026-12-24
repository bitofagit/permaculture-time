extends "res://render_3d/joinery.gd"

func build() -> void:
    bank()
    stones()
    stakes()
    pleachers()
    shoots()
    foliage()
    berries()
    binders()
    brass_staple()

func bank() -> void:
    box(Vector3(0.0, 0.15, 0.0), Vector3(4.60, 0.30, 0.94), "5c4636")
    box(Vector3(-0.08, 0.32, 0.02), Vector3(4.48, 0.08, 0.88), "4a682e")
    box(Vector3(-1.35, 0.37, 0.22), Vector3(1.55, 0.06, 0.40), "5d7c34")
    box(Vector3(0.85, 0.36, -0.20), Vector3(1.90, 0.05, 0.36), "3e5a26")
    box(Vector3(1.70, 0.37, 0.18), Vector3(0.95, 0.06, 0.34), "547430")
    for i: int in range(11):
        var x: float = -2.10 + float(i) * 0.42
        var z: float = 0.28 + sin(float(i) * 1.3) * 0.10
        var h: float = 0.05 + absf(sin(float(i) * 0.9)) * 0.04
        box(Vector3(x, 0.38 + h * 0.5, z), Vector3(0.16, h, 0.10), "628438")

func stones() -> void:
    for i: int in range(9):
        var x: float = -2.05 + float(i) * 0.50 + sin(float(i) * 2.1) * 0.06
        var w: float = 0.22 + absf(sin(float(i) * 1.4)) * 0.10
        var h: float = 0.12 + absf(cos(float(i) * 1.1)) * 0.08
        var hex: String = "6a6e62"
        if i % 3 == 0:
            hex = "5c6158"
        elif i % 3 == 1:
            hex = "7a8074"
        box(Vector3(x, h * 0.5, 0.50), Vector3(w, h, 0.16), hex)
        box(Vector3(x + 0.04, h + 0.03, 0.50), Vector3(w * 0.55, 0.04, 0.10), "4d6b3a")
        box(Vector3(x - 0.08, h * 0.45, -0.50), Vector3(w * 0.85, h * 0.9, 0.14), "656960")

func stakes() -> void:
    for i: int in range(9):
        var x: float = -2.00 + float(i) * 0.50
        var lean_x: float = sin(float(i) * 1.9) * 0.05
        var lean_z: float = cos(float(i) * 1.3) * 0.03
        var h: float = 1.68 + absf(sin(float(i) * 0.7)) * 0.12
        var hex: String = "6b4a30"
        if i % 2 == 0:
            hex = "5c3d28"
        rod(Vector3(x, 0.30, lean_z * 0.4), Vector3(x + lean_x, h, lean_z), 0.038, hex, 6)
        rod(Vector3(x + lean_x, h - 0.04, lean_z), Vector3(x + lean_x + 0.01, h + 0.08, lean_z), 0.028, "4a3220", 6)

func pleachers() -> void:
    for i: int in range(7):
        var x0: float = -2.20 + float(i) * 0.62
        var z: float = 0.10
        if i % 2 == 0:
            z = -0.10
        var y_cut: float = 0.38
        var y_lay: float = 0.74 + float(i % 3) * 0.08
        var hex: String = "4a3a2c"
        if i % 2 == 1:
            hex = "5a4636"
        rod(Vector3(x0, y_cut, z), Vector3(x0 + 0.28, y_lay, z * 0.4), 0.034, hex, 6)
        rod(Vector3(x0 + 0.28, y_lay, z * 0.4), Vector3(x0 + 1.35, y_lay + 0.04, -z * 0.5), 0.032, hex, 6)
        rod(Vector3(x0 + 1.35, y_lay + 0.04, -z * 0.5), Vector3(minf(x0 + 1.85, 2.22), y_lay - 0.02, z * 0.3), 0.028, "3e3228", 6)
    rod(Vector3(-2.18, 0.40, 0.04), Vector3(-1.62, 0.92, -0.06), 0.042, "4a3220", 6)
    rod(Vector3(-1.62, 0.92, -0.06), Vector3(-0.20, 0.98, 0.08), 0.038, "5c3d28", 6)

func shoots() -> void:
    for i: int in range(14):
        var x: float = -2.00 + float(i) * 0.30 + sin(float(i) * 1.1) * 0.04
        var z: float = sin(float(i) * 1.6) * 0.12
        var y0: float = 0.80 + absf(sin(float(i) * 0.8)) * 0.16
        var h: float = 0.48 + absf(cos(float(i) * 1.2)) * 0.42
        var hex: String = "4d6b32"
        if i % 3 == 0:
            hex = "3f5a28"
        rod(Vector3(x, y0, z), Vector3(x + sin(float(i)) * 0.06, minf(y0 + h, 1.80), z + 0.03), 0.018, hex, 5)

func foliage() -> void:
    for i: int in range(36):
        var x: float = -2.10 + float(i) * 0.118
        var y: float = 0.98 + absf(sin(float(i) * 0.73)) * 0.68
        var z: float = 0.16 + sin(float(i) * 1.4) * 0.10
        var s: float = 0.07 + absf(cos(float(i) * 0.9)) * 0.04
        var hex: String = "3d6b32"
        if i % 4 == 0:
            hex = "4a7a38"
        elif i % 4 == 1:
            hex = "2f5a28"
        elif i % 4 == 2:
            hex = "5c8a40"
        tri(Vector3(x, y, z), Vector3(x + s, y + s * 0.35, z + 0.02), Vector3(x + s * 0.2, y + s, z - 0.03), hex)
        tri(Vector3(x - 0.02, y + 0.04, -z), Vector3(x + s * 0.8, y + 0.02, -z - 0.02), Vector3(x + 0.03, y + s * 0.9, -z + 0.03), hex)

func berries() -> void:
    for i: int in range(16):
        var x: float = -1.90 + float(i) * 0.25 + sin(float(i) * 2.0) * 0.05
        var y: float = 1.08 + absf(sin(float(i) * 1.5)) * 0.42
        var z: float = 0.20 + cos(float(i) * 0.8) * 0.06
        var hex: String = "c42828"
        if i % 3 == 0:
            hex = "d43430"
        elif i % 3 == 1:
            hex = "b01c24"
        cone(Vector3(x, y, z), Vector3(x, y - 0.032, z), 0.018, 0.014, hex, 6)

func binders() -> void:
    rod(Vector3(-2.15, 1.58, 0.08), Vector3(2.18, 1.62, -0.04), 0.022, "5c3d28", 6)
    rod(Vector3(-2.10, 1.60, -0.08), Vector3(2.12, 1.56, 0.06), 0.020, "4a3220", 6)
    rod(Vector3(-1.92, 1.66, 0.02), Vector3(-1.88, 1.78, 0.03), 0.016, "8a6a38", 6)
    cone(Vector3(-1.88, 1.78, 0.03), Vector3(-1.88, 1.82, 0.03), 0.018, 0.012, "7a6840", 6)

func brass_staple() -> void:
    rod(Vector3(0.48, 1.22, 0.12), Vector3(0.48, 1.34, 0.12), 0.012, "8a7340", 6)
    rod(Vector3(0.48, 1.34, 0.12), Vector3(0.56, 1.34, 0.12), 0.012, "7a6840", 6)
    rod(Vector3(0.56, 1.34, 0.12), Vector3(0.56, 1.22, 0.12), 0.012, "6e7a58", 6)
    box(Vector3(-1.55, 1.18, 0.14), Vector3(0.08, 0.06, 0.03), "c45a3a")
