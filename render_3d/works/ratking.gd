extends "res://render_3d/joinery.gd"

func build() -> void:
    _hind_paws()
    _body()
    _head()
    _ears()
    _face()
    _arms()
    _wheat()
    _tail()
    _fur_tufts()

func _hind_paws() -> void:
    box(Vector3(-0.12, 0.034, 0.10), Vector3(0.15, 0.068, 0.19), "D49296")
    box(Vector3(0.13, 0.034, 0.08), Vector3(0.14, 0.068, 0.18), "C8888C")
    box(Vector3(-0.17, 0.024, 0.19), Vector3(0.05, 0.048, 0.05), "E0A0A4")
    box(Vector3(-0.11, 0.024, 0.20), Vector3(0.048, 0.048, 0.05), "E4A8AC")
    box(Vector3(-0.06, 0.024, 0.185), Vector3(0.046, 0.046, 0.048), "D8989C")
    box(Vector3(0.08, 0.024, 0.17), Vector3(0.046, 0.046, 0.048), "D8989C")
    box(Vector3(0.14, 0.024, 0.175), Vector3(0.048, 0.048, 0.05), "E0A0A4")
    box(Vector3(0.19, 0.024, 0.155), Vector3(0.046, 0.046, 0.046), "C88084")
    cone(Vector3(-0.11, 0.06, 0.04), Vector3(-0.10, 0.30, 0.00), 0.072, 0.095, "5C6570", 7)
    cone(Vector3(0.12, 0.06, 0.03), Vector3(0.11, 0.29, -0.01), 0.070, 0.092, "545C68", 7)

func _body() -> void:
    box(Vector3(0.00, 0.34, -0.02), Vector3(0.40, 0.28, 0.34), "5A6370")
    box(Vector3(0.01, 0.36, 0.04), Vector3(0.36, 0.26, 0.30), "6A7380")
    box(Vector3(0.00, 0.30, 0.12), Vector3(0.30, 0.22, 0.16), "8A9098")
    box(Vector3(-0.02, 0.42, 0.10), Vector3(0.26, 0.16, 0.14), "90969E")
    box(Vector3(0.00, 0.50, 0.00), Vector3(0.32, 0.16, 0.28), "646D7A")
    box(Vector3(0.00, 0.22, -0.10), Vector3(0.34, 0.16, 0.22), "545C68")
    box(Vector3(-0.14, 0.40, -0.08), Vector3(0.12, 0.18, 0.16), "6E7784")
    box(Vector3(0.15, 0.39, -0.07), Vector3(0.11, 0.17, 0.15), "58616C")
    cone(Vector3(0.00, 0.52, 0.02), Vector3(0.00, 0.60, 0.04), 0.12, 0.10, "626B78", 8)

func _head() -> void:
    box(Vector3(0.01, 0.66, 0.06), Vector3(0.28, 0.22, 0.24), "6A7380")
    box(Vector3(0.00, 0.64, 0.10), Vector3(0.24, 0.18, 0.18), "747E8C")
    box(Vector3(-0.12, 0.63, 0.12), Vector3(0.10, 0.12, 0.10), "7C8694")
    box(Vector3(0.13, 0.62, 0.11), Vector3(0.11, 0.13, 0.10), "5E6774")
    cone(Vector3(0.01, 0.62, 0.16), Vector3(0.02, 0.60, 0.30), 0.08, 0.045, "7A8492", 8)
    box(Vector3(0.02, 0.595, 0.31), Vector3(0.05, 0.04, 0.04), "D08088")
    box(Vector3(0.02, 0.575, 0.28), Vector3(0.07, 0.03, 0.05), "C87880")

func _ears() -> void:
    box(Vector3(-0.20, 0.78, 0.04), Vector3(0.16, 0.22, 0.06), "E09AA0")
    box(Vector3(0.22, 0.76, 0.03), Vector3(0.15, 0.20, 0.06), "D89096")
    box(Vector3(-0.20, 0.78, 0.055), Vector3(0.10, 0.14, 0.03), "F0B4B8")
    box(Vector3(0.22, 0.76, 0.045), Vector3(0.09, 0.13, 0.03), "E8A8AE")
    for i: int in range(8):
        var t: float = float(i)
        var ang: float = t * 0.78
        var lx: float = -0.20 + cos(ang) * 0.07
        var ly: float = 0.78 + sin(ang) * 0.09
        var lz: float = 0.07 + float(i % 2) * 0.012
        cone(Vector3(lx, ly, 0.04), Vector3(lx, ly, lz + 0.03), 0.028, 0.018, "E8A4AA", 6)
        var rx: float = 0.22 + cos(ang + 0.3) * 0.065
        var ry: float = 0.76 + sin(ang + 0.3) * 0.085
        cone(Vector3(rx, ry, 0.035), Vector3(rx, ry, 0.078), 0.026, 0.016, "DC949A", 6)
    cone(Vector3(-0.20, 0.88, 0.04), Vector3(-0.21, 0.90, 0.05), 0.04, 0.02, "F0B4B8", 6)
    cone(Vector3(0.23, 0.85, 0.03), Vector3(0.24, 0.88, 0.04), 0.038, 0.018, "E4A0A6", 6)

