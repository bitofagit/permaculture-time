extends "res://render_3d/joinery.gd"

func build() -> void:
    rod(Vector3(0.0, 0.0, 0.0), Vector3(0.02, 0.16, -0.01), 0.055, "4A3828", 7)
    rod(Vector3(0.0, 0.03, 0.0), Vector3(0.11, 0.02, 0.04), 0.022, "5A4630", 6)
    rod(Vector3(0.0, 0.03, 0.0), Vector3(-0.09, 0.015, 0.07), 0.02, "3F3224", 6)
    rod(Vector3(0.0, 0.03, 0.0), Vector3(0.03, 0.02, -0.12), 0.021, "53402C", 6)
    for s: int in range(12):
        var ang: float = float(s) * 0.5236 + 0.19
        var reach: float = 0.78 + 0.11 * float((s * 3) % 5)
        var height: float = 1.72 + 0.09 * float((s * 2) % 6)
        if s == 0:
            height = 2.46
            reach = 0.22
        elif s == 5:
            height = 2.18
            reach = 1.18
        elif s == 9:
            height = 1.58
            reach = 1.28
        var base: Vector3 = Vector3(cos(ang) * 0.07, 0.0, sin(ang) * 0.07)
        var mid: Vector3 = Vector3(cos(ang) * reach * 0.42, height * 0.52, sin(ang) * reach * 0.42)
        mid.x += 0.05 * float((s % 3) - 1)
        mid.z += 0.04 * float((s % 2) * 2 - 1)
        var tip: Vector3 = Vector3(cos(ang) * reach, height, sin(ang) * reach)
        var stem_hex: String = "3A6234"
        if s % 3 == 1:
            stem_hex = "456E3A"
        elif s % 3 == 2:
            stem_hex = "2F542C"
        rod(base, mid, 0.03, stem_hex, 6)
        rod(mid, tip, 0.024, "4A7A40", 6)
        for k: int in range(4):
            var t: float = 0.26 + 0.16 * float(k)
            var pos: Vector3 = base.lerp(tip, t)
            var yaw: float = ang + 0.9 + float(k) * 1.37 + float(s) * 0.21
            var leaf_size: float = 0.2 + 0.025 * float((k + s) % 3)
            trifoliate(pos, yaw, leaf_size, s + k)
        if s % 3 != 2:
            var rise: float = 0.22
            if s == 0:
                rise = 0.24
            flower_spike(tip, rise, s)

func trifoliate(pos: Vector3, yaw: float, size: float, tone: int) -> void:
    var out: Vector3 = Vector3(cos(yaw), 0.1, sin(yaw))
    var joint: Vector3 = pos + out * size * 0.52
    leaflet(joint, yaw, size, tone)
    leaflet(joint, yaw + 1.08, size * 0.86, tone + 1)
    leaflet(joint, yaw - 1.08, size * 0.86, tone + 2)

func leaflet(origin: Vector3, ang: float, size: float, tone: int) -> void:
    var along: Vector3 = Vector3(cos(ang) * size, size * 0.16, sin(ang) * size)
    var across: Vector3 = Vector3(-sin(ang) * size * 0.3, 0.028, cos(ang) * size * 0.3)
    var tip: Vector3 = origin + along
    var left: Vector3 = origin + along * 0.42 + across
    var right: Vector3 = origin + along * 0.42 - across
    var mid: Vector3 = origin + along * 0.5 + Vector3(0.0, 0.022, 0.0)
    var hex_a: String = "3F8C46"
    var hex_b: String = "52A050"
    var hex_c: String = "2F7438"
    var hex_d: String = "63B45A"
    if tone % 4 == 1:
        hex_a = "347A3C"
        hex_b = "4A9848"
        hex_c = "2A6834"
        hex_d = "5EAE56"
    elif tone % 4 == 2:
        hex_a = "4A9450"
        hex_b = "5EAA58"
        hex_c = "3A8244"
        hex_d = "6FBE64"
    elif tone % 4 == 3:
        hex_a = "2C6E36"
        hex_b = "3E8640"
        hex_c = "245C30"
        hex_d = "4E9A4C"
    tri(origin, left, mid, hex_a)
    tri(left, tip, mid, hex_b)
    tri(origin, mid, right, hex_c)
    tri(mid, tip, right, hex_d)

func flower_spike(tip: Vector3, rise: float, seed: int) -> void:
    var lean_x: float = 0.03 * float((seed % 3) - 1)
    var lean_z: float = 0.025 * float((seed % 2) * 2 - 1)
    var top: Vector3 = tip + Vector3(lean_x, rise, lean_z)
    rod(tip, top, 0.018, "3F6E38", 5)
    for f: int in range(3):
        var t: float = 0.18 + 0.32 * float(f)
        var p: Vector3 = tip.lerp(top, t)
        var ox: float = 0.038 * cos(float(f) * 2.1 + float(seed))
        var oz: float = 0.038 * sin(float(f) * 2.1 + float(seed))
        var hex: String = "6E3D86"
        if f == 1:
            hex = "824E9A"
        elif f == 2:
            hex = "5C2F74"
        var floret_end: Vector3 = p + Vector3(ox, 0.055, oz)
        if seed == 0 and f == 2:
            floret_end = Vector3(top.x + ox * 0.4, 2.75, top.z + oz * 0.4)
        cone(p, floret_end, 0.03, 0.012, hex, 6)
        if f == 1:
            cone(p + Vector3(-oz * 0.4, 0.01, ox * 0.4), p + Vector3(-oz, 0.04, ox), 0.022, 0.01, "9A62B0", 6)
