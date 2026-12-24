extends "res://render_3d/joinery.gd"

func build() -> void:
    _site()
    _storey_low()
    _storey_high()
    _bands()
    _door()
    _slots()
    _deck()
    _posts()
    _ladder()
    _roof()
    _scope()
    _reeds()

func _tone(i: int, pal: Array[String]) -> String:
    return pal[i % pal.size()]

func _site() -> void:
    box(Vector3(0.04, 0.03, -0.06), Vector3(3.55, 0.06, 3.35), "5C584A")
    box(Vector3(-0.08, 0.05, 1.42), Vector3(1.15, 0.05, 0.42), "6A6556")
    var moss: Array[String] = ["4A6B3A", "5A7A42", "3D5C32", "547044"]
    var i: int = 0
    while i < 7:
        var x: float = -1.42 + float(i) * 0.46
        box(Vector3(x, 0.08, -1.28), Vector3(0.34, 0.08, 0.22), _tone(i, moss))
        i += 1
    box(Vector3(-1.18, 0.11, 1.22), Vector3(0.38, 0.10, 0.28), "6B6A58")
    box(Vector3(1.22, 0.10, 1.18), Vector3(0.32, 0.09, 0.26), "7A7564")
    box(Vector3(0.62, 0.09, 1.48), Vector3(0.28, 0.08, 0.22), "5C5A4E")

func _run_x(x0: float, x1: float, z: float, y0: float, y1: float, thick: float, seed: int, out_z: float) -> void:
    var pal: Array[String] = ["6A6758", "7C7766", "5A584C", "8A8472", "4F5348", "6E6A5A", "74705E"]
    var moss: Array[String] = ["4A6B3A", "5A7A42", "3D5C32"]
    var y: float = y0
    var course: int = 0
    while y < y1 - 0.06:
        var h: float = 0.26 + float((course + seed) % 3) * 0.045
        if y + h > y1:
            h = y1 - y
        var x: float = x0
        var n: int = 0
        while x < x1 - 0.10:
            var w: float = 0.26 + float((n * 2 + course + seed) % 4) * 0.065
            if x + w > x1:
                w = x1 - x
            var hex: String = _tone(n + course * 3 + seed, pal)
            box(Vector3(x + w * 0.5, y + h * 0.5, z), Vector3(w - 0.022, h - 0.022, thick), hex)
            if (n + course + seed) % 5 == 0:
                box(Vector3(x + w * 0.5, y + h * 0.42, z + out_z), Vector3(w * 0.55, h * 0.38, 0.05), _tone(n + course, moss))
            x += w
            n += 1
        y += h
        course += 1

func _run_z(z0: float, z1: float, x: float, y0: float, y1: float, thick: float, seed: int, out_x: float) -> void:
    var pal: Array[String] = ["6B6A58", "7A7564", "5C5A4E", "8A8470", "4E5348", "6E6B5C"]
    var moss: Array[String] = ["4A6B3A", "3D5C32", "547044"]
    var y: float = y0
    var course: int = 0
    while y < y1 - 0.06:
        var h: float = 0.25 + float((course + seed) % 3) * 0.05
        if y + h > y1:
            h = y1 - y
        var z: float = z0
        var n: int = 0
        while z < z1 - 0.10:
            var d: float = 0.25 + float((n * 3 + course + seed) % 4) * 0.06
            if z + d > z1:
                d = z1 - z
            var hex: String = _tone(n + course * 2 + seed, pal)
            box(Vector3(x, y + h * 0.5, z + d * 0.5), Vector3(thick, h - 0.022, d - 0.022), hex)
            if (n + course + seed) % 4 == 1:
                box(Vector3(x + out_x, y + h * 0.40, z + d * 0.5), Vector3(0.05, h * 0.36, d * 0.50), _tone(n + seed, moss))
            z += d
            n += 1
        y += h
        course += 1

