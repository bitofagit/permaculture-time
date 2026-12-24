extends "res://render_3d/joinery.gd"


func build()->void:
    plinth()
    pasture_bits()
    beck()
    farmhouse()
    field_walls()
    hedge()
    thorns()
    willow()
    rushes()


func plinth()->void:
    box(Vector3(0.0, -0.359, 0.0), Vector3(7.10, 0.042, 7.10), "1A1612")
    box(Vector3(0.0, -0.198, 0.0), Vector3(7.00, 0.314, 7.00), "5A3E2C")
    box(Vector3(0.0, -0.024, 0.0), Vector3(7.00, 0.048, 7.00), "7C5C3A")
    for k: int in range(3):
        for i: int in range(4):
            box(Vector3(sx(i) * 3.513, -0.300 + float(k) * 0.085, sz(i) * 3.513), Vector3(6.94 if sz(i) != 0.0 else 0.026, 0.052, 6.94 if sx(i) != 0.0 else 0.026), soil_hex(k))
    for i: int in range(4):
        box(Vector3(sx(i) * 3.522, -0.058, sz(i) * 3.522), Vector3(7.06 if sz(i) != 0.0 else 0.030, 0.024, 7.06 if sx(i) != 0.0 else 0.030), "8E7844" if i % 2 == 0 else "7A6838")


func sx(i: int)->float:
    if i == 2:
        return 1.0
    if i == 3:
        return -1.0
    return 0.0


func sz(i: int)->float:
    if i == 0:
        return 1.0
    if i == 1:
        return -1.0
    return 0.0


func soil_hex(k: int)->String:
    if k == 0:
        return "4A3224"
    if k == 1:
        return "6A4A32"
    return "7A5840"


func pasture_bits()->void:
    for i: int in range(8):
        box(Vector3(-2.6 + float(i % 4) * 1.55, 0.011, -2.2 + float(i / 4) * 2.6 + float(i % 3) * 0.18), Vector3(0.72, 0.022, 0.46), "6E5234" if i % 2 == 0 else "8A6840")
    for i: int in range(5):
        box(Vector3(-1.05 + float(i) * 0.16, 0.012, -0.55 + float(i) * 0.22), Vector3(0.28, 0.024, 0.34), "6A4E30")


func beck()->void:
    for i: int in range(16):
        box(Vector3(-2.15 + sin(float(i) * 0.62) * 1.05 + float(i) * 0.08, 0.016, -3.15 + float(i) * 0.40), Vector3(0.78 + float(i % 4) * 0.16, 0.028, 0.52), beck_hex(i))
    for i: int in range(7):
        box(Vector3(-1.40 + sin(float(i) * 1.10) * 1.30, 0.014, -2.40 + float(i) * 0.72), Vector3(1.15, 0.024, 0.70), "4A7A96" if i % 2 == 0 else "3D6E8A")
    for i: int in range(5):
        box(Vector3(-1.70 + sin(float(i) * 0.9) * 0.85, 0.038, -2.55 + float(i) * 1.05), Vector3(0.16, 0.070, 0.14), "8A8478" if i % 2 == 0 else "6E7A58")


func beck_hex(i: int)->String:
    if i % 3 == 0:
        return "2E5A78"
    if i % 3 == 1:
        return "3D7190"
    return "4A82A0"


