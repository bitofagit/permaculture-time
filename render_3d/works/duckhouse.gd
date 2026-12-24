extends "res://render_3d/joinery.gd"


func build() -> void:
    _footings()
    _carcass()
    _planks()
    _gables()
    _roof()
    _entry()
    _ramp()
    _feathers()
    _trim()


func _footings() -> void:
    var px: Array[float] = [-0.64, 0.62, -0.62, 0.66, -0.10, 0.20]
    var pz: Array[float] = [-0.54, -0.52, 0.22, 0.20, -0.56, 0.24]
    var sc: Array[String] = ["6E7560", "5C634E", "7A816C", "4E5544", "656C58", "737A64"]
    var moss: Array[String] = ["4A6238", "3E5430", "567044", "4A6238", "3E5430", "567044"]
    for i: int in range(6):
        var cx: float = px[i]
        var cz: float = pz[i]
        var w: float = 0.24 + 0.02 * float(i % 3)
        var d: float = 0.20 + 0.02 * float(i % 2)
        box(Vector3(cx, 0.05, cz), Vector3(w, 0.10, d), sc[i])
        box(Vector3(cx + 0.03, 0.09, cz + 0.02), Vector3(0.14, 0.04, 0.12), moss[i])
        box(Vector3(cx - 0.04, 0.08, cz - 0.03), Vector3(0.10, 0.03, 0.08), "3E5430")


func _carcass() -> void:
    box(Vector3(-0.58, 0.12, -0.16), Vector3(0.10, 0.08, 0.98), "6A4328")
    box(Vector3(0.58, 0.12, -0.16), Vector3(0.10, 0.08, 0.98), "4E301C")
    box(Vector3(0.0, 0.17, -0.16), Vector3(1.28, 0.06, 0.86), "5C3820")
    box(Vector3(0.0, 0.54, -0.16), Vector3(1.24, 0.72, 0.80), "143E3C")
    beam(Vector3(-0.66, 0.16, -0.58), Vector3(-0.66, 0.94, -0.58), 0.08, "6A4328")
    beam(Vector3(0.66, 0.16, -0.58), Vector3(0.66, 0.94, -0.58), 0.08, "5C3820")
    beam(Vector3(-0.66, 0.16, 0.26), Vector3(-0.66, 0.94, 0.26), 0.08, "7A5232")
    beam(Vector3(0.66, 0.16, 0.26), Vector3(0.66, 0.94, 0.26), 0.08, "6A4328")
    box(Vector3(-0.80, 0.50, -0.08), Vector3(0.20, 0.30, 0.38), "1A504C")
    box(Vector3(-0.80, 0.67, -0.08), Vector3(0.24, 0.05, 0.42), "C4923A")
    box(Vector3(-0.90, 0.50, -0.08), Vector3(0.04, 0.22, 0.28), "164440")


func _planks() -> void:
    var blues: Array[String] = ["1B4D4A", "164440", "215854", "1A504C", "123C3A", "26605C", "1E5552", "184844", "1C524E"]
    for i: int in range(9):
        var y: float = 0.22 + float(i) * 0.08
        var c: String = blues[i]
        var c2: String = blues[(i + 3) % 9]
        var zf: float = 0.285 + 0.006 * float(i % 2)
        var zb: float = -0.605 - 0.006 * float(i % 2)
        var xl: float = -0.665 - 0.006 * float(i % 2)
        var xr: float = 0.665 + 0.006 * float(i % 2)
        box(Vector3(0.01, y, zb), Vector3(1.30, 0.072, 0.04), c)
        box(Vector3(xl, y, -0.16), Vector3(0.04, 0.072, 0.86), c2)
        box(Vector3(xr, y, -0.16), Vector3(0.04, 0.072, 0.86), c)
        if y < 0.70:
            box(Vector3(-0.42, y, zf), Vector3(0.42, 0.072, 0.04), c2)
            box(Vector3(0.45, y, zf), Vector3(0.38, 0.072, 0.04), c)
        else:
            box(Vector3(0.01, y, zf), Vector3(1.30, 0.072, 0.04), c)


func _gables() -> void:
    var blues: Array[String] = ["1A504C", "215854", "164440", "1B4D4A", "26605C"]
    for i: int in range(5):
        var y: float = 0.96 + float(i) * 0.07
        var w: float = 1.22 - float(i) * 0.22
        var c: String = blues[i]
        box(Vector3(0.0, y, 0.27), Vector3(w, 0.064, 0.04), c)
        box(Vector3(0.0, y, -0.59), Vector3(w - 0.04, 0.064, 0.04), blues[(i + 2) % 5])
    tri(Vector3(-0.62, 0.93, 0.295), Vector3(0.62, 0.93, 0.295), Vector3(0.0, 1.30, 0.295), "184844")
    tri(Vector3(-0.62, 0.93, -0.615), Vector3(0.0, 1.30, -0.615), Vector3(0.62, 0.93, -0.615), "143E3C")