func _storey_low() -> void:
    _run_x(-1.30, -0.40, 1.08, 0.09, 1.84, 0.32, 1, 0.18)
    _run_x(0.40, 1.30, 1.08, 0.09, 1.84, 0.32, 2, 0.18)
    _run_x(-0.40, 0.40, 1.08, 1.52, 1.84, 0.32, 3, 0.18)
    _run_x(-1.30, 1.30, -1.08, 0.09, 1.84, 0.32, 5, -0.18)
    _run_z(-0.90, 0.90, -1.30, 0.09, 1.84, 0.32, 7, -0.18)
    _run_z(-0.90, -0.22, 1.30, 0.09, 1.84, 0.32, 8, 0.18)
    _run_z(0.28, 0.90, 1.30, 0.09, 1.84, 0.32, 9, 0.18)
    _run_z(-0.22, 0.28, 1.30, 1.18, 1.84, 0.32, 4, 0.18)
    box(Vector3(-1.30, 0.96, 0.03), Vector3(0.06, 0.42, 0.38), "1A1814")
    box(Vector3(1.48, 0.96, 0.03), Vector3(0.05, 0.40, 0.36), "2A4F52")

func _storey_high() -> void:
    _run_x(-1.22, -0.92, 1.00, 1.98, 3.18, 0.30, 11, 0.17)
    _run_x(-0.28, 0.22, 1.00, 1.98, 3.18, 0.30, 12, 0.17)
    _run_x(0.88, 1.22, 1.00, 1.98, 3.18, 0.30, 13, 0.17)
    _run_x(-1.22, 1.22, 1.00, 1.98, 2.32, 0.30, 14, 0.17)
    _run_x(-1.22, 1.22, 1.00, 2.92, 3.18, 0.30, 15, 0.17)
    _run_x(-1.22, 1.22, -1.00, 1.98, 3.18, 0.30, 16, -0.17)
    _run_z(-0.84, 0.84, -1.22, 1.98, 3.18, 0.30, 17, -0.17)
    _run_z(-0.84, -0.18, 1.22, 1.98, 3.18, 0.30, 18, 0.17)
    _run_z(0.32, 0.84, 1.22, 1.98, 3.18, 0.30, 19, 0.17)
    _run_z(-0.18, 0.32, 1.22, 1.98, 2.34, 0.30, 20, 0.17)
    _run_z(-0.18, 0.32, 1.22, 2.90, 3.18, 0.30, 21, 0.17)

func _bands() -> void:
    box(Vector3(0.0, 1.91, 0.02), Vector3(2.72, 0.12, 2.28), "5C3A28")
    box(Vector3(0.02, 1.90, 1.18), Vector3(2.55, 0.08, 0.18), "6B4530")
    box(Vector3(-1.18, 0.92, 1.26), Vector3(0.22, 1.62, 0.18), "6E6A5A")
    box(Vector3(1.20, 0.90, 1.26), Vector3(0.20, 1.58, 0.18), "7A7564")
    box(Vector3(-1.16, 2.56, 1.16), Vector3(0.18, 1.18, 0.16), "6A6758")
    box(Vector3(1.16, 2.54, 1.16), Vector3(0.18, 1.16, 0.16), "5A584C")

func _door() -> void:
    box(Vector3(0.0, 0.80, 1.20), Vector3(0.72, 1.40, 0.08), "4A2E20")
    var p: int = 0
    while p < 5:
        var x: float = -0.28 + float(p) * 0.14
        box(Vector3(x, 0.80, 1.25), Vector3(0.12, 1.34, 0.04), _tone(p, ["5C3A28", "6B4530", "4A2E20"]))
        p += 1
    box(Vector3(0.26, 0.78, 1.29), Vector3(0.06, 0.06, 0.04), "8A7340")
    box(Vector3(0.0, 1.54, 1.24), Vector3(0.86, 0.12, 0.16), "6B4530")
    box(Vector3(0.02, 0.12, 1.38), Vector3(0.78, 0.10, 0.28), "7A7564")

func _shutter(cx: float, cy: float, cz: float, w: float, h: float, open_x: float, hex_a: String, hex_b: String) -> void:
    box(Vector3(cx, cy, cz - 0.04), Vector3(w, h, 0.06), "1C1A16")
    var n: int = 0
    while n < 4:
        var px: float = cx - w * 0.36 + float(n) * (w * 0.24) + open_x
        var hex: String = hex_a if n % 2 == 0 else hex_b
        box(Vector3(px, cy, cz + 0.03), Vector3(w * 0.20, h - 0.04, 0.045), hex)
        n += 1
    box(Vector3(cx + open_x, cy + h * 0.42, cz + 0.05), Vector3(w * 0.92, 0.05, 0.04), "2A4F52")
    box(Vector3(cx + open_x, cy - h * 0.42, cz + 0.05), Vector3(w * 0.92, 0.05, 0.04), "3A6B6A")

