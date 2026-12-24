extends "res://render_3d/joinery.gd"

const LX: Array[float] = [-0.050, -0.178, -0.108, -0.172, 0.000, 0.176, 0.112, 0.170, 0.048]
const LY: Array[float] = [0.010, 0.000, 0.020, 0.008, 0.040, 0.006, 0.018, 0.002, 0.012]
const LZ: Array[float] = [0.030, 0.128, 0.188, 0.268, 0.400, 0.264, 0.184, 0.124, 0.028]
const UP: Array[String] = ["355F2C", "4A7834", "2C5424", "5A8640", "3E6E30"]
const DN: Array[String] = ["6E9048", "7A9A52", "628444", "86A45A"]
const FG: Array[String] = ["5C2A4A", "6E3658", "4A223C", "784464", "4A6834"]
const BK: Array[String] = ["5A4436", "6C5444", "4C3A2E", "7A6248"]

func spin(p: Vector3, yaw: float, pitch: float) -> Vector3:
    var cp: float = cos(pitch)
    var spn: float = sin(pitch)
    var y1: float = p.y * cp - p.z * spn
    var z1: float = p.y * spn + p.z * cp
    var cy: float = cos(yaw)
    var sy: float = sin(yaw)
    return Vector3(p.x * cy + z1 * sy, y1, -p.x * sy + z1 * cy)

func blade(i: int, sc: float, lift: float) -> Vector3:
    return Vector3(LX[i] * sc, (LY[i] + lift) * sc, LZ[i] * sc)

func add_leaf(origin: Vector3, yaw: float, pitch: float, sc: float, tone: int) -> void:
    for i: int in range(8):
        var hub: Vector3 = origin + spin(Vector3(0.0, 0.018 * sc, 0.17 * sc), yaw, pitch)
        var pa: Vector3 = origin + spin(blade(i, sc, 0.0), yaw, pitch)
        var pb: Vector3 = origin + spin(blade(i + 1, sc, 0.0), yaw, pitch)
        tri(hub, pa, pb, UP[(i + tone) % 5])
        var hubd: Vector3 = origin + spin(Vector3(0.0, -0.014 * sc, 0.17 * sc), yaw, pitch)
        var da: Vector3 = origin + spin(blade(i, sc, -0.030), yaw, pitch)
        var db: Vector3 = origin + spin(blade(i + 1, sc, -0.030), yaw, pitch)
        tri(hubd, db, da, DN[(i + tone) % 4])
    beam(origin, origin + spin(Vector3(0.0, 0.0, 0.034 * sc), yaw, pitch), 0.028, "6B7040")

func add_fig(node: Vector3, yaw: float, ripe: int) -> void:
    var neck: Vector3 = node + Vector3(sin(yaw) * 0.020, -0.032, cos(yaw) * 0.020)
    var eye: Vector3 = neck + Vector3(sin(yaw) * 0.012, -0.102, cos(yaw) * 0.012)
    cone(neck, eye, 0.018, 0.044, FG[ripe % 5], 6)
    cone(neck, neck + Vector3(0.0, 0.028, 0.0), 0.018, 0.012, "6A7040", 6)

func build() -> void:
    rod(Vector3(0.000, 0.000, 0.000), Vector3(0.028, 0.36, -0.018), 0.122, BK[0], 8)
    rod(Vector3(0.028, 0.36, -0.018), Vector3(-0.008, 0.58, 0.022), 0.104, BK[1], 8)
    rod(Vector3(0.070, 0.000, 0.042), Vector3(0.108, 0.44, 0.070), 0.070, BK[2], 7)
    rod(Vector3(-0.062, 0.000, -0.038), Vector3(-0.096, 0.38, -0.072), 0.066, BK[3], 7)
    rod(Vector3(-0.008, 0.58, 0.022), Vector3(0.016, 2.40, -0.012), 0.048, BK[1], 7)
    for b: int in range(6):
        var yaw: float = float(b) * 1.0472 + 0.27
        var reach: float = 0.80 + 0.13 * float(b % 3)
        var lift: float = 1.50 + 0.12 * float((b + 1) % 3)
        var root: Vector3 = Vector3(-0.008, 0.57, 0.022)
        var mid: Vector3 = root + Vector3(sin(yaw) * reach * 0.50, lift * 0.48, cos(yaw) * reach * 0.50)
        var tip: Vector3 = mid + Vector3(sin(yaw + 0.22) * reach * 0.55, lift * 0.62, cos(yaw + 0.22) * reach * 0.55)
        rod(root, mid, 0.052, BK[b % 4], 7)
        rod(mid, tip, 0.030, BK[(b + 2) % 4], 7)
        for s: int in range(3):
            var t: float = 0.22 + 0.28 * float(s)
            var along: Vector3 = mid.lerp(tip, t)
            var side: float = -1.0 if s % 2 == 0 else 1.0
            var lyaw: float = yaw + side * (0.72 + 0.08 * float(b % 2))
            var lpitch: float = 0.28 - 0.18 * float(s)
            var pet: Vector3 = along + Vector3(sin(lyaw) * 0.035, 0.015, cos(lyaw) * 0.035)
            add_leaf(pet, lyaw, lpitch, 0.94 + 0.08 * float((s + b) % 3), b * 3 + s)
            if s != 1:
                add_fig(along, lyaw, b + s)
        add_leaf(tip + Vector3(0.0, 0.02, 0.0), yaw + 0.15, -0.22, 1.02, b + 4)
        add_fig(tip, yaw - 0.3, b + 1)
    for k: int in range(2):
        var ay: float = 0.55 + float(k) * 2.10
        var ht: float = 1.28 + 0.34 * float(k)
        var inn: Vector3 = Vector3(sin(ay) * 0.18, ht, cos(ay) * 0.16)
        add_leaf(inn, ay + 0.4, 0.18 - 0.10 * float(k % 2), 0.90, k + 1)
    add_leaf(Vector3(-0.10, 0.40, -0.06), -2.2, 0.32, 0.86, 2)
    add_leaf(Vector3(0.12, 0.46, 0.08), 0.9, 0.26, 0.88, 5)
    add_leaf(Vector3(0.016, 2.431, -0.012), 0.35, -0.82, 1.00, 3)
    add_fig(Vector3(0.016, 2.18, -0.010), 0.8, 0)
