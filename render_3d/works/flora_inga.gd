extends "res://render_3d/joinery.gd"

func build()->void:
    cone(Vector3(0.0, 0.0, 0.0), Vector3(0.03, 0.58, 0.02), 0.12, 0.09, "5A3C28", 8)
    cone(Vector3(0.03, 0.58, 0.02), Vector3(0.07, 1.18, -0.03), 0.09, 0.062, "6B4630", 8)
    rod(Vector3(0.08, 0.22, 0.06), Vector3(0.11, 0.36, 0.07), 0.028, "4A6A38", 6)
    rod(Vector3(-0.07, 0.41, -0.04), Vector3(-0.09, 0.54, -0.05), 0.026, "3E5C32", 6)
    rod(Vector3(0.02, 0.78, 0.08), Vector3(0.04, 0.90, 0.10), 0.024, "547444", 6)
    for b: int in range(6):
        var ang: float = float(b) * 1.0472 + 0.18
        var reach: float = 0.78 + float(b % 3) * 0.11
        var lift: float = 1.42 + float(b % 2) * 0.16
        var tip: Vector3 = Vector3(cos(ang) * reach, lift, sin(ang) * reach)
        var root: Vector3 = Vector3(0.06, 1.12 + float(b % 3) * 0.05, -0.02)
        rod(root, tip, 0.038 - float(b % 2) * 0.006, "6A4632", 7)
        rod(tip, tip + Vector3(cos(ang) * 0.22, 0.18, sin(ang) * 0.22), 0.026, "5C3E2A", 6)
        for k: int in range(3):
            var along: float = 0.42 + float(k) * 0.22
            var pet: Vector3 = root.lerp(tip, along)
            var yaw: float = ang + float(k) * 0.55 - 0.4
            var droop: float = -0.22 - float(k) * 0.06
            var dir: Vector3 = Vector3(cos(yaw), droop, sin(yaw)).normalized()
            add_compound_leaf(pet, dir, b * 3 + k)
        if b % 2 == 0:
            add_flower(tip + Vector3(0.0, 0.08, 0.0), ang)
        else:
            add_pod(tip + Vector3(cos(ang) * 0.06, -0.04, sin(ang) * 0.06), ang + 0.3, 0.62 + float(b) * 0.04)
    for c: int in range(5):
        var ca: float = float(c) * 1.2566 + 0.4
        var crown: Vector3 = Vector3(cos(ca) * 0.28, 1.55, sin(ca) * 0.28)
        rod(Vector3(0.07, 1.18, -0.03), crown + Vector3(0.0, 0.42, 0.0), 0.03, "62402C", 6)
        add_compound_leaf(crown + Vector3(0.0, 0.38, 0.0), Vector3(cos(ca), 0.35, sin(ca)).normalized(), 20 + c)
        add_compound_leaf(crown + Vector3(cos(ca) * 0.12, 0.52, sin(ca) * 0.12), Vector3(cos(ca + 0.7), 0.55, sin(ca + 0.7)).normalized(), 26 + c)
    add_flower(Vector3(0.10, 2.18, 0.06), 0.2)
    add_flower(Vector3(-0.16, 2.05, -0.12), 1.4)
    add_pod(Vector3(0.22, 1.62, -0.18), 0.8, 0.70)
    add_pod(Vector3(-0.28, 1.48, 0.20), 2.1, 0.66)
    add_compound_leaf(Vector3(0.04, 2.28, 0.02), Vector3(0.12, 0.92, 0.18).normalized(), 32)
    add_compound_leaf(Vector3(-0.08, 2.22, -0.06), Vector3(-0.22, 0.88, -0.10).normalized(), 33)
    add_compound_leaf(Vector3(0.14, 2.16, -0.10), Vector3(0.30, 0.80, -0.24).normalized(), 34)

