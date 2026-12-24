extends "res://render_3d/joinery.gd"

func side_axis(dir: Vector3) -> Vector3:
    var side: Vector3 = dir.cross(Vector3.UP)
    if side.length() < 0.02:
        side = dir.cross(Vector3.RIGHT)
    return side.normalized()

func feather(base: Vector3, tip: Vector3, wide: float, vane: String, quill: String) -> void:
    var dir: Vector3 = (tip - base).normalized()
    var side: Vector3 = side_axis(dir) * wide
    var mid: Vector3 = base.lerp(tip, 0.42)
    var lift: Vector3 = side.cross(dir).normalized() * (wide * 0.28)
    tri(base + lift * 0.2, mid + side, tip, vane)
    tri(base + lift * 0.2, tip, mid - side, vane)
    tri(base - lift * 0.15, mid + side * 0.82, tip, vane)
    tri(base - lift * 0.15, tip, mid - side * 0.82, vane)
    beam(base, tip, 0.02, quill)

func speck(at: Vector3, size: Vector3, hex: String) -> void:
    box(at, size, hex)

func build() -> void:
    cone(Vector3(0.004, 0.268, -0.188), Vector3(-0.006, 0.286, -0.072), 0.068, 0.124, "7A4228", 8)
    cone(Vector3(-0.006, 0.284, -0.082), Vector3(0.008, 0.296, 0.048), 0.128, 0.144, "A35A32", 8)
    cone(Vector3(0.008, 0.294, 0.036), Vector3(-0.004, 0.326, 0.142), 0.132, 0.082, "B86A3A", 8)
    cone(Vector3(-0.004, 0.318, 0.112), Vector3(0.002, 0.352, 0.168), 0.064, 0.044, "C47A45", 7)
    cone(Vector3(0.01, 0.242, -0.102), Vector3(-0.012, 0.252, 0.098), 0.086, 0.102, "C9844E", 8)
    cone(Vector3(-0.008, 0.232, -0.048), Vector3(0.01, 0.238, 0.072), 0.074, 0.08, "D4925A", 7)
    cone(Vector3(0.006, 0.336, -0.052), Vector3(-0.01, 0.354, 0.062), 0.092, 0.086, "9A5230", 8)
    cone(Vector3(-0.012, 0.322, -0.148), Vector3(0.01, 0.308, -0.038), 0.052, 0.094, "6B3A22", 7)
    cone(Vector3(0.014, 0.308, -0.028), Vector3(-0.006, 0.318, 0.088), 0.108, 0.096, "A86238", 8)
    cone(Vector3(-0.055, 0.206, 0.0), Vector3(-0.055, 0.232, 0.0), 0.03, 0.024, "5A341C", 6)
    cone(Vector3(0.055, 0.206, 0.0), Vector3(0.055, 0.232, 0.0), 0.03, 0.024, "5A341C", 6)
    cone(Vector3(0.0, 0.338, 0.142), Vector3(0.0, 0.358, 0.162), 0.04, 0.034, "8A4A2C", 6)
    cone(Vector3(-0.092, 0.292, -0.02), Vector3(-0.108, 0.278, -0.108), 0.046, 0.028, "7A4228", 7)
    cone(Vector3(0.096, 0.294, -0.016), Vector3(0.112, 0.276, -0.102), 0.048, 0.03, "8B4E2A", 7)
    for w: int in range(2):
        var sx: float = -1.0 if w == 0 else 1.0
        var ox: float = 0.008 if w == 0 else -0.005
        var oy: float = 0.006 if w == 0 else 0.0
        for f: int in range(7):
            var t: float = float(f) / 6.0
            var root: Vector3 = Vector3(sx * (0.074 + ox), 0.308 - t * 0.02 + oy, 0.058 - t * 0.03)
            var tip: Vector3 = Vector3(sx * (0.122 + t * 0.014 + ox * 0.4), 0.262 - t * 0.024 + oy, -0.102 - t * 0.02)
            var vane: String = "8B4E2A"
            if f % 3 == 0:
                vane = "6B3A22"
            elif f % 3 == 1:
                vane = "9A5230"
            if f > 4:
                vane = "5C321E"
            feather(root, tip, 0.03 - t * 0.005, vane, "4A2C1A")
        var cover_a: Vector3 = Vector3(sx * (0.07 + ox), 0.318 + oy, 0.04)
        var cover_b: Vector3 = Vector3(sx * (0.118 + ox), 0.292 + oy, -0.07)
        feather(cover_a, cover_b, 0.034, "A35A32", "5A341C")
        var covert_c: Vector3 = Vector3(sx * (0.078 + ox), 0.328 + oy, 0.01)
        var covert_d: Vector3 = Vector3(sx * (0.11 + ox), 0.304 + oy, -0.088)
        feather(covert_c, covert_d, 0.028, "B86A3A", "6B3A22")
    for f: int in range(9):
        var u: float = float(f) - 4.0
        var lean: float = 0.006 if f == 2 else 0.0
        var root: Vector3 = Vector3(u * 0.011 + lean, 0.302, -0.178)
        var tip: Vector3 = Vector3(u * 0.03 + lean, 0.408 - absf(u) * 0.01, -0.262 + absf(u) * 0.014)
        var vane: String = "3D2A1C"
        if f % 2 == 0:
            vane = "4A3220"
        if f == 4:
            vane = "2E3A28"
        feather(root, tip, 0.026, vane, "2A1C12")
    for f: int in range(5):
        var u: float = float(f) - 2.0
        var root: Vector3 = Vector3(u * 0.014, 0.292, -0.168)
        var tip: Vector3 = Vector3(u * 0.022, 0.368 - absf(u) * 0.008, -0.228)
        feather(root, tip, 0.024, "5C3A22", "3A2418")
    speck(Vector3(-0.062, 0.318, 0.028), Vector3(0.024, 0.02, 0.022), "E0B07A")
    speck(Vector3(0.048, 0.326, -0.018), Vector3(0.022, 0.02, 0.026), "C9A06A")
    speck(Vector3(-0.028, 0.342, -0.062), Vector3(0.02, 0.02, 0.024), "5C3A22")
    speck(Vector3(0.07, 0.3, 0.052), Vector3(0.026, 0.02, 0.02), "D4B07A")
    speck(Vector3(-0.074, 0.288, -0.048), Vector3(0.022, 0.02, 0.024), "4A2C1A")
    speck(Vector3(0.022, 0.268, 0.078), Vector3(0.024, 0.02, 0.022), "E8C090")
    speck(Vector3(-0.018, 0.258, -0.012), Vector3(0.02, 0.02, 0.026), "C4A070")
    speck(Vector3(0.054, 0.274, -0.088), Vector3(0.022, 0.02, 0.02), "6B3F24")
    speck(Vector3(-0.04, 0.334, 0.07), Vector3(0.02, 0.02, 0.022), "F0D0A0")
    speck(Vector3(0.036, 0.348, 0.012), Vector3(0.024, 0.02, 0.02), "7A4A28")
    speck(Vector3(-0.086, 0.27, 0.018), Vector3(0.022, 0.02, 0.024), "B88850")
    speck(Vector3(0.08, 0.262, -0.03), Vector3(0.02, 0.02, 0.022), "3D2914")
    speck(Vector3(0.008, 0.312, 0.108), Vector3(0.022, 0.02, 0.02), "E0B888")
    speck(Vector3(-0.05, 0.3, -0.12), Vector3(0.024, 0.02, 0.02), "C9A06A")
    speck(Vector3(0.018, 0.29, -0.142), Vector3(0.02, 0.02, 0.024), "5A341C")
    speck(Vector3(-0.012, 0.246, 0.04), Vector3(0.026, 0.02, 0.022), "D8B080")
    for h: int in range(6):
        var a: float = float(h) / 5.0
        var hx: float = (a - 0.5) * 0.07
        var root: Vector3 = Vector3(hx, 0.338, 0.128)
        var tip: Vector3 = Vector3(hx * 1.15, 0.362 - absf(a - 0.5) * 0.02, 0.168)
        feather(root, tip, 0.022, "C47A45" if h % 2 == 0 else "B86A3A", "8A4A2C")
    cone(Vector3(0.0, 0.3, -0.198), Vector3(0.004, 0.318, -0.228), 0.048, 0.03, "5C321E", 7)
    cone(Vector3(-0.02, 0.286, 0.15), Vector3(0.016, 0.3, 0.176), 0.05, 0.028, "C9844E", 7)
