extends "res://render_3d/joinery.gd"

func sash(cx: float, cy: float, zf: float, w: float, h: float, face: float) -> void:
    box(Vector3(cx, cy, zf + face * 0.06), Vector3(w + 0.16, h + 0.16, 0.08), "D4C8B0")
    box(Vector3(cx, cy, zf + face * 0.14), Vector3(w, h, 0.04), "6A8C9A")
    box(Vector3(cx, cy + 0.02, zf + face * 0.18), Vector3(w - 0.05, 0.05, 0.03), "E8DCC8")
    box(Vector3(cx, cy + h * 0.26, zf + face * 0.18), Vector3(0.045, h * 0.44, 0.03), "E8DCC8")
    box(Vector3(cx, cy - h * 0.26, zf + face * 0.18), Vector3(0.045, h * 0.44, 0.03), "E8DCC8")
    box(Vector3(cx, cy - h * 0.50 - 0.08, zf + face * 0.12), Vector3(w + 0.24, 0.09, 0.18), "B6A686")
    box(Vector3(cx, cy + h * 0.50 + 0.10, zf + face * 0.09), Vector3(w + 0.22, 0.10, 0.12), "A89878")

func sash_x(cz: float, cy: float, xf: float, w: float, h: float, face: float) -> void:
    box(Vector3(xf + face * 0.06, cy, cz), Vector3(0.08, h + 0.16, w + 0.16), "D4C8B0")
    box(Vector3(xf + face * 0.14, cy, cz), Vector3(0.04, h, w), "6A8C9A")
    box(Vector3(xf + face * 0.18, cy + 0.02, cz), Vector3(0.03, 0.05, w - 0.05), "E8DCC8")
    box(Vector3(xf + face * 0.18, cy + h * 0.26, cz), Vector3(0.03, h * 0.44, 0.045), "E8DCC8")
    box(Vector3(xf + face * 0.18, cy - h * 0.26, cz), Vector3(0.03, h * 0.44, 0.045), "E8DCC8")
    box(Vector3(xf + face * 0.12, cy - h * 0.50 - 0.08, cz), Vector3(0.18, 0.09, w + 0.24), "B6A686")

func pot(px: float, py: float, pz: float, sc: float, leaf: String) -> void:
    cone(Vector3(px, py, pz), Vector3(px, py + 0.18 * sc, pz), 0.08 * sc, 0.11 * sc, "C45C34", 8)
    rod(Vector3(px, py + 0.17 * sc, pz), Vector3(px, py + 0.21 * sc, pz), 0.09 * sc, "3C2C1E", 7)
    cone(Vector3(px, py + 0.19 * sc, pz), Vector3(px + 0.03 * sc, py + 0.42 * sc, pz), 0.05 * sc, 0.12 * sc, leaf, 7)

func pane_grid(cx: float, cy: float, z: float, w: float, h: float, hex: String) -> void:
    box(Vector3(cx, cy, z), Vector3(w, h, 0.04), hex)
    box(Vector3(cx, cy, z + 0.04), Vector3(0.045, h, 0.03), "C6A035")
    box(Vector3(cx, cy, z + 0.04), Vector3(w, 0.045, 0.03), "C6A035")

