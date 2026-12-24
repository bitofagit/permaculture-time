extends "res://render_3d/joinery.gd"

func bloom_hex(i:int)->String:
    var cols:Array[String] = ["6A4878", "7A5688", "5C3C6C", "8A6294", "4E3460"]
    return cols[i % cols.size()]

func moss_hex(i:int)->String:
    var cols:Array[String] = ["4A6840", "3C5A34", "5A7848", "466240"]
    return cols[i % cols.size()]

func grit_hex(i:int)->String:
    var cols:Array[String] = ["8B8476", "9A9284", "7C766A", "A39A8C", "6E6A60"]
    return cols[i % cols.size()]

func shale_hex(i:int)->String:
    var cols:Array[String] = ["5C5E58", "4A4E4A", "6A6C64", "545850"]
    return cols[i % cols.size()]

func tuft(origin:Vector3, lean:float, tone:int)->void:
    var crown:Vector3 = origin + Vector3(lean, 0.40 + lean * 0.12, lean * 0.20)
    rod(origin + Vector3(0.0, 0.03, 0.0), crown, 0.030, "5A4030", 6)
    for k:int in range(4):
        var a:float = float(k) * 1.5708 + lean * 2.0
        var tip:Vector3 = crown + Vector3(cos(a) * 0.12 + lean * 0.32, 0.08 + float(k % 2) * 0.05, sin(a) * 0.10)
        cone(crown, tip, 0.050, 0.024, bloom_hex(tone + k), 6)

