extends "res://render_3d/joinery.gd"


func build() -> void:
    add_culm(Vector3(0.00, 0.0, 0.00), Vector3(-0.08, 2.48, 0.06), 0.050, 7, 0)
    add_culm(Vector3(0.18, 0.0, -0.08), Vector3(0.36, 2.22, -0.18), 0.044, 6, 1)
    add_culm(Vector3(-0.20, 0.0, -0.12), Vector3(-0.38, 2.34, -0.24), 0.046, 6, 2)
    add_culm(Vector3(0.12, 0.0, 0.20), Vector3(0.26, 2.02, 0.38), 0.040, 5, 3)
    add_culm(Vector3(-0.26, 0.0, 0.14), Vector3(-0.44, 1.86, 0.28), 0.038, 5, 4)
    add_culm(Vector3(0.24, 0.0, 0.12), Vector3(0.40, 2.14, 0.26), 0.042, 6, 5)
    add_culm(Vector3(-0.06, 0.0, -0.24), Vector3(-0.14, 1.58, -0.40), 0.034, 4, 6)


func add_culm(base: Vector3, tip: Vector3, radius: float, nodes: int, seed: int) -> void:
    var dir: Vector3 = (tip - base).normalized()
    var side: Vector3 = dir.cross(Vector3.UP)
    if side.length() < 0.08:
        side = dir.cross(Vector3.RIGHT)
    side = side.normalized()
    var fwd: Vector3 = side.cross(dir).normalized()
    var culm_hex: String = culm_tone(seed)
    var node_hex: String = node_tone(seed)
    for i: int in range(nodes):
        var t0: float = float(i) / float(nodes)
        var t1: float = float(i + 1) / float(nodes)
        var p0: Vector3 = base.lerp(tip, t0)
        var p1: Vector3 = base.lerp(tip, t1)
        var r0: float = radius * (1.02 - 0.28 * t0)
        var r1: float = radius * (1.02 - 0.28 * t1)
        cone(p0, p1, r0, r1, culm_hex, 5)
        rod(p1 - dir * 0.017, p1 + dir * 0.017, r1 + 0.013, node_hex, 5)
        if (i + seed) % 3 == 1:
            tri(p1 + side * (r1 + 0.004), p1 - fwd * (r1 + 0.004), p1 - dir * 0.11 + side * 0.03, sheath_tone(seed + i))
        if i >= 3 and nodes >= 4:
            add_branchlet(p1, dir, side, fwd, i, seed)
    add_crown(tip, dir, side, fwd, seed)
    if tip.y > 2.40:
        tri(tip + side * 0.02, tip - side * 0.02, Vector3(-0.04, 2.75, 0.04), "5C8A38")


func add_branchlet(origin: Vector3, dir: Vector3, side: Vector3, fwd: Vector3, i: int, seed: int) -> void:
    var turn: int = (i * 2 + seed) % 4
    var out: Vector3 = side
    if turn == 1:
        out = fwd
    elif turn == 2:
        out = -side
    elif turn == 3:
        out = -fwd
    var twist: float = 0.16 if (seed + i) % 2 == 0 else -0.14
    out = (out + fwd * twist + dir * 0.32).normalized()
    var blen: float = 0.20 + 0.035 * float((i + seed) % 3)
    var btip: Vector3 = origin + out * blen + dir * 0.05
    rod(origin + out * 0.01, btip, 0.012, culm_tone(seed + 2), 5)
    add_leaf_fan(btip, out, dir, side, seed + i * 3, 3)


func add_crown(origin: Vector3, dir: Vector3, side: Vector3, fwd: Vector3, seed: int) -> void:
    add_leaf_fan(origin, dir, side, fwd, seed + 11, 4)


func add_leaf_fan(origin: Vector3, out: Vector3, dir: Vector3, side: Vector3, seed: int, count: int) -> void:
    var across: Vector3 = out.cross(dir)
    if across.length() < 0.08:
        across = out.cross(side)
    across = across.normalized()
    var lift: Vector3 = across.cross(out).normalized()
    for k: int in range(count):
        var spread: float = (float(k) - float(count - 1) * 0.5) * 0.34
        var along: Vector3 = (out + across * spread + lift * (0.12 + 0.05 * float(k % 2))).normalized()
        var llen: float = 0.15 + 0.025 * float((seed + k) % 3)
        var half_w: float = 0.026 + 0.005 * float(k % 2)
        var mid: Vector3 = origin + along * (llen * 0.42)
        var tip: Vector3 = origin + along * llen
        tri(origin, mid + across * half_w + lift * 0.008, tip, leaf_tone(seed + k))
        tri(origin, tip, mid - across * half_w - lift * 0.006, leaf_tone(seed + k + 3))


func culm_tone(k: int) -> String:
    var m: int = posmod(k, 5)
    if m == 0:
        return "6E8F3A"
    if m == 1:
        return "7C9A42"
    if m == 2:
        return "C4B05A"
    if m == 3:
        return "5A7A32"
    return "8B9A48"


func node_tone(k: int) -> String:
    var m: int = posmod(k, 4)
    if m == 0:
        return "4A5C28"
    if m == 1:
        return "5A4A28"
    if m == 2:
        return "3F5224"
    return "6A5830"


func sheath_tone(k: int) -> String:
    var m: int = posmod(k, 3)
    if m == 0:
        return "C4A86A"
    if m == 1:
        return "B89558"
    return "D4BC7A"


func leaf_tone(k: int) -> String:
    var m: int = posmod(k, 7)
    if m == 0:
        return "3F6E2C"
    if m == 1:
        return "4E7C34"
    if m == 2:
        return "2F5A24"
    if m == 3:
        return "5C8A38"
    if m == 4:
        return "6B7A32"
    if m == 5:
        return "3A6428"
    return "7A8C3C"
