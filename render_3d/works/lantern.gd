extends "res://render_3d/joinery.gd"


func build() -> void:
    _footing()
    _stand()
    _lantern()
    _wren()


func _footing() -> void:
    box(Vector3(0.012, 0.046, -0.008), Vector3(0.58, 0.092, 0.42), "5C3A22")
    box(Vector3(-0.018, 0.098, 0.014), Vector3(0.50, 0.038, 0.36), "6B4423")
    box(Vector3(0.04, 0.028, 0.02), Vector3(0.46, 0.04, 0.32), "4A2E18")
    box(Vector3(0.19, 0.032, 0.155), Vector3(0.12, 0.064, 0.10), "8A8478")
    box(Vector3(-0.205, 0.030, -0.148), Vector3(0.11, 0.058, 0.092), "7A7568")
    box(Vector3(-0.16, 0.026, 0.16), Vector3(0.09, 0.05, 0.08), "9A9488")
    box(Vector3(0.145, 0.124, 0.102), Vector3(0.10, 0.028, 0.08), "4A6B32")
    box(Vector3(-0.118, 0.122, -0.078), Vector3(0.092, 0.026, 0.072), "5C7A3A")
    box(Vector3(0.022, 0.123, -0.138), Vector3(0.084, 0.024, 0.062), "3D5A28")
    box(Vector3(-0.04, 0.121, 0.13), Vector3(0.07, 0.022, 0.055), "4A6B32")
    _toadstool(-0.162, 0.118, 0.092, 0.050, "E8DCC8", "8B3A2A")
    _toadstool(0.188, -0.102, 0.074, 0.042, "F0E6D0", "A3442C")
    _toadstool(-0.038, -0.142, 0.108, 0.054, "E4D4B8", "6B2A22")


func _toadstool(px: float, pz: float, h: float, cap_r: float, stem_hex: String, cap_hex: String) -> void:
    var base_y: float = 0.116
    cone(Vector3(px, base_y, pz), Vector3(px + 0.01, base_y + h, pz - 0.008), 0.020, 0.016, stem_hex, 6)
    cone(Vector3(px + 0.01, base_y + h - 0.014, pz - 0.008), Vector3(px + 0.004, base_y + h + 0.040, pz - 0.004), cap_r, 0.016, cap_hex, 7)
    cone(Vector3(px + 0.004, base_y + h + 0.028, pz - 0.004), Vector3(px + 0.002, base_y + h + 0.050, pz - 0.002), cap_r * 0.38, 0.012, "C45C3A", 6)


func _stand() -> void:
    _leg(-1.0, 0.016)
    _leg(1.0, -0.011)
    beam(Vector3(-0.168, 1.12, 0.0), Vector3(0.172, 1.118, 0.012), 0.028, "3A3836")
    beam(Vector3(-0.23, 0.43, 0.012), Vector3(0.236, 0.412, -0.01), 0.024, "2A2A2C")
    box(Vector3(-0.16, 0.128, 0.0), Vector3(0.072, 0.032, 0.072), "4A4540")
    box(Vector3(0.162, 0.128, 0.004), Vector3(0.070, 0.030, 0.070), "3A3836")
    box(Vector3(0.0, 1.148, 0.0), Vector3(0.10, 0.024, 0.08), "2F6A52")
    rod(Vector3(-0.168, 1.12, 0.0), Vector3(-0.205, 1.205, 0.028), 0.014, "8A7340", 6)
    rod(Vector3(0.172, 1.118, 0.012), Vector3(0.214, 1.192, -0.022), 0.014, "6B7A48", 6)
    rod(Vector3(-0.16, 0.14, 0.0), Vector3(-0.16, 0.22, 0.0), 0.018, "2C2A28", 6)
    rod(Vector3(0.16, 0.14, 0.0), Vector3(0.16, 0.22, 0.0), 0.018, "3A3836", 6)


func _leg(side: float, lean: float) -> void:
    var prev: Vector3 = Vector3(side * 0.16, 0.20, 0.0)
    for i: int in range(1, 10):
        var t: float = float(i) / 9.0
        var bulge: float = sin(t * PI) * (0.214 + lean)
        var x: float = side * (0.16 + bulge)
        var y: float = 0.20 + t * 0.92
        var z: float = lean * sin(t * PI) * 0.85
        var nxt: Vector3 = Vector3(x, y, z)
        var hex: String = "2C2A28"
        if i % 2 == 0:
            hex = "3A3836"
        if i % 3 == 0:
            hex = "4A4540"
        rod(prev, nxt, 0.017, hex, 6)
        prev = nxt


