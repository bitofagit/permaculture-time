extends "res://render_3d/joinery.gd"

func build()->void:
    build_rack()
    build_flax()
    build_wheel()
    build_stool()
    build_basket()
    build_yard()

func build_rack()->void:
    var xs: Array[float] = [-1.26, 1.22]
    var tops: Array[float] = [1.98, 1.93]
    var oaks: Array[String] = ["7A4A22", "6E431C"]
    for i: int in range(2):
        var x: float = xs[i]
        var top_y: float = tops[i]
        var oak: String = oaks[i]
        beam(Vector3(x, 0.03, 0.5), Vector3(x, top_y, 0.03), 0.1, oak)
        beam(Vector3(x, 0.03, -0.48), Vector3(x, top_y, -0.03), 0.1, "5C3818")
        beam(Vector3(x, 0.7, 0.34), Vector3(x, 0.7, -0.32), 0.07, "8B5A2B")
        beam(Vector3(x, 1.26, 0.2), Vector3(x, 1.26, -0.18), 0.06, "A0673A")
        rod(Vector3(x, top_y - 0.02, 0.0), Vector3(x, top_y + 0.05, 0.0), 0.055, "4A2E14", 6)
        box(Vector3(x, 0.07, 0.52), Vector3(0.22, 0.14, 0.18), "6F7F4E")
        box(Vector3(x, 0.06, -0.5), Vector3(0.2, 0.12, 0.16), "5E6E42")
    beam(Vector3(-1.26, 1.84, 0.0), Vector3(1.22, 1.8, 0.0), 0.085, "8B5A2B")
    beam(Vector3(-1.26, 1.04, 0.04), Vector3(1.22, 1.01, -0.02), 0.075, "6E431C")
    beam(Vector3(-1.26, 1.88, 0.07), Vector3(1.22, 1.84, 0.06), 0.042, "A0673A")
    rod(Vector3(-0.42, 1.8, 0.0), Vector3(-0.42, 1.9, 0.0), 0.022, "8A7A3A", 6)
    rod(Vector3(0.48, 1.78, 0.0), Vector3(0.48, 1.88, 0.0), 0.022, "6B8F71", 6)

func build_flax()->void:
    var golds: Array[String] = ["C9A227", "D4AF37", "B8860B", "E6C35C", "C4A035", "F0D080"]
    for k: int in range(3):
        var z: float = -0.07 + float(k) * 0.07
        var y: float = 1.74 - float(k) * 0.018
        rod(Vector3(-1.18, y, z), Vector3(1.15, y - 0.025, z + 0.015), 0.016, "8A7A4A", 6)
    for b: int in range(9):
        var x: float = -0.94 + float(b) * 0.23
        var hang: float = 0.52 + float(b % 3) * 0.11
        var z: float = -0.05 + float(b % 3) * 0.065
        var y0: float = 1.71
        var gold: String = golds[b % 6]
        cone(Vector3(x, y0, z), Vector3(x + 0.025, y0 - hang, z + 0.02), 0.072, 0.028, gold, 6)
        rod(Vector3(x, y0 + 0.03, z), Vector3(x, y0 - 0.07, z), 0.02, "A67C2A", 5)
    cone(Vector3(-1.48, 0.04, -0.58), Vector3(-1.36, 0.82, -0.42), 0.09, 0.04, "C9A227", 6)
    cone(Vector3(-1.4, 0.04, -0.5), Vector3(-1.3, 0.7, -0.36), 0.07, 0.032, "D4AF37", 6)

