extends "res://render_3d/joinery.gd"

func build()->void:
    _boards()
    _plinth()
    _kiln()
    _wood()
    _props()

func _boards()->void:
    var boards: PackedStringArray = PackedStringArray(["5C4332", "4E3828", "654A36", "523C2C", "5A4030", "614832"])
    for i: int in range(6):
        var z: float = -0.50 + float(i) * 0.20
        box(Vector3(0.03, 0.025, z), Vector3(1.46, 0.05, 0.18), boards[i % boards.size()])
    box(Vector3(-0.62, 0.04, 0.08), Vector3(0.22, 0.03, 0.16), "3F5A34")
    box(Vector3(0.58, 0.04, -0.42), Vector3(0.18, 0.03, 0.12), "36502E")

func _plinth()->void:
    rod(Vector3(0.06, 0.05, 0.0), Vector3(0.06, 0.17, 0.0), 0.50, "3C4650", 10)
    var slates: PackedStringArray = PackedStringArray(["4A5560", "55626C", "3E4852", "5E6A74", "46525C", "62707A", "515C66"])
    var moss: PackedStringArray = PackedStringArray(["3F5A34", "4A6840", "36502E", "527044"])
    for i: int in range(12):
        var a: float = float(i) * TAU / 12.0 + 0.11
        var r: float = 0.50 + float(i % 3) * 0.014
        var px: float = 0.06 + cos(a) * r
        var pz: float = sin(a) * r
        var h: float = 0.11 + float(i % 4) * 0.012
        var w: float = 0.20 + float(i % 3) * 0.018
        box(Vector3(px, 0.05 + h * 0.5, pz), Vector3(w, h, 0.15), slates[i % slates.size()])
        if i % 3 == 0:
            box(Vector3(px + 0.01, 0.05 + h + 0.016, pz), Vector3(0.11, 0.032, 0.09), moss[i % moss.size()])
    box(Vector3(0.06, 0.175, 0.0), Vector3(0.78, 0.03, 0.78), "434E58")

func _kiln()->void:
    var soot: PackedStringArray = PackedStringArray(["1C2834", "243040", "1A2430", "2A3848"])
    rod(Vector3(0.06, 0.19, 0.0), Vector3(0.06, 0.28, 0.0), 0.41, soot[0], 11)
    rod(Vector3(0.06, 0.28, 0.0), Vector3(0.06, 0.86, 0.0), 0.40, soot[1], 11)
    rod(Vector3(0.06, 0.82, 0.0), Vector3(0.06, 0.87, 0.0), 0.415, "A88848", 11)
    rod(Vector3(0.06, 0.86, 0.0), Vector3(0.06, 0.95, 0.0), 0.43, soot[2], 11)
    rod(Vector3(0.06, 0.95, 0.0), Vector3(0.06, 0.99, 0.0), 0.36, soot[3], 11)
    box(Vector3(0.06, 0.50, 0.42), Vector3(0.30, 0.38, 0.05), "24303C")
    box(Vector3(0.06, 0.50, 0.448), Vector3(0.26, 0.34, 0.03), "1E2A36")
    box(Vector3(0.06, 0.54, 0.468), Vector3(0.16, 0.14, 0.03), "3A2418")
    box(Vector3(0.06, 0.54, 0.486), Vector3(0.11, 0.09, 0.025), "E07020")
    box(Vector3(0.06, 0.54, 0.500), Vector3(0.07, 0.055, 0.02), "F09030")
    _handle(-0.12)
    _handle(0.24)
    rod(Vector3(0.30, 0.70, 0.34), Vector3(0.30, 0.70, 0.41), 0.058, "C4A35A", 8)
    rod(Vector3(0.30, 0.70, 0.41), Vector3(0.30, 0.70, 0.43), 0.042, "8A7040", 8)
    beam(Vector3(0.30, 0.70, 0.432), Vector3(0.33, 0.735, 0.432), 0.022, "D4B46A")
    box(Vector3(-0.10, 0.50, 0.455), Vector3(0.04, 0.10, 0.03), "B8954A")
    box(Vector3(0.22, 0.50, 0.455), Vector3(0.04, 0.10, 0.03), "A88848")
    rod(Vector3(0.14, 0.99, -0.07), Vector3(0.16, 1.62, -0.09), 0.058, "2A343E", 8)
    rod(Vector3(0.145, 1.08, -0.075), Vector3(0.15, 1.14, -0.078), 0.068, "A88848", 8)
    cone(Vector3(0.16, 1.62, -0.09), Vector3(0.165, 1.80, -0.092), 0.078, 0.034, "3A444E", 8)
    box(Vector3(0.06, 0.22, 0.38), Vector3(0.22, 0.04, 0.08), "2A2018")

