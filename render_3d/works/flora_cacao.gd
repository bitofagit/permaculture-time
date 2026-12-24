extends "res://render_3d/joinery.gd"


func perp(dir: Vector3) -> Vector3:
    var n: Vector3 = dir.cross(Vector3.UP)
    if n.length_squared() < 0.0025:
        n = dir.cross(Vector3.RIGHT)
    return n.normalized()


func leaf(base: Vector3, tip: Vector3, half_w: float, h0: String, h1: String, h2: String) -> void:
    var axis: Vector3 = tip - base
    var dir: Vector3 = axis.normalized()
    var side: Vector3 = perp(dir) * half_w
    var nrm: Vector3 = side.cross(dir).normalized() * half_w * 0.22
    var mid: Vector3 = base.lerp(tip, 0.38)
    var left: Vector3 = mid + side + nrm
    var right: Vector3 = mid - side + nrm
    var shoulder: Vector3 = base.lerp(tip, 0.16) + nrm * 0.35
    tri(base, left, tip, h0)
    tri(base, tip, right, h1)
    tri(shoulder, left, mid + nrm, h2)
    tri(shoulder, mid + nrm, right, h0)
    tri(left, tip, mid + nrm * 1.15, h1)


func spray(origin: Vector3, heading: Vector3, young: bool, count: int) -> void:
    for i: int in range(count):
        var dir: Vector3 = heading.normalized()
        var side: Vector3 = perp(dir)
        var flip: float = 1.0 if (i % 2) == 0 else -1.0
        var droop: float = -0.20 - float(i % 3) * 0.045
        var reach: float = 0.108 + float(i % 4) * 0.016
        var t: float = 0.14 + float(i) * (0.72 / float(count))
        var base: Vector3 = origin + dir * t + side * flip * 0.018
        var tip: Vector3 = base + side * flip * reach + dir * 0.035 + Vector3(0.0, droop, 0.0)
        if young:
            var c0: String = "C4784A"
            var c1: String = "A85A38"
            var c2: String = "D49262"
            if (i % 3) == 1:
                c0 = "B86A40"
                c1 = "C98452"
                c2 = "9A4E32"
            elif (i % 3) == 2:
                c0 = "D08A58"
                c1 = "B5683A"
                c2 = "E0B078"
            leaf(base, tip, 0.034 + float(i % 3) * 0.003, c0, c1, c2)
        else:
            var g0: String = "1E4A30"
            var g1: String = "2A5C3C"
            var g2: String = "163824"
            if (i % 3) == 1:
                g0 = "245838"
                g1 = "1A4030"
                g2 = "2F6844"
            elif (i % 3) == 2:
                g0 = "1A3E2C"
                g1 = "326848"
                g2 = "214E34"
            leaf(base, tip, 0.046 + float(i % 3) * 0.005, g0, g1, g2)


func pod(attach: Vector3, outward: Vector3, length: float, body: String, ridge: String, tipc: String) -> void:
    rod(attach, attach + outward.normalized() * 0.035, 0.014, "5C4332", 5)
    cone(attach + outward.normalized() * 0.035, attach + outward.normalized() * (0.035 + length * 0.42), 0.026, 0.058, body, 7)
    cone(attach + outward.normalized() * (0.035 + length * 0.42), attach + outward.normalized() * (0.035 + length), 0.058, 0.016, tipc, 7)
    for k: int in range(8):
        var dir: Vector3 = outward.normalized()
        var side: Vector3 = perp(dir)
        var upv: Vector3 = dir.cross(side).normalized()
        var a: float = float(k) * TAU / 8.0 + 0.18
        var radial: Vector3 = side * cos(a) + upv * sin(a)
        var neck: Vector3 = attach + dir * 0.035
        var end: Vector3 = neck + dir * length
        var p0: Vector3 = neck + dir * 0.028 + radial * 0.032
        var p2: Vector3 = end - dir * 0.022 + radial * 0.022
        beam(p0, p2, 0.022, ridge)


