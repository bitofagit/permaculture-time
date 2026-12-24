extends "res://render_3d/joinery.gd"

func build() -> void:
    _feet()
    _posts()
    _cabinet()
    _doors()
    _shelves()
    _roof()
    _finial()
    _bench()

func _feet() -> void:
    box(Vector3(-0.24, 0.07, 0.02), Vector3(0.28, 0.14, 0.26), "6A6C60")
    box(Vector3(0.26, 0.065, 0.00), Vector3(0.30, 0.13, 0.24), "5C5F54")
    box(Vector3(-0.30, 0.05, 0.10), Vector3(0.12, 0.10, 0.12), "73766A")
    box(Vector3(0.34, 0.048, 0.08), Vector3(0.11, 0.096, 0.13), "65685C")
    box(Vector3(-0.22, 0.15, 0.04), Vector3(0.18, 0.05, 0.16), "4E6A38")
    box(Vector3(0.28, 0.145, -0.02), Vector3(0.16, 0.045, 0.14), "5A7840")

func _posts() -> void:
    beam(Vector3(-0.22, 0.14, 0.02), Vector3(-0.20, 1.20, 0.03), 0.11, "5A3820")
    beam(Vector3(0.24, 0.13, 0.01), Vector3(0.22, 1.20, 0.02), 0.11, "6B4423")
    beam(Vector3(-0.20, 0.58, 0.03), Vector3(0.22, 0.56, 0.02), 0.07, "4A2F1A")
    rod(Vector3(-0.20, 1.16, 0.03), Vector3(-0.20, 1.24, 0.03), 0.062, "8A7340", 6)
    rod(Vector3(0.22, 1.16, 0.02), Vector3(0.22, 1.24, 0.02), 0.062, "7A6840", 6)

func _cabinet() -> void:
    box(Vector3(0.01, 1.52, -0.16), Vector3(0.82, 0.64, 0.05), "4A2F1A")
    box(Vector3(-0.40, 1.52, 0.03), Vector3(0.06, 0.64, 0.38), "5C3A21")
    box(Vector3(0.42, 1.52, 0.03), Vector3(0.06, 0.64, 0.38), "6B4423")
    box(Vector3(0.01, 1.20, 0.03), Vector3(0.90, 0.07, 0.42), "5A3820")
    box(Vector3(0.01, 1.84, 0.03), Vector3(0.90, 0.07, 0.42), "7A5230")
    box(Vector3(-0.445, 1.52, 0.03), Vector3(0.024, 0.48, 0.28), "3D6B8A")
    box(Vector3(0.465, 1.52, 0.03), Vector3(0.024, 0.48, 0.28), "2F5D4A")
    box(Vector3(0.01, 1.78, 0.23), Vector3(0.70, 0.05, 0.04), "8A7340")

func _doors() -> void:
    box(Vector3(-0.46, 1.51, 0.43), Vector3(0.05, 0.56, 0.40), "6B4423")
    box(Vector3(0.48, 1.52, 0.42), Vector3(0.05, 0.58, 0.38), "5C3A21")
    box(Vector3(-0.46, 1.53, 0.43), Vector3(0.072, 0.34, 0.24), "5A9AAA")
    box(Vector3(0.48, 1.54, 0.42), Vector3(0.072, 0.32, 0.22), "C47A6A")
    rod(Vector3(-0.49, 1.48, 0.58), Vector3(-0.53, 1.48, 0.58), 0.016, "B08D57", 6)
    rod(Vector3(0.51, 1.50, 0.56), Vector3(0.55, 1.50, 0.56), 0.016, "8A7340", 6)
    box(Vector3(-0.42, 1.70, 0.24), Vector3(0.04, 0.06, 0.05), "B08D57")
    box(Vector3(0.44, 1.34, 0.24), Vector3(0.04, 0.06, 0.05), "7A6840")

func _shelves() -> void:
    var papers: Array[String] = ["E8DCC8", "DCCFB4", "F0E6D2", "D4C4A8", "E4D4B8"]
    var motifs: Array[String] = ["3D6B4A", "C45C4A", "3D6B8A", "C4A03A", "6B3D5A"]
    var shelf_y: Array[float] = [1.34, 1.50, 1.66]
    var shelf_c: Array[String] = ["6B4423", "5C3A21", "7A5230"]
    for s: int in shelf_y.size():
        var sy: float = shelf_y[s]
        box(Vector3(0.01, sy, 0.02), Vector3(0.74, 0.03, 0.32), shelf_c[s])
        var n: int = 5 if s != 1 else 6
        for e: int in n:
            var w: float = 0.052 + 0.01 * float((e + s) % 3)
            var h: float = 0.08 + 0.014 * float((e + s * 2) % 3)
            var x: float = -0.28 + float(e) * 0.11 + 0.008 * float(s)
            var z: float = 0.05 + 0.012 * float((e + s) % 2)
            if s == 1 and e == 2:
                z = 0.12
            var y: float = sy + 0.015 + h * 0.5
            box(Vector3(x, y, z), Vector3(w, h, 0.024), papers[(e + s) % papers.size()])
            box(Vector3(x, y + 0.012, z + 0.016), Vector3(0.03, 0.03, 0.02), motifs[(e + s) % motifs.size()])

