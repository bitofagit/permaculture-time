extends "res://render_3d/joinery.gd"


func build() -> void:
    _clearing()
    _shelter()
    _log_ring()
    _charcoal()
    _pan_stone()
    _details()


func _tone(i: int, a: String, b: String, c: String) -> String:
    var m: int = i % 3
    if m == 0:
        return a
    if m == 1:
        return b
    return c


func _clearing() -> void:
    cone(Vector3(0.02, 0.0, 0.06), Vector3(0.02, 0.038, 0.06), 2.48, 2.32, "5A4632", 12)
    cone(Vector3(-0.16, 0.02, 0.18), Vector3(-0.16, 0.05, 0.18), 1.62, 1.48, "4A3A28", 10)
    cone(Vector3(0.28, 0.022, 0.64), Vector3(0.28, 0.046, 0.64), 1.22, 1.08, "3E3224", 9)
    for i: int in range(8):
        var ang: float = 0.42 + float(i) * 0.68
        var rad: float = 1.92 + float(i % 3) * 0.11
        var px: float = sin(ang) * rad
        var pz: float = cos(ang) * rad - 0.08
        box(Vector3(px, 0.028, pz), Vector3(0.24, 0.036, 0.18), _tone(i, "6A684C", "5E6244", "747056"))
        box(Vector3(px + 0.04, 0.046, pz - 0.03), Vector3(0.12, 0.024, 0.10), _tone(i + 1, "4A6B32", "3D5A28", "5A7A3A"))


func _shelter() -> void:
    var cx: float = -0.10
    var cz: float = -1.04
    var rad: float = 1.04
    var segs: int = 12
    cone(Vector3(cx, 0.04, cz), Vector3(cx, 0.78, cz), 0.76, 0.70, "100E0C", 10)
    for i: int in range(segs):
        var a0: float = TAU * float(i) / float(segs)
        var a1: float = TAU * float(i + 1) / float(segs)
        var x0: float = cx + sin(a0) * rad
        var z0: float = cz + cos(a0) * rad
        var x1: float = cx + sin(a1) * rad
        var z1: float = cz + cos(a1) * rad
        if i != 0:
            rod(Vector3(x0, 0.02, z0), Vector3(x0 + 0.01, 0.80, z0), 0.058, _tone(i, "5C3A22", "4A2E1A", "6B4428"), 6)
            box(Vector3(x0, 0.82, z0), Vector3(0.22, 0.08, 0.20), _tone(i, "5A7A3A", "4A6B32", "6B8A42"))
        if i == 0 or i == segs - 1:
            continue
        beam(Vector3(x0, 0.20, z0), Vector3(x1, 0.20, z1), 0.38, _tone(i, "4E6A34", "3F5A2C", "5A7840"))
        beam(Vector3(x0, 0.54, z0), Vector3(x1, 0.55, z1), 0.34, _tone(i + 1, "456230", "536E38", "3A5428"))
        box(Vector3((x0 + x1) * 0.5, 0.38, (z0 + z1) * 0.5), Vector3(0.16, 0.10, 0.16), _tone(i, "6B6A4A", "5C5A42", "7A7560"))
    var jx: float = cx + sin(TAU / float(segs)) * rad
    var jz: float = cz + cos(TAU / float(segs)) * rad
    var kx: float = cx + sin(TAU * float(segs - 1) / float(segs)) * rad
    var kz: float = cz + cos(TAU * float(segs - 1) / float(segs)) * rad
    rod(Vector3(jx, 0.02, jz), Vector3(jx, 0.86, jz), 0.062, "5A3820", 6)
    rod(Vector3(kx, 0.02, kz), Vector3(kx, 0.84, kz), 0.060, "4A2E1A", 6)
    beam(Vector3(jx, 0.84, jz), Vector3(kx, 0.83, kz), 0.12, "6B4428")
    box(Vector3(cx, 0.40, cz + rad - 0.10), Vector3(0.42, 0.74, 0.08), "0E0C0A")
    box(Vector3(cx + 0.02, 0.06, cz + rad + 0.08), Vector3(0.50, 0.08, 0.22), "6B6A4A")
    cone(Vector3(cx, 0.78, cz), Vector3(cx + 0.03, 1.30, cz - 0.02), 1.20, 0.14, "4A6B32", 12)
    cone(Vector3(cx + 0.02, 1.16, cz - 0.02), Vector3(cx + 0.05, 1.38, cz - 0.04), 0.30, 0.06, "3D5A28", 8)
    cone(Vector3(cx - 0.22, 0.92, cz + 0.18), Vector3(cx - 0.18, 1.08, cz + 0.14), 0.28, 0.10, "5A7A3A", 7)
    beam(Vector3(cx - 0.72, 0.86, cz + 0.42), Vector3(cx + 0.08, 1.22, cz - 0.18), 0.07, "5C3A22")
    beam(Vector3(cx + 0.68, 0.84, cz + 0.38), Vector3(cx - 0.06, 1.20, cz - 0.22), 0.07, "4A2E1A")


