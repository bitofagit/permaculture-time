extends "res://render_3d/joinery.gd"

func build() -> void:
    ground_and_pond()
    stone_bank()
    platform()
    rail_left()
    reeds_and_rushes()
    dressing()
    dragonfly()

func ground_and_pond() -> void:
    box(Vector3(0.12, 0.012, 0.18), Vector3(4.5, 0.024, 3.7), "6A5C3C")
    box(Vector3(-2.38, 0.018, -0.12), Vector3(1.92, 0.028, 2.72), "4A5A38")
    box(Vector3(-2.36, 0.038, -0.14), Vector3(1.68, 0.032, 2.46), "3A6460")
    box(Vector3(-2.22, 0.05, -0.08), Vector3(1.12, 0.02, 1.55), "4A7870")
    box(Vector3(0.32, 0.02, 1.4), Vector3(0.74, 0.022, 0.44), "4A6864")
    box(Vector3(0.18, 0.028, 1.5), Vector3(0.4, 0.02, 0.24), "3E5C58")
    box(Vector3(-1.52, 0.03, 1.18), Vector3(0.58, 0.036, 0.42), "5A6A3A")
    box(Vector3(1.58, 0.028, -0.88), Vector3(0.5, 0.034, 0.38), "6B7A4A")
    box(Vector3(1.22, 0.026, 1.22), Vector3(0.46, 0.03, 0.34), "5E6A40")
    box(Vector3(-0.35, 0.022, -1.28), Vector3(0.62, 0.028, 0.3), "6A7044")

func stone_bank() -> void:
    box(Vector3(-1.64, 0.08, -0.88), Vector3(0.3, 0.14, 0.24), "6E6A52")
    box(Vector3(-1.58, 0.07, -0.44), Vector3(0.26, 0.12, 0.22), "5E6A48")
    box(Vector3(-1.66, 0.09, 0.04), Vector3(0.28, 0.16, 0.26), "7A7460")
    box(Vector3(-1.6, 0.07, 0.5), Vector3(0.24, 0.12, 0.2), "5A6844")
    box(Vector3(-1.68, 0.08, 0.96), Vector3(0.32, 0.14, 0.22), "6A6650")
    box(Vector3(-1.5, 0.06, -1.18), Vector3(0.28, 0.1, 0.2), "6E7058")
    box(Vector3(-1.54, 0.125, -0.84), Vector3(0.18, 0.05, 0.14), "6B7A4A")
    box(Vector3(-1.56, 0.135, 0.08), Vector3(0.16, 0.05, 0.14), "5A7040")
    box(Vector3(-1.52, 0.12, 0.92), Vector3(0.16, 0.048, 0.12), "6A7A46")
    box(Vector3(1.62, 0.07, 0.22), Vector3(0.26, 0.12, 0.2), "6A6652")
    box(Vector3(1.7, 0.065, -0.28), Vector3(0.22, 0.11, 0.18), "5E6848")

func platform() -> void:
    var i: int = 0
    while i < 6:
        var x: float = -1.25 + float(i) * 0.5
        var hx: String = "4E321C"
        if i % 2 == 0:
            hx = "5A3A22"
        rod(Vector3(x, 0.0, -0.82), Vector3(x, 0.36, -0.82), 0.068, hx, 7)
        rod(Vector3(x + 0.05, 0.0, 0.78), Vector3(x + 0.05, 0.36, 0.78), 0.064, "5A3A22", 7)
        box(Vector3(x, 0.03, -0.82), Vector3(0.2, 0.04, 0.2), "5A5A3A")
        box(Vector3(x + 0.05, 0.028, 0.78), Vector3(0.18, 0.036, 0.18), "6A5A3A")
        i += 1
    beam(Vector3(-1.48, 0.38, -0.82), Vector3(1.5, 0.38, -0.82), 0.08, "5C3A1E")
    beam(Vector3(-1.48, 0.38, 0.78), Vector3(1.5, 0.38, 0.78), 0.08, "4E321C")
    beam(Vector3(-1.42, 0.38, -0.92), Vector3(-1.42, 0.38, 0.92), 0.07, "5A3A22")
    beam(Vector3(0.0, 0.375, -0.9), Vector3(0.0, 0.375, 0.9), 0.065, "6B4428")
    beam(Vector3(1.44, 0.38, -0.9), Vector3(1.44, 0.38, 0.9), 0.07, "5C3A1E")
    var p: int = 0
    while p < 14:
        var z: float = -0.91 + float(p) * 0.14
        var hex: String = "6B4428"
        if p % 3 == 1:
            hex = "7A5230"
        elif p % 3 == 2:
            hex = "5C3A1E"
        var shift: float = 0.028
        if p % 2 == 1:
            shift = -0.022
        box(Vector3(shift, 0.448, z), Vector3(2.98, 0.056, 0.126), hex)
        p += 1
    box(Vector3(-1.38, 0.47, 0.86), Vector3(0.22, 0.04, 0.16), "6B7A4A")
    box(Vector3(1.28, 0.468, -0.78), Vector3(0.18, 0.036, 0.14), "5A7040")

