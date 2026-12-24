extends "res://render_3d/joinery.gd"

func build() -> void:
    _plinth()
    _walls()
    _roof()
    _gutter()
    _barrel()
    _overflow()
    _reeds()
    _props()

func _tone(i: int, a: String, b: String, c: String) -> String:
    var m: int = i % 3
    if m == 0:
        return a
    if m == 1:
        return b
    return c

func _plinth() -> void:
    box(Vector3(0.0, 0.04, 0.00), Vector3(3.52, 0.08, 2.40), "5A564C")
    box(Vector3(-0.08, 0.09, 0.02), Vector3(3.22, 0.04, 2.16), "6A6254")
    box(Vector3(0.22, 0.10, 1.48), Vector3(1.18, 0.04, 0.62), "4E5A52")
    box(Vector3(-1.18, 0.11, 1.52), Vector3(0.86, 0.04, 0.48), "5A6A3C")

func _walls() -> void:
    box(Vector3(0.0, 1.18, -1.06), Vector3(3.36, 2.20, 0.26), "4A4840")
    box(Vector3(-1.62, 1.02, 0.00), Vector3(0.26, 1.88, 2.28), "4A4840")
    box(Vector3(1.62, 1.02, 0.00), Vector3(0.26, 1.88, 2.28), "4A4840")
    box(Vector3(-1.52, 0.96, 1.08), Vector3(0.42, 1.76, 0.30), "555348")
    box(Vector3(1.52, 0.96, 1.08), Vector3(0.42, 1.76, 0.30), "555348")
    beam(Vector3(-1.34, 1.88, 1.10), Vector3(1.34, 1.88, 1.10), 0.12, "5C3A24")
    var ix: int = 0
    for row: int in range(8):
        var y: float = 0.22 + float(row) * 0.24
        var shift: float = 0.0
        if row % 2 == 1:
            shift = 0.18
        for col: int in range(6):
            var x: float = -1.46 + shift + float(col) * 0.54
            if x > 1.52:
                continue
            var hex: String = _tone(ix + row, "6E6C5E", "7A7668", "5C5E54")
            if (ix + row) % 7 == 0:
                hex = "5A6A3C"
            box(Vector3(x, y, -1.22), Vector3(0.48, 0.20, 0.10), hex)
            ix += 1
    for side: int in range(2):
        var sx: float = -1.0 if side == 0 else 1.0
        for row: int in range(7):
            var y: float = 0.22 + float(row) * 0.24
            var zshift: float = 0.0
            if row % 2 == 1:
                zshift = 0.16
            for col: int in range(5):
                var z: float = -0.92 + zshift + float(col) * 0.42
                var hex: String = _tone(row + col + side, "6A685C", "767264", "585A50")
                if (row + col) % 6 == 0:
                    hex = "546438"
                box(Vector3(sx * 1.76, y, z), Vector3(0.10, 0.20, 0.36), hex)
        tri(Vector3(sx * 1.62, 1.90, 1.14), Vector3(sx * 1.62, 1.90, -1.14), Vector3(sx * 1.62, 2.28, -1.14), "5C5A50")
        tri(Vector3(sx * 1.62, 1.90, 1.14), Vector3(sx * 1.62, 2.28, -1.14), Vector3(sx * 1.62, 2.04, 1.14), "58564C")

func _slate_tile(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, hex: String) -> void:
    tri(Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y1, z1), hex)
    tri(Vector3(x0, y0, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1), hex)
    tri(Vector3(x0, y0 - 0.03, z0), Vector3(x0, y1 - 0.03, z1), Vector3(x1, y1 - 0.03, z1), "3A4248")
    tri(Vector3(x0, y0 - 0.03, z0), Vector3(x1, y1 - 0.03, z1), Vector3(x1, y0 - 0.03, z0), "3A4248")