func _roof() -> void:
    var ochre: Array[String] = ["C4923A", "B8842E", "D4A24A", "A67428", "C89A42", "B07828", "D0A044", "BE8C34", "C6983C", "AA7024"]
    for i: int in range(10):
        var z: float = -0.68 + float(i) * 0.115
        var c: String = ochre[i]
        var c2: String = ochre[(i + 4) % 10]
        var lift: float = 0.012 * float(i % 3)
        beam(Vector3(-0.88, 0.93 + lift, z), Vector3(-0.02, 1.31, z), 0.10, c)
        beam(Vector3(0.88, 0.93 + lift, z), Vector3(0.02, 1.31, z), 0.10, c2)
    beam(Vector3(0.0, 1.325, -0.72), Vector3(0.0, 1.325, 0.42), 0.07, "A67428")
    beam(Vector3(-0.90, 0.90, -0.70), Vector3(-0.78, 1.04, -0.70), 0.06, "D4A24A")
    beam(Vector3(0.90, 0.90, -0.70), Vector3(0.78, 1.04, -0.70), 0.06, "C4923A")
    beam(Vector3(-0.90, 0.90, 0.40), Vector3(-0.78, 1.05, 0.40), 0.06, "C89A42")
    beam(Vector3(0.90, 0.90, 0.40), Vector3(0.78, 1.05, 0.40), 0.06, "D4A24A")
    beam(Vector3(-0.86, 0.94, -0.16), Vector3(-0.86, 0.98, 0.08), 0.05, "B8842E")
    beam(Vector3(0.86, 0.94, -0.22), Vector3(0.86, 0.97, 0.04), 0.05, "BE8C34")


func _entry() -> void:
    box(Vector3(0.0, 0.40, 0.30), Vector3(0.34, 0.40, 0.05), "1C1612")
    rod(Vector3(0.0, 0.58, 0.275), Vector3(0.0, 0.58, 0.325), 0.17, "14100E", 9)
    box(Vector3(-0.20, 0.42, 0.31), Vector3(0.05, 0.46, 0.05), "6A4328")
    box(Vector3(0.20, 0.42, 0.31), Vector3(0.05, 0.46, 0.05), "5C3820")
    rod(Vector3(-0.17, 0.58, 0.30), Vector3(0.17, 0.58, 0.30), 0.025, "7A5232", 7)
    box(Vector3(0.0, 0.20, 0.31), Vector3(0.40, 0.05, 0.08), "4E301C")
    box(Vector3(0.14, 0.46, 0.33), Vector3(0.04, 0.04, 0.03), "8C7A38")
    box(Vector3(0.42, 0.72, 0.30), Vector3(0.16, 0.12, 0.04), "2A221C")
    box(Vector3(0.42, 0.72, 0.325), Vector3(0.18, 0.14, 0.03), "6E6230")
    box(Vector3(0.42, 0.72, 0.335), Vector3(0.12, 0.08, 0.025), "1C1612")


func _ramp() -> void:
    beam(Vector3(0.0, 0.19, 0.32), Vector3(0.0, 0.04, 0.67), 0.36, "6A4328")
    beam(Vector3(-0.20, 0.22, 0.32), Vector3(-0.21, 0.07, 0.67), 0.05, "5C3820")
    beam(Vector3(0.20, 0.22, 0.32), Vector3(0.21, 0.07, 0.67), 0.05, "4E301C")
    var slat: Array[String] = ["7A5232", "6A4328", "5C3820", "7A5232", "6A4328"]
    for i: int in range(5):
        var t: float = float(i) / 4.0
        var z: float = 0.36 + t * 0.28
        var y: float = 0.205 - t * 0.145
        box(Vector3(0.01 * float(i % 2), y, z), Vector3(0.34, 0.035, 0.045), slat[i])
    box(Vector3(0.0, 0.03, 0.68), Vector3(0.40, 0.04, 0.06), "5C634E")
    box(Vector3(-0.08, 0.05, 0.66), Vector3(0.12, 0.03, 0.08), "4A6238")


func _feathers() -> void:
    beam(Vector3(0.08, 0.23, 0.33), Vector3(0.16, 0.25, 0.44), 0.028, "F2EBDC")
    beam(Vector3(-0.06, 0.22, 0.34), Vector3(-0.14, 0.24, 0.46), 0.026, "E6DCC8")
    beam(Vector3(0.02, 0.21, 0.48), Vector3(0.10, 0.18, 0.58), 0.025, "F7F2E6")
    beam(Vector3(-0.12, 0.20, 0.40), Vector3(-0.04, 0.23, 0.52), 0.024, "DDD2BC")
    cone(Vector3(0.12, 0.24, 0.36), Vector3(0.18, 0.26, 0.42), 0.018, 0.012, "F2EBDC", 6)
    cone(Vector3(-0.10, 0.23, 0.38), Vector3(-0.16, 0.25, 0.45), 0.016, 0.011, "E6DCC8", 6)


func _trim() -> void:
    box(Vector3(0.68, 0.62, -0.28), Vector3(0.04, 0.22, 0.18), "1A504C")
    box(Vector3(0.70, 0.62, -0.28), Vector3(0.03, 0.18, 0.14), "2A221C")
    rod(Vector3(0.70, 0.70, -0.28), Vector3(0.73, 0.70, -0.28), 0.018, "8C7A38", 7)
    box(Vector3(-0.28, 0.78, 0.30), Vector3(0.14, 0.08, 0.03), "E4D8B8")
    box(Vector3(-0.28, 0.78, 0.318), Vector3(0.10, 0.05, 0.02), "D8CCAC")
    box(Vector3(0.52, 0.36, -0.62), Vector3(0.16, 0.10, 0.04), "6E6230")
    box(Vector3(-0.50, 0.88, 0.18), Vector3(0.08, 0.04, 0.10), "4A6238")
    box(Vector3(0.46, 0.90, -0.40), Vector3(0.10, 0.035, 0.08), "3E5430")
    rod(Vector3(-0.66, 0.50, 0.26), Vector3(-0.66, 0.50, 0.30), 0.022, "A09048", 7)
    rod(Vector3(0.66, 0.34, 0.26), Vector3(0.66, 0.34, 0.30), 0.022, "8C7A38", 7)
    box(Vector3(0.22, 0.14, 0.30), Vector3(0.10, 0.04, 0.08), "567044")
    cone(Vector3(-0.58, 0.10, -0.50), Vector3(-0.58, 0.16, -0.50), 0.05, 0.03, "4A6238", 7)