func build() -> void:
    cone(Vector3(0.0, 0.0, 0.0), Vector3(0.015, 0.14, 0.008), 0.108, 0.072, "4A3428", 8)
    rod(Vector3(0.012, 0.12, 0.006), Vector3(0.028, 0.46, -0.012), 0.070, "5A4030", 8)
    rod(Vector3(0.026, 0.44, -0.010), Vector3(0.008, 0.82, 0.016), 0.064, "4E3828", 8)
    rod(Vector3(0.010, 0.80, 0.014), Vector3(-0.006, 1.16, 0.004), 0.058, "624636", 8)
    rod(Vector3(-0.004, 1.12, 0.002), Vector3(0.018, 1.28, -0.010), 0.050, "5A4030", 7)
    rod(Vector3(0.010, 1.24, -0.006), Vector3(-0.012, 1.92, 0.018), 0.038, "6A4A34", 7)
    rod(Vector3(-0.010, 1.88, 0.016), Vector3(0.008, 2.42, -0.008), 0.028, "74523A", 6)
    rod(Vector3(0.006, 2.38, -0.006), Vector3(0.000, 2.62, 0.004), 0.020, "7A5840", 6)
    for m: int in range(5):
        var ma: float = float(m) * 1.27 + 0.4
        var my: float = 0.24 + float(m) * 0.15
        var mp: Vector3 = Vector3(cos(ma) * 0.062, my, sin(ma) * 0.062)
        cone(mp, mp + Vector3(cos(ma) * 0.028, 0.024, sin(ma) * 0.028), 0.022, 0.012, "3F5A32", 5)
    for b: int in range(5):
        var ba: float = float(b) * TAU / 5.0 + 0.28
        var lift: float = 0.08 + float(b % 3) * 0.04
        var blen: float = 0.78 + float(b % 3) * 0.10
        var b0: Vector3 = Vector3(-0.004, 1.14 + float(b % 2) * 0.03, 0.002)
        var b1: Vector3 = b0 + Vector3(cos(ba) * blen * 0.52, lift, sin(ba) * blen * 0.52)
        var b2: Vector3 = b1 + Vector3(cos(ba + 0.18) * blen * 0.50, -0.06 + float(b % 2) * 0.05, sin(ba + 0.18) * blen * 0.50)
        rod(b0, b1, 0.028, "5C4332", 6)
        rod(b1, b2, 0.020, "6A4C36", 6)
        spray(b0, b2 - b0, false, 6)
        var tw: Vector3 = b1 + Vector3(cos(ba + 1.1) * 0.22, 0.10, sin(ba + 1.1) * 0.22)
        rod(b1, tw, 0.014, "74523A", 5)
        spray(b1, tw - b1, (b % 2) == 0, 3)
    spray(Vector3(-0.008, 1.70, 0.010), Vector3(0.02, 0.72, -0.02), true, 5)
    spray(Vector3(0.004, 2.18, -0.004), Vector3(-0.01, 0.50, 0.02), true, 4)
    for i: int in range(4):
        var ya: float = float(i) * 1.57 + 0.5
        var yb: Vector3 = Vector3(cos(ya) * 0.028, 2.30 + float(i) * 0.045, sin(ya) * 0.028)
        var yt: Vector3 = yb + Vector3(cos(ya) * 0.09, 0.15 + float(i % 2) * 0.035, sin(ya) * 0.09)
        leaf(yb, yt, 0.033, "C98452", "B86A40", "D9A06A")
    leaf(Vector3(0.000, 2.58, 0.004), Vector3(0.02, 2.75, -0.01), 0.032, "D08A58", "C07048", "E0B078")
    for p: int in range(6):
        var pa: float = float(p) * 1.05 + 0.22
        var py: float = 0.30 + float(p % 4) * 0.17
        var attach: Vector3 = Vector3(cos(pa) * 0.066, py, sin(pa) * 0.066)
        var outward: Vector3 = Vector3(cos(pa), -0.28 - float(p % 3) * 0.07, sin(pa))
        var plen: float = 0.20 + float(p % 3) * 0.025
        if (p % 2) == 0:
            pod(attach, outward, plen, "C9A227", "A7841C", "E0BC4A")
        else:
            pod(attach, outward, plen, "B4332C", "8C2420", "C94A3A")
