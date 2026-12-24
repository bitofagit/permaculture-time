extends "res://render_3d/joinery.gd"

func pick(i: int, a: String, b: String, c: String) -> String:
    var m: int = posmod(i, 3)
    if m == 0:
        return a
    if m == 1:
        return b
    return c

func stonework() -> void:
    box(Vector3(0.02, 0.05, -0.01), Vector3(1.38, 0.10, 0.68), "6B675A")
    box(Vector3(-0.58, 0.04, 0.18), Vector3(0.34, 0.08, 0.26), "5C594E")
    box(Vector3(0.54, 0.045, -0.16), Vector3(0.36, 0.09, 0.28), "7A7566")
    for i: int in range(7):
        var x: float = -0.60 + float(i) * 0.20
        var z: float = 0.30 if i % 2 == 0 else -0.28
        var h: float = 0.07 + float(i % 3) * 0.012
        box(Vector3(x, h * 0.5, z), Vector3(0.22, h, 0.16), pick(i, "5C594E", "7A7566", "64685A"))
        box(Vector3(x + 0.02, h + 0.013, z), Vector3(0.14, 0.026, 0.10), pick(i + 1, "4A6238", "5A7040", "3E5830"))
    box(Vector3(-0.22, 0.118, 0.08), Vector3(0.42, 0.024, 0.22), "4E6840")
    box(Vector3(0.36, 0.116, -0.10), Vector3(0.30, 0.022, 0.18), "3E5830")

func frame() -> void:
    beam(Vector3(-0.64, 0.13, 0.26), Vector3(0.00, 1.66, 0.26), 0.072, "6B4428")
    beam(Vector3(0.64, 0.13, 0.26), Vector3(0.00, 1.66, 0.26), 0.072, "5C3A22")
    beam(Vector3(-0.64, 0.13, -0.26), Vector3(0.00, 1.66, -0.26), 0.072, "4A301C")
    beam(Vector3(0.64, 0.13, -0.26), Vector3(0.00, 1.66, -0.26), 0.072, "6B4428")
    beam(Vector3(-0.66, 0.14, 0.26), Vector3(-0.66, 0.14, -0.26), 0.068, "5A4030")
    beam(Vector3(0.66, 0.14, 0.26), Vector3(0.66, 0.14, -0.26), 0.068, "4A301C")
    beam(Vector3(0.00, 1.66, 0.30), Vector3(0.00, 1.66, -0.30), 0.064, "3E2818")
    beam(Vector3(-0.42, 0.78, 0.26), Vector3(0.42, 0.78, 0.26), 0.052, "7A5230")
    beam(Vector3(-0.28, 1.18, 0.26), Vector3(0.28, 1.18, 0.26), 0.048, "6B4428")
    beam(Vector3(-0.50, 0.46, -0.26), Vector3(0.50, 0.46, -0.26), 0.050, "5C3A22")
    for i: int in range(7):
        var x: float = -0.48 + float(i) * 0.16
        var h: float = 1.48 - absf(x) * 1.55
        box(Vector3(x, 0.14 + h * 0.5, -0.29), Vector3(0.145, h, 0.036), pick(i, "5C3A22", "6B4428", "4A301C"))
    for i: int in range(5):
        var y: float = 0.28 + float(i) * 0.26
        rod(Vector3(-0.62 + float(i) * 0.04, y, 0.30), Vector3(-0.62 + float(i) * 0.04, y, 0.34), 0.014, "8A7A48", 6)
        rod(Vector3(0.62 - float(i) * 0.04, y + 0.04, 0.30), Vector3(0.62 - float(i) * 0.04, y + 0.04, 0.34), 0.014, "6A7048", 6)

