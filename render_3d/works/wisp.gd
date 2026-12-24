extends "res://render_3d/joinery.gd"

func build() -> void:
    _cloak()
    _head()
    _cap()
    _locks()
    _face()
    _arms()
    _spade()

func _cloak() -> void:
    cone(Vector3(-0.05, 0.03, -0.07), Vector3(0.01, 0.20, -0.02), 0.022, 0.13, "5EAA92", 6)
    cone(Vector3(0.01, 0.20, -0.02), Vector3(0.00, 0.46, 0.00), 0.13, 0.31, "6BB89A", 7)
    cone(Vector3(0.00, 0.46, 0.00), Vector3(-0.02, 0.74, 0.01), 0.31, 0.40, "7EC9A8", 8)
    cone(Vector3(-0.02, 0.74, 0.01), Vector3(0.00, 0.96, 0.00), 0.40, 0.25, "8FDBB8", 8)
    cone(Vector3(0.00, 0.96, 0.00), Vector3(0.00, 1.04, 0.02), 0.25, 0.17, "9EE4C4", 7)
    cone(Vector3(-0.08, 0.08, -0.10), Vector3(-0.03, 0.22, -0.04), 0.020, 0.06, "6BB89A", 5)
    cone(Vector3(0.07, 0.06, -0.08), Vector3(0.03, 0.18, -0.03), 0.020, 0.05, "5EAA92", 5)
    var fold_hex: Array[String] = ["5EAA92", "6BB89A", "7EC9A8", "8FDBB8"]
    for i: int in range(8):
        var a: float = TAU * float(i) / 8.0 + 0.16
        var y0: float = 0.30 + float(i % 3) * 0.035
        var y1: float = 0.68 + float(i % 2) * 0.05
        var r0: float = 0.22 + float(i % 3) * 0.018
        var r1: float = 0.43
        var p0: Vector3 = Vector3(cos(a) * r0, y0, sin(a) * r0)
        var p1: Vector3 = Vector3(cos(a + 0.20) * r0, y0 + 0.02, sin(a + 0.20) * r0)
        var p2: Vector3 = Vector3(cos(a + 0.09) * r1, y1, sin(a + 0.09) * r1)
        var hex: String = fold_hex[i % 4]
        tri(p0, p1, p2, hex)
    box(Vector3(0.11, 0.63, 0.36), Vector3(0.10, 0.08, 0.04), "C4A04A")
    box(Vector3(-0.20, 0.40, 0.24), Vector3(0.08, 0.05, 0.04), "4E8A62")
    box(Vector3(0.17, 0.35, 0.25), Vector3(0.07, 0.04, 0.04), "5A9A70")
    box(Vector3(-0.06, 0.52, 0.34), Vector3(0.09, 0.07, 0.035), "6BB89A")
    rod(Vector3(0.00, 0.98, 0.16), Vector3(0.00, 1.02, 0.16), 0.022, "D4B45A", 6)

func _head() -> void:
    cone(Vector3(0.00, 0.98, 0.02), Vector3(0.00, 1.12, 0.03), 0.13, 0.17, "A8E6CE", 8)
    cone(Vector3(0.00, 1.12, 0.03), Vector3(0.01, 1.28, 0.02), 0.17, 0.11, "B8EED4", 8)
    cone(Vector3(-0.10, 1.10, 0.11), Vector3(-0.12, 1.12, 0.15), 0.04, 0.03, "C4A04A", 6)
    cone(Vector3(0.11, 1.10, 0.11), Vector3(0.13, 1.12, 0.15), 0.04, 0.03, "D4B45A", 6)
    cone(Vector3(0.00, 1.08, 0.16), Vector3(0.00, 1.10, 0.19), 0.035, 0.022, "A8E6CE", 6)

func _cap() -> void:
    cone(Vector3(0.00, 1.26, 0.01), Vector3(0.00, 1.32, 0.00), 0.19, 0.18, "6A5844", 8)
    cone(Vector3(0.00, 1.32, 0.00), Vector3(0.03, 1.43, -0.02), 0.18, 0.07, "7C6A52", 8)
    box(Vector3(0.01, 1.275, 0.13), Vector3(0.30, 0.028, 0.15), "564636")
    box(Vector3(-0.02, 1.30, -0.04), Vector3(0.22, 0.04, 0.10), "5A4A38")
    rod(Vector3(0.03, 1.43, -0.02), Vector3(0.03, 1.45, -0.02), 0.025, "C4A04A", 6)
    box(Vector3(0.08, 1.33, 0.08), Vector3(0.06, 0.03, 0.04), "7A6852")