func rail_left() -> void:
    var i: int = 0
    while i < 5:
        var z: float = -0.88 + float(i) * 0.44
        beam(Vector3(-1.46, 0.47, z), Vector3(-1.46, 0.94, z), 0.066, "5A3A22")
        rod(Vector3(-1.46, 0.94, z), Vector3(-1.46, 0.975, z), 0.03, "8A7A48", 6)
        i += 1
    beam(Vector3(-1.46, 0.9, -0.98), Vector3(-1.46, 0.9, 0.98), 0.056, "6B4428")
    beam(Vector3(-1.46, 0.7, -0.98), Vector3(-1.46, 0.7, 0.98), 0.046, "5C3A1E")
    rod(Vector3(-1.4, 0.78, 0.42), Vector3(-1.28, 0.62, 0.5), 0.022, "8A7A48", 6)
    cone(Vector3(-1.28, 0.62, 0.5), Vector3(-1.22, 0.5, 0.54), 0.04, 0.028, "6A8A62", 7)

func reed_stem(x: float, z: float, h: float, lean: float, hex: String) -> void:
    rod(Vector3(x, 0.04, z), Vector3(x + lean, h, z + lean * 0.45), 0.024, hex, 6)
    cone(Vector3(x + lean, h - 0.1, z + lean * 0.45), Vector3(x + lean * 1.15, h + 0.14, z + lean * 0.55), 0.034, 0.012, "4A6A32", 6)

func bulrush(x: float, z: float, h: float, lean: float) -> void:
    rod(Vector3(x, 0.04, z), Vector3(x + lean, h, z + 0.02), 0.022, "5A6A32", 6)
    rod(Vector3(x + lean, h - 0.26, z + 0.02), Vector3(x + lean, h - 0.06, z + 0.02), 0.038, "6B4A28", 7)
    cone(Vector3(x + lean, h - 0.06, z + 0.02), Vector3(x + lean, h + 0.08, z + 0.02), 0.02, 0.01, "5A3A20", 6)

func reeds_and_rushes() -> void:
    var i: int = 0
    while i < 11:
        var ox: float = -2.05 - float(i % 3) * 0.11
        var oz: float = -1.05 + float(i) * 0.2
        var h: float = 0.78 + float(i % 4) * 0.09
        var lean: float = 0.05 + float(i % 3) * 0.025
        var hex: String = "4E6A34"
        if i % 2 == 0:
            hex = "5A7A3C"
        reed_stem(ox, oz, h, lean, hex)
        i += 1
    var j: int = 0
    while j < 7:
        var bx: float = -1.82 - float(j % 2) * 0.12
        var bz: float = -0.72 + float(j) * 0.24
        var bh: float = 0.7 + float(j % 3) * 0.08
        bulrush(bx, bz, bh, 0.04 + float(j % 2) * 0.03)
        j += 1
    reed_stem(-2.42, 0.88, 0.92, 0.07, "4A6830")
    reed_stem(-2.28, 1.02, 0.8, -0.04, "5A7A3C")
    bulrush(-2.18, 0.78, 0.74, 0.05)
    reed_stem(1.48, 1.32, 0.62, 0.06, "4E6A34")
    reed_stem(1.62, 1.18, 0.7, -0.03, "5A7A3C")