func roof() -> void:
    beam(Vector3(-0.70, 0.24, 0.00), Vector3(-0.04, 1.70, 0.00), 0.070, "4A301C")
    beam(Vector3(0.70, 0.24, 0.00), Vector3(0.04, 1.70, 0.00), 0.070, "3E2818")
    beam(Vector3(-0.72, 0.22, 0.32), Vector3(0.00, 1.74, 0.32), 0.046, "5A4030")
    beam(Vector3(0.72, 0.22, 0.32), Vector3(0.00, 1.74, 0.32), 0.046, "4A301C")
    beam(Vector3(-0.72, 0.22, -0.32), Vector3(0.00, 1.74, -0.32), 0.046, "6B4428")
    beam(Vector3(0.72, 0.22, -0.32), Vector3(0.00, 1.74, -0.32), 0.046, "5C3A22")
    for side_i: int in range(2):
        var side: float = -1.0 if side_i == 0 else 1.0
        for row: int in range(8):
            var t: float = float(row) / 7.0
            var y: float = lerpf(0.32, 1.68, t)
            var x: float = side * lerpf(0.74, 0.08, t)
            var thick: float = lerpf(0.15, 0.11, t)
            for k: int in range(4):
                var z: float = -0.27 + float(k) * 0.18
                var lift: float = 0.008 * float((row + k) % 2)
                box(Vector3(x, y + lift, z), Vector3(thick, 0.058, 0.168), pick(row + k + side_i, "5C4030", "6A4A34", "4E3828"))
    box(Vector3(0.00, 1.76, 0.00), Vector3(0.12, 0.08, 0.80), "4A301C")
    box(Vector3(0.01, 1.795, 0.02), Vector3(0.08, 0.022, 0.62), "3E2818")
    box(Vector3(-0.18, 1.42, 0.34), Vector3(0.10, 0.024, 0.08), "5A7040")

func shelves() -> void:
    box(Vector3(0.00, 0.48, 0.00), Vector3(1.08, 0.036, 0.50), "6B4428")
    box(Vector3(0.00, 0.86, 0.00), Vector3(0.82, 0.034, 0.48), "5C3A22")
    box(Vector3(0.00, 1.24, 0.00), Vector3(0.54, 0.032, 0.46), "7A5230")
    box(Vector3(-0.18, 0.30, 0.00), Vector3(0.030, 0.32, 0.46), "4A301C")
    box(Vector3(0.16, 0.67, 0.00), Vector3(0.028, 0.34, 0.44), "5A4030")
    box(Vector3(-0.08, 1.05, 0.00), Vector3(0.026, 0.34, 0.42), "4A301C")
    box(Vector3(0.00, 0.155, 0.00), Vector3(1.16, 0.030, 0.50), "5C3A22")

func fillings() -> void:
    for i: int in range(6):
        var col: int = i % 3
        var row: int = i / 3
        var x: float = -0.46 + float(col) * 0.12
        var y: float = 0.22 + float(row) * 0.11
        box(Vector3(x, y, 0.04), Vector3(0.11, 0.10, 0.28), pick(i, "8E4C38", "9A5840", "743C2C"))
        rod(Vector3(x, y, 0.16), Vector3(x, y, 0.20), 0.016, "2A2018", 6)
    for i: int in range(5):
        var x: float = 0.08 + float(i % 3) * 0.14
        var y: float = 0.24 + float(i / 3) * 0.12
        var r: float = 0.042 + float(i % 2) * 0.006
        rod(Vector3(x, y, -0.16), Vector3(x, y, 0.18), r, pick(i, "6B4428", "5A4030", "7A5230"), 6)
        rod(Vector3(x, y, 0.17), Vector3(x, y, 0.205), 0.014, "2A2018", 6)
    for i: int in range(12):
        var col: int = i % 4
        var row: int = i / 4
        var x: float = -0.34 + float(col) * 0.055
        var y: float = 0.56 + float(row) * 0.055
        rod(Vector3(x, y, -0.14), Vector3(x, y, 0.20), 0.012, pick(i, "B8A060", "A89050", "8C7840"), 5)
    for i: int in range(4):
        var x: float = 0.26 + float(i % 2) * 0.13
        var y: float = 0.58 + float(i / 2) * 0.13
        rod(Vector3(x, y, -0.15), Vector3(x, y, 0.18), 0.040, pick(i, "5C3A22", "6B4428", "4A301C"), 6)
        rod(Vector3(x + 0.012, y - 0.008, 0.17), Vector3(x + 0.012, y - 0.008, 0.208), 0.013, "2A2018", 6)
    for i: int in range(8):
        var x: float = -0.18 + float(i % 4) * 0.10
        var y: float = 0.96 + float(i / 4) * 0.09
        var z: float = 0.02 + float(i % 3) * 0.035
        box(Vector3(x, y, z), Vector3(0.12, 0.042, 0.24), pick(i, "C9B05A", "A89040", "DCC878"))
    for i: int in range(6):
        var x: float = -0.12 + float(i % 3) * 0.09
        var y: float = 1.34 + float(i / 3) * 0.08
        box(Vector3(x, y, 0.03), Vector3(0.11, 0.040, 0.22), pick(i + 2, "D4BC6A", "C4A85A", "B89848"))
    box(Vector3(0.10, 1.36, 0.04), Vector3(0.10, 0.08, 0.18), "C9B05A")