func _roof() -> void:
    var z_hi: float = -1.32
    var z_lo: float = 1.30
    var y_hi: float = 2.58
    var y_lo: float = 2.06
    beam(Vector3(-1.80, 2.58, z_hi), Vector3(-1.80, 2.06, z_lo), 0.10, "5C3A24")
    beam(Vector3(1.80, 2.58, z_hi), Vector3(1.80, 2.06, z_lo), 0.10, "5C3A24")
    beam(Vector3(-1.80, 2.59, z_hi), Vector3(1.80, 2.59, z_hi), 0.12, "4A2E1C")
    for r: int in range(5):
        var rx: float = -1.20 + float(r) * 0.60
        beam(Vector3(rx, 2.50, -1.18), Vector3(rx, 2.00, 1.18), 0.08, "6B4530")
    for row: int in range(6):
        var t0: float = float(row) / 6.0
        var t1: float = float(row + 1) / 6.0
        var za: float = z_hi + (z_lo - z_hi) * t0
        var zb: float = z_hi + (z_lo - z_hi) * t1 + 0.04
        var ya: float = y_hi + (y_lo - y_hi) * t0 + 0.05 + float(row) * 0.004
        var yb: float = y_hi + (y_lo - y_hi) * t1 + 0.05 + float(row) * 0.004
        for col: int in range(8):
            var x0: float = -1.72 + float(col) * 0.43
            var x1: float = x0 + 0.40
            var hex: String = _tone(row * 8 + col, "4A5560", "3E4852", "556068")
            if (row + col) % 5 == 0:
                hex = "5A6470"
            _slate_tile(x0, x1, za, zb, ya, yb, hex)

func _gutter() -> void:
    box(Vector3(0.02, 1.94, 1.36), Vector3(3.46, 0.04, 0.18), "5A6260")
    box(Vector3(0.02, 2.02, 1.27), Vector3(3.46, 0.12, 0.04), "4E5654")
    box(Vector3(0.02, 2.00, 1.45), Vector3(3.46, 0.10, 0.04), "4E5654")
    box(Vector3(-1.72, 2.00, 1.36), Vector3(0.04, 0.12, 0.18), "4A524E")
    box(Vector3(1.74, 2.00, 1.36), Vector3(0.04, 0.12, 0.18), "4A524E")
    box(Vector3(0.00, 1.97, 1.36), Vector3(3.28, 0.03, 0.10), "3A6A70")
    rod(Vector3(1.58, 1.92, 1.36), Vector3(1.58, 1.16, 1.36), 0.038, "6A706C", 6)
    rod(Vector3(1.58, 1.16, 1.36), Vector3(1.22, 1.08, 1.58), 0.038, "6A706C", 6)
    rod(Vector3(1.22, 1.08, 1.58), Vector3(1.22, 0.96, 1.62), 0.036, "5E6460", 6)
    box(Vector3(1.58, 1.54, 1.28), Vector3(0.10, 0.04, 0.08), "8A7A4A")
    box(Vector3(1.58, 1.22, 1.28), Vector3(0.10, 0.04, 0.08), "6B6A3E")

func _hoop(cx: float, cy: float, cz: float, radius: float, hex: String) -> void:
    var n: int = 8
    for i: int in range(n):
        var a0: float = float(i) * TAU / float(n)
        var a1: float = float(i + 1) * TAU / float(n)
        var p0: Vector3 = Vector3(cx + cos(a0) * radius, cy, cz + sin(a0) * radius)
        var p1: Vector3 = Vector3(cx + cos(a1) * radius, cy, cz + sin(a1) * radius)
        rod(p0, p1, 0.018, hex, 5)

