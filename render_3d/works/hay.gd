extends "res://render_3d/joinery.gd"

const HAY_A: String = "C9A227"
const HAY_B: String = "D4B04A"
const HAY_C: String = "B8862A"
const HAY_D: String = "E2C45A"
const WOOD_A: String = "6B4423"
const WOOD_B: String = "5A381C"
const WOOD_C: String = "7A5230"
const MOSS: String = "4A6B3A"
const GRASS_A: String = "5E8234"
const GRASS_B: String = "6E923C"
const STONE: String = "8A8478"
const STONE_B: String = "9A9488"
const TWINE: String = "C4B08A"
const BRASS: String = "8A7840"
const ENAMEL: String = "3D6B52"
const CREAM: String = "D8C8A4"
const SOIL: String = "6A5438"

func build() -> void:
    meadow()
    fence()
    stook(Vector3(-0.82, 0.0, 0.12), 1.16, 0.18)
    stook(Vector3(0.08, 0.0, -0.18), 1.30, -0.22)
    stook(Vector3(0.98, 0.0, 0.22), 1.10, 0.34)
    rake(Vector3(-1.52, 0.05, 0.62), Vector3(-1.18, 1.64, 0.08), ENAMEL)
    rake(Vector3(-0.28, 0.05, 0.78), Vector3(-0.08, 1.52, 0.38), CREAM)
    hay_fork(Vector3(1.48, 0.05, 0.52), Vector3(1.22, 1.58, 0.18))
    rod(Vector3(-0.42, 0.07, 0.42), Vector3(-0.18, 0.08, 0.58), 0.012, HAY_D, 5)
    rod(Vector3(0.55, 0.07, 0.48), Vector3(0.78, 0.08, 0.36), 0.012, HAY_B, 5)
    rod(Vector3(0.22, 0.07, 0.62), Vector3(0.46, 0.08, 0.70), 0.012, HAY_C, 5)

func meadow() -> void:
    box(Vector3(0.0, 0.025, 0.0), Vector3(4.4, 0.05, 3.4), GRASS_A)
    for i in range(8):
        var col: int = i % 4
        var row: int = i / 4
        var px: float = -1.55 + float(col) * 1.05
        var pz: float = -0.85 + float(row) * 1.35
        var tone: String = GRASS_B
        if i % 3 == 0:
            tone = MOSS
        elif i % 3 == 1:
            tone = SOIL
        box(Vector3(px, 0.064, pz), Vector3(0.62, 0.024, 0.48), tone)
    for i in range(5):
        var sx: float = -1.85 + float(i) * 0.82
        var sz: float = -1.28 + float(i % 2) * 0.16
        var stone_hex: String = STONE
        if i % 2 == 1:
            stone_hex = STONE_B
        box(Vector3(sx, 0.10, sz), Vector3(0.20, 0.10, 0.16), stone_hex)
        box(Vector3(sx + 0.03, 0.158, sz + 0.01), Vector3(0.14, 0.03, 0.12), MOSS)
    for i in range(8):
        var gx: float = -1.85 + float(i) * 0.52
        var gz: float = 1.18 - float(i % 3) * 0.18
        var gh: float = 0.22 + float(i % 3) * 0.04
        cone(Vector3(gx, 0.05, gz), Vector3(gx + 0.03, gh, gz + 0.02), 0.045, 0.014, GRASS_B, 5)

func fence() -> void:
    var xs: Array[float] = [-1.85, -1.05, -0.22, 0.62, 1.42, 1.95]
    var hs: Array[float] = [0.72, 0.68, 0.76, 0.70, 0.74, 0.66]
    for i in range(xs.size()):
        var x: float = xs[i]
        var h: float = hs[i]
        var lean: float = 0.02 * float(i % 2)
        var post_hex: String = WOOD_A
        if i % 2 == 1:
            post_hex = WOOD_B
        beam(Vector3(x, 0.04, -1.22), Vector3(x + lean, h, -1.20), 0.07, post_hex)
        box(Vector3(x + lean, h + 0.03, -1.21), Vector3(0.09, 0.05, 0.09), WOOD_C)
        box(Vector3(x + lean, h * 0.55, -1.16), Vector3(0.08, 0.04, 0.03), MOSS)
    for i in range(xs.size() - 1):
        var x0: float = xs[i]
        var x1: float = xs[i + 1]
        var y0: float = 0.28 + 0.02 * float(i % 2)
        var y1: float = 0.30 - 0.015 * float(i % 2)
        beam(Vector3(x0, y0, -1.21), Vector3(x1, y1, -1.21), 0.045, WOOD_C)
        if i != 2:
            beam(Vector3(x0, y0 + 0.26, -1.21), Vector3(x1, y1 + 0.24, -1.21), 0.04, WOOD_A)