func flower(x: float, z: float, h: float, petal: String, lean: float) -> void:
    rod(Vector3(x, 0.02, z), Vector3(x + lean, h, z + 0.02), 0.012, "3D6A32", 5)
    cone(Vector3(x + lean, h, z + 0.02), Vector3(x + lean, h + 0.05, z + 0.02), 0.028, 0.012, petal, 6)
    box(Vector3(x + lean * 0.4, h * 0.45, z), Vector3(0.05, 0.022, 0.03), "4A7A38")

func meadow() -> void:
    flower(-0.62, 0.40, 0.28, "E8E0D0", -0.04)
    flower(-0.48, 0.44, 0.36, "E0B830", 0.03)
    flower(-0.34, 0.42, 0.24, "C45A78", -0.02)
    flower(0.52, 0.42, 0.32, "7A4A88", 0.04)
    flower(0.66, 0.36, 0.22, "E8E0D0", -0.03)
    flower(-0.70, -0.08, 0.30, "E0B830", 0.02)
    flower(0.70, 0.10, 0.26, "C45A78", -0.02)
    flower(-0.22, 0.46, 0.20, "E8E0D0", 0.01)
    rod(Vector3(-0.58, 0.20, 0.30), Vector3(-0.50, 0.62, 0.32), 0.012, "3D6A32", 5)
    cone(Vector3(-0.50, 0.62, 0.32), Vector3(-0.50, 0.67, 0.32), 0.026, 0.010, "C45A78", 6)
    rod(Vector3(-0.54, 0.48, 0.30), Vector3(-0.40, 0.92, 0.31), 0.012, "4A7A38", 5)
    cone(Vector3(-0.40, 0.92, 0.31), Vector3(-0.40, 0.97, 0.31), 0.024, 0.010, "E0B830", 6)
    box(Vector3(0.40, 0.145, 0.30), Vector3(0.10, 0.036, 0.08), "E6D8C0")
    rod(Vector3(0.58, 0.92, 0.30), Vector3(0.64, 0.92, 0.36), 0.012, "6A7048", 6)
    box(Vector3(0.46, 1.08, 0.30), Vector3(0.08, 0.05, 0.024), "3D6A82")
    rod(Vector3(0.50, 0.38, 0.44), Vector3(0.50, 0.40, 0.50), 0.012, "2A2018", 5)
    tri(Vector3(0.50, 0.40, 0.48), Vector3(0.42, 0.46, 0.47), Vector3(0.44, 0.36, 0.49), "D47828")
    tri(Vector3(0.50, 0.40, 0.48), Vector3(0.58, 0.46, 0.47), Vector3(0.56, 0.36, 0.49), "C46A22")
    tri(Vector3(0.50, 0.40, 0.48), Vector3(0.43, 0.44, 0.47), Vector3(0.46, 0.38, 0.49), "2A2018")
    tri(Vector3(0.50, 0.40, 0.48), Vector3(0.57, 0.44, 0.47), Vector3(0.54, 0.38, 0.49), "2A2018")

func build() -> void:
    stonework()
    frame()
    roof()
    shelves()
    fillings()
    meadow()
