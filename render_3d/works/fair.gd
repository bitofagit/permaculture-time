extends "res://render_3d/joinery.gd"

func build() -> void:
    pave_square()
    raise_frame()
    hang_awning()
    place_stalls()
    load_produce()
    set_scales()
    fly_pennants()
    scatter_details()

func pave_square() -> void:
    for ix: int in range(8):
        for iz: int in range(5):
            var cx: float = -2.45 + float(ix) * 0.70
            var cz: float = -1.52 + float(iz) * 0.68
            var w: float = 0.66 + float((ix + iz) % 3) * 0.02
            var hex: String = "6B6A62"
            if (ix + iz) % 2 == 0:
                hex = "5C684E"
            elif (ix * 2 + iz) % 3 == 0:
                hex = "75746C"
            box(Vector3(cx, 0.04, cz), Vector3(w, 0.08, 0.60), hex)
    for m: int in range(6):
        var mx: float = -2.10 + float(m) * 0.84
        var mz: float = -1.18 + float(m % 3) * 0.52
        box(Vector3(mx, 0.095, mz), Vector3(0.22, 0.03, 0.16), "4A6238")

func raise_frame() -> void:
    for i: int in range(4):
        var px: float = -2.70 + float(i) * 1.80
        box(Vector3(px, 0.09, -1.48), Vector3(0.30, 0.18, 0.30), "5A6848")
        rod(Vector3(px, 0.16, -1.48), Vector3(px, 2.86, -1.48), 0.065, "5A3A22", 6)
        rod(Vector3(px, 2.78, -1.48), Vector3(px, 2.90, -1.48), 0.075, "8A7028", 6)
    for i: int in range(2):
        var px: float = -2.70 + float(i) * 5.40
        box(Vector3(px, 0.09, 1.32), Vector3(0.30, 0.18, 0.30), "4E6244")
        rod(Vector3(px, 0.16, 1.32), Vector3(px, 2.46, 1.32), 0.065, "5C3A24", 6)
        rod(Vector3(px, 2.38, 1.32), Vector3(px, 2.50, 1.32), 0.075, "6B6B3A", 6)
    beam(Vector3(-2.70, 2.82, -1.48), Vector3(2.70, 2.82, -1.48), 0.08, "4A2E1C")
    beam(Vector3(-2.70, 2.42, 1.32), Vector3(2.70, 2.42, 1.32), 0.07, "4A2E1C")
    beam(Vector3(-2.70, 2.82, -1.48), Vector3(-2.70, 2.42, 1.32), 0.06, "5C3A24")
    beam(Vector3(2.70, 2.82, -1.48), Vector3(2.70, 2.42, 1.32), 0.06, "5C3A24")
    beam(Vector3(-2.70, 1.10, -1.48), Vector3(-2.70, 1.05, 1.32), 0.05, "6B4428")
    beam(Vector3(2.70, 1.10, -1.48), Vector3(2.70, 1.05, 1.32), 0.05, "6B4428")

func hang_awning() -> void:
    for s: int in range(14):
        var x0: float = -2.80 + float(s) * 0.40
        var x1: float = x0 + 0.40
        var hex: String = "7A2438"
        if s % 2 == 1:
            hex = "E6D8C0"
        if s == 4:
            hex = "8B2E42"
        if s == 9:
            hex = "F0E6D2"
        tri(Vector3(x0, 2.80, -1.42), Vector3(x1, 2.80, -1.42), Vector3(x1, 2.40, 1.28), hex)
        tri(Vector3(x0, 2.80, -1.42), Vector3(x1, 2.40, 1.28), Vector3(x0, 2.40, 1.28), hex)
        var drop: float = 0.20 + float(s % 3) * 0.04
        tri(Vector3(x0 + 0.02, 2.38, 1.30), Vector3(x1 - 0.02, 2.38, 1.30), Vector3((x0 + x1) * 0.5, 2.38 - drop, 1.33), hex)

func place_stalls() -> void:
    for k: int in range(3):
        var sx: float = -1.88 + float(k) * 1.90
        if k == 1:
            sx = 0.04
        var wood: String = "6B4428"
        if k == 2:
            wood = "5C3A24"
        box(Vector3(sx, 0.82, 0.02), Vector3(1.68, 0.08, 0.88), wood)
        box(Vector3(sx, 0.30, 0.02), Vector3(1.52, 0.05, 0.74), "4A2E1C")
        box(Vector3(sx, 1.16, -0.40), Vector3(1.68, 0.60, 0.06), "5A3A22")
        for lx: int in range(2):
            for lz: int in range(2):
                var px: float = sx - 0.72 + float(lx) * 1.44
                var pz: float = -0.32 + float(lz) * 0.68
                box(Vector3(px, 0.39, pz), Vector3(0.08, 0.78, 0.08), "3E2818")
        box(Vector3(sx, 0.87, 0.02), Vector3(1.50, 0.04, 0.70), "E6D8C0")

func pumpkin_at(p: Vector3, s: float, hex: String) -> void:
    box(Vector3(p.x, p.y + s * 0.42, p.z), Vector3(s, s * 0.80, s * 0.90), hex)
    rod(Vector3(p.x, p.y + s * 0.80, p.z), Vector3(p.x + 0.03, p.y + s * 1.02, p.z + 0.01), 0.025, "3A5428", 5)

func carrot_at(p: Vector3, lean: float) -> void:
    cone(Vector3(p.x, p.y, p.z), Vector3(p.x + lean, p.y + 0.20, p.z + 0.04), 0.038, 0.020, "D46818", 5)
    rod(Vector3(p.x + lean, p.y + 0.20, p.z + 0.04), Vector3(p.x + lean + 0.02, p.y + 0.30, p.z + 0.06), 0.020, "3D6B32", 5)