func _lantern() -> void:
    var hw: float = 0.126
    var y0: float = 1.198
    var y1: float = 1.498
    var inset: float = 0.102
    box(Vector3(0.0, 1.176, 0.0), Vector3(0.286, 0.032, 0.286), "3A3836")
    box(Vector3(0.0, 1.154, 0.0), Vector3(0.242, 0.026, 0.242), "8A7340")
    box(Vector3(0.0, 1.512, 0.0), Vector3(0.268, 0.024, 0.268), "2C2A28")
    for i: int in range(4):
        var sx: float = 1.0 if i % 2 == 0 else -1.0
        var sz: float = 1.0 if i < 2 else -1.0
        rod(Vector3(sx * hw, y0, sz * hw), Vector3(sx * hw, y1, sz * hw), 0.014, "2C2A28", 6)
    for k: int in range(2):
        var yy: float = y0 if k == 0 else y1
        var hex: String = "3A3836" if k == 0 else "2A2A2C"
        beam(Vector3(-hw, yy, hw), Vector3(hw, yy, hw), 0.022, hex)
        beam(Vector3(-hw, yy, -hw), Vector3(hw, yy, -hw), 0.022, hex)
        beam(Vector3(hw, yy, -hw), Vector3(hw, yy, hw), 0.022, hex)
        beam(Vector3(-hw, yy, -hw), Vector3(-hw, yy, hw), 0.022, hex)
    _pane(-inset, inset, inset, inset, y0 + 0.02, y1 - 0.02, "C9A227", "D4B44A")
    _pane(inset, inset, inset, -inset, y0 + 0.02, y1 - 0.02, "B8922A", "C4A03A")
    _pane(inset, -inset, -inset, -inset, y0 + 0.02, y1 - 0.02, "E0C060", "C9A227")
    _pane(-inset, -inset, -inset, inset, y0 + 0.02, y1 - 0.02, "D4B44A", "B8922A")
    var peak: Vector3 = Vector3(0.0, 1.658, 0.0)
    var eave: float = 0.156
    var yr: float = 1.528
    tri(Vector3(-eave, yr, eave), Vector3(eave, yr, eave), peak, "4A4540")
    tri(Vector3(eave, yr, eave), Vector3(eave, yr, -eave), peak, "3A3836")
    tri(Vector3(eave, yr, -eave), Vector3(-eave, yr, -eave), peak, "2C2A28")
    tri(Vector3(-eave, yr, -eave), Vector3(-eave, yr, eave), peak, "4A4038")
    cone(peak, Vector3(0.004, 1.698, 0.002), 0.030, 0.014, "8A7340", 6)
    box(Vector3(0.0, 1.34, 0.128), Vector3(0.036, 0.05, 0.022), "9A8450")
    rod(Vector3(0.0, 1.34, 0.138), Vector3(0.0, 1.34, 0.156), 0.012, "6B7A48", 5)


func _pane(ax: float, az: float, bx: float, bz: float, y0: float, y1: float, hex_a: String, hex_b: String) -> void:
    tri(Vector3(ax, y0, az), Vector3(bx, y0, bz), Vector3(bx, y1, bz), hex_a)
    tri(Vector3(ax, y0, az), Vector3(bx, y1, bz), Vector3(ax, y1, az), hex_b)


func _wren() -> void:
    rod(Vector3(-0.016, 1.698, 0.012), Vector3(-0.014, 1.742, 0.014), 0.011, "6B4A2A", 5)
    rod(Vector3(0.018, 1.698, 0.008), Vector3(0.020, 1.740, 0.010), 0.011, "6B4A2A", 5)
    cone(Vector3(-0.006, 1.748, -0.052), Vector3(0.018, 1.762, 0.042), 0.040, 0.032, "8C6239", 7)
    cone(Vector3(0.016, 1.764, 0.038), Vector3(0.022, 1.778, 0.080), 0.030, 0.024, "A07848", 6)
    cone(Vector3(0.022, 1.776, 0.078), Vector3(0.024, 1.772, 0.112), 0.014, 0.010, "C4A060", 5)
    cone(Vector3(-0.004, 1.752, -0.050), Vector3(-0.002, 1.800, -0.092), 0.024, 0.012, "6B4A2A", 6)
    box(Vector3(-0.032, 1.756, 0.002), Vector3(0.052, 0.024, 0.072), "7A5530")
    box(Vector3(0.046, 1.758, 0.006), Vector3(0.042, 0.022, 0.066), "6B4A2A")
    box(Vector3(0.010, 1.742, 0.018), Vector3(0.046, 0.022, 0.040), "C4A882")