func stook(origin: Vector3, height: float, twist: float) -> void:
    for i in range(3):
        var a: float = twist + float(i) * 2.094
        var foot: Vector3 = origin + Vector3(cos(a) * 0.22, 0.05, sin(a) * 0.22)
        var top: Vector3 = origin + Vector3(cos(a) * 0.05, height * 0.70, sin(a) * 0.05)
        var stake_hex: String = WOOD_A
        if i == 1:
            stake_hex = WOOD_B
        beam(foot, top, 0.045, stake_hex)
    for i in range(6):
        var a2: float = twist + float(i) * 1.047
        var base: Vector3 = origin + Vector3(cos(a2) * 0.17, 0.08, sin(a2) * 0.17)
        var tip: Vector3 = origin + Vector3(cos(a2) * 0.04, height, sin(a2) * 0.04)
        cone(base, tip, 0.075, 0.028, hay_tone(i), 6)
    for i in range(8):
        var a3: float = twist + 0.22 + float(i) * 0.785
        var spread: float = 0.20 + 0.02 * float(i % 2)
        var stalk_base: Vector3 = origin + Vector3(cos(a3) * spread, 0.07, sin(a3) * spread)
        var stalk_tip: Vector3 = origin + Vector3(cos(a3) * 0.06, height - 0.04 + 0.03 * float(i % 3), sin(a3) * 0.06)
        rod(stalk_base, stalk_tip, 0.012, hay_tone(i + 1), 5)
    string_ring(origin + Vector3(0.0, height * 0.36, 0.0), 0.145, twist)
    string_ring(origin + Vector3(0.0, height * 0.60, 0.0), 0.105, twist + 0.35)

func string_ring(centre: Vector3, radius: float, twist: float) -> void:
    for i in range(5):
        var a0: float = twist + float(i) * 1.2566
        var a1: float = twist + float(i + 1) * 1.2566
        var p0: Vector3 = centre + Vector3(cos(a0) * radius, 0.0, sin(a0) * radius)
        var p1: Vector3 = centre + Vector3(cos(a1) * radius, 0.0, sin(a1) * radius)
        rod(p0, p1, 0.013, TWINE, 5)
    rod(centre + Vector3(radius, 0.0, 0.0), centre + Vector3(radius + 0.05, -0.04, 0.02), 0.012, TWINE, 5)

func hay_tone(i: int) -> String:
    if i % 4 == 0:
        return HAY_A
    if i % 4 == 1:
        return HAY_B
    if i % 4 == 2:
        return HAY_C
    return HAY_D

func rake(foot: Vector3, grip: Vector3, paint: String) -> void:
    var dir: Vector3 = (grip - foot).normalized()
    var side: Vector3 = dir.cross(Vector3.UP)
    if side.length() < 0.2:
        side = Vector3.RIGHT
    else:
        side = side.normalized()
    rod(foot, grip, 0.018, WOOD_C, 6)
    var head_c: Vector3 = foot + dir * 0.06
    beam(head_c - side * 0.28, head_c + side * 0.28, 0.042, WOOD_A)
    for t in range(6):
        var u: float = -0.22 + float(t) * 0.088
        var root: Vector3 = head_c + side * u
        var tip: Vector3 = Vector3(root.x, 0.04, root.z + 0.12)
        rod(root, tip, 0.012, WOOD_B, 5)
    rod(grip - dir * 0.10, grip, 0.022, paint, 6)
    rod(foot, foot + dir * 0.07, 0.024, BRASS, 6)

func hay_fork(foot: Vector3, grip: Vector3) -> void:
    var dir: Vector3 = (grip - foot).normalized()
    var side: Vector3 = dir.cross(Vector3.UP)
    if side.length() < 0.2:
        side = Vector3.RIGHT
    else:
        side = side.normalized()
    rod(foot, grip, 0.018, WOOD_C, 6)
    var head_c: Vector3 = foot + dir * 0.05
    beam(head_c - side * 0.10, head_c + side * 0.10, 0.04, WOOD_A)
    for t in range(3):
        var u: float = -0.08 + float(t) * 0.08
        var root: Vector3 = head_c + side * u
        var tip: Vector3 = Vector3(root.x + 0.02, 0.04, root.z + 0.22)
        rod(root, tip, 0.013, BRASS, 5)
    rod(grip - dir * 0.10, grip, 0.022, ENAMEL, 6)
    rod(foot, foot + dir * 0.08, 0.024, BRASS, 6)
    box(Vector3(grip.x, grip.y - 0.04, grip.z), Vector3(0.05, 0.03, 0.05), CREAM)
