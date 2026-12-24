extends "res://render_3d/joinery.gd"

func tone(i: int, moss: bool) -> String:
    var greys: Array[String] = ["8A847C", "7A756E", "948E86", "6E6A64", "817B74", "9A948C"]
    var mossy: Array[String] = ["5A6844", "4E5C3C", "66744C"]
    if moss:
        return mossy[i % 3]
    return greys[i % 6]

func build() -> void:
    box(Vector3(0.0, 0.04, 0.0), Vector3(2.0, 0.08, 0.76), "767068")
    box(Vector3(0.0, 0.075, 0.29), Vector3(1.90, 0.05, 0.18), "8A847C")
    box(Vector3(-0.62, 0.09, 0.30), Vector3(0.52, 0.04, 0.14), "5A6844")
    box(Vector3(0.58, 0.09, 0.31), Vector3(0.46, 0.04, 0.12), "4E5C3C")
    for course: int in range(5):
        var y: float = 0.18 + float(course) * 0.168
        for col: int in range(2):
            var wobble: float = 0.014 * float((course * 3 + col) % 3 - 1)
            var left_moss: bool = course == 0 and col == 0
            var right_moss: bool = course <= 1 and col == 1
            box(Vector3(-0.73 + float(col) * 0.27 + wobble, y, -0.03 + wobble), Vector3(0.30, 0.158, 0.70), tone(course + col, left_moss))
            box(Vector3(0.73 - float(col) * 0.27 - wobble, y + 0.008, -0.03 - wobble), Vector3(0.30, 0.158, 0.70), tone(course + col + 3, right_moss))
    box(Vector3(-0.73, 0.52, -0.34), Vector3(0.54, 0.92, 0.10), "6C6862")
    box(Vector3(0.73, 0.52, -0.34), Vector3(0.54, 0.92, 0.10), "7A756E")
    box(Vector3(0.0, 0.50, -0.30), Vector3(0.92, 0.78, 0.14), "6E6A64")
    box(Vector3(0.0, 0.50, -0.22), Vector3(0.80, 0.70, 0.06), "1A1A1C")
    box(Vector3(-0.02, 0.62, -0.185), Vector3(0.28, 0.22, 0.03), "242426")
    box(Vector3(0.18, 0.38, -0.185), Vector3(0.22, 0.18, 0.03), "161618")
    box(Vector3(-0.45, 0.50, 0.02), Vector3(0.10, 0.68, 0.50), "3A3834")
    box(Vector3(0.45, 0.50, 0.02), Vector3(0.10, 0.68, 0.50), "32302E")
    box(Vector3(0.0, 0.13, 0.02), Vector3(0.80, 0.08, 0.50), "2A2826")
    box(Vector3(0.0, 0.175, 0.26), Vector3(0.78, 0.05, 0.08), "3A3834")
    box(Vector3(0.0, 0.955, 0.24), Vector3(1.10, 0.17, 0.20), "8E8880")
    box(Vector3(0.0, 0.955, 0.335), Vector3(1.16, 0.15, 0.06), "9A948C")
    box(Vector3(-0.50, 0.955, 0.30), Vector3(0.10, 0.19, 0.12), "7A756E")
    box(Vector3(0.51, 0.948, 0.30), Vector3(0.10, 0.18, 0.12), "847E76")
    box(Vector3(0.0, 1.08, -0.06), Vector3(2.0, 0.10, 0.64), "6E6A64")
    for course: int in range(4):
        var y: float = 1.24 + float(course) * 0.135
        for col: int in range(4):
            var x: float = -0.75 + float(col) * 0.50
            var shift: float = 0.012 * float((course + col) % 3 - 1)
            box(Vector3(x + shift, y, -0.08), Vector3(0.48, 0.128, 0.58), tone(course * 4 + col, course == 0 and col == 3))
    box(Vector3(0.0, 1.76, -0.08), Vector3(2.0, 0.08, 0.62), "8A847C")
    box(Vector3(0.0, 1.12, 0.08), Vector3(1.84, 0.08, 0.52), "5A3824")
    box(Vector3(0.0, 1.075, 0.32), Vector3(1.90, 0.07, 0.08), "4A2C1A")
    box(Vector3(-0.90, 1.12, 0.10), Vector3(0.08, 0.10, 0.50), "6A4430")
    box(Vector3(0.90, 1.12, 0.10), Vector3(0.08, 0.10, 0.50), "4A2C1A")
    for d: int in range(11):
        var dx: float = -0.80 + float(d) * 0.16
        var drop: float = 0.01 * float(d % 2)
        box(Vector3(dx, 1.042 - drop, 0.345), Vector3(0.07, 0.055, 0.05), "6A4430")
    rod(Vector3(-0.58, 1.16, 0.08), Vector3(-0.58, 1.30, 0.08), 0.055, "C5D0D6", 8)
    rod(Vector3(-0.58, 1.30, 0.08), Vector3(-0.58, 1.335, 0.08), 0.058, "8C7A42", 8)
    cone(Vector3(-0.52, 1.24, 0.08), Vector3(-0.46, 1.26, 0.10), 0.018, 0.012, "C5D0D6", 7)
    box(Vector3(0.42, 1.175, 0.06), Vector3(0.16, 0.04, 0.12), "3A5A42")
    box(Vector3(0.42, 1.205, 0.06), Vector3(0.14, 0.03, 0.10), "2E4A36")
    for bar: int in range(6):
        var bx: float = -0.28 + float(bar) * 0.112
        rod(Vector3(bx, 0.24, -0.16), Vector3(bx, 0.24, 0.20), 0.016, "2C2C2E", 7)
    beam(Vector3(-0.34, 0.225, -0.16), Vector3(-0.34, 0.225, 0.20), 0.035, "3A3A3C")
    beam(Vector3(0.34, 0.225, -0.16), Vector3(0.34, 0.225, 0.20), 0.035, "3A3A3C")
    beam(Vector3(-0.34, 0.225, 0.20), Vector3(0.34, 0.225, 0.20), 0.032, "2C2C2E")
    rod(Vector3(-0.30, 0.16, -0.12), Vector3(-0.30, 0.24, -0.12), 0.018, "2A2A2C", 6)
    rod(Vector3(0.30, 0.16, -0.12), Vector3(0.30, 0.24, -0.12), 0.018, "2A2A2C", 6)
    rod(Vector3(-0.30, 0.16, 0.16), Vector3(-0.30, 0.24, 0.16), 0.018, "2A2A2C", 6)
    rod(Vector3(0.30, 0.16, 0.16), Vector3(0.30, 0.24, 0.16), 0.018, "2A2A2C", 6)
    beam(Vector3(-0.26, 0.30, -0.10), Vector3(0.24, 0.31, 0.14), 0.07, "5A3C24")
    beam(Vector3(-0.22, 0.31, 0.12), Vector3(0.26, 0.30, -0.08), 0.065, "4A3220")
    rod(Vector3(-0.18, 0.36, -0.06), Vector3(0.20, 0.37, 0.10), 0.038, "6A4428", 7)
    box(Vector3(0.22, 0.31, 0.14), Vector3(0.05, 0.06, 0.04), "8A6840")
    box(Vector3(-0.24, 0.30, -0.10), Vector3(0.05, 0.06, 0.04), "7A5A34")
    for row: int in range(3):
        var count: int = 4 - row
        for k: int in range(count):
            var lx: float = -0.90 + float(k) * 0.13 + float(row) * 0.055
            var ly: float = 0.145 + float(row) * 0.105
            var bark: String = "5A3C24"
            if (row + k) % 2 == 0:
                bark = "4A3220"
            beam(Vector3(lx, ly, 0.16), Vector3(lx + 0.02, ly, 0.48), 0.09, bark)
            box(Vector3(lx + 0.02, ly, 0.50), Vector3(0.07, 0.07, 0.04), "8A6840")
    rod(Vector3(0.50, 0.20, 0.16), Vector3(0.50, 0.94, 0.16), 0.022, "3A3A3C", 7)
    beam(Vector3(0.50, 0.90, 0.16), Vector3(0.70, 0.86, 0.34), 0.04, "3A3836")
    rod(Vector3(0.70, 0.86, 0.34), Vector3(0.70, 0.62, 0.36), 0.016, "6E6840", 6)
    cone(Vector3(0.70, 0.34, 0.36), Vector3(0.70, 0.52, 0.36), 0.10, 0.08, "2F4F6A", 8)
    rod(Vector3(0.70, 0.52, 0.36), Vector3(0.70, 0.56, 0.36), 0.055, "8C7A42", 8)
    cone(Vector3(0.78, 0.44, 0.36), Vector3(0.90, 0.50, 0.38), 0.028, 0.016, "2A4660", 7)
    rod(Vector3(0.62, 0.54, 0.36), Vector3(0.62, 0.62, 0.36), 0.014, "6E6840", 6)
    rod(Vector3(0.78, 0.54, 0.36), Vector3(0.78, 0.62, 0.36), 0.014, "6E6840", 6)
    rod(Vector3(0.62, 0.62, 0.36), Vector3(0.78, 0.62, 0.36), 0.014, "8C7A42", 6)
    beam(Vector3(0.62, 0.12, 0.18), Vector3(0.78, 0.13, 0.40), 0.05, "5A3824")
    beam(Vector3(0.64, 0.20, 0.20), Vector3(0.80, 0.18, 0.40), 0.045, "6A4430")
    cone(Vector3(0.70, 0.16, 0.28), Vector3(0.72, 0.16, 0.12), 0.07, 0.03, "6A3A28", 8)
    rod(Vector3(0.72, 0.16, 0.12), Vector3(0.74, 0.16, 0.04), 0.018, "8C7A42", 7)
    box(Vector3(0.60, 0.16, 0.38), Vector3(0.06, 0.08, 0.05), "4A2C1A")
    beam(Vector3(-0.38, 0.18, 0.34), Vector3(-0.22, 0.86, 0.30), 0.028, "3A3A3C")
    rod(Vector3(-0.22, 0.86, 0.30), Vector3(-0.18, 0.92, 0.28), 0.016, "6E6840", 6)
    box(Vector3(0.0, 0.20, -0.08), Vector3(0.36, 0.04, 0.22), "2C2C2E")
