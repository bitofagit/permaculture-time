extends "res://render_3d/joinery.gd"


func build() -> void:
    stem(Vector3(0.0, 0.0, 0.0), Vector3(0.04, 1.76, 0.02), 0.155, 0.088)
    stem(Vector3(0.33, 0.0, 0.13), Vector3(0.39, 1.50, 0.17), 0.128, 0.078)
    stem(Vector3(-0.29, 0.0, -0.15), Vector3(-0.35, 1.32, -0.11), 0.118, 0.072)
    add_leaf(Vector3(0.04, 1.76, 0.02), 0.18, 0.92, 1.18, 0.34, 1, 0.79, "3F7A32", "5C9A44")
    add_leaf(Vector3(0.04, 1.76, 0.02), 2.35, 0.62, 1.12, 0.31, 3, 0.42, "2F6A28", "4E8C3A")
    add_leaf(Vector3(0.04, 1.76, 0.02), 4.20, 0.70, 1.08, 0.30, 2, 0.48, "4A8636", "6AAA4A")
    add_leaf(Vector3(0.39, 1.50, 0.17), 0.85, 0.58, 1.04, 0.29, 4, 0.36, "3A742E", "5A9A42")
    add_leaf(Vector3(0.39, 1.50, 0.17), 2.90, 0.50, 0.98, 0.27, 0, 0.30, "356E2C", "548A38")
    add_leaf(Vector3(0.39, 1.50, 0.17), 5.10, 0.66, 1.02, 0.28, 5, 0.34, "457C34", "62A246")
    add_leaf(Vector3(-0.35, 1.32, -0.11), 3.55, 0.54, 0.96, 0.26, 2, 0.28, "2C6426", "4C8638")
    add_leaf(Vector3(-0.35, 1.32, -0.11), 5.55, 0.48, 0.92, 0.25, 1, 0.24, "3E7830", "5E9840")
    bloom(Vector3(0.06, 1.68, 0.06))
    bunch(Vector3(0.12, 1.38, 0.20))


func stem(base: Vector3, top: Vector3, r0: float, r1: float) -> void:
    cone(base, base + Vector3(0.0, 0.18, 0.0), r0 + 0.048, r0 + 0.008, "5A4A28", 8)
    for i: int in range(4):
        var t0: float = float(i) / 4.0
        var t1: float = float(i + 1) / 4.0
        var p0: Vector3 = base.lerp(top, t0)
        var p1: Vector3 = base.lerp(top, t1)
        var ra: float = lerpf(r0, r1, t0)
        var rb: float = lerpf(r0, r1, t1)
        if i % 2 == 0:
            ra += 0.016
        var hex: String = "6B7C3A"
        if i % 3 == 1:
            hex = "7A8A44"
        elif i % 3 == 2:
            hex = "5C6A32"
        if i == 0:
            hex = "6A5A34"
        cone(p0, p1, ra, rb, hex, 8)


