extends "res://render_3d/joinery.gd"

func tower(cx: float, cz: float, h: float, hex: String) -> void:
    box(Vector3(cx, h * 0.5, cz), Vector3(0.44, h, 0.44), hex)
    box(Vector3(cx, h + 0.05, cz), Vector3(0.52, 0.1, 0.52), "8c4030")
    box(Vector3(cx, h + 0.14, cz), Vector3(0.18, 0.08, 0.18), "a04c34")
    box(Vector3(cx, h * 0.58, cz + 0.23), Vector3(0.09, 0.18, 0.04), "2a2218")
    box(Vector3(cx + 0.23, h * 0.58, cz), Vector3(0.04, 0.18, 0.09), "2a2218")
    box(Vector3(cx, h * 0.58, cz + 0.245), Vector3(0.12, 0.04, 0.03), "3d8a7c")

func palm(px: float, pz: float, ht: float, lx: float, lz: float) -> void:
    rod(Vector3(px, -0.02, pz), Vector3(px + lx, ht, pz + lz), 0.078, "6e4a2c", 7)
    rod(Vector3(px + lx * 0.55, ht * 0.52, pz + lz * 0.55), Vector3(px + lx * 0.62, ht * 0.58, pz + lz * 0.62), 0.092, "5c3c22", 7)
    rod(Vector3(px + lx, ht - 0.1, pz + lz), Vector3(px + lx, ht + 0.08, pz + lz), 0.12, "5a3a20", 7)
    for f: int in 9:
        var a: float = float(f) * 0.698132 + lx * 0.8
        var reach: float = 0.58 + float(f % 3) * 0.07
        var drop: float = 0.16 + float(f % 2) * 0.1
        beam(Vector3(px + lx, ht + 0.05, pz + lz), Vector3(px + lx + cos(a) * reach, ht + 0.05 - drop, pz + lz + sin(a) * reach), 0.044, "3a6840" if f % 2 == 0 else "2c5832")
        beam(Vector3(px + lx + cos(a) * reach * 0.55, ht + 0.02, pz + lz + sin(a) * reach * 0.55), Vector3(px + lx + cos(a) * reach * 0.92, ht - drop - 0.04, pz + lz + sin(a) * reach * 0.92), 0.03, "4a7a42")
    for d: int in 6:
        var da: float = float(d) * 1.047198
        box(Vector3(px + lx + cos(da) * 0.13, ht - 0.08, pz + lz + sin(da) * 0.13), Vector3(0.07, 0.1, 0.07), "b85a28" if d % 2 == 0 else "8a3e20")

func bush(bx: float, bz: float, sc: float) -> void:
    cone(Vector3(bx, 0.02, bz), Vector3(bx, 0.5 * sc, bz), 0.24 * sc, 0.08 * sc, "3d6234", 8)
    cone(Vector3(bx + 0.1 * sc, 0.02, bz - 0.06 * sc), Vector3(bx + 0.12 * sc, 0.38 * sc, bz - 0.07 * sc), 0.16 * sc, 0.06 * sc, "4a7040", 7)
    cone(Vector3(bx - 0.08 * sc, 0.02, bz + 0.07 * sc), Vector3(bx - 0.1 * sc, 0.34 * sc, bz + 0.08 * sc), 0.14 * sc, 0.05 * sc, "345830", 7)
    for p: int in 5:
        var pa: float = float(p) * 1.256637
        box(Vector3(bx + cos(pa) * 0.15 * sc, 0.26 * sc + float(p % 2) * 0.08, bz + sin(pa) * 0.15 * sc), Vector3(0.07, 0.07, 0.07), "b42830" if p % 2 == 0 else "8e2430")