func build_wheel()->void:
    var cx: float = 1.58
    var cz: float = 0.88
    var hub_y: float = 0.64
    beam(Vector3(cx - 0.38, 0.05, cz), Vector3(cx + 0.44, 0.05, cz + 0.03), 0.08, "5C3818")
    beam(Vector3(cx - 0.1, 0.05, cz), Vector3(cx - 0.08, hub_y, cz), 0.07, "6E431C")
    beam(Vector3(cx + 0.2, 0.05, cz), Vector3(cx + 0.18, hub_y, cz), 0.07, "7A4A22")
    rod(Vector3(cx - 0.02, hub_y, cz - 0.09), Vector3(cx - 0.02, hub_y, cz + 0.11), 0.026, "8A7A3A", 6)
    rod(Vector3(cx - 0.02, hub_y, cz + 0.02), Vector3(cx - 0.02, hub_y, cz + 0.08), 0.048, "6B8F71", 7)
    var segs: int = 10
    for s: int in range(segs):
        var a0: float = float(s) * TAU / float(segs)
        var a1: float = float(s + 1) * TAU / float(segs)
        var r: float = 0.46
        var p0: Vector3 = Vector3(cx - 0.02 + cos(a0) * r, hub_y + sin(a0) * r, cz + 0.02)
        var p1: Vector3 = Vector3(cx - 0.02 + cos(a1) * r, hub_y + sin(a1) * r, cz + 0.02)
        var tone: String = "8B5A2B"
        if s % 2 == 1:
            tone = "6E431C"
        beam(p0, p1, 0.046, tone)
    for sp: int in range(8):
        var a: float = float(sp) * TAU / 8.0
        var tip: Vector3 = Vector3(cx - 0.02 + cos(a) * 0.43, hub_y + sin(a) * 0.43, cz + 0.02)
        rod(Vector3(cx - 0.02, hub_y, cz + 0.02), tip, 0.016, "A0673A", 5)
    beam(Vector3(cx + 0.46, 0.05, cz - 0.18), Vector3(cx + 0.5, 0.42, cz - 0.16), 0.05, "5C4033")
    rod(Vector3(cx + 0.5, 0.42, cz - 0.22), Vector3(cx + 0.5, 0.42, cz - 0.08), 0.018, "8A7A3A", 6)
    rod(Vector3(cx - 0.02, hub_y + 0.46, cz + 0.02), Vector3(cx + 0.5, 0.46, cz - 0.16), 0.012, "C4A035", 5)
    rod(Vector3(cx - 0.02, hub_y - 0.46, cz + 0.02), Vector3(cx + 0.5, 0.38, cz - 0.16), 0.012, "B8860B", 5)
    cone(Vector3(cx + 0.5, 0.34, cz - 0.16), Vector3(cx + 0.5, 0.5, cz - 0.16), 0.03, 0.018, "F0D080", 6)

func build_stool()->void:
    box(Vector3(0.82, 0.3, 1.18), Vector3(0.34, 0.055, 0.3), "5C4033")
    box(Vector3(0.82, 0.335, 1.18), Vector3(0.3, 0.02, 0.26), "4A3728")
    beam(Vector3(0.7, 0.02, 1.08), Vector3(0.72, 0.28, 1.1), 0.045, "6E431C")
    beam(Vector3(0.94, 0.02, 1.08), Vector3(0.92, 0.28, 1.1), 0.045, "7A4A22")
    beam(Vector3(0.7, 0.02, 1.28), Vector3(0.72, 0.28, 1.26), 0.045, "5C3818")
    beam(Vector3(0.94, 0.02, 1.28), Vector3(0.92, 0.28, 1.26), 0.045, "8B5A2B")
    beam(Vector3(0.71, 0.14, 1.09), Vector3(0.93, 0.14, 1.09), 0.032, "A0673A")

func build_basket()->void:
    cone(Vector3(-1.52, 0.03, 0.72), Vector3(-1.52, 0.28, 0.72), 0.15, 0.2, "A67C52", 8)
    rod(Vector3(-1.52, 0.27, 0.72), Vector3(-1.52, 0.3, 0.72), 0.205, "8B5A2B", 8)
    var blues: Array[String] = ["5B7FBF", "6A8FCB", "4A6FA5", "7BA3D0"]
    for f: int in range(8):
        var a: float = float(f) * TAU / 8.0
        var fx: float = -1.52 + cos(a) * 0.08
        var fz: float = 0.72 + sin(a) * 0.08
        var fy: float = 0.3 + float(f % 3) * 0.03
        rod(Vector3(fx, 0.26, fz), Vector3(fx, fy + 0.08, fz), 0.012, "6F7F4E", 5)
        cone(Vector3(fx, fy + 0.06, fz), Vector3(fx, fy + 0.14, fz), 0.028, 0.012, blues[f % 4], 6)
    cone(Vector3(-1.52, 0.32, 0.72), Vector3(-1.52, 0.42, 0.72), 0.04, 0.016, "5B7FBF", 6)

func build_yard()->void:
    box(Vector3(-0.18, 0.05, 1.22), Vector3(0.28, 0.1, 0.2), "8A8478")
    box(Vector3(-0.12, 0.11, 1.2), Vector3(0.18, 0.06, 0.14), "6F7F4E")
    box(Vector3(0.22, 0.045, -0.92), Vector3(0.24, 0.09, 0.18), "7A756C")
    box(Vector3(0.26, 0.1, -0.9), Vector3(0.14, 0.05, 0.12), "5E6E42")
    cone(Vector3(-0.38, 0.03, 1.08), Vector3(-0.38, 0.22, 1.08), 0.11, 0.12, "E4DCC8", 8)
    rod(Vector3(-0.38, 0.21, 1.08), Vector3(-0.38, 0.24, 1.08), 0.125, "C45C3A", 8)
    rod(Vector3(-0.5, 0.16, 1.08), Vector3(-0.26, 0.16, 1.08), 0.012, "8A7A3A", 5)
    box(Vector3(1.12, 0.04, -0.72), Vector3(0.22, 0.08, 0.16), "9A9488")
    cone(Vector3(0.18, 0.03, 0.95), Vector3(0.22, 0.18, 0.98), 0.06, 0.03, "C9A227", 6)