func farmhouse()->void:
    box(Vector3(-0.85, 0.51, -1.40), Vector3(1.20, 1.02, 0.86), "CDC7B8")
    box(Vector3(-0.85, 0.10, -1.40), Vector3(1.24, 0.20, 0.90), "6E8050")
    box(Vector3(-1.42, 0.51, -1.80), Vector3(0.10, 1.02, 0.10), "B8B2A4")
    box(Vector3(-0.28, 0.51, -1.80), Vector3(0.10, 1.02, 0.10), "C4BEB0")
    box(Vector3(-1.42, 0.51, -1.00), Vector3(0.10, 1.02, 0.10), "B4AEA0")
    box(Vector3(-0.28, 0.51, -1.00), Vector3(0.10, 1.02, 0.10), "C8C2B4")
    box(Vector3(-0.85, 0.28, -0.955), Vector3(0.22, 0.52, 0.04), "5A3A28")
    box(Vector3(-1.18, 0.62, -0.955), Vector3(0.16, 0.18, 0.04), "3A4A58")
    box(Vector3(-0.52, 0.62, -0.955), Vector3(0.16, 0.18, 0.04), "3A4A58")
    box(Vector3(-0.255, 0.64, -1.40), Vector3(0.04, 0.18, 0.16), "3A4A58")
    box(Vector3(-0.85, 0.92, -0.948), Vector3(1.08, 0.08, 0.05), "7A8A58")
    tri(Vector3(-1.52, 1.04, -0.90), Vector3(-0.18, 1.04, -0.90), Vector3(-0.18, 1.50, -1.40), "8A8680")
    tri(Vector3(-1.52, 1.04, -0.90), Vector3(-0.18, 1.50, -1.40), Vector3(-1.52, 1.50, -1.40), "7A7670")
    tri(Vector3(-1.52, 1.04, -1.90), Vector3(-1.52, 1.50, -1.40), Vector3(-0.18, 1.50, -1.40), "848078")
    tri(Vector3(-1.52, 1.04, -1.90), Vector3(-0.18, 1.50, -1.40), Vector3(-0.18, 1.04, -1.90), "747068")
    tri(Vector3(-1.45, 1.02, -1.83), Vector3(-1.45, 1.02, -0.97), Vector3(-1.45, 1.50, -1.40), "C4BEB0")
    tri(Vector3(-0.25, 1.02, -0.97), Vector3(-0.25, 1.02, -1.83), Vector3(-0.25, 1.50, -1.40), "B8B2A4")
    box(Vector3(-1.22, 1.42, -1.52), Vector3(0.22, 0.52, 0.22), "B8B0A4")
    box(Vector3(-1.22, 1.70, -1.52), Vector3(0.28, 0.06, 0.28), "8A8478")
    box(Vector3(-0.85, 0.08, -0.78), Vector3(0.46, 0.16, 0.28), "A8A294")
    beam(Vector3(-1.12, 0.78, -0.70), Vector3(-0.58, 0.78, -0.70), 0.06, "6E6A62")


func field_walls()->void:
    for i: int in range(10):
        box(Vector3(-3.18, 0.13 + float(i % 3) * 0.012, -2.70 + float(i) * 0.42), Vector3(0.16, 0.26 + float(i % 3) * 0.02, 0.40), wall_hex(i))
        box(Vector3(-3.18, 0.27 + float(i % 3) * 0.012, -2.70 + float(i) * 0.42), Vector3(0.18, 0.05, 0.36), "6A7A48")
    for i: int in range(8):
        box(Vector3(0.55 + float(i) * 0.36, 0.12, 1.55 + sin(float(i) * 0.5) * 0.08), Vector3(0.34, 0.24, 0.15), wall_hex(i + 2))
    for i: int in range(6):
        box(Vector3(2.95, 0.13, -2.40 + float(i) * 0.44), Vector3(0.15, 0.26, 0.42), wall_hex(i + 1))
    box(Vector3(-2.55, 0.16, 0.95), Vector3(0.22, 0.32, 0.18), "A8A294")
    box(Vector3(-2.18, 0.16, 0.95), Vector3(0.22, 0.32, 0.18), "B4AEA0")
    beam(Vector3(-2.55, 0.34, 0.95), Vector3(-2.18, 0.34, 0.95), 0.05, "5A3A28")


func wall_hex(i: int)->String:
    if i % 3 == 0:
        return "C4BEB0"
    if i % 3 == 1:
        return "B0AA9C"
    return "A39E90"


func hedge()->void:
    for i: int in range(12):
        box(Vector3(-3.05 + float(i) * 0.28, 0.20 + float(i % 3) * 0.02, -3.18), Vector3(0.30, 0.40 + float(i % 4) * 0.03, 0.24), hedge_hex(i))
        box(Vector3(-3.05 + float(i) * 0.28, 0.38 + float(i % 3) * 0.02, -3.18), Vector3(0.22, 0.10, 0.18), "3A5530")


