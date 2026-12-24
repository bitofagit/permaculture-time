extends "res://render_3d/joinery.gd"

func build()->void:
    build_body()
    build_head()
    build_front()
    build_hind()
    build_mottle()

func build_body() -> void:
    cone(Vector3(0.0, 0.058, -0.168), Vector3(0.0, 0.082, -0.062), 0.064, 0.096, "4A582E", 8)
    cone(Vector3(0.0, 0.082, -0.062), Vector3(0.0, 0.092, 0.028), 0.096, 0.09, "5C6A38", 8)
    cone(Vector3(0.0, 0.092, 0.028), Vector3(0.0, 0.076, 0.098), 0.09, 0.06, "667444", 8)
    box(Vector3(0.0, 0.122, -0.028), Vector3(0.136, 0.058, 0.168), "6C7846")
    box(Vector3(0.014, 0.136, -0.052), Vector3(0.094, 0.044, 0.112), "78844E")
    box(Vector3(-0.02, 0.13, 0.008), Vector3(0.086, 0.04, 0.096), "5A6836")
    box(Vector3(0.006, 0.142, -0.018), Vector3(0.07, 0.028, 0.08), "849056")
    cone(Vector3(0.0, 0.04, -0.05), Vector3(0.0, 0.044, 0.078), 0.074, 0.058, "C4B888", 8)
    box(Vector3(0.0, 0.03, -0.018), Vector3(0.124, 0.028, 0.188), "B8AC80")
    box(Vector3(-0.048, 0.07, -0.04), Vector3(0.036, 0.05, 0.12), "546232")
    box(Vector3(0.05, 0.068, -0.036), Vector3(0.034, 0.048, 0.116), "5A6836")
    box(Vector3(0.018, 0.148, -0.07), Vector3(0.032, 0.02, 0.03), "4A6B3C")

func build_head() -> void:
    cone(Vector3(0.0, 0.08, 0.088), Vector3(0.002, 0.072, 0.158), 0.064, 0.05, "6A7848", 8)
    cone(Vector3(0.002, 0.072, 0.158), Vector3(0.006, 0.06, 0.198), 0.05, 0.03, "748250", 8)
    box(Vector3(0.002, 0.05, 0.128), Vector3(0.094, 0.034, 0.074), "E6D8B4")
    box(Vector3(0.004, 0.044, 0.162), Vector3(0.058, 0.028, 0.044), "F0E4C4")
    beam(Vector3(-0.022, 0.058, 0.19), Vector3(0.026, 0.056, 0.192), 0.02, "C8B890")
    box(Vector3(-0.016, 0.068, 0.186), Vector3(0.02, 0.02, 0.02), "3A3424")
    box(Vector3(0.02, 0.067, 0.188), Vector3(0.02, 0.02, 0.02), "3A3424")
    build_eyes()
    build_stripes()

func build_eyes() -> void:
    var side: float = -1.0
    for i: int in range(2):
        var lift: float = 0.005 if i == 0 else 0.0
        var sx: float = side
        cone(Vector3(sx * 0.05, 0.11 + lift, 0.11), Vector3(sx * 0.054, 0.138 + lift, 0.114), 0.03, 0.024, "E0BC58", 8)
        cone(Vector3(sx * 0.052, 0.124 + lift, 0.112), Vector3(sx * 0.056, 0.142 + lift, 0.116), 0.02, 0.016, "F0D070", 8)
        rod(Vector3(sx * 0.052, 0.12 + lift, 0.102), Vector3(sx * 0.058, 0.132 + lift, 0.124), 0.012, "1A160E", 7)
        box(Vector3(sx * 0.05, 0.102 + lift, 0.102), Vector3(0.042, 0.024, 0.04), "5C6A38")
        side = 1.0

func build_stripes() -> void:
    beam(Vector3(-0.03, 0.08, 0.182), Vector3(-0.058, 0.094, 0.072), 0.022, "2C2818")
    beam(Vector3(0.032, 0.078, 0.18), Vector3(0.06, 0.092, 0.058), 0.022, "322C1C")
    beam(Vector3(-0.058, 0.094, 0.072), Vector3(-0.066, 0.084, 0.008), 0.02, "2A2618")
    beam(Vector3(0.06, 0.092, 0.058), Vector3(0.064, 0.082, -0.008), 0.02, "302A1A")
    box(Vector3(-0.062, 0.086, 0.04), Vector3(0.024, 0.02, 0.036), "3A3220")
    box(Vector3(0.064, 0.084, 0.028), Vector3(0.024, 0.02, 0.034), "342C1C")

