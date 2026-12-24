extends "res://render_3d/joinery.gd"

func bark(i: int) -> String:
    var cols: Array[String] = ["6A4A32", "5B3C28", "734E36", "4C3222", "624430", "5A4030"]
    return cols[i % cols.size()]

func leaf(i: int) -> String:
    var cols: Array[String] = ["4E6A34", "5C783C", "3F5A2A", "6A8246", "547038", "466230"]
    return cols[i % cols.size()]

func apple(i: int) -> String:
    var cols: Array[String] = ["A0442C", "8C3424", "B45634", "9A3C28", "C05A38"]
    return cols[i % cols.size()]

func moss(i: int) -> String:
    var cols: Array[String] = ["5C6B3A", "6A7544", "4F6234", "73804A"]
    return cols[i % cols.size()]

func stone(i: int) -> String:
    var cols: Array[String] = ["8A8478", "7A746A", "969084", "6E6A62"]
    return cols[i % cols.size()]

func trunk_pt(i: int) -> Vector3:
    var t: float = float(i)
    return Vector3(0.05 * sin(t * 0.72) + 0.012 * t, 0.10 + t * 0.27, 0.04 * cos(t * 0.58) - 0.008 * t)

func roots_and_stones() -> void:
    var a: float = 0.0
    var reach: float = 0.0
    for i in range(7):
        a = float(i) * 0.90 - 0.35
        reach = 0.40 + 0.05 * float(i % 3)
        rod(Vector3(0.08 * cos(a), 0.16, 0.07 * sin(a)), Vector3(cos(a) * reach, 0.07, sin(a) * reach * 0.92), 0.058 - 0.004 * float(i % 3), bark(i), 6)
    for i in range(5):
        a = float(i) * 1.26 + 0.4
        box(Vector3(cos(a) * 0.52, 0.07, sin(a) * 0.48), Vector3(0.16 + 0.03 * float(i % 2), 0.12, 0.14), stone(i))
    box(Vector3(-0.38, 0.05, 0.34), Vector3(0.10, 0.08, 0.10), apple(1))
    box(Vector3(0.22, 0.045, -0.41), Vector3(0.08, 0.07, 0.09), "8E3A28")

func trunk_mass() -> void:
    var p0: Vector3 = Vector3.ZERO
    var p1: Vector3 = Vector3.ZERO
    var r0: float = 0.0
    var r1: float = 0.0
    cone(Vector3(0.02, 0.06, 0.01), Vector3(0.03, 0.38, 0.02), 0.34, 0.27, bark(0), 8)
    for i in range(8):
        p0 = trunk_pt(i)
        p1 = trunk_pt(i + 1)
        r0 = 0.26 - float(i) * 0.016
        r1 = 0.244 - float(i) * 0.016
        cone(p0, p1, r0, r1, bark(i + 1), 7)
    box(Vector3(-0.18, 0.22, 0.16), Vector3(0.14, 0.08, 0.10), moss(0))
    box(Vector3(0.20, 0.18, -0.12), Vector3(0.12, 0.07, 0.09), moss(2))
    box(Vector3(-0.10, 0.34, -0.20), Vector3(0.11, 0.06, 0.08), moss(1))

func hollow_and_knot() -> void:
    rod(Vector3(0.10, 0.58, 0.20), Vector3(0.12, 0.96, 0.22), 0.095, "2A2018", 6)
    cone(Vector3(0.08, 0.54, 0.18), Vector3(0.10, 0.62, 0.24), 0.13, 0.11, bark(3), 6)
    cone(Vector3(0.11, 0.92, 0.20), Vector3(0.13, 1.02, 0.24), 0.12, 0.10, bark(1), 6)
    box(Vector3(0.02, 0.76, 0.26), Vector3(0.05, 0.22, 0.04), bark(4))
    box(Vector3(0.20, 0.74, 0.24), Vector3(0.05, 0.20, 0.04), bark(2))
    cone(Vector3(-0.22, 1.18, 0.08), Vector3(-0.32, 1.26, 0.12), 0.09, 0.06, bark(5), 6)
    box(Vector3(-0.28, 1.22, 0.10), Vector3(0.08, 0.05, 0.06), "4A3324")
    cone(Vector3(0.24, 1.42, -0.06), Vector3(0.34, 1.50, -0.10), 0.08, 0.05, bark(0), 6)
    box(Vector3(0.30, 1.46, -0.08), Vector3(0.07, 0.04, 0.05), moss(3))

func dead_limb() -> void:
    rod(Vector3(-0.10, 1.92, 0.02), Vector3(-0.62, 2.18, -0.16), 0.048, "8A7868", 6)
    rod(Vector3(-0.62, 2.18, -0.16), Vector3(-1.18, 2.42, -0.28), 0.036, "9A8A76", 6)
    rod(Vector3(-0.62, 2.18, -0.16), Vector3(-0.78, 2.46, 0.04), 0.028, "7E7060", 5)
    rod(Vector3(-0.90, 2.32, -0.22), Vector3(-1.04, 2.18, -0.38), 0.026, "8A7868", 5)
    box(Vector3(-1.16, 2.44, -0.26), Vector3(0.08, 0.06, 0.07), "7A6A5C")