func add_leaf(root: Vector3, yaw: float, rise: float, length: float, half_w: float, slit: int, arch: float, face: String, back: String) -> void:
    var along: Vector3 = Vector3(sin(yaw) * 0.58, rise, cos(yaw) * 0.58).normalized()
    var side: Vector3 = Vector3(cos(yaw), 0.0, -sin(yaw)).normalized()
    var lift: Vector3 = along.cross(side).normalized()
    var petiole_end: Vector3 = root + along * 0.22
    rod(root, petiole_end, 0.028, "8A7A42", 7)
    for s: int in range(6):
        var u0: float = float(s) / 6.0
        var u1: float = float(s + 1) / 6.0
        var m0: Vector3 = petiole_end + along * (length * u0) + Vector3(0.0, arch * sin(u0 * PI) - 0.16 * u0 * u0 * length, 0.0)
        var m1: Vector3 = petiole_end + along * (length * u1) + Vector3(0.0, arch * sin(u1 * PI) - 0.16 * u1 * u1 * length, 0.0)
        var w0: float = half_w * (0.20 + 0.80 * sin(u0 * PI))
        var w1: float = half_w * (0.20 + 0.80 * sin(u1 * PI))
        var left_hex: String = face
        var right_hex: String = back
        if s % 3 == 0:
            left_hex = back
            right_hex = "6AAA4A"
        elif s % 3 == 1:
            left_hex = "4E8C3A"
            right_hex = "2F6A28"
        var left_ok: bool = ((s * 3 + slit) % 5) != 2
        var right_ok: bool = ((s * 2 + slit) % 4) != 1
        if s == 0 or s == 5:
            left_ok = true
            right_ok = true
        if left_ok:
            tri(m0, m1, m0 + side * w0, left_hex)
            tri(m1, m1 + side * w1, m0 + side * w0, right_hex)
        if right_ok:
            tri(m0, m0 - side * w0, m1, right_hex)
            tri(m1, m0 - side * w0, m1 - side * w1, left_hex)
        if s == 1 or s == 3:
            if left_ok:
                beam(m0 + lift * 0.022, m0 + side * w0 * 0.90 + lift * 0.022, 0.02, "C4B45A")
            if right_ok:
                beam(m0 + lift * 0.022, m0 - side * w0 * 0.90 + lift * 0.022, 0.02, "B8A84A")
        beam(m0 + lift * 0.018, m1 + lift * 0.018, 0.034, "C8B45C")
    var tip: Vector3 = petiole_end + along * length + Vector3(0.0, -0.16 * length, 0.0)
    cone(tip - along * 0.08, tip, 0.03, 0.022, "6A4A28", 7)


func bloom(crown: Vector3) -> void:
    var hang: Vector3 = crown + Vector3(0.05, -0.10, 0.16)
    rod(crown, hang, 0.028, "7A6A40", 7)
    cone(hang, hang + Vector3(0.03, -0.26, 0.09), 0.098, 0.052, "6A2A58", 8)
    cone(hang + Vector3(0.03, -0.26, 0.09), hang + Vector3(0.04, -0.44, 0.13), 0.052, 0.022, "4A1E48", 8)
    for b: int in range(3):
        var a: float = float(b) * 2.1
        var hex: String = "7A3468"
        if b == 1:
            hex = "8A4070"
        cone(hang + Vector3(0.01, -0.08 - 0.06 * float(b), 0.03), hang + Vector3(sin(a) * 0.08, -0.16 - 0.07 * float(b), 0.08 + cos(a) * 0.05), 0.038, 0.022, hex, 7)


func bunch(anchor: Vector3) -> void:
    rod(anchor + Vector3(-0.02, 0.16, -0.06), anchor, 0.026, "6A5A38", 7)
    for f: int in range(5):
        var yaw: float = -0.55 + float(f) * 0.28
        var hex: String = "6A9A38"
        if f % 2 == 0:
            hex = "5A8A30"
        elif f == 3:
            hex = "7AAA42"
        finger(anchor + Vector3(sin(yaw) * 0.05, -0.02 * float(f % 2), cos(yaw) * 0.04), yaw, hex)


func finger(base: Vector3, yaw: float, hex: String) -> void:
    for k: int in range(3):
        var p0: Vector3 = base + Vector3(sin(yaw) * 0.028 * float(k), -0.058 * float(k) + 0.016 * float(k) * float(k), cos(yaw) * 0.024 * float(k))
        var p1: Vector3 = base + Vector3(sin(yaw) * 0.028 * float(k + 1), -0.058 * float(k + 1) + 0.016 * float(k + 1) * float(k + 1), cos(yaw) * 0.024 * float(k + 1))
        beam(p0, p1, 0.032, hex)
    var tip: Vector3 = base + Vector3(sin(yaw) * 0.084, -0.030, cos(yaw) * 0.072)
    cone(tip, tip + Vector3(sin(yaw) * 0.02, 0.03, cos(yaw) * 0.016), 0.022, 0.012, "C4B45A", 6)