func _locks() -> void:
    rod(Vector3(-0.14, 1.24, 0.02), Vector3(-0.20, 1.08, 0.06), 0.028, "D8F4E8", 6)
    rod(Vector3(-0.20, 1.08, 0.06), Vector3(-0.18, 0.96, 0.08), 0.022, "C8EBD8", 6)
    rod(Vector3(0.15, 1.23, 0.01), Vector3(0.22, 1.06, 0.05), 0.030, "D4F0E4", 6)
    rod(Vector3(0.22, 1.06, 0.05), Vector3(0.19, 0.94, 0.07), 0.022, "BEE6D0", 6)
    rod(Vector3(-0.08, 1.26, -0.10), Vector3(-0.12, 1.16, -0.14), 0.024, "C8EBD8", 5)
    rod(Vector3(0.10, 1.25, -0.11), Vector3(0.14, 1.14, -0.15), 0.022, "D8F4E8", 5)

func _face() -> void:
    box(Vector3(-0.065, 1.155, 0.178), Vector3(0.050, 0.072, 0.028), "2A2622")
    box(Vector3(0.070, 1.150, 0.178), Vector3(0.048, 0.068, 0.028), "2A2622")
    box(Vector3(0.004, 1.068, 0.188), Vector3(0.056, 0.022, 0.022), "3D342C")
    _ring(Vector3(-0.065, 1.155, 0.200), 0.050, "C4A04A")
    _ring(Vector3(0.070, 1.150, 0.200), 0.048, "D4B45A")
    rod(Vector3(-0.016, 1.155, 0.200), Vector3(0.024, 1.152, 0.200), 0.012, "A88838", 5)
    rod(Vector3(-0.114, 1.155, 0.200), Vector3(-0.148, 1.176, 0.082), 0.012, "C4A04A", 5)
    rod(Vector3(0.118, 1.150, 0.200), Vector3(0.152, 1.170, 0.076), 0.012, "C4A04A", 5)

func _ring(centre: Vector3, radius: float, hex: String) -> void:
    for i: int in range(8):
        var a0: float = TAU * float(i) / 8.0
        var a1: float = TAU * float(i + 1) / 8.0
        var p0: Vector3 = centre + Vector3(cos(a0) * radius, sin(a0) * radius * 1.14, 0.0)
        var p1: Vector3 = centre + Vector3(cos(a1) * radius, sin(a1) * radius * 1.14, 0.0)
        rod(p0, p1, 0.012, hex, 5)

func _arms() -> void:
    beam(Vector3(-0.20, 0.86, 0.06), Vector3(-0.30, 0.62, 0.15), 0.09, "7EC9A8")
    beam(Vector3(0.20, 0.86, 0.05), Vector3(0.28, 0.68, 0.17), 0.09, "8FDBB8")
    rod(Vector3(-0.30, 0.62, 0.15), Vector3(-0.32, 0.54, 0.19), 0.055, "A8E6CE", 7)
    rod(Vector3(0.28, 0.68, 0.17), Vector3(0.30, 0.60, 0.21), 0.055, "A8E6CE", 7)
    box(Vector3(-0.33, 0.56, 0.20), Vector3(0.07, 0.04, 0.05), "9EE4C4")

func _spade() -> void:
    rod(Vector3(0.30, 0.80, 0.21), Vector3(0.33, 0.24, 0.25), 0.016, "C4A04A", 6)
    rod(Vector3(0.305, 0.70, 0.22), Vector3(0.312, 0.58, 0.23), 0.022, "8FDBB8", 6)
    cone(Vector3(0.33, 0.24, 0.25), Vector3(0.34, 0.08, 0.26), 0.055, 0.014, "7EC9A8", 6)
    box(Vector3(0.335, 0.18, 0.255), Vector3(0.11, 0.10, 0.028), "8FDBB8")
    box(Vector3(0.33, 0.24, 0.25), Vector3(0.04, 0.03, 0.04), "D4B45A")
    box(Vector3(0.34, 0.14, 0.27), Vector3(0.06, 0.04, 0.022), "6BB89A")