func _barrel() -> void:
    var bx: float = 1.20
    var bz: float = 1.64
    cone(Vector3(bx, 0.10, bz), Vector3(bx, 0.48, bz), 0.28, 0.34, "6B4530", 10)
    cone(Vector3(bx, 0.48, bz), Vector3(bx, 0.86, bz), 0.34, 0.28, "7A5438", 10)
    for i: int in range(12):
        var ang: float = float(i) * TAU / 12.0
        var hex: String = _tone(i, "6B4530", "7A5438", "5C3A24")
        var x0: float = bx + cos(ang) * 0.29
        var z0: float = bz + sin(ang) * 0.29
        var x1: float = bx + cos(ang) * 0.335
        var z1: float = bz + sin(ang) * 0.335
        rod(Vector3(x0, 0.12, z0), Vector3(x1, 0.48, z1), 0.026, hex, 5)
        rod(Vector3(x1, 0.48, z1), Vector3(x0, 0.84, z0), 0.026, hex, 5)
    _hoop(bx, 0.24, bz, 0.31, "8A7A4A")
    _hoop(bx, 0.48, bz, 0.36, "9A8B52")
    _hoop(bx, 0.74, bz, 0.31, "6B6A3E")
    cone(Vector3(bx, 0.86, bz), Vector3(bx, 0.93, bz), 0.30, 0.30, "5C3A24", 10)
    rod(Vector3(bx - 0.04, 0.93, bz), Vector3(bx + 0.04, 1.02, bz), 0.028, "8A7A4A", 6)
    rod(Vector3(bx, 0.36, bz + 0.32), Vector3(bx, 0.36, bz + 0.48), 0.024, "8A7A4A", 6)
    rod(Vector3(bx, 0.36, bz + 0.48), Vector3(bx, 0.26, bz + 0.48), 0.018, "6B6A3E", 6)
    box(Vector3(bx, 0.08, bz + 0.52), Vector3(0.22, 0.04, 0.18), "4A6A62")

func _overflow() -> void:
    rod(Vector3(0.86, 0.28, 1.64), Vector3(0.62, 0.16, 2.08), 0.028, "3A6B68", 6)
    box(Vector3(-0.42, 0.05, 2.12), Vector3(2.28, 0.08, 0.20), "2F5A58")
    box(Vector3(-0.42, 0.09, 2.12), Vector3(2.16, 0.04, 0.12), "4A8A82")
    box(Vector3(-0.42, 0.10, 2.12), Vector3(2.04, 0.03, 0.08), "3A7A78")
    box(Vector3(0.70, 0.06, 2.10), Vector3(0.16, 0.10, 0.22), "3A6B68")
    box(Vector3(-1.54, 0.06, 2.12), Vector3(0.18, 0.10, 0.24), "2F5A58")

func _reeds() -> void:
    for i: int in range(10):
        var rx: float = -1.62 + float(i % 4) * 0.11
        var rz: float = 2.02 + float(i / 4) * 0.13
        var h: float = 0.46 + float(i % 5) * 0.07
        var lean: float = 0.03 if i % 2 == 0 else -0.02
        var hex: String = _tone(i, "6B7A3A", "5A6B32", "7A8444")
        rod(Vector3(rx, 0.00, rz), Vector3(rx + lean, h, rz - 0.02), 0.018, hex, 5)
        cone(Vector3(rx + lean, h, rz - 0.02), Vector3(rx + lean + 0.02, h + 0.14, rz - 0.04), 0.032, 0.012, "8A8B4A", 5)
    box(Vector3(-1.48, 0.04, 2.18), Vector3(0.52, 0.06, 0.36), "4A5A38")

func _props() -> void:
    box(Vector3(-0.42, 0.42, -0.62), Vector3(1.10, 0.08, 0.36), "6B4530")
    beam(Vector3(-0.88, 0.12, -0.74), Vector3(-0.88, 0.40, -0.74), 0.08, "5C3A24")
    beam(Vector3(0.04, 0.12, -0.74), Vector3(0.04, 0.40, -0.74), 0.08, "5C3A24")
    beam(Vector3(-0.88, 0.12, -0.50), Vector3(-0.88, 0.40, -0.50), 0.08, "4A2E1C")
    beam(Vector3(0.04, 0.12, -0.50), Vector3(0.04, 0.40, -0.50), 0.08, "4A2E1C")
    cone(Vector3(-0.18, 0.46, -0.62), Vector3(-0.18, 0.62, -0.62), 0.07, 0.06, "E8DCC8", 8)
    cone(Vector3(-0.18, 0.62, -0.62), Vector3(-0.18, 0.66, -0.62), 0.06, 0.07, "2F4A3A", 8)
    box(Vector3(-1.28, 0.18, -1.18), Vector3(0.28, 0.10, 0.08), "5A6A3C")
    box(Vector3(1.22, 0.20, -1.18), Vector3(0.22, 0.08, 0.08), "546438")
    box(Vector3(1.70, 1.42, 0.42), Vector3(0.08, 0.16, 0.22), "5A6A3C")
    box(Vector3(-0.96, 0.12, 1.18), Vector3(0.34, 0.06, 0.22), "6A6254")
