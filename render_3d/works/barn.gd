extends "res://render_3d/joinery.gd"

func grit(i: int) -> String:
    var pal: Array[String] = ["8B7C69", "9A8A76", "746656", "A39480", "6C6052", "857666", "7F7161"]
    return pal[posmod(i, 7)]

func mossy(i: int) -> String:
    var pal: Array[String] = ["5A6840", "4E5C38", "667448", "3F4E30"]
    return pal[posmod(i, 4)]

func slate(i: int) -> String:
    var pal: Array[String] = ["6E6A64", "7C7870", "5C5854", "868078", "64605A", "736E68"]
    return pal[posmod(i, 6)]

func leaf(i: int) -> String:
    var pal: Array[String] = ["2A4530", "243C2A", "315038", "1E3426", "2C4A34", "35543A"]
    return pal[posmod(i, 6)]

func rim_pt(hub: Vector3, radius: float, ang: float, tilt: float) -> Vector3:
    var ly: float = sin(ang) * radius
    return Vector3(hub.x + cos(ang) * radius, hub.y + ly * cos(tilt), hub.z + ly * sin(tilt))

func build() -> void:
    var ox: float = 2.40
    var oz: float = 1.75
    var th: float = 0.46
    var eave: float = 2.38
    var apex: float = 4.60
    var door_l: float = -0.70
    var door_r: float = 0.50
    var door_t: float = 1.98
    box(Vector3(0.0, 0.06, 0.0), Vector3(5.04, 0.12, 3.74), "6A5E50")
    box(Vector3(0.0, 0.09, 0.0), Vector3(3.86, 0.10, 2.48), "2A241C")
    var hs: Array[float] = [0.26, 0.22, 0.28, 0.24, 0.27, 0.23, 0.25, 0.29, 0.22]
    var y: float = 0.12
    var c: int = 0
    while c < 9:
        var h: float = hs[c]
        var cy: float = y + h * 0.5
        box(Vector3(-ox + th * 0.5, cy, 0.0), Vector3(th, h, oz * 2.0), grit(c))
        box(Vector3(ox - th * 0.5, cy, 0.0), Vector3(th, h, oz * 2.0), grit(c + 2))
        box(Vector3(0.0, cy, -oz + th * 0.5), Vector3((ox - th) * 2.0, h, th), grit(c + 1))
        var inner_w: float = (ox - th) * 2.0
        if y >= door_t:
            box(Vector3(0.0, cy, oz - th * 0.5), Vector3(inner_w, h, th), grit(c + 3))
        else:
            var left_w: float = door_l - (-ox + th)
            var right_w: float = (ox - th) - door_r
            box(Vector3(-ox + th + left_w * 0.5, cy, oz - th * 0.5), Vector3(left_w, h, th), grit(c))
            box(Vector3(door_r + right_w * 0.5, cy, oz - th * 0.5), Vector3(right_w, h, th), grit(c + 4))
            if y + h > door_t:
                box(Vector3((door_l + door_r) * 0.5, (door_t + y + h) * 0.5, oz - th * 0.5), Vector3(door_r - door_l, y + h - door_t, th), grit(c + 1))
        var k: int = 0
        while k < 5:
            var sx: float = -1.92 + float(k) * 0.92 + 0.05 * float((c + k) % 2)
            var sw: float = 0.58 + 0.07 * float((c + k) % 3)
            var pr: float = 0.042
            var over_door: bool = y < door_t and sx + sw * 0.5 > door_l - 0.04 and sx - sw * 0.5 < door_r + 0.04
            if not over_door:
                box(Vector3(sx, cy, oz + pr * 0.5), Vector3(sw, h * 0.80, pr), grit(c + k + 1))
            box(Vector3(sx * 0.90, cy, -oz - pr * 0.5), Vector3(sw * 0.92, h * 0.78, pr), grit(c + k + 3))
            k += 1
        k = 0
        while k < 3:
            var sz: float = -1.12 + float(k) * 0.92 + 0.04 * float((c + k) % 2)
            box(Vector3(-ox - 0.021, cy, sz), Vector3(0.042, h * 0.82, 0.56), grit(c + k + 2))
            box(Vector3(ox + 0.021, cy, sz + 0.05), Vector3(0.042, h * 0.80, 0.52), grit(c + k + 5))
            k += 1
        y += h
        c += 1
    box(Vector3(-ox - 0.05, 1.34, -0.38), Vector3(0.64, 0.17, 0.24), "9C8E7A")
    box(Vector3(ox + 0.05, 1.70, 0.52), Vector3(0.64, 0.18, 0.22), "8A7C68")
    box(Vector3(-1.55, 0.28, oz + 0.03), Vector3(0.86, 0.18, 0.08), mossy(1))
    box(Vector3(1.72, 0.26, -oz - 0.03), Vector3(0.74, 0.16, 0.08), mossy(2))
    box(Vector3(-ox - 0.03, 0.30, 0.95), Vector3(0.08, 0.20, 0.62), mossy(0))
    var gy: float = eave
    var g: int = 0
    while g < 8:
        var gh: float = 0.26 if g < 7 else 0.16
        if gy + gh > apex - 0.08:
            gh = apex - 0.08 - gy
        var gcy: float = gy + gh * 0.5
        var half: float = ox * (apex - gcy) / (apex - eave)
        if half < 0.18:
            half = 0.18
        var hole: bool = gcy > 2.70 and gcy < 3.70
        if hole:
            var hw: float = 0.46
            var lw: float = half - hw
            if lw > 0.12:
                box(Vector3(-hw - lw * 0.5, gcy, oz - th * 0.5), Vector3(lw, gh, th), grit(g + 2))
                box(Vector3(hw + lw * 0.5, gcy, oz - th * 0.5), Vector3(lw, gh, th), grit(g + 4))
                box(Vector3(-hw - lw * 0.5, gcy, -oz + th * 0.5), Vector3(lw, gh, th), grit(g + 1))
                box(Vector3(hw + lw * 0.5, gcy, -oz + th * 0.5), Vector3(lw, gh, th), grit(g + 3))
        else:
            box(Vector3(0.0, gcy, oz - th * 0.5), Vector3(half * 2.0, gh, th), grit(g + 2))
            box(Vector3(0.0, gcy, -oz + th * 0.5), Vector3(half * 2.0, gh, th), grit(g + 5))
        gy += gh
        g += 1
    var a: int = 0
    while a < 7:
        var ang: float = PI * float(a) / 6.0
        var ax: float = cos(ang) * 0.50
        var ay: float = 3.28 + sin(ang) * 0.42
        box(Vector3(ax, ay, oz - th * 0.5), Vector3(0.18, 0.16, th + 0.04), grit(a + 1))
        a += 1
    box(Vector3(0.02, 3.18, oz - th - 0.04), Vector3(0.84, 0.92, 0.10), "1A1612")
    box(Vector3(-0.08, 3.22, -oz + th + 0.02), Vector3(0.28, 0.26, 0.12), "1C1814")
    box(Vector3((door_l + door_r) * 0.5, 1.02, oz - th - 0.05), Vector3(1.16, 1.88, 0.10), "16120E")
    box(Vector3((door_l + door_r) * 0.5, 0.05, oz + 0.08), Vector3(1.28, 0.10, 0.28), "7A6C5C")
    var p: int = 0
    while p < 6:
        var px: float = door_l + 0.12 + float(p) * 0.19
        box(Vector3(px, 1.48, oz + 0.03), Vector3(0.17, 0.92, 0.05), leaf(p))
        box(Vector3(px + 0.01, 0.56, oz + 0.035), Vector3(0.17, 0.88, 0.05), leaf(p + 2))
        p += 1
    box(Vector3((door_l + door_r) * 0.5, 1.02, oz + 0.055), Vector3(1.14, 0.08, 0.04), "3A2A1C")
    box(Vector3(door_l + 0.08, 1.46, oz + 0.06), Vector3(0.08, 0.22, 0.03), "3A3834")
    box(Vector3(door_l + 0.08, 0.58, oz + 0.06), Vector3(0.08, 0.22, 0.03), "3A3834")
    box(Vector3(door_r - 0.10, 1.08, oz + 0.07), Vector3(0.10, 0.06, 0.04), "A08048")
    cone(Vector3(door_r + 0.42, 0.04, oz + 0.28), Vector3(door_r + 0.42, 0.28, oz + 0.28), 0.11, 0.13, "C4B89A", 8)
    rod(Vector3(door_r + 0.42, 0.26, oz + 0.28), Vector3(door_r + 0.42, 0.30, oz + 0.28), 0.135, "3A5A62", 8)
    var r: int = 0
    while r < 8:
        var t0: float = float(r) / 8.0
        var t1: float = float(r + 1) / 8.0
        var tm: float = (t0 + t1) * 0.5
        var run: float = 2.62
        var drop: float = apex - 0.10 - (eave - 0.18)
        var y_m: float = apex - 0.06 - tm * drop
        var x_m: float = 0.10 + tm * run
        var thick: float = 0.08
        var span_z: float = oz * 2.0 + 0.28
        var f: int = 0
        while f < 3:
            var fz: float = -oz - 0.08 + (float(f) + 0.5) * (span_z / 3.0)
            var fw: float = span_z / 3.0 - 0.03
            var lift: float = 0.012 * float((r + f) % 2)
            box(Vector3(-x_m, y_m + lift, fz), Vector3(run / 8.0 + 0.06, thick, fw), slate(r + f))
            box(Vector3(x_m, y_m + lift, fz + 0.02), Vector3(run / 8.0 + 0.06, thick, fw), slate(r + f + 2))
            f += 1
        r += 1
    beam(Vector3(0.0, apex - 0.02, -oz - 0.16), Vector3(0.0, apex - 0.02, oz + 0.16), 0.14, "5C5854")
    beam(Vector3(-ox - 0.08, eave - 0.10, oz + 0.10), Vector3(-0.06, apex + 0.02, oz + 0.10), 0.12, "7A7064")
    beam(Vector3(ox + 0.08, eave - 0.10, oz + 0.10), Vector3(0.06, apex + 0.02, oz + 0.10), 0.12, "746A5E")
    beam(Vector3(-ox - 0.08, eave - 0.10, -oz - 0.10), Vector3(-0.06, apex + 0.02, -oz - 0.10), 0.12, "7A7064")
    beam(Vector3(ox + 0.08, eave - 0.10, -oz - 0.10), Vector3(0.06, apex + 0.02, -oz - 0.10), 0.12, "746A5E")
    tri(Vector3(-ox + 0.04, eave - 0.02, -oz + 0.08), Vector3(ox - 0.04, eave - 0.02, -oz + 0.08), Vector3(0.0, apex - 0.16, 0.0), "3A3228")
    tri(Vector3(-ox + 0.04, eave - 0.02, oz - 0.08), Vector3(0.0, apex - 0.16, 0.0), Vector3(ox - 0.04, eave - 0.02, oz - 0.08), "3A3228")
    var tilt: float = -0.32
    var wr: float = 0.56
    var hub: Vector3 = Vector3(1.28, wr * cos(tilt), 1.96)
    var s: int = 0
    while s < 8:
        var sa: float = TAU * float(s) / 8.0
        beam(hub, rim_pt(hub, wr - 0.05, sa, tilt), 0.045, "5C3A24")
        s += 1
    s = 0
    while s < 12:
        var a0: float = TAU * float(s) / 12.0
        var a1: float = TAU * float(s + 1) / 12.0
        rod(rim_pt(hub, wr - 0.03, a0, tilt), rim_pt(hub, wr - 0.03, a1, tilt), 0.034, "4A2E1C", 6)
        rod(rim_pt(hub, wr + 0.01, a0, tilt), rim_pt(hub, wr + 0.01, a1, tilt), 0.028, "3A3834", 6)
        s += 1
    var axle: Vector3 = Vector3(0.0, sin(tilt), -cos(tilt))
    rod(hub - axle * 0.09, hub + axle * 0.09, 0.09, "5C3A24", 8)
    rod(hub - axle * 0.10, hub + axle * 0.10, 0.045, "8A7340", 7)
    box(Vector3(1.62, 0.08, 2.22), Vector3(0.22, 0.10, 0.16), "6E6254")