func hedge_hex(i: int)->String:
    if i % 3 == 0:
        return "2C4628"
    if i % 3 == 1:
        return "355230"
    return "3E5C34"


func thorns()->void:
    thorn(-2.45, 0.55, 1.12, 0.10)
    thorn(1.85, -2.25, 1.28, -0.08)
    thorn(-2.55, -2.35, 1.05, 0.06)
    thorn(0.95, 1.85, 1.18, -0.12)
    thorn(2.15, -0.55, 0.98, 0.09)


func thorn(x: float, z: float, h: float, lean: float)->void:
    rod(Vector3(x, 0.0, z), Vector3(x + lean, h * 0.72, z + lean * 0.35), 0.038, "4A3424", 6)
    rod(Vector3(x + lean * 0.4, h * 0.42, z), Vector3(x + lean + 0.16, h * 0.78, z - 0.10), 0.022, "3E2C1E", 5)
    cone(Vector3(x + lean, h * 0.58, z), Vector3(x + lean * 1.3, h + 0.16, z + 0.04), 0.20, 0.04, "3D4A28", 6)
    cone(Vector3(x + lean + 0.10, h * 0.70, z - 0.06), Vector3(x + lean + 0.18, h + 0.08, z - 0.12), 0.12, 0.03, "4A5530", 5)


func willow()->void:
    rod(Vector3(2.62, 0.0, 2.48), Vector3(2.58, 0.62, 2.44), 0.078, "6A5340", 6)
    box(Vector3(2.58, 0.68, 2.44), Vector3(0.30, 0.16, 0.28), "5A4634")
    for i: int in range(7):
        rod(Vector3(2.58, 0.70, 2.44), Vector3(2.58 + cos(float(i) * 0.90) * 0.22, 1.18 + float(i % 3) * 0.08, 2.44 + sin(float(i) * 0.90) * 0.22), 0.018, "6A8A38", 5)
        cone(Vector3(2.58 + cos(float(i) * 0.90) * 0.16, 1.02, 2.44 + sin(float(i) * 0.90) * 0.16), Vector3(2.58 + cos(float(i) * 0.90) * 0.28, 1.42 + float(i % 3) * 0.10, 2.44 + sin(float(i) * 0.90) * 0.28), 0.13, 0.03, willow_hex(i), 6)


func willow_hex(i: int)->String:
    if i % 3 == 0:
        return "6FBF4A"
    if i % 3 == 1:
        return "7ED056"
    return "5AAA3C"


func rushes()->void:
    for i: int in range(9):
        rod(Vector3(-2.35 + float(i) * 0.18, 0.0, 1.15 + sin(float(i) * 0.8) * 0.22), Vector3(-2.32 + float(i) * 0.18, 0.42 + float(i % 3) * 0.06, 1.18 + sin(float(i) * 0.8) * 0.22), 0.016, rush_hex(i), 5)
    for i: int in range(8):
        rod(Vector3(0.15 + float(i) * 0.16, 0.0, -0.35 + cos(float(i) * 0.7) * 0.18), Vector3(0.18 + float(i) * 0.16, 0.38 + float(i % 4) * 0.05, -0.32 + cos(float(i) * 0.7) * 0.18), 0.016, rush_hex(i + 1), 5)
    for i: int in range(7):
        rod(Vector3(-0.55 + sin(float(i) * 0.9) * 0.20, 0.0, 2.35 + float(i) * 0.12), Vector3(-0.52 + sin(float(i) * 0.9) * 0.20, 0.40 + float(i % 3) * 0.05, 2.38 + float(i) * 0.12), 0.016, rush_hex(i + 2), 5)


func rush_hex(i: int)->String:
    if i % 3 == 0:
        return "C4A84A"
    if i % 3 == 1:
        return "D4BC62"
    return "B89838"
