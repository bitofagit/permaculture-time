extends "res://render_3d/joinery.gd"

func build()->void:
    _litter()
    _stones()
    _roots()
    _hyphae()
    _trunk()
    _cavity()
    _pollard()
    _horns()
    _crown()
    _keepsakes()

func _litter()->void:
    var tones:Array[String] = ["8A5A28", "A06830", "6B4A20", "9A7040", "7A4E22", "B07838"]
    var px:float
    var pz:float
    var sx:float
    var sz:float
    for i:int in range(16):
        px = -1.62 + float(i % 4) * 0.92 + float((i * 3) % 5) * 0.05
        pz = -1.48 + float(i / 4) * 0.78 + float(i % 3) * 0.06
        sx = 0.58 + float(i % 3) * 0.09
        sz = 0.46 + float(i % 4) * 0.06
        box(Vector3(px, 0.028 + float(i % 3) * 0.006, pz), Vector3(sx, 0.048, sz), tones[i % 6])

func _stones()->void:
    var stones:Array[String] = ["8A8478", "9A9488", "6E6A62", "7A756C"]
    var moss:Array[String] = ["4A6B3A", "5C7A45", "3D5A32"]
    for i:int in range(5):
        box(Vector3(-1.15 + float(i) * 0.52, 0.07, 1.22 - float(i % 2) * 0.18), Vector3(0.28 + float(i % 2) * 0.06, 0.12, 0.22), stones[i % 4])
        box(Vector3(-1.15 + float(i) * 0.52, 0.132, 1.22 - float(i % 2) * 0.18), Vector3(0.20, 0.04, 0.16), moss[i % 3])

func _roots()->void:
    var a:float
    var reach:float
    var tones:Array[String] = ["4A3828", "5C4838", "3A2C20", "6A5440", "523C2C", "453428"]
    for i:int in range(8):
        a = -2.55 + float(i) * 0.68
        reach = 1.28 + float(i % 3) * 0.22
        beam(Vector3(cos(a) * 0.26, 0.18, sin(a) * 0.24), Vector3(cos(a) * reach, 0.045, sin(a) * reach * 0.92), 0.13 + float(i % 2) * 0.05, tones[i % 6])
        box(Vector3(cos(a) * reach * 0.62, 0.205, sin(a) * reach * 0.55), Vector3(0.16, 0.05, 0.14), "4A6B3A")

func _hyphae()->void:
    var a:float
    var r:float
    var x0:float
    var z0:float
    var x1:float
    var z1:float
    var hex:String
    for i:int in range(20):
        a = float(i) * 0.48
        r = 0.32 + float(i) * 0.055
        x0 = cos(a) * r * 0.95 + 0.08
        z0 = sin(a * 1.15) * r * 0.72 - 0.06
        x1 = cos(a + 0.62) * (r + 0.14) * 0.95 + 0.08
        z1 = sin((a + 0.62) * 1.15) * (r + 0.14) * 0.72 - 0.06
        hex = "E8E0C8"
        if i % 3 == 1:
            hex = "D4C8A8"
        if i % 3 == 2:
            hex = "C8B890"
        rod(Vector3(x0, 0.058, z0), Vector3(x1, 0.062, z1), 0.012, hex, 5)

func _trunk()->void:
    beam(Vector3(-0.20, 0.10, 0.04), Vector3(-0.26, 2.38, -0.06), 0.44, "4A3828")
    beam(Vector3(0.22, 0.10, -0.03), Vector3(0.28, 2.30, 0.08), 0.42, "5C4838")
    beam(Vector3(0.015, 0.55, 0.02), Vector3(0.02, 2.05, 0.00), 0.06, "C4A878")
    beam(Vector3(0.01, 0.70, -0.02), Vector3(0.018, 1.85, -0.01), 0.04, "A88858")
    box(Vector3(0.02, 1.25, 0.30), Vector3(0.08, 1.36, 0.05), "1A120C")
    box(Vector3(-0.40, 1.15, 0.18), Vector3(0.10, 0.55, 0.08), "3D5A32")
    box(Vector3(-0.36, 1.55, -0.22), Vector3(0.08, 0.42, 0.10), "4A6B3A")
    box(Vector3(0.08, 0.85, -0.30), Vector3(0.22, 0.18, 0.08), "5C7A45")
    rod(Vector3(-0.18, 0.12, 0.24), Vector3(-0.22, 2.20, 0.18), 0.07, "3A2C20", 6)
    rod(Vector3(0.34, 0.14, 0.12), Vector3(0.38, 2.10, 0.16), 0.06, "3A2C20", 6)