func plot(px: float, pz: float, sx: float, sz: float, soil: String, rim: String) -> void:
    box(Vector3(px, 0.05, pz), Vector3(sx, 0.12, sz), soil)
    box(Vector3(px, 0.12, pz - sz * 0.5 + 0.035), Vector3(sx, 0.06, 0.07), rim)
    box(Vector3(px, 0.12, pz + sz * 0.5 - 0.035), Vector3(sx, 0.06, 0.07), rim)
    box(Vector3(px - sx * 0.5 + 0.035, 0.12, pz), Vector3(0.07, 0.06, sz), rim)
    box(Vector3(px + sx * 0.5 - 0.035, 0.12, pz), Vector3(0.07, 0.06, sz), rim)

func build() -> void:
    box(Vector3(0.0, -0.365, 0.0), Vector3(7.0, 0.03, 7.0), "16110e")
    box(Vector3(0.0, -0.328, 0.0), Vector3(6.98, 0.07, 6.98), "4a2c1c")
    box(Vector3(0.0, -0.252, 0.0), Vector3(6.96, 0.09, 6.96), "6e3e24")
    box(Vector3(0.0, -0.164, 0.0), Vector3(6.94, 0.09, 6.94), "8c5230")
    box(Vector3(0.0, -0.086, 0.0), Vector3(6.92, 0.07, 6.92), "a86438")
    box(Vector3(0.0, -0.03, 0.0), Vector3(7.02, 0.028, 7.02), "8a7340")
    box(Vector3(0.0, -0.012, 0.0), Vector3(6.86, 0.024, 6.86), "c4843c")
    box(Vector3(-2.15, 0.008, 1.95), Vector3(1.55, 0.022, 1.15), "b87332")
    box(Vector3(2.05, 0.008, 2.05), Vector3(1.35, 0.022, 1.05), "d09248")
    box(Vector3(-2.35, 0.008, -0.35), Vector3(1.05, 0.022, 1.45), "a8642c")
    box(Vector3(0.15, 0.008, 2.35), Vector3(1.7, 0.022, 0.72), "c89040")
    box(Vector3(2.25, 0.008, -2.15), Vector3(1.15, 0.022, 0.95), "b06830")
    box(Vector3(-1.28, 0.58, -1.72), Vector3(2.05, 1.16, 1.52), "c46a42")
    box(Vector3(-1.28, 1.2, -1.72), Vector3(2.12, 0.1, 1.58), "a85838")
    box(Vector3(-1.28, 0.22, -0.94), Vector3(0.28, 0.44, 0.06), "3d8a7c")
    box(Vector3(-1.28, 0.48, -0.93), Vector3(0.36, 0.06, 0.08), "5a3a22")
    box(Vector3(-0.22, 0.42, -1.72), Vector3(0.08, 0.84, 1.2), "b85c3a")
    box(Vector3(-1.28, 0.08, -0.72), Vector3(0.7, 0.08, 0.42), "8c5230")
    tower(-2.28, -2.46, 1.48, "b85c3a")
    tower(-0.28, -2.46, 1.5, "c8724a")
    tower(-2.28, -0.98, 1.46, "c46a42")
    tower(-0.28, -0.98, 1.49, "b05034")
    for m: int in 6:
        box(Vector3(-2.05 + float(m) * 0.3, 1.32, -0.98), Vector3(0.12, 0.14, 0.1), "8c4030")
        box(Vector3(-2.05 + float(m) * 0.3, 1.32, -2.46), Vector3(0.12, 0.14, 0.1), "8c4030")
    for w: int in 3:
        box(Vector3(-1.78 + float(w) * 0.5, 0.78, -0.95), Vector3(0.12, 0.18, 0.04), "2c241c")
        box(Vector3(-1.78 + float(w) * 0.5, 0.78, -0.93), Vector3(0.16, 0.04, 0.03), "4a9a8a")
    box(Vector3(-0.55, 0.28, -0.55), Vector3(0.62, 0.36, 0.5), "b85c3a")
    box(Vector3(-0.55, 0.48, -0.55), Vector3(0.5, 0.06, 0.38), "3d8f82")
    box(Vector3(-0.55, 0.18, -0.28), Vector3(0.18, 0.22, 0.08), "5a3a22")
    box(Vector3(-0.42, 0.08, 0.18), Vector3(0.22, 0.08, 1.15), "3d8f82")
    box(Vector3(-0.42, 0.07, 0.82), Vector3(1.55, 0.07, 0.18), "3d8f82")
    box(Vector3(0.42, 0.07, 1.22), Vector3(0.16, 0.07, 0.72), "4a9a88")
    box(Vector3(-1.22, 0.07, 0.82), Vector3(0.16, 0.07, 0.55), "3d8f82")
    box(Vector3(-1.55, 0.07, 1.18), Vector3(0.55, 0.07, 0.16), "6a8a78")
    box(Vector3(-1.92, 0.09, 1.42), Vector3(0.28, 0.05, 0.14), "5a7a6c")
    beam(Vector3(-1.78, 0.1, 1.28), Vector3(-1.62, 0.04, 1.52), 0.08, "8a6840")
    plot(0.55, 0.55, 1.15, 0.85, "b07838", "8c5230")
    plot(-0.55, 1.55, 1.05, 0.78, "a87034", "8c5230")
    plot(0.72, 1.62, 1.12, 0.82, "4a7a38", "6a8a48")
    plot(-1.62, 1.62, 1.08, 0.8, "9a7044", "8a6840")
    plot(1.55, -0.15, 0.95, 0.72, "b07838", "8c5230")
    for r: int in 4:
        for c: int in 5:
            box(Vector3(0.38 + float(c) * 0.16, 0.16, 1.4 + float(r) * 0.14), Vector3(0.1, 0.08, 0.1), "5c9a42" if (r + c) % 2 == 0 else "3d6a30")
    for k: int in 3:
        box(Vector3(-1.88 + float(k) * 0.28, 0.13, 1.62), Vector3(0.22, 0.03, 0.08), "6e5030")
        box(Vector3(-1.7 + float(k) * 0.22, 0.13, 1.78), Vector3(0.08, 0.03, 0.2), "5c4428")
    box(Vector3(0.55, 0.14, 0.55), Vector3(0.7, 0.04, 0.08), "9a6840")
    box(Vector3(-0.55, 0.14, 1.55), Vector3(0.08, 0.04, 0.5), "9a6840")
    palm(1.85, -0.85, 2.92, 0.08, -0.04)
    palm(2.28, 0.22, 3.08, -0.06, 0.07)
    palm(1.62, 0.95, 2.74, 0.05, 0.03)
    palm(2.42, -1.55, 2.58, -0.04, -0.05)
    bush(1.72, -0.42, 1.0)
    bush(2.05, 0.62, 0.92)
    bush(1.48, 0.48, 0.86)
    cone(Vector3(-2.55, 0.02, 0.55), Vector3(-2.55, 0.28, 0.55), 0.12, 0.08, "c46a42", 8)
    cone(Vector3(-2.55, 0.26, 0.55), Vector3(-2.55, 0.34, 0.55), 0.09, 0.07, "a85838", 8)
    box(Vector3(-2.72, 0.08, 0.72), Vector3(0.16, 0.12, 0.14), "8a6840")
    box(Vector3(2.55, 0.1, 1.55), Vector3(0.22, 0.16, 0.18), "7a5430")
    box(Vector3(-2.85, 0.07, -1.15), Vector3(0.28, 0.12, 0.22), "8c5230")
    rod(Vector3(-2.95, 0.02, 1.85), Vector3(-2.88, 0.42, 1.9), 0.035, "6e4a2c", 6)
    cone(Vector3(-2.88, 0.38, 1.9), Vector3(-2.82, 0.62, 1.94), 0.16, 0.04, "8a6840", 7)
    box(Vector3(0.08, 0.06, -2.55), Vector3(0.55, 0.08, 0.22), "8c5230")
    box(Vector3(-2.55, 0.05, 2.45), Vector3(0.7, 0.06, 0.18), "a86438")
    for s: int in 4:
        box(Vector3(-2.4 + float(s) * 0.18, 0.05, -2.85), Vector3(0.14, 0.08, 0.12), "8a6840" if s % 2 == 0 else "7a5430")