func _slots() -> void:
    _shutter(-0.60, 2.62, 1.18, 0.58, 0.54, -0.10, "3A6B6A", "2F5A5C")
    _shutter(0.55, 2.60, 1.18, 0.60, 0.56, 0.16, "4A7A78", "2A4F52")
    box(Vector3(1.40, 2.62, 0.07), Vector3(0.05, 0.50, 0.42), "1C1A16")
    box(Vector3(1.44, 2.62, 0.07), Vector3(0.045, 0.46, 0.18), "3A6B6A")
    box(Vector3(1.44, 2.62, 0.22), Vector3(0.045, 0.46, 0.16), "2F5A5C")
    box(Vector3(-1.40, 2.58, -0.10), Vector3(0.05, 0.48, 0.40), "1C1A16")
    box(Vector3(-1.44, 2.58, -0.10), Vector3(0.045, 0.44, 0.36), "2A4F52")
    box(Vector3(1.48, 0.96, 0.03), Vector3(0.04, 0.36, 0.16), "3A6B6A")
    box(Vector3(1.48, 0.96, 0.16), Vector3(0.04, 0.36, 0.14), "4A7A78")

func _deck() -> void:
    var i: int = 0
    while i < 7:
        var z: float = 1.18 + float(i) * 0.12
        var hex: String = _tone(i, ["5C3A28", "6B4530", "4A2E20", "704830"])
        box(Vector3(0.06, 1.98, z), Vector3(2.48, 0.07, 0.10), hex)
        i += 1
    box(Vector3(0.06, 1.94, 1.90), Vector3(2.52, 0.10, 0.08), "4A2E20")
    beam(Vector3(-1.18, 2.28, 1.90), Vector3(1.30, 2.28, 1.90), 0.06, "6B4530")
    beam(Vector3(-1.18, 2.04, 1.90), Vector3(-1.18, 2.30, 1.90), 0.06, "5C3A28")
    beam(Vector3(1.30, 2.04, 1.90), Vector3(1.30, 2.30, 1.90), 0.06, "5C3A28")
    box(Vector3(-0.92, 2.08, 1.52), Vector3(0.16, 0.14, 0.16), "3A6B6A")
    cone(Vector3(-0.92, 2.14, 1.52), Vector3(-0.92, 2.22, 1.52), 0.09, 0.07, "2F5A5C", 7)
    rod(Vector3(-1.08, 2.02, 1.70), Vector3(-1.22, 2.62, 1.58), 0.018, "6B4530", 6)

func _posts() -> void:
    beam(Vector3(-1.12, 0.08, 1.86), Vector3(-1.10, 3.34, 1.78), 0.12, "5C3A28")
    beam(Vector3(1.22, 0.08, 1.88), Vector3(1.18, 3.32, 1.80), 0.12, "4A2E20")
    beam(Vector3(-1.10, 3.22, 1.78), Vector3(1.18, 3.20, 1.80), 0.10, "6B4530")
    box(Vector3(-1.12, 0.10, 1.86), Vector3(0.22, 0.12, 0.22), "6B6A58")
    box(Vector3(1.22, 0.10, 1.88), Vector3(0.22, 0.12, 0.22), "7A7564")

func _ladder() -> void:
    beam(Vector3(1.42, 0.08, 1.52), Vector3(1.28, 2.02, 1.18), 0.07, "5C3A28")
    beam(Vector3(1.62, 0.08, 1.58), Vector3(1.48, 2.02, 1.24), 0.07, "4A2E20")
    var r: int = 0
    while r < 7:
        var t: float = float(r) / 6.0
        var y: float = 0.22 + t * 1.68
        var z: float = 1.54 - t * 0.32
        var x0: float = 1.44 - t * 0.12
        beam(Vector3(x0, y, z), Vector3(x0 + 0.20, y, z + 0.06), 0.045, "6B4530")
        r += 1
    rod(Vector3(1.30, 1.92, 1.16), Vector3(1.22, 2.08, 1.04), 0.016, "8A7A50", 6)
    rod(Vector3(1.50, 1.90, 1.22), Vector3(1.26, 2.10, 1.08), 0.016, "7A6A42", 6)
    rod(Vector3(1.36, 1.18, 1.38), Vector3(1.28, 1.22, 1.08), 0.015, "8A7A50", 6)