func _cavity()->void:
    box(Vector3(0.50, 1.05, 0.10), Vector3(0.10, 0.42, 0.28), "2A1C14")
    box(Vector3(0.54, 1.05, 0.10), Vector3(0.06, 0.34, 0.22), "1A120C")
    box(Vector3(0.48, 1.28, 0.10), Vector3(0.12, 0.06, 0.24), "6A5440")
    box(Vector3(0.48, 0.82, 0.10), Vector3(0.12, 0.06, 0.24), "5C4838")
    rod(Vector3(0.50, 0.92, 0.02), Vector3(0.56, 0.90, 0.16), 0.015, "6B4A20", 5)
    rod(Vector3(0.51, 0.96, 0.04), Vector3(0.57, 0.94, 0.18), 0.014, "8A5A28", 5)

func _pollard()->void:
    box(Vector3(-0.18, 2.42, -0.04), Vector3(0.52, 0.28, 0.46), "4A3828")
    box(Vector3(0.22, 2.38, 0.06), Vector3(0.48, 0.26, 0.44), "5C4838")
    box(Vector3(0.02, 2.52, 0.00), Vector3(0.36, 0.18, 0.32), "6A5440")
    box(Vector3(-0.32, 2.50, 0.16), Vector3(0.22, 0.20, 0.20), "3A2C20")
    box(Vector3(0.34, 2.46, -0.14), Vector3(0.20, 0.18, 0.22), "523C2C")
    box(Vector3(-0.08, 2.58, -0.18), Vector3(0.18, 0.12, 0.16), "4A6B3A")

func _horns()->void:
    beam(Vector3(-0.28, 2.48, -0.02), Vector3(-0.92, 3.55, -0.28), 0.12, "7A756C")
    cone(Vector3(-0.92, 3.55, -0.28), Vector3(-1.18, 3.82, -0.38), 0.055, 0.018, "8A8478", 6)
    beam(Vector3(0.30, 2.42, 0.08), Vector3(1.05, 3.28, 0.42), 0.11, "6E6A62")
    cone(Vector3(1.05, 3.28, 0.42), Vector3(1.32, 3.52, 0.55), 0.050, 0.016, "9A9488", 6)
    box(Vector3(-0.55, 2.95, -0.12), Vector3(0.08, 0.10, 0.07), "3D5A32")
    box(Vector3(0.62, 2.78, 0.22), Vector3(0.07, 0.09, 0.08), "4A6B3A")

func _crown()->void:
    var a:float
    var lean:float
    var top:float
    var tx:float
    var tz:float
    var bx:float
    var bz:float
    var bark:Array[String] = ["5C4838", "4A3828", "6A5440", "523C2C"]
    var leaf:Array[String] = ["C4783A", "D4A04A", "B85A28", "8A6B28", "C4A060", "6B8A3A", "A07030"]
    for i:int in range(18):
        a = float(i) * 0.35 - 0.4
        lean = 0.85 + float(i % 4) * 0.28
        top = 3.22 + float(i % 5) * 0.17
        bx = cos(a) * 0.18
        bz = sin(a) * 0.16
        tx = cos(a) * lean
        tz = sin(a) * lean * 0.9
        rod(Vector3(bx, 2.52, bz), Vector3(tx, top, tz), 0.028 + float(i % 3) * 0.006, bark[i % 4], 5)
        rod(Vector3(tx * 0.7, top - 0.35, tz * 0.7), Vector3(tx * 1.12, minf(top + 0.26, 4.12), tz * 1.10), 0.018, bark[(i + 1) % 4], 5)
        tri(Vector3(tx, minf(top + 0.04, 4.16), tz), Vector3(tx + 0.16, top - 0.06, tz + 0.05), Vector3(tx - 0.05, top - 0.08, tz + 0.14), leaf[i % 7])
        tri(Vector3(tx * 1.12, minf(top + 0.28, 4.18), tz * 1.10), Vector3(tx * 1.12 + 0.14, top + 0.16, tz * 1.10 + 0.04), Vector3(tx * 1.12 - 0.04, top + 0.14, tz * 1.10 + 0.12), leaf[(i + 2) % 7])
        tri(Vector3(tx + 0.08, top - 0.18, tz - 0.06), Vector3(tx + 0.22, top - 0.28, tz), Vector3(tx + 0.02, top - 0.30, tz + 0.10), leaf[(i + 4) % 7])

func _keepsakes()->void:
    box(Vector3(0.95, 0.09, 0.72), Vector3(0.12, 0.10, 0.12), "2E5A4A")
    box(Vector3(0.95, 0.145, 0.72), Vector3(0.10, 0.03, 0.10), "C45A3A")
    rod(Vector3(0.95, 0.145, 0.72), Vector3(0.95, 0.185, 0.72), 0.02, "8A7A4A", 6)
    box(Vector3(-0.12, 1.42, 0.28), Vector3(0.04, 0.04, 0.04), "B8A060")
    rod(Vector3(-0.12, 1.42, 0.28), Vector3(-0.12, 1.42, 0.34), 0.012, "8A7A4A", 5)