func _handle(hx: float)->void:
    var brass: String = "C4A35A"
    if hx > 0.0:
        brass = "B8954A"
    rod(Vector3(hx, 0.60, 0.45), Vector3(hx, 0.60, 0.51), 0.016, brass, 6)
    rod(Vector3(hx, 0.42, 0.45), Vector3(hx, 0.42, 0.51), 0.016, brass, 6)
    rod(Vector3(hx, 0.42, 0.51), Vector3(hx, 0.60, 0.51), 0.016, brass, 6)

func _wood()->void:
    var woods: PackedStringArray = PackedStringArray(["6B4A32", "8B6344", "5A3C28", "7A5438", "734E34", "624430"])
    var bark: PackedStringArray = PackedStringArray(["4A3424", "3E2C1E", "523828"])
    for row: int in range(3):
        var n: int = 4 - row
        for col: int in range(n):
            var x: float = -0.74 + float(col) * 0.125 + float(row) * 0.04
            var y: float = 0.10 + float(row) * 0.115
            var z0: float = -0.24 - float(col % 2) * 0.02
            var z1: float = 0.26 + float((col + row) % 2) * 0.03
            var rad: float = 0.048 + float(col % 2) * 0.006
            rod(Vector3(x, y, z0), Vector3(x, y, z1), rad, woods[(row + col) % woods.size()], 7)
            rod(Vector3(x, y, z1 - 0.03), Vector3(x, y, z1 + 0.012), rad * 0.92, bark[col % bark.size()], 7)
    rod(Vector3(-0.58, 0.09, -0.38), Vector3(-0.42, 0.09, 0.18), 0.046, "6B4A32", 7)
    box(Vector3(-0.70, 0.08, 0.34), Vector3(0.16, 0.08, 0.12), "5A3C28")
    box(Vector3(-0.52, 0.08, 0.36), Vector3(0.14, 0.07, 0.11), "7A5438")

func _props()->void:
    rod(Vector3(0.58, 0.05, 0.38), Vector3(0.58, 0.24, 0.38), 0.085, "3A6A78", 8)
    rod(Vector3(0.58, 0.24, 0.38), Vector3(0.58, 0.27, 0.38), 0.092, "C8D0C4", 8)
    rod(Vector3(0.50, 0.26, 0.38), Vector3(0.66, 0.26, 0.38), 0.012, "A88848", 6)
    rod(Vector3(0.52, 0.07, -0.22), Vector3(0.68, 0.58, -0.34), 0.016, "5A4030", 6)
    rod(Vector3(0.67, 0.56, -0.335), Vector3(0.70, 0.64, -0.36), 0.018, "8A7040", 6)
    cone(Vector3(0.22, 0.05, 0.46), Vector3(0.22, 0.09, 0.46), 0.09, 0.04, "6A6560", 7)
    box(Vector3(-0.18, 0.07, -0.52), Vector3(0.28, 0.08, 0.16), "4E3828")
    box(Vector3(-0.18, 0.13, -0.52), Vector3(0.24, 0.05, 0.13), "5C4332")
    rod(Vector3(0.42, 0.08, -0.48), Vector3(0.42, 0.20, -0.48), 0.055, "8A3A28", 7)
    box(Vector3(0.42, 0.21, -0.48), Vector3(0.08, 0.03, 0.08), "C4A35A")
