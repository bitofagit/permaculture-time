extends "res://render_3d/joinery.gd"

func build() -> void:
    for i: int in range(12):
        var ang: float = float(i) * 0.523599 + 0.09
        var rad: float = 0.05 + float(i % 4) * 0.028
        var reach: float = 0.26 + float(i % 5) * 0.04
        var base: Vector3 = Vector3(cos(ang) * rad, 0.0, sin(ang) * rad)
        var mid: Vector3 = Vector3(cos(ang + 0.16) * (rad + reach * 0.42), 0.18 + float(i % 3) * 0.03, sin(ang + 0.16) * (rad + reach * 0.42))
        var tip: Vector3 = Vector3(cos(ang + 0.28) * (rad + reach), 0.34 + float(i % 4) * 0.05, sin(ang + 0.28) * (rad + reach))
        var side: Vector3 = Vector3(-sin(ang), 0.0, cos(ang)) * (0.038 + float(i % 3) * 0.006)
        tri(base, mid + side, tip, pick_leaf(i, 0))
        tri(base, tip, mid - side, pick_leaf(i, 1))
        tri(base, mid - side * 0.35, mid + side, pick_leaf(i, 2))
    for i: int in range(10):
        var ang: float = float(i) * 0.628319 + 0.05 * float(i % 3)
        var h: float = 1.85 - float(i % 4) * 0.07
        var lean: float = 0.22 + float((i * 3) % 6) * 0.04
        var twist: float = 0.14 * float((i % 5) - 2)
        add_tiller(ang, h, lean, twist, i)

func pick_leaf(idx: int, face: int) -> String:
    var tone: int = (idx + face) % 3
    if face == 0:
        if tone == 1:
            return "7A9A42"
        if tone == 2:
            return "628636"
        return "6B8F3A"
    if face == 1:
        if tone == 1:
            return "9BB85A"
        if tone == 2:
            return "86A64C"
        return "8AAA48"
    if tone == 1:
        return "648438"
    if tone == 2:
        return "54702C"
    return "5C7A32"

func pick_stem(idx: int) -> String:
    if idx % 4 == 1:
        return "7A8C32"
    if idx % 4 == 2:
        return "A3B04A"
    if idx % 4 == 3:
        return "93A444"
    return "8B9A3C"

func pick_gold(idx: int) -> String:
    if idx % 3 == 1:
        return "D4B03A"
    if idx % 3 == 2:
        return "E0C04A"
    return "C9A227"

func add_tiller(ang: float, h: float, lean: float, twist: float, idx: int) -> void:
    var p0: Vector3 = Vector3(cos(ang) * 0.055, 0.0, sin(ang) * 0.055)
    if idx == 0:
        p0 = Vector3(0.0, 0.0, 0.0)
    var p1: Vector3 = Vector3(cos(ang + twist * 0.35) * (0.07 + lean * 0.28), h * 0.33, sin(ang + twist * 0.35) * (0.07 + lean * 0.28))
    var p2: Vector3 = Vector3(cos(ang + twist * 0.72) * (0.09 + lean * 0.64), h * 0.67, sin(ang + twist * 0.72) * (0.09 + lean * 0.64))
    var p3: Vector3 = Vector3(cos(ang + twist) * (0.11 + lean), h, sin(ang + twist) * (0.11 + lean))
    var stem_hex: String = pick_stem(idx)
    rod(p0, p1, 0.030, stem_hex, 5)
    rod(p1, p2, 0.025, stem_hex, 5)
    rod(p2, p3, 0.021, pick_gold(idx), 5)
    for j: int in range(2):
        var leaf_ang: float = ang + 0.95 - float(j) * 2.05
        var leaf_len: float = 0.50 + float((idx + j) % 3) * 0.07
        var origin: Vector3 = p1
        if j == 1:
            origin = p2
        add_leaf(origin, leaf_ang, leaf_len, idx + j * 3)
    add_spike(p3, ang + twist, idx)

func add_leaf(origin: Vector3, ang: float, length: float, idx: int) -> void:
    var dir: Vector3 = Vector3(cos(ang), -0.22, sin(ang)).normalized()
    var side: Vector3 = Vector3(-sin(ang), 0.0, cos(ang))
    var mid: Vector3 = origin + dir * (length * 0.46) + Vector3(0.0, 0.07, 0.0)
    var tip: Vector3 = origin + dir * length + Vector3(0.0, -0.10, 0.0)
    var w: float = 0.052 + float(idx % 3) * 0.006
    tri(origin, mid + side * w, tip, pick_leaf(idx, 0))
    tri(origin, tip, mid - side * w, pick_leaf(idx, 1))
    tri(origin, mid - side * (w * 0.4), mid + side * w, pick_leaf(idx, 2))

func add_spike(base: Vector3, ang: float, idx: int) -> void:
    var nod: float = 0.28 + float(idx % 4) * 0.10
    var axis: Vector3 = Vector3(cos(ang) * nod, 0.92, sin(ang) * nod).normalized()
    var spike_len: float = 0.36 + float(idx % 3) * 0.03
    var tip: Vector3 = base + axis * spike_len
    cone(base, tip, 0.058, 0.026, pick_gold(idx), 6)
    rod(base, tip, 0.018, "B8922A", 5)
    var side: Vector3 = Vector3(-sin(ang), 0.0, cos(ang))
    var fwd: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
    for k: int in range(6):
        var t: float = 0.14 + float(k) * 0.13
        var node: Vector3 = base.lerp(tip, t)
        var sign_k: float = 1.0
        if k % 2 == 0:
            sign_k = -1.0
        var spread: float = 0.48 + float(k % 3) * 0.10
        var awn_len: float = 0.40 + float((idx + k) % 4) * 0.045
        var awn_dir: Vector3 = (axis * 0.78 + side * sign_k * spread + fwd * (0.10 + float(k % 2) * 0.08)).normalized()
        var awn_tip: Vector3 = node + awn_dir * awn_len
        if awn_tip.y > 2.72:
            awn_tip.y = 2.72
        if idx == 0 and k == 5:
            awn_tip = Vector3(node.x + 0.06, 2.75, node.z + 0.04)
        var awn_hex: String = "E8D070"
        if k % 2 == 0:
            awn_hex = "DCC868"
        if k % 3 == 0:
            awn_hex = "F0E090"
        rod(node, awn_tip, 0.012, awn_hex, 4)