func build()->void:
    box(Vector3(0.08, 0.42, -0.06), Vector3(3.48, 0.84, 3.18), grit_hex(0))
    box(Vector3(-1.52, 0.36, 0.38), Vector3(1.78, 0.72, 2.02), grit_hex(2))
    box(Vector3(1.58, 0.30, -0.48), Vector3(1.62, 0.60, 1.78), grit_hex(4))
    box(Vector3(0.35, 0.28, 1.48), Vector3(2.08, 0.56, 1.38), grit_hex(1))
    box(Vector3(-0.42, 0.32, -1.58), Vector3(2.22, 0.64, 1.22), grit_hex(3))
    box(Vector3(0.02, 0.90, -0.02), Vector3(3.22, 0.16, 2.92), shale_hex(0))
    for layer:int in range(4):
        var y_shale:float = 1.18 + float(layer) * 0.62
        var y_grit:float = y_shale + 0.36
        var shrink:float = float(layer) * 0.16
        var ox:float = 0.04 * float(layer) - 0.05
        var oz:float = 0.03 * float(layer) - 0.02
        box(Vector3(ox, y_shale, oz), Vector3(3.02 - shrink, 0.14, 2.72 - shrink), shale_hex(layer + 1))
        box(Vector3(ox + 0.04, y_grit, oz + 0.03), Vector3(2.86 - shrink, 0.56, 2.56 - shrink), grit_hex(layer + 1))
    box(Vector3(-0.92, 2.55, 0.18), Vector3(0.70, 2.15, 1.42), grit_hex(2))
    box(Vector3(0.08, 2.62, 0.24), Vector3(0.66, 2.28, 1.36), grit_hex(4))
    box(Vector3(1.02, 2.48, 0.08), Vector3(0.62, 1.98, 1.28), grit_hex(1))
    box(Vector3(-1.72, 1.55, -0.35), Vector3(0.58, 1.85, 0.95), grit_hex(3))
    beam(Vector3(-1.85, 0.55, 0.85), Vector3(-2.05, 1.95, 0.55), 0.62, grit_hex(2))
    beam(Vector3(1.75, 0.48, -1.05), Vector3(1.95, 1.72, -1.25), 0.58, grit_hex(4))
    beam(Vector3(-0.22, 3.38, -0.15), Vector3(0.16, 3.58, 0.58), 1.52, grit_hex(0))
    beam(Vector3(0.10, 3.52, 0.46), Vector3(0.40, 4.08, 1.78), 1.32, grit_hex(3))
    beam(Vector3(0.36, 3.98, 1.66), Vector3(0.50, 4.38, 2.16), 1.02, grit_hex(1))
    beam(Vector3(-0.52, 3.48, 0.32), Vector3(-0.34, 4.02, 1.08), 0.82, grit_hex(2))
    box(Vector3(1.88, 0.24, 1.58), Vector3(0.88, 0.48, 0.72), grit_hex(3))
    box(Vector3(-1.86, 0.20, -1.40), Vector3(0.76, 0.40, 0.64), grit_hex(1))
    beam(Vector3(2.00, 0.16, -0.52), Vector3(2.22, 0.42, -0.20), 0.48, grit_hex(4))
    box(Vector3(-0.28, 4.22, 1.42), Vector3(0.46, 0.38, 0.42), grit_hex(0))
    tri(Vector3(1.55, 0.72, 1.35), Vector3(1.92, 0.18, 1.58), Vector3(1.48, 0.14, 1.72), grit_hex(2))
    tri(Vector3(-1.62, 0.68, -1.15), Vector3(-1.95, 0.16, -1.35), Vector3(-1.52, 0.12, -1.48), grit_hex(4))
    tri(Vector3(0.52, 4.48, 1.98), Vector3(0.92, 4.16, 2.12), Vector3(0.58, 4.12, 2.26), grit_hex(0))
    for i:int in range(6):
        var sx:float = -1.15 + float(i) * 0.42
        box(Vector3(sx, 1.22 + float(i % 2) * 0.04, 1.42), Vector3(0.36, 0.08, 0.10), shale_hex(1))
        box(Vector3(sx + 0.08, 1.84, 1.28), Vector3(0.32, 0.07, 0.09), shale_hex(0))
        box(Vector3(sx - 0.04, 2.46, 1.14), Vector3(0.30, 0.07, 0.08), shale_hex(2))
        box(Vector3(sx + 0.02, 3.08, 1.00), Vector3(0.28, 0.07, 0.08), shale_hex(3))
    for p:int in range(8):
        var px:float = -1.05 + float(p % 4) * 0.62
        var pz:float = -0.72 + float(p / 4) * 0.70
        var py:float = 3.42 + float(p % 3) * 0.02
        box(Vector3(px, py, pz), Vector3(0.48, 0.06, 0.36), moss_hex(p))
    box(Vector3(-1.15, 1.85, -1.22), Vector3(0.55, 0.42, 0.08), moss_hex(0))
    box(Vector3(-0.35, 2.45, -1.18), Vector3(0.48, 0.36, 0.07), moss_hex(1))
    box(Vector3(0.42, 1.55, -1.38), Vector3(0.40, 0.28, 0.07), moss_hex(2))
    box(Vector3(-1.55, 0.78, 0.15), Vector3(0.08, 0.32, 0.50), moss_hex(0))
    box(Vector3(0.18, 3.92, 0.52), Vector3(0.70, 0.05, 0.42), moss_hex(1))
    box(Vector3(0.42, 4.52, 1.48), Vector3(0.52, 0.05, 0.34), moss_hex(2))
    box(Vector3(-0.18, 3.78, -0.42), Vector3(0.38, 0.05, 0.28), "8A8A70")
    box(Vector3(0.85, 2.15, 1.22), Vector3(0.28, 0.06, 0.22), "8A8A70")
    box(Vector3(-0.62, 0.92, 1.52), Vector3(0.34, 0.05, 0.24), moss_hex(3))
    for t:int in range(8):
        var ang:float = float(t) * 0.7854 - 0.40
        var rad:float = 2.05 + float(t % 3) * 0.16
        var lean:float = 0.22 + float(t % 4) * 0.04
        tuft(Vector3(cos(ang) * rad, 0.0, sin(ang) * rad), lean, t)
    tuft(Vector3(-0.55, 3.28, 0.92), 0.26, 1)
    tuft(Vector3(0.72, 3.28, 0.84), 0.30, 3)
    tuft(Vector3(-1.15, 0.72, 1.52), 0.18, 2)
    tuft(Vector3(1.32, 0.56, 1.58), 0.24, 0)
    tuft(Vector3(0.22, 4.18, 1.22), 0.28, 4)