func build_front() -> void:
    var side: float = -1.0
    for i: int in range(2):
        var zoff: float = 0.008 if i == 1 else 0.0
        var sx: float = side
        beam(Vector3(sx * 0.052, 0.056, 0.092), Vector3(sx * 0.066, 0.03, 0.124 + zoff), 0.03, "556434")
        beam(Vector3(sx * 0.066, 0.03, 0.124 + zoff), Vector3(sx * 0.06, 0.016, 0.158 + zoff), 0.026, "5E6E3A")
        box(Vector3(sx * 0.06, 0.016, 0.162 + zoff), Vector3(0.046, 0.022, 0.036), "627240")
        build_front_toes(sx, zoff)
        side = 1.0

func build_front_toes(sx: float, zoff: float) -> void:
    for t: int in range(4):
        var ft: float = float(t)
        var ox: float = (ft - 1.5) * 0.02
        var reach: float = 0.196 + zoff - absf(ft - 1.5) * 0.006
        beam(Vector3(sx * 0.06 + ox * sx, 0.014, 0.164 + zoff), Vector3(sx * 0.064 + ox * sx * 1.12, 0.012, reach), 0.02, "6C7A42")
        box(Vector3(sx * 0.064 + ox * sx * 1.12, 0.012, reach), Vector3(0.022, 0.02, 0.022), "748448")

func build_hind() -> void:
    build_hind_leg(-1.0, 0.0)
    build_hind_leg(1.0, 0.014)

func build_hind_leg(sx: float, zoff: float) -> void:
    beam(Vector3(sx * 0.068, 0.058, -0.086), Vector3(sx * 0.152, 0.05, -0.128 + zoff), 0.046, "4A582E")
    box(Vector3(sx * 0.118, 0.056, -0.108 + zoff), Vector3(0.07, 0.048, 0.078), "526032")
    beam(Vector3(sx * 0.152, 0.05, -0.128 + zoff), Vector3(sx * 0.142, 0.032, -0.018 + zoff), 0.036, "566434")
    box(Vector3(sx * 0.146, 0.04, -0.07 + zoff), Vector3(0.05, 0.036, 0.07), "5C6A38")
    beam(Vector3(sx * 0.142, 0.032, -0.018 + zoff), Vector3(sx * 0.122, 0.018, 0.072 + zoff), 0.03, "5E6E3A")
    build_hind_foot(sx, zoff)

func build_hind_foot(sx: float, zoff: float) -> void:
    var heel: Vector3 = Vector3(sx * 0.12, 0.016, 0.068 + zoff)
    box(heel, Vector3(0.054, 0.024, 0.048), "5A6836")
    var prev: Vector3 = Vector3(sx * 0.086, 0.014, 0.1 + zoff)
    for t: int in range(5):
        var ft: float = float(t)
        var spread: float = (ft - 2.0) * 0.03
        var tip_z: float = 0.156 + zoff - absf(ft - 2.0) * 0.01
        var tip: Vector3 = Vector3(sx * 0.124 + spread * sx, 0.012, tip_z)
        beam(heel, tip, 0.02, "6A7840")
        box(tip, Vector3(0.022, 0.02, 0.022), "748448")
        if t > 0:
            tri(heel + Vector3(0.0, 0.006, 0.0), prev, tip, "7C8A52")
            tri(heel + Vector3(0.0, -0.002, 0.0), prev, tip, "6E7C46")
        prev = tip

func build_mottle() -> void:
    for i: int in range(14):
        var fi: float = float(i)
        var px: float = sin(fi * 1.73) * 0.048
        var pz: float = -0.12 + fi * 0.015
        var py: float = 0.134 + cos(fi * 1.27) * 0.01
        var hex: String = "3E4A28"
        if i % 4 == 0:
            hex = "7C7848"
        elif i % 4 == 1:
            hex = "4A3C24"
        elif i % 4 == 2:
            hex = "6A5A32"
        box(Vector3(px, py, pz), Vector3(0.03, 0.02, 0.028), hex)
    for j: int in range(8):
        var fj: float = float(j)
        var fx: float = -0.07 + fj * 0.02
        var fz: float = -0.09 + sin(fj * 1.4) * 0.05
        var side_hex: String = "3A4626" if j % 2 == 0 else "6E6440"
        box(Vector3(fx, 0.09, fz), Vector3(0.026, 0.022, 0.03), side_hex)
    box(Vector3(-0.03, 0.1, 0.12), Vector3(0.028, 0.02, 0.026), "4A3C24")
    box(Vector3(0.028, 0.098, 0.126), Vector3(0.026, 0.02, 0.024), "3E4A28")
    box(Vector3(0.0, 0.086, 0.15), Vector3(0.03, 0.02, 0.024), "5A4A2C")