func _slate_face(z_eave: float, y_eave: float, z_ridge: float, y_ridge: float, flip: float) -> void:
    var pal: Array[String] = ["5A5E62", "4A4E52", "6A6E70", "3E4246", "55595C"]
    var c: int = 0
    while c < 6:
        var t0: float = float(c) / 6.0
        var t1: float = float(c + 1) / 6.0
        var z0: float = z_eave + (z_ridge - z_eave) * t0
        var z1: float = z_eave + (z_ridge - z_eave) * t1
        var y0: float = y_eave + (y_ridge - y_eave) * t0 + 0.012 * float(c)
        var y1: float = y_eave + (y_ridge - y_eave) * t1 + 0.012 * float(c)
        var s: int = 0
        while s < 8:
            var x0: float = -1.64 + float(s) * 0.41
            var x1: float = x0 + 0.40
            var hex: String = _tone(s + c * 2, pal)
            tri(Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y1, z1), hex)
            tri(Vector3(x0, y0, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1), hex)
            s += 1
        c += 1
    var m: int = 0
    while m < 8:
        var mx: float = -1.52 + float(m) * 0.42
        var mh: String = _tone(m, ["4A6B3A", "5A7A42", "3D5C32", "547044"])
        box(Vector3(mx, y_eave + 0.02, z_eave + 0.04 * flip), Vector3(0.30, 0.07, 0.12), mh)
        m += 1

func _roof() -> void:
    _slate_face(1.52, 3.26, -0.04, 3.96, 1.0)
    _slate_face(-1.46, 3.28, -0.04, 3.96, -1.0)
    beam(Vector3(-1.68, 3.98, -0.04), Vector3(1.68, 3.96, -0.02), 0.10, "4A4E52")
    box(Vector3(-1.66, 3.30, 0.02), Vector3(0.08, 0.10, 3.05), "5C3A28")
    box(Vector3(1.66, 3.30, 0.02), Vector3(0.08, 0.10, 3.05), "4A2E20")
    box(Vector3(-0.40, 3.34, 1.50), Vector3(0.36, 0.08, 0.14), "3D5C32")
    box(Vector3(0.88, 3.32, -1.44), Vector3(0.32, 0.07, 0.12), "4A6B3A")

func _scope() -> void:
    var brass: String = "A08448"
    var pat: String = "6B5A32"
    rod(Vector3(-0.10, 2.02, 1.48), Vector3(0.10, 2.46, 1.58), 0.018, pat, 6)
    rod(Vector3(0.28, 2.02, 1.46), Vector3(0.12, 2.46, 1.58), 0.018, brass, 6)
    rod(Vector3(0.10, 2.02, 1.78), Vector3(0.11, 2.46, 1.58), 0.018, pat, 6)
    box(Vector3(0.11, 2.48, 1.58), Vector3(0.10, 0.06, 0.10), brass)
    rod(Vector3(0.08, 2.54, 1.38), Vector3(0.16, 2.62, 1.86), 0.038, brass, 8)
    rod(Vector3(0.16, 2.62, 1.86), Vector3(0.18, 2.64, 1.96), 0.046, pat, 8)
    rod(Vector3(0.07, 2.53, 1.32), Vector3(0.08, 2.54, 1.38), 0.028, "8A7340", 7)
    cone(Vector3(0.18, 2.64, 1.96), Vector3(0.19, 2.65, 2.04), 0.048, 0.036, brass, 8)

func _reeds() -> void:
    var pal: Array[String] = ["6B7A48", "5A6840", "8A7A50", "4E5C38"]
    var i: int = 0
    while i < 18:
        var side: float = -1.0 if i < 9 else 1.0
        var x: float = side * (1.55 + float(i % 5) * 0.16)
        var z: float = -1.55 + float(i % 9) * 0.28
        var h: float = 0.72 + float(i % 4) * 0.16
        var lean: float = 0.06 * side
        rod(Vector3(x, 0.06, z), Vector3(x + lean, h, z + 0.04), 0.016, _tone(i, pal), 5)
        if i % 3 == 0:
            cone(Vector3(x + lean, h, z + 0.04), Vector3(x + lean * 1.2, h + 0.16, z + 0.05), 0.028, 0.012, "8A7A50", 5)
        i += 1
    var b: int = 0
    while b < 8:
        var bx: float = -1.20 + float(b) * 0.34
        var bh: float = 0.80 + float(b % 3) * 0.14
        rod(Vector3(bx, 0.06, -1.62), Vector3(bx + 0.05, bh, -1.70), 0.015, _tone(b + 2, pal), 5)
        b += 1