func _log_ring() -> void:
    var cx: float = 0.24
    var cz: float = 0.78
    for i: int in range(15):
        var ang: float = 0.48 + float(i) * 0.38
        if ang > 2.42 and ang < 3.92:
            continue
        var rad: float = 1.16 + float(i % 3) * 0.03
        var x: float = cx + sin(ang) * rad
        var z: float = cz + cos(ang) * rad
        var tx: float = cos(ang)
        var tz: float = -sin(ang)
        var half: float = 0.26 + float(i % 4) * 0.025
        var y0: float = 0.088 + float(i % 2) * 0.008
        rod(Vector3(x - tx * half, y0, z - tz * half), Vector3(x + tx * half, y0 + 0.012, z + tz * half), 0.086, _tone(i, "5C3A22", "6B4428", "4A2E1A"), 6)
        var rx: float = sin(ang)
        var rz: float = cos(ang)
        var y1: float = 0.248 + float(i % 3) * 0.006
        rod(Vector3(x - rx * 0.22, y1, z - rz * 0.22), Vector3(x + rx * 0.20, y1 + 0.01, z + rz * 0.20), 0.078, _tone(i + 1, "6B4428", "5A3820", "7A5230"), 6)
        if i % 3 == 0:
            var y2: float = 0.392
            rod(Vector3(x - tx * 0.20, y2, z - tz * 0.20), Vector3(x + tx * 0.18, y2, z + tz * 0.18), 0.072, _tone(i, "4A2E1A", "5C3A22", "6B4428"), 6)
    rod(Vector3(-0.42, 0.09, 1.62), Vector3(0.38, 0.10, 1.48), 0.080, "5C3A22", 6)
    rod(Vector3(-0.18, 0.24, 1.70), Vector3(0.52, 0.25, 1.42), 0.074, "4A2E1A", 6)
    rod(Vector3(1.42, 0.09, 0.22), Vector3(1.58, 0.10, 0.78), 0.082, "6B4428", 6)
    beam(Vector3(-1.18, 0.08, 1.22), Vector3(-0.62, 0.09, 1.48), 0.12, "5A3820")
    beam(Vector3(-1.08, 0.22, 1.18), Vector3(-0.70, 0.23, 1.52), 0.11, "4A2E1A")


func _charcoal() -> void:
    for i: int in range(18):
        var ang: float = 0.70 + float(i) * 0.29
        if ang > 2.50 and ang < 3.80:
            ang += 1.35
        var rad: float = 0.28 + float(i % 5) * 0.12
        var x: float = 0.20 + sin(ang) * rad
        var z: float = 0.74 + cos(ang) * rad
        var s: float = 0.046 + float(i % 4) * 0.012
        box(Vector3(x, 0.028 + s * 0.42, z), Vector3(s * 1.35, s * 0.72, s * 0.95), _tone(i, "1A1A18", "2A2824", "121210"))
        if i % 2 == 0:
            cone(Vector3(x + 0.06, 0.03, z - 0.05), Vector3(x + 0.05, 0.03 + s, z - 0.04), s * 0.55, s * 0.22, _tone(i + 1, "2A2824", "3A3834", "1A1A18"), 5)
    for i: int in range(7):
        var bx: float = -0.55 + float(i) * 0.16
        var bz: float = 1.18 + float(i % 3) * 0.08
        box(Vector3(bx, 0.04, bz), Vector3(0.08, 0.04, 0.06), _tone(i, "121210", "1A1A18", "2C2A26"))


func _pan_stone() -> void:
    box(Vector3(-1.32, 0.09, 0.58), Vector3(0.40, 0.16, 0.32), "6B6A4A")
    box(Vector3(-1.28, 0.17, 0.56), Vector3(0.30, 0.05, 0.24), "5A6840")
    box(Vector3(-1.38, 0.08, 0.70), Vector3(0.18, 0.12, 0.16), "5C5A42")
    cone(Vector3(-1.30, 0.20, 0.57), Vector3(-1.30, 0.27, 0.57), 0.15, 0.175, "C8C4B0", 8)
    cone(Vector3(-1.30, 0.255, 0.57), Vector3(-1.30, 0.268, 0.57), 0.12, 0.13, "A8B0A0", 8)
    rod(Vector3(-1.12, 0.25, 0.58), Vector3(-0.94, 0.26, 0.62), 0.022, "8A7A48", 6)
    box(Vector3(-1.30, 0.22, 0.57), Vector3(0.08, 0.03, 0.08), "6A6840")


func _details() -> void:
    box(Vector3(-0.08, 0.04, 0.22), Vector3(0.28, 0.05, 0.20), "6A684C")
    box(Vector3(0.10, 0.038, 0.46), Vector3(0.22, 0.046, 0.18), "5E6244")
    box(Vector3(-0.22, 0.036, 0.68), Vector3(0.20, 0.042, 0.16), "747056")
    rod(Vector3(1.18, 0.02, -0.42), Vector3(1.22, 0.46, -0.38), 0.16, "5C3A22", 7)
    cone(Vector3(1.20, 0.44, -0.40), Vector3(1.20, 0.50, -0.40), 0.18, 0.16, "4A6B32", 7)
    rod(Vector3(-1.62, 0.04, -0.22), Vector3(-1.48, 0.92, 0.18), 0.042, "4A2E1A", 6)
    rod(Vector3(-1.58, 0.88, 0.12), Vector3(-1.22, 0.18, 0.46), 0.028, "6B4428", 6)
    for i: int in range(6):
        var sx: float = 0.92 + float(i % 3) * 0.14
        var sz: float = -0.18 + float(i) * 0.11
        box(Vector3(sx, 0.03, sz), Vector3(0.10, 0.036, 0.07), _tone(i, "5C3A22", "6B4428", "4A2E1A"))
    box(Vector3(0.62, 0.07, -0.18), Vector3(0.26, 0.12, 0.20), "6B6A4A")
    box(Vector3(0.64, 0.13, -0.16), Vector3(0.16, 0.04, 0.12), "4A6B32")
    cone(Vector3(-0.86, 0.04, -0.28), Vector3(-0.86, 0.10, -0.28), 0.22, 0.18, "5A7A3A", 7)
    rod(Vector3(0.08, 0.05, -0.08), Vector3(0.10, 0.05, 0.18), 0.05, "3A3834", 6)