func build() -> void:
    box(Vector3(0.0, 3.30, 0.0), Vector3(5.00, 6.60, 3.80), "C2B496")
    box(Vector3(0.0, 0.18, 0.0), Vector3(5.10, 0.36, 3.90), "A09070")
    box(Vector3(-2.42, 3.30, 1.86), Vector3(0.22, 6.50, 0.16), "B8A888")
    box(Vector3(2.42, 3.30, 1.86), Vector3(0.22, 6.50, 0.16), "B0A080")
    box(Vector3(-2.42, 3.30, -1.86), Vector3(0.22, 6.50, 0.16), "B4A484")
    box(Vector3(2.42, 3.30, -1.86), Vector3(0.22, 6.50, 0.16), "AA9C7C")
    for i: int in range(4):
        var yy: float = 3.62 + float(i) * 0.72
        var tone: String = "B8A888" if i % 2 == 0 else "A89878"
        box(Vector3(0.0, yy, 1.94), Vector3(4.70, 0.04, 0.04), tone)
    box(Vector3(-1.80, 4.55, 1.95), Vector3(0.55, 0.22, 0.04), "5C6B3E")
    box(Vector3(2.10, 5.40, 1.95), Vector3(0.40, 0.18, 0.04), "4E6236")
    box(Vector3(-2.55, 2.20, 0.40), Vector3(0.05, 0.50, 0.70), "5C6B3E")
    tri(Vector3(-2.50, 6.60, 1.90), Vector3(-2.50, 6.60, -1.90), Vector3(-2.50, 7.96, 0.0), "C0B294")
    tri(Vector3(2.50, 6.60, -1.90), Vector3(2.50, 6.60, 1.90), Vector3(2.50, 7.96, 0.0), "BEB092")
    tri(Vector3(-2.64, 6.56, 2.10), Vector3(2.64, 6.56, 2.10), Vector3(2.64, 8.00, 0.0), "3E4A54")
    tri(Vector3(-2.64, 6.56, 2.10), Vector3(2.64, 8.00, 0.0), Vector3(-2.64, 8.00, 0.0), "44525C")
    tri(Vector3(2.64, 6.56, -2.10), Vector3(-2.64, 6.56, -2.10), Vector3(-2.64, 8.00, 0.0), "3A4650")
    tri(Vector3(2.64, 6.56, -2.10), Vector3(-2.64, 8.00, 0.0), Vector3(2.64, 8.00, 0.0), "42505A")
    beam(Vector3(-2.64, 8.00, 0.0), Vector3(2.64, 8.00, 0.0), 0.10, "4A4038")
    for i: int in range(5):
        var t: float = 0.12 + float(i) * 0.18
        var ys: float = 6.56 + t * 1.44
        var zs: float = 2.10 - t * 2.10
        beam(Vector3(-2.62, ys, zs), Vector3(2.62, ys, zs), 0.045, "4A5864")
        beam(Vector3(-2.62, ys, -zs), Vector3(2.62, ys, -zs), 0.045, "465460")
    beam(Vector3(-2.52, 6.62, 1.92), Vector3(-2.52, 7.98, 0.0), 0.08, "5A3820")
    beam(Vector3(-2.52, 6.62, -1.92), Vector3(-2.52, 7.98, 0.0), 0.08, "5A3820")
    beam(Vector3(2.52, 6.62, 1.92), Vector3(2.52, 7.98, 0.0), 0.08, "5A3820")
    beam(Vector3(2.52, 6.62, -1.92), Vector3(2.52, 7.98, 0.0), 0.08, "5A3820")
    box(Vector3(1.55, 7.55, -0.35), Vector3(0.72, 1.70, 0.62), "B0A080")
    box(Vector3(1.55, 8.42, -0.35), Vector3(0.80, 0.12, 0.70), "A09070")
    cone(Vector3(1.38, 8.48, -0.35), Vector3(1.38, 8.82, -0.35), 0.11, 0.09, "C45C34", 8)
    cone(Vector3(1.72, 8.48, -0.35), Vector3(1.74, 8.86, -0.33), 0.11, 0.09, "B84A28", 8)
    rod(Vector3(1.38, 8.80, -0.35), Vector3(1.38, 8.86, -0.35), 0.07, "3A2A1C", 7)
    rod(Vector3(1.74, 8.84, -0.33), Vector3(1.74, 8.90, -0.33), 0.07, "3A2A1C", 7)
    box(Vector3(0.0, 1.58, 1.96), Vector3(4.86, 2.52, 0.10), "163834")
    box(Vector3(0.0, 2.95, 2.02), Vector3(4.86, 0.52, 0.14), "1A3F3C")
    box(Vector3(0.0, 3.20, 2.04), Vector3(4.92, 0.08, 0.16), "C6A035")
    box(Vector3(0.0, 2.70, 2.04), Vector3(4.92, 0.07, 0.16), "C6A035")
    box(Vector3(-2.28, 1.55, 2.02), Vector3(0.16, 2.40, 0.14), "1A3F3C")
    box(Vector3(2.28, 1.55, 2.02), Vector3(0.16, 2.40, 0.14), "163834")
    box(Vector3(0.42, 1.55, 2.02), Vector3(0.14, 2.40, 0.14), "1A3F3C")
    box(Vector3(-1.00, 1.55, 2.02), Vector3(0.14, 2.40, 0.14), "1A3F3C")
    box(Vector3(-1.64, 0.52, 2.02), Vector3(1.20, 0.40, 0.12), "163834")
    box(Vector3(1.42, 0.52, 2.02), Vector3(1.55, 0.40, 0.12), "1A3F3C")
    pane_grid(-1.64, 1.62, 2.00, 1.12, 1.70, "C9842E")
    pane_grid(1.42, 1.62, 2.00, 1.42, 1.70, "D09038")
    box(Vector3(-0.29, 1.48, 1.94), Vector3(0.92, 2.20, 0.10), "122824")
    box(Vector3(-0.29, 1.42, 1.98), Vector3(0.78, 2.02, 0.08), "1A3F3C")
    box(Vector3(-0.29, 2.28, 2.04), Vector3(0.62, 0.36, 0.04), "C9842E")
    box(Vector3(-0.29, 1.42, 2.05), Vector3(0.04, 1.90, 0.03), "C6A035")
    rod(Vector3(0.02, 1.38, 2.04), Vector3(0.02, 1.38, 2.12), 0.025, "A8883C", 7)
    box(Vector3(-0.29, 0.10, 2.10), Vector3(1.05, 0.20, 0.42), "A09070")
    box(Vector3(-0.29, 0.22, 2.24), Vector3(0.92, 0.08, 0.28), "B0A080")
    var wx: Array[float] = [-1.55, 0.05, 1.62]
    var ww: Array[float] = [0.92, 0.92, 0.88]
    var wh: Array[float] = [1.28, 1.28, 1.22]
    var wy: Array[float] = [4.28, 4.28, 4.32]
    for i: int in range(3):
        sash(wx[i], wy[i], 1.90, ww[i], wh[i], 1.0)
    var ux: Array[float] = [-1.55, 0.08, 1.62]
    var uw: Array[float] = [0.86, 0.86, 0.82]
    var uh: Array[float] = [1.05, 1.05, 1.02]
    var uy: Array[float] = [5.78, 5.78, 5.76]
    for i: int in range(3):
        sash(ux[i], uy[i], 1.90, uw[i], uh[i], 1.0)
    sash_x(0.35, 4.28, 2.50, 0.78, 1.20, 1.0)
    sash_x(-0.55, 5.76, 2.50, 0.70, 0.98, 1.0)
    sash(-0.90, 4.28, -1.90, 0.88, 1.22, -1.0)
    sash(1.10, 4.28, -1.90, 0.88, 1.22, -1.0)
    sash(0.10, 5.76, -1.90, 0.84, 1.00, -1.0)
    box(Vector3(0.95, 1.20, -1.98), Vector3(0.78, 2.10, 0.08), "5A3820")
    box(Vector3(0.95, 1.20, -2.04), Vector3(0.62, 1.92, 0.04), "4A2E1A")
    pot(-1.55, 3.62, 2.16, 0.85, "4E6A38")
    pot(1.62, 3.66, 2.16, 0.78, "5C6B3E")
    pot(-1.85, 0.36, 2.22, 1.05, "3E5A30")
    pot(1.95, 0.36, 2.26, 0.95, "4A6234")
    pot(0.55, 0.36, 2.32, 0.72, "556B38")
    var flag_cols: Array[String] = ["C45C34", "C6A035", "1A3F3C", "E8DCC8", "8B3A32", "4E6A38", "C9842E", "2C5F4A"]
    for i: int in range(8):
        var t0: float = float(i) / 8.0
        var t1: float = float(i + 1) / 8.0
        var x0: float = -2.15 + t0 * 4.30
        var x1: float = -2.15 + t1 * 4.30
        var y0: float = 2.58 - 0.16 * sin(t0 * PI)
        var y1: float = 2.58 - 0.16 * sin(t1 * PI)
        rod(Vector3(x0, y0, 2.14), Vector3(x1, y1, 2.14), 0.02, "5A3820", 6)
        var xm: float = (x0 + x1) * 0.5
        var ym: float = (y0 + y1) * 0.5
        tri(Vector3(xm - 0.10, ym, 2.14), Vector3(xm + 0.10, ym, 2.14), Vector3(xm, ym - 0.22, 2.15), flag_cols[i])
    rod(Vector3(-2.38, 6.50, 2.00), Vector3(-2.38, 0.40, 2.00), 0.045, "6A5A48", 7)
    box(Vector3(-2.38, 6.42, 2.00), Vector3(0.16, 0.18, 0.16), "5A5044")
    rod(Vector3(-2.38, 0.40, 2.00), Vector3(-2.38, 0.22, 2.14), 0.045, "6A5A48", 7)
    box(Vector3(-0.85, 2.95, 2.16), Vector3(0.42, 0.28, 0.06), "F0E6D4")
    beam(Vector3(-0.85, 3.18, 2.08), Vector3(-0.85, 3.18, 2.24), 0.03, "A8883C")
    box(Vector3(2.05, 1.55, -1.96), Vector3(0.55, 0.70, 0.06), "6A8C9A")