func greens_at(p: Vector3, hex: String) -> void:
    cone(Vector3(p.x, p.y, p.z), Vector3(p.x, p.y + 0.20, p.z), 0.13, 0.04, hex, 6)
    cone(Vector3(p.x + 0.04, p.y + 0.04, p.z - 0.03), Vector3(p.x - 0.02, p.y + 0.18, p.z + 0.02), 0.08, 0.03, "4A7A3C", 5)

func crate_at(p: Vector3, hex: String) -> void:
    box(p, Vector3(0.44, 0.26, 0.34), hex)
    beam(p + Vector3(-0.20, 0.10, 0.17), p + Vector3(0.20, 0.10, 0.17), 0.03, "3E2818")
    beam(p + Vector3(-0.20, 0.10, -0.17), p + Vector3(0.20, 0.10, -0.17), 0.03, "3E2818")

func load_produce() -> void:
    pumpkin_at(Vector3(-2.20, 0.89, 0.10), 0.28, "D4782A")
    pumpkin_at(Vector3(-1.82, 0.89, -0.08), 0.24, "C45C18")
    pumpkin_at(Vector3(-1.50, 0.89, 0.16), 0.22, "E08A30")
    pumpkin_at(Vector3(-2.05, 0.89, 0.28), 0.18, "C86820")
    greens_at(Vector3(-0.30, 0.89, 0.16), "3D6B32")
    greens_at(Vector3(0.36, 0.89, 0.18), "2F5A28")
    greens_at(Vector3(-0.06, 0.89, 0.28), "4A7A3C")
    greens_at(Vector3(0.22, 0.89, -0.02), "3A6830")
    for c: int in range(7):
        var cx: float = 1.42 + float(c % 4) * 0.16
        var cz: float = -0.10 + float(c / 4) * 0.22
        carrot_at(Vector3(cx, 0.89, cz), 0.03 - float(c % 3) * 0.02)
    crate_at(Vector3(-2.42, 0.20, 0.52), "8B6914")
    crate_at(Vector3(2.40, 0.20, 0.48), "7A5A20")
    crate_at(Vector3(-2.38, 0.20, -0.95), "6B4A18")
    crate_at(Vector3(-0.55, 0.42, 0.02), "7A5A20")
    pumpkin_at(Vector3(-2.42, 0.33, 0.52), 0.16, "D4782A")
    for g: int in range(3):
        carrot_at(Vector3(2.28 + float(g) * 0.10, 0.33, 0.48), 0.02)

func set_scales() -> void:
    box(Vector3(0.04, 0.915, -0.18), Vector3(0.24, 0.06, 0.16), "6B6B3A")
    rod(Vector3(0.04, 0.95, -0.18), Vector3(0.04, 1.32, -0.18), 0.022, "B08D3E", 6)
    beam(Vector3(-0.26, 1.30, -0.18), Vector3(0.34, 1.28, -0.18), 0.028, "C4A24A")
    rod(Vector3(-0.24, 1.30, -0.18), Vector3(-0.24, 1.12, -0.18), 0.020, "8A7A3A", 5)
    rod(Vector3(0.32, 1.28, -0.18), Vector3(0.32, 1.10, -0.18), 0.020, "8A7A3A", 5)
    cone(Vector3(-0.24, 1.12, -0.18), Vector3(-0.24, 1.06, -0.18), 0.10, 0.08, "B08D3E", 7)
    cone(Vector3(0.32, 1.10, -0.18), Vector3(0.32, 1.04, -0.18), 0.10, 0.08, "A88838", 7)
    box(Vector3(-0.24, 1.08, -0.18), Vector3(0.08, 0.05, 0.08), "5C3A24")

func fly_pennants() -> void:
    rod(Vector3(-2.55, 2.32, 1.40), Vector3(2.55, 2.28, 1.40), 0.020, "C4B496", 5)
    for p: int in range(9):
        var x: float = -2.40 + float(p) * 0.58
        var hex: String = "7A2438"
        if p % 3 == 1:
            hex = "C4A24A"
        elif p % 3 == 2:
            hex = "E6D8C0"
        var dip: float = 2.06 - float(p % 2) * 0.04
        tri(Vector3(x, 2.30, 1.41), Vector3(x + 0.26, 2.29, 1.41), Vector3(x + 0.12, dip, 1.44), hex)

func scatter_details() -> void:
    rod(Vector3(2.48, 0.06, -0.85), Vector3(2.48, 0.70, -0.85), 0.22, "6B4428", 7)
    rod(Vector3(2.48, 0.28, -0.85), Vector3(2.48, 0.34, -0.85), 0.23, "8A7028", 7)
    rod(Vector3(2.48, 0.52, -0.85), Vector3(2.48, 0.58, -0.85), 0.23, "6B6B3A", 7)
    rod(Vector3(-2.15, 0.89, -0.22), Vector3(-2.15, 1.08, -0.22), 0.07, "F2EDE0", 6)
    cone(Vector3(-2.15, 1.08, -0.22), Vector3(-2.15, 1.14, -0.22), 0.07, 0.04, "7A2438", 6)
    box(Vector3(0.42, 0.92, -0.22), Vector3(0.16, 0.06, 0.12), "5A6848")
    box(Vector3(1.95, 0.92, 0.22), Vector3(0.20, 0.08, 0.14), "3D6B32")
    rod(Vector3(-2.70, 2.20, 1.32), Vector3(-2.48, 2.05, 1.38), 0.02, "8A7028", 5)