func add_compound_leaf(origin: Vector3, dir: Vector3, seed: int)->void:
    var side: Vector3 = dir.cross(Vector3(0.0, 1.0, 0.0))
    if side.length() < 0.08:
        side = dir.cross(Vector3(1.0, 0.0, 0.0))
    side = side.normalized()
    var nrm: Vector3 = side.cross(dir).normalized()
    var rach: float = 0.46 + float(seed % 3) * 0.03
    beam(origin, origin + dir * rach, 0.024, "4A6A30")
    for p: int in range(3):
        var t: float = 0.18 + float(p) * 0.28
        var joint: Vector3 = origin + dir * (rach * t)
        var span: float = 0.078 + float((seed + p) % 3) * 0.008
        var llen: float = 0.17 + float((seed + p) % 2) * 0.025
        var tilt: Vector3 = (dir * 0.35 + nrm * 0.12).normalized()
        add_leaflet(joint, (side + tilt * 0.25).normalized(), dir, llen, span, seed + p)
        add_leaflet(joint, (-side + tilt * 0.25).normalized(), dir, llen * 0.96, span * 0.94, seed + p + 7)
    add_leaflet(origin + dir * rach, dir, side, 0.15, 0.07, seed + 11)

func add_leaflet(base: Vector3, across: Vector3, along: Vector3, length: float, width: float, seed: int)->void:
    var tip: Vector3 = base + along * length * 0.22 + across * length
    var mid: Vector3 = base + along * length * 0.10 + across * length * 0.46
    var left: Vector3 = mid + along * width
    var right: Vector3 = mid - along * width * 0.92
    var ridge: Vector3 = mid + along.cross(across).normalized() * 0.022
    var ha: String = "2C642E"
    var hb: String = "3A7836"
    var hc: String = "245828"
    var hd: String = "4A8A40"
    if seed % 4 == 1:
        ha = "347034"
        hb = "4A8640"
        hc = "2A5C2C"
        hd = "3E7A38"
    elif seed % 4 == 2:
        ha = "245A28"
        hb = "2F6A30"
        hc = "1E4A24"
        hd = "3A7434"
    elif seed % 4 == 3:
        ha = "3E7C38"
        hb = "528C44"
        hc = "2C642C"
        hd = "468440"
    tri(base, left, ridge, ha)
    tri(base, ridge, right, hb)
    tri(left, tip, ridge, hc)
    tri(ridge, tip, right, hd)

func add_flower(centre: Vector3, yaw: float)->void:
    cone(centre, centre + Vector3(0.0, 0.07, 0.0), 0.034, 0.022, "E8E0C8", 7)
    for s: int in range(9):
        var a: float = yaw + float(s) * 0.698
        var up: float = 0.55 + float(s % 3) * 0.12
        var out: Vector3 = Vector3(cos(a) * 0.72, up, sin(a) * 0.72).normalized()
        var hex: String = "F4F0E0"
        if s % 3 == 1:
            hex = "EFE6CC"
        elif s % 3 == 2:
            hex = "F7F4EA"
        cone(centre + Vector3(0.0, 0.03, 0.0), centre + out * 0.11, 0.026, 0.018, hex, 6)
    rod(centre + Vector3(0.0, -0.02, 0.0), centre + Vector3(0.0, 0.04, 0.0), 0.028, "D8D0B4", 6)

func add_pod(hang: Vector3, yaw: float, length: float)->void:
    var prev: Vector3 = hang
    for i: int in range(5):
        var t: float = float(i + 1) / 5.0
        var sway: float = sin(t * 2.4) * 0.07
        var nxt: Vector3 = hang + Vector3(cos(yaw) * sway, -length * t, sin(yaw) * sway)
        var tone: String = "6A8A38"
        if i % 2 == 1:
            tone = "5C7A32"
        rod(prev, nxt, 0.046 - t * 0.008, tone, 7)
        prev = nxt
    var side_a: Vector3 = Vector3(cos(yaw + 1.57), 0.0, sin(yaw + 1.57))
    var side_b: Vector3 = Vector3(cos(yaw), 0.0, sin(yaw))
    beam(hang + side_a * 0.042, hang + Vector3(cos(yaw) * 0.04, -length, sin(yaw) * 0.04) + side_a * 0.034, 0.022, "4A6A28")
    beam(hang - side_a * 0.042, hang + Vector3(cos(yaw) * 0.04, -length, sin(yaw) * 0.04) - side_a * 0.034, 0.022, "547430")
    beam(hang + side_b * 0.040, hang + Vector3(cos(yaw) * 0.04, -length, sin(yaw) * 0.04) + side_b * 0.032, 0.022, "3E5C24")
    beam(hang - side_b * 0.040, hang + Vector3(cos(yaw) * 0.04, -length, sin(yaw) * 0.04) - side_b * 0.032, 0.022, "628038")
    cone(prev, prev + Vector3(0.0, -0.05, 0.0), 0.036, 0.018, "4E6C2A", 6)