func _face() -> void:
    box(Vector3(-0.07, 0.68, 0.17), Vector3(0.05, 0.055, 0.03), "2C2A28")
    box(Vector3(0.09, 0.675, 0.17), Vector3(0.048, 0.042, 0.03), "2C2A28")
    box(Vector3(-0.065, 0.688, 0.186), Vector3(0.018, 0.018, 0.012), "F2EDE0")
    box(Vector3(0.095, 0.688, 0.186), Vector3(0.016, 0.016, 0.012), "F2EDE0")
    box(Vector3(-0.08, 0.715, 0.16), Vector3(0.07, 0.022, 0.03), "545C68")
    box(Vector3(0.10, 0.705, 0.16), Vector3(0.06, 0.018, 0.028), "4A5360")
    box(Vector3(-0.01, 0.545, 0.275), Vector3(0.028, 0.04, 0.022), "F2EDE0")
    box(Vector3(0.03, 0.542, 0.272), Vector3(0.026, 0.038, 0.022), "E8E2D4")
    for i: int in range(3):
        var k: float = float(i)
        var y0: float = 0.60 - k * 0.018
        rod(Vector3(-0.04, y0, 0.26), Vector3(-0.22, y0 + 0.02 - k * 0.01, 0.34), 0.011, "E8E0D4", 6)
        rod(Vector3(0.06, y0, 0.26), Vector3(0.24, y0 + 0.015 - k * 0.012, 0.33), 0.011, "E4DCD0", 6)

func _arms() -> void:
    cone(Vector3(-0.16, 0.50, 0.06), Vector3(-0.14, 0.42, 0.20), 0.055, 0.048, "5C6570", 7)
    cone(Vector3(0.17, 0.49, 0.05), Vector3(0.15, 0.41, 0.19), 0.054, 0.046, "545C68", 7)
    cone(Vector3(-0.14, 0.42, 0.20), Vector3(-0.08, 0.40, 0.28), 0.046, 0.040, "6A7380", 7)
    cone(Vector3(0.15, 0.41, 0.19), Vector3(0.09, 0.39, 0.27), 0.045, 0.038, "626B78", 7)
    box(Vector3(-0.07, 0.40, 0.30), Vector3(0.08, 0.06, 0.07), "D49296")
    box(Vector3(0.08, 0.39, 0.29), Vector3(0.08, 0.06, 0.07), "C8888C")
    box(Vector3(-0.09, 0.385, 0.34), Vector3(0.03, 0.03, 0.03), "E0A0A4")
    box(Vector3(0.10, 0.375, 0.33), Vector3(0.03, 0.03, 0.03), "D8989C")

func _wheat() -> void:
    for i: int in range(9):
        var t: float = float(i)
        var x: float = (t - 4.0) * 0.028
        var lean: float = (t - 4.0) * 0.012
        var z: float = 0.26 + absf(t - 4.0) * 0.006
        var top: float = 0.70 + float(i % 3) * 0.025
        var hex: String = "D4A84A"
        if i % 3 == 1:
            hex = "E8C56A"
        elif i % 3 == 2:
            hex = "C09038"
        rod(Vector3(x, 0.36, z), Vector3(x + lean, top, z + 0.03), 0.012, hex, 6)
        cone(Vector3(x + lean, top, z + 0.03), Vector3(x + lean * 1.4, top + 0.08, z + 0.05), 0.018, 0.008, "E0B84E", 6)
        box(Vector3(x + lean, top + 0.02, z + 0.045), Vector3(0.03, 0.05, 0.02), "C4A050")
    box(Vector3(0.00, 0.46, 0.28), Vector3(0.22, 0.05, 0.08), "B08A48")
    box(Vector3(0.00, 0.46, 0.30), Vector3(0.18, 0.03, 0.04), "8A6A38")
    rod(Vector3(-0.10, 0.46, 0.32), Vector3(0.10, 0.46, 0.32), 0.012, "9A7840", 6)

func _tail() -> void:
    var prev: Vector3 = Vector3(0.02, 0.30, -0.18)
    for i: int in range(11):
        var t: float = float(i) / 10.0
        var ang: float = t * 4.6
        var rad: float = 0.09 + t * 0.10
        var nxt: Vector3 = Vector3(0.16 + cos(ang) * rad, 0.28 + t * 0.26 + sin(ang) * 0.05, -0.20 - sin(ang) * rad * 0.55)
        var r0: float = 0.034 - t * 0.016
        var r1: float = 0.032 - t * 0.016
        var hex: String = "C46B4E"
        if i % 2 == 1:
            hex = "A8563C"
        cone(prev, nxt, r0, r1, hex, 7)
        prev = nxt
    cone(prev, prev + Vector3(0.02, 0.03, -0.02), 0.016, 0.010, "B85A3A", 6)

func _fur_tufts() -> void:
    for i: int in range(6):
        var t: float = float(i)
        var x: float = -0.12 + t * 0.048
        var y: float = 0.48 + float(i % 2) * 0.03
        cone(Vector3(x, y, -0.14), Vector3(x - 0.01, y + 0.05, -0.18), 0.03, 0.012, "6E7784", 6)
    cone(Vector3(-0.04, 0.74, 0.02), Vector3(-0.05, 0.80, -0.02), 0.035, 0.014, "7C8694", 6)
    cone(Vector3(0.06, 0.73, 0.01), Vector3(0.08, 0.79, -0.03), 0.032, 0.012, "5E6774", 6)
    box(Vector3(0.00, 0.18, -0.16), Vector3(0.10, 0.06, 0.08), "4A5360")