func _roof() -> void:
    var copper: Array[String] = ["B87333", "A86B32", "C4843A", "8F6A3C", "6E8A62"]
    tri(Vector3(-0.48, 1.88, 0.28), Vector3(0.50, 1.88, 0.28), Vector3(0.50, 2.06, 0.03), "B87333")
    tri(Vector3(-0.48, 1.88, 0.28), Vector3(0.50, 2.06, 0.03), Vector3(-0.48, 2.06, 0.03), "A86B32")
    tri(Vector3(-0.48, 1.90, -0.22), Vector3(-0.48, 2.06, 0.03), Vector3(0.50, 2.06, 0.03), "8F6A3C")
    tri(Vector3(-0.48, 1.90, -0.22), Vector3(0.50, 2.06, 0.03), Vector3(0.50, 1.90, -0.22), "9A7040")
    tri(Vector3(-0.48, 1.88, 0.28), Vector3(-0.48, 2.06, 0.03), Vector3(-0.48, 1.90, -0.22), "6B4423")
    tri(Vector3(0.50, 1.88, 0.28), Vector3(0.50, 1.90, -0.22), Vector3(0.50, 2.06, 0.03), "5C3A21")
    beam(Vector3(-0.50, 2.06, 0.03), Vector3(0.52, 2.07, 0.03), 0.05, "8A7340")
    beam(Vector3(-0.50, 1.88, 0.28), Vector3(0.52, 1.88, 0.28), 0.04, "6E8A62")
    for i: int in range(8):
        var x: float = -0.38 + float(i) * 0.11
        var y: float = 1.86 - 0.01 * float(i % 2)
        cone(Vector3(x, 1.88, 0.29), Vector3(x, y, 0.32), 0.05, 0.022, copper[i % copper.size()], 6)
    for i: int in range(5):
        var z: float = -0.14 + float(i) * 0.09
        cone(Vector3(-0.49, 1.90, z), Vector3(-0.52, 1.86, z), 0.04, 0.02, copper[i % copper.size()], 5)
        cone(Vector3(0.51, 1.90, z), Vector3(0.54, 1.86, z), 0.04, 0.02, copper[(i + 2) % copper.size()], 5)
    box(Vector3(-0.16, 1.98, 0.12), Vector3(0.18, 0.04, 0.12), "4A6B38")
    box(Vector3(0.20, 2.00, 0.02), Vector3(0.16, 0.045, 0.11), "5C7A42")
    box(Vector3(0.02, 2.04, -0.06), Vector3(0.14, 0.04, 0.10), "3F6234")
    box(Vector3(-0.28, 1.94, -0.08), Vector3(0.12, 0.035, 0.10), "56743C")

func _finial() -> void:
    rod(Vector3(0.01, 2.06, 0.03), Vector3(0.01, 2.18, 0.03), 0.022, "B08D57", 6)
    cone(Vector3(0.01, 2.16, 0.03), Vector3(0.01, 2.27, 0.03), 0.038, 0.012, "C9A24A", 6)
    var petal: Array[String] = ["C45C4A", "D4786A", "B84A42", "C96A58", "A8443C"]
    for i: int in range(5):
        var a: float = TAU * float(i) / 5.0
        var px: float = 0.01 + cos(a) * 0.058
        var pz: float = 0.03 + sin(a) * 0.058
        cone(Vector3(0.01, 2.18, 0.03), Vector3(px, 2.23, pz), 0.024, 0.012, petal[i], 5)
    box(Vector3(0.01, 2.20, 0.03), Vector3(0.04, 0.04, 0.04), "E8C86A")

func _bench() -> void:
    box(Vector3(0.98, 0.40, 0.28), Vector3(0.70, 0.07, 0.30), "6B4423")
    beam(Vector3(0.72, 0.00, 0.18), Vector3(0.74, 0.37, 0.18), 0.07, "5A3820")
    beam(Vector3(1.22, 0.00, 0.18), Vector3(1.20, 0.37, 0.19), 0.07, "4A2F1A")
    beam(Vector3(0.74, 0.00, 0.38), Vector3(0.73, 0.36, 0.38), 0.07, "5C3A21")
    beam(Vector3(1.20, 0.02, 0.38), Vector3(1.22, 0.37, 0.37), 0.065, "6B4423")
    box(Vector3(1.18, 0.04, 0.40), Vector3(0.14, 0.08, 0.12), "5E6156")
    box(Vector3(0.86, 0.448, 0.30), Vector3(0.09, 0.024, 0.06), "E8DCC8")
    box(Vector3(0.86, 0.468, 0.31), Vector3(0.03, 0.02, 0.03), "3D6B4A")
    box(Vector3(1.10, 0.438, 0.22), Vector3(0.16, 0.03, 0.08), "5A7840")
