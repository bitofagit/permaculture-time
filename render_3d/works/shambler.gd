extends "res://render_3d/joinery.gd"


func straw_burst(origin: Vector3, spread: float, hex_a: String, hex_b: String) -> void:
    for i: int in range(6):
        var a: float = float(i) * TAU / 6.0 + 0.4
        var lift: float = 0.03 + float(i % 3) * 0.016
        var tip: Vector3 = origin + Vector3(cos(a) * spread, lift, sin(a) * spread * 0.65)
        var hex: String = hex_a if i % 2 == 0 else hex_b
        rod(origin, tip, 0.016, hex, 6)


func moss_pad(p: Vector3, sx: float, sz: float) -> void:
    box(p, Vector3(sx, 0.04, sz), "4A6A30")
    box(p + Vector3(sx * 0.16, 0.014, sz * -0.12), Vector3(sx * 0.52, 0.032, sz * 0.48), "365424")


func star_eye(c: Vector3, r: float, tilt: float) -> void:
    rod(c + Vector3(0.0, 0.0, -0.012), c + Vector3(0.0, 0.0, 0.01), r * 0.32, "FFF4B0", 6)
    for i: int in range(5):
        var a0: float = -PI * 0.5 + tilt + float(i) * TAU / 5.0
        var a1: float = a0 + TAU / 10.0
        var a2: float = -PI * 0.5 + tilt + float((i + 1) % 5) * TAU / 5.0
        var p0: Vector3 = c + Vector3(cos(a0) * r, sin(a0) * r, 0.0)
        var p1: Vector3 = c + Vector3(cos(a1) * r * 0.40, sin(a1) * r * 0.40, 0.0)
        var p2: Vector3 = c + Vector3(cos(a2) * r, sin(a2) * r, 0.0)
        tri(c, p0, p1, "F6E45A")
        tri(c, p1, p2, "E0BE32")


func build() -> void:
    box(Vector3(-0.30, 0.035, 0.16), Vector3(0.14, 0.07, 0.11), "6A6860")
    box(Vector3(0.34, 0.03, -0.10), Vector3(0.12, 0.06, 0.10), "5C5A54")
    moss_pad(Vector3(-0.28, 0.07, 0.16), 0.10, 0.08)
    rod(Vector3(0.01, 0.02, -0.09), Vector3(0.03, 1.18, -0.11), 0.028, "5A3A24", 7)
    box(Vector3(-0.12, 0.06, 0.03), Vector3(0.17, 0.12, 0.24), "4A3020")
    box(Vector3(0.13, 0.055, 0.01), Vector3(0.16, 0.11, 0.26), "3E2818")
    box(Vector3(-0.12, 0.115, 0.08), Vector3(0.15, 0.03, 0.10), "6B4A30")
    moss_pad(Vector3(-0.12, 0.13, 0.02), 0.12, 0.10)
    box(Vector3(-0.11, 0.40, 0.00), Vector3(0.18, 0.54, 0.17), "3E5A78")
    box(Vector3(0.12, 0.39, 0.01), Vector3(0.17, 0.52, 0.18), "35506C")
    box(Vector3(-0.11, 0.28, 0.095), Vector3(0.10, 0.10, 0.03), "8A4030")
    straw_burst(Vector3(-0.11, 0.16, 0.02), 0.07, "C9A24E", "B8903C")
    straw_burst(Vector3(0.12, 0.15, 0.03), 0.065, "D4B45A", "A87830")
    box(Vector3(0.00, 0.68, 0.00), Vector3(0.44, 0.16, 0.22), "3A5470")
    box(Vector3(0.00, 0.92, 0.00), Vector3(0.40, 0.34, 0.24), "3E5A78")
    box(Vector3(-0.01, 1.06, 0.11), Vector3(0.28, 0.24, 0.06), "4A6888")
    box(Vector3(0.08, 1.00, 0.145), Vector3(0.10, 0.09, 0.025), "35506C")
    box(Vector3(-0.09, 1.12, 0.148), Vector3(0.026, 0.026, 0.022), "8A7840")
    box(Vector3(0.09, 1.12, 0.148), Vector3(0.026, 0.026, 0.022), "6E6A38")
    beam(Vector3(-0.10, 1.16, 0.10), Vector3(-0.16, 1.20, -0.08), 0.035, "3E5A78")
    beam(Vector3(0.10, 1.16, 0.10), Vector3(0.17, 1.18, -0.08), 0.035, "35506C")
    box(Vector3(-0.15, 1.18, 0.02), Vector3(0.04, 0.03, 0.03), "8A7840")
    box(Vector3(0.16, 1.17, 0.02), Vector3(0.04, 0.03, 0.03), "6E6A38")
    straw_burst(Vector3(0.00, 1.16, 0.02), 0.10, "C9A24E", "D4B45A")
    moss_pad(Vector3(-0.14, 1.18, 0.00), 0.12, 0.10)
    moss_pad(Vector3(0.16, 1.16, -0.02), 0.11, 0.09)
    rod(Vector3(-0.20, 1.10, 0.05), Vector3(-0.36, 1.06, 0.28), 0.055, "3A5C32", 7)
    rod(Vector3(-0.36, 1.06, 0.28), Vector3(-0.50, 1.00, 0.50), 0.050, "456838", 7)
    rod(Vector3(0.22, 1.07, 0.04), Vector3(0.38, 1.00, 0.26), 0.052, "34542E", 7)
    rod(Vector3(0.38, 1.00, 0.26), Vector3(0.52, 0.93, 0.48), 0.048, "3A5C32", 7)
    box(Vector3(-0.34, 1.12, 0.30), Vector3(0.07, 0.04, 0.06), "8A4030")
    box(Vector3(0.40, 1.04, 0.28), Vector3(0.06, 0.04, 0.055), "C4A050")
    box(Vector3(-0.42, 1.06, 0.40), Vector3(0.055, 0.035, 0.05), "4A6080")
    straw_burst(Vector3(-0.50, 1.00, 0.50), 0.06, "D4B45A", "B8903C")
    straw_burst(Vector3(0.52, 0.93, 0.48), 0.058, "C9A24E", "A87830")
    box(Vector3(-0.52, 0.99, 0.54), Vector3(0.09, 0.07, 0.08), "C9A24E")
    box(Vector3(0.54, 0.92, 0.52), Vector3(0.085, 0.065, 0.08), "B8903C")
    box(Vector3(0.04, 1.32, 0.03), Vector3(0.30, 0.26, 0.28), "B45418")
    for i: int in range(6):
        var a: float = float(i) * TAU / 6.0 + 0.25
        var ox: float = cos(a) * 0.11
        var oz: float = sin(a) * 0.10
        var tone: String = "C86820" if i % 2 == 0 else "A84812"
        rod(Vector3(0.04 + ox, 1.20, 0.03 + oz), Vector3(0.04 + ox * 0.75, 1.44, 0.03 + oz * 0.75), 0.065, tone, 7)
    cone(Vector3(0.05, 1.44, 0.03), Vector3(0.07, 1.55, 0.01), 0.035, 0.022, "4A5A28", 7)
    straw_burst(Vector3(0.02, 1.46, 0.02), 0.08, "C9A24E", "D4B45A")
    moss_pad(Vector3(-0.08, 1.40, 0.08), 0.08, 0.06)
    star_eye(Vector3(-0.05, 1.34, 0.21), 0.048, 0.08)
    star_eye(Vector3(0.12, 1.31, 0.21), 0.044, -0.12)
    box(Vector3(0.03, 1.24, 0.205), Vector3(0.10, 0.035, 0.03), "3A2010")