func branches() -> void:
    rod(Vector3(0.06, 2.18, 0.00), Vector3(0.86, 2.52, 0.28), 0.062, bark(2), 6)
    rod(Vector3(0.86, 2.52, 0.28), Vector3(1.28, 2.38, 0.42), 0.042, bark(4), 6)
    rod(Vector3(0.04, 2.28, -0.02), Vector3(-0.22, 2.72, -0.78), 0.055, bark(1), 6)
    rod(Vector3(-0.22, 2.72, -0.78), Vector3(-0.18, 2.88, -1.18), 0.038, bark(3), 6)
    rod(Vector3(0.08, 2.36, 0.02), Vector3(0.34, 2.90, -0.46), 0.050, bark(0), 6)
    rod(Vector3(0.10, 2.42, 0.04), Vector3(-0.48, 2.78, 0.52), 0.048, bark(5), 6)
    rod(Vector3(-0.48, 2.78, 0.52), Vector3(-0.82, 2.70, 0.74), 0.034, bark(2), 6)
    rod(Vector3(0.08, 2.48, 0.02), Vector3(0.18, 3.18, 0.16), 0.046, bark(3), 6)
    rod(Vector3(0.18, 3.18, 0.16), Vector3(0.22, 3.52, 0.10), 0.032, bark(1), 6)
    rod(Vector3(0.02, 2.40, -0.02), Vector3(-0.36, 3.08, -0.22), 0.040, bark(4), 6)
    rod(Vector3(0.06, 2.46, 0.00), Vector3(0.52, 3.02, 0.08), 0.038, bark(0), 6)

func wooden_prop() -> void:
    beam(Vector3(0.92, 0.07, 0.46), Vector3(0.78, 2.36, 0.34), 0.09, "6A4530")
    beam(Vector3(0.86, 0.08, 0.58), Vector3(0.74, 1.12, 0.40), 0.07, "5C3A28")
    box(Vector3(0.78, 2.40, 0.32), Vector3(0.16, 0.08, 0.14), "5A3824")
    rod(Vector3(0.74, 1.48, 0.38), Vector3(0.84, 1.48, 0.38), 0.018, "8A7048", 6)
    box(Vector3(0.80, 0.08, 0.50), Vector3(0.18, 0.08, 0.16), stone(1))
    box(Vector3(0.70, 2.28, 0.36), Vector3(0.06, 0.05, 0.05), "7A6840")

func leaf_cloud(centre: Vector3, seed: int, count: int) -> void:
    var ox: float = 0.0
    var oy: float = 0.0
    var oz: float = 0.0
    var sx: float = 0.0
    for k in range(count):
        ox = 0.12 * float((k * 3 + seed) % 5) - 0.24
        oy = 0.10 * float((k * 2 + seed) % 4) - 0.14
        oz = 0.12 * float((k * 5 + seed) % 5) - 0.24
        sx = 0.15 + 0.02 * float((k + seed) % 3)
        box(centre + Vector3(ox, oy, oz), Vector3(sx, 0.12, sx - 0.02), leaf(k + seed))
        if (k + seed) % 3 == 0:
            cone(centre + Vector3(ox, oy + 0.04, oz), centre + Vector3(ox + 0.02, oy + 0.12, oz - 0.01), 0.07, 0.03, leaf(k + seed + 2), 5)

func apple_cluster(centre: Vector3, seed: int) -> void:
    var ox: float = 0.0
    var oz: float = 0.0
    for k in range(3):
        ox = 0.06 * float(k - 1) + 0.01 * float(seed % 2)
        oz = 0.04 * float((k + seed) % 3) - 0.04
        cone(centre + Vector3(ox, -0.02, oz), centre + Vector3(ox, -0.11, oz), 0.038, 0.030, apple(k + seed), 6)

func canopy() -> void:
    leaf_cloud(Vector3(1.22, 2.46, 0.40), 1, 8)
    leaf_cloud(Vector3(-0.16, 2.90, -1.12), 2, 7)
    leaf_cloud(Vector3(0.36, 2.96, -0.44), 3, 7)
    leaf_cloud(Vector3(-0.78, 2.76, 0.72), 4, 8)
    leaf_cloud(Vector3(0.22, 3.62, 0.10), 5, 9)
    leaf_cloud(Vector3(-0.34, 3.16, -0.20), 6, 7)
    leaf_cloud(Vector3(0.54, 3.08, 0.10), 0, 7)
    leaf_cloud(Vector3(0.88, 2.58, 0.26), 7, 6)
    apple_cluster(Vector3(1.18, 2.32, 0.38), 0)
    apple_cluster(Vector3(-0.14, 2.74, -1.06), 1)
    apple_cluster(Vector3(-0.74, 2.60, 0.68), 2)
    apple_cluster(Vector3(0.20, 3.42, 0.08), 3)
    apple_cluster(Vector3(0.50, 2.92, 0.06), 4)
    apple_cluster(Vector3(0.34, 2.80, -0.40), 1)

func build() -> void:
    roots_and_stones()
    trunk_mass()
    hollow_and_knot()
    dead_limb()
    branches()
    wooden_prop()
    canopy()
    box(Vector3(-0.42, 0.42, 0.22), Vector3(0.10, 0.05, 0.08), "C4B49A")