func dressing() -> void:
    cone(Vector3(0.92, 0.48, 0.42), Vector3(0.92, 0.78, 0.42), 0.11, 0.13, "3A6A78", 8)
    rod(Vector3(0.92, 0.78, 0.42), Vector3(0.92, 0.8, 0.42), 0.125, "2E5A68", 8)
    beam(Vector3(0.82, 0.8, 0.42), Vector3(1.02, 0.8, 0.42), 0.022, "8A7A48")
    box(Vector3(-0.55, 0.49, -0.55), Vector3(0.28, 0.04, 0.18), "6B4428")
    rod(Vector3(-0.62, 0.51, -0.55), Vector3(-0.48, 0.51, -0.55), 0.028, "8A7A48", 6)
    box(Vector3(0.15, 0.03, 1.22), Vector3(0.22, 0.04, 0.16), "6E6A52")
    box(Vector3(0.18, 0.055, 1.2), Vector3(0.12, 0.03, 0.1), "6B7A4A")

func dragonfly() -> void:
    var c: Vector3 = Vector3(-1.46, 0.99, 0.16)
    rod(c + Vector3(0.0, 0.0, -0.09), c + Vector3(0.0, 0.012, 0.1), 0.024, "2E5A9A", 7)
    rod(c + Vector3(0.0, 0.012, 0.1), c + Vector3(0.0, 0.02, 0.16), 0.028, "3A6AAA", 7)
    rod(c + Vector3(0.0, 0.02, 0.16), c + Vector3(0.0, 0.028, 0.2), 0.022, "4A78C0", 6)
    beam(c + Vector3(-0.03, -0.01, 0.04), c + Vector3(-0.05, -0.04, 0.02), 0.02, "2A4A78")
    beam(c + Vector3(0.03, -0.01, 0.04), c + Vector3(0.05, -0.04, 0.02), 0.02, "2A4A78")
    beam(c + Vector3(-0.028, -0.008, -0.02), c + Vector3(-0.048, -0.038, -0.04), 0.02, "2A4A78")
    beam(c + Vector3(0.028, -0.008, -0.02), c + Vector3(0.048, -0.038, -0.04), 0.02, "2A4A78")
    tri(c + Vector3(0.0, 0.02, 0.04), c + Vector3(-0.16, 0.05, 0.1), c + Vector3(-0.14, 0.04, -0.02), "D4E4F0")
    tri(c + Vector3(0.0, 0.02, 0.04), c + Vector3(0.16, 0.05, 0.1), c + Vector3(0.14, 0.04, -0.02), "D0E0EE")
    tri(c + Vector3(0.0, 0.018, 0.0), c + Vector3(-0.15, 0.042, -0.08), c + Vector3(-0.12, 0.036, 0.04), "C8D8E8")
    tri(c + Vector3(0.0, 0.018, 0.0), c + Vector3(0.15, 0.042, -0.08), c + Vector3(0.12, 0.036, 0.04), "D4E4F0")
    tri(c + Vector3(0.0, 0.022, 0.04), c + Vector3(-0.08, 0.04, 0.08), c + Vector3(-0.15, 0.048, 0.04), "E4EEF6")
    tri(c + Vector3(0.0, 0.022, 0.04), c + Vector3(0.08, 0.04, 0.08), c + Vector3(0.15, 0.048, 0.04), "E4EEF6")
    tri(c + Vector3(0.0, 0.02, 0.0), c + Vector3(-0.07, 0.034, -0.04), c + Vector3(-0.14, 0.04, -0.02), "DCE8F2")
    tri(c + Vector3(0.0, 0.02, 0.0), c + Vector3(0.07, 0.034, -0.04), c + Vector3(0.14, 0.04, -0.02), "DCE8F2")
