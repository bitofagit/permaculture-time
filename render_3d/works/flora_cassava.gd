extends "res://render_3d/joinery.gd"


func build() -> void:
    stem_and_branches()
    for i: int in range(5):
        var yaw: float = float(i) * 2.399963 + 0.55
        var y: float = 0.20 + float(i) * 0.12
        var px: float = 0.038 * cos(yaw)
        var pz: float = 0.038 * sin(yaw)
        cone(Vector3(px, y, pz), Vector3(px + 0.055 * cos(yaw), y + 0.012, pz + 0.055 * sin(yaw)), 0.020, 0.012, "8A6848", 6)
    cone(Vector3(0.048, 0.14, 0.018), Vector3(0.070, 0.20, 0.028), 0.022, 0.012, "4A5C38", 6)
    cone(Vector3(-0.042, 0.36, -0.020), Vector3(-0.064, 0.42, -0.030), 0.020, 0.012, "3E5234", 6)
    for i: int in range(10):
        var yaw: float = float(i) * 2.399963 + 0.18
        var hy: float = 0.82 + float(i) * 0.132
        var lean: float = 0.030 * sin(float(i) * 1.65)
        var attach: Vector3 = Vector3(lean, hy, 0.024 * sin(float(i) * 1.35 + 0.4))
        var pet: float = 0.44 + 0.07 * sin(float(i) * 1.85)
        var sc: float = 0.33 + 0.045 * cos(float(i) * 1.15)
        add_leaf(attach, yaw, 0.20 + 0.07 * sin(float(i) * 0.9), pet, sc, i)
    add_leaf(Vector3(0.50, 2.16, 0.18), 0.42, 0.34, 0.34, 0.28, 2)
    add_leaf(Vector3(0.46, 2.08, 0.24), 1.10, 0.28, 0.32, 0.26, 7)
    add_leaf(Vector3(-0.44, 2.26, -0.30), 3.55, 0.32, 0.33, 0.27, 4)
    add_leaf(Vector3(-0.40, 2.18, -0.24), 4.20, 0.26, 0.30, 0.25, 8)
    add_leaf(Vector3(0.00, 2.22, 0.00), 0.35, 0.58, 0.22, 0.22, 3)
    rod(Vector3(0.008, 2.34, 0.000), Vector3(0.000, 2.46, 0.000), 0.020, "7A5A42", 6)
    finger_lobe(Vector3(0.000, 2.46, 0.000), Vector3.UP, Vector3.RIGHT, Vector3.BACK, 0.290, 0.042, "5C8A46", "6B9A4C")
    finger_lobe(Vector3(0.000, 2.46, 0.000), Vector3(0.42, 0.90, 0.08).normalized(), Vector3.BACK, Vector3.RIGHT, 0.240, 0.036, "4A7A40", "7A9A48")
    finger_lobe(Vector3(0.000, 2.46, 0.000), Vector3(-0.38, 0.90, -0.10).normalized(), Vector3.BACK, Vector3.LEFT, 0.230, 0.034, "3D6B38", "5C8A46")


func stem_and_branches() -> void:
    for i: int in range(9):
        var y0: float = float(i) * 0.26
        var y1: float = float(i + 1) * 0.26
        var x0: float = 0.0
        var z0: float = 0.0
        if i > 0:
            x0 = 0.032 * sin(float(i) * 1.65)
            z0 = 0.024 * sin(float(i) * 1.35 + 0.4)
        var x1: float = 0.032 * sin(float(i + 1) * 1.65)
        var z1: float = 0.024 * sin(float(i + 1) * 1.35 + 0.4)
        var r0: float = 0.064 - float(i) * 0.0036
        var r1: float = 0.064 - float(i + 1) * 0.0036
        var hex: String = "6A4E38"
        if i % 2 == 0:
            hex = "7A5A42"
        if i % 3 == 0:
            hex = "5C4030"
        cone(Vector3(x0, y0, z0), Vector3(x1, y1, z1), r0, r1, hex, 6)
        cone(Vector3(x1, y1 - 0.016, z1), Vector3(x1, y1 + 0.016, z1), r1 + 0.012, r1 + 0.007, "8A6848", 6)
    cone(Vector3(0.018, 1.50, 0.010), Vector3(0.36, 1.90, 0.20), 0.032, 0.022, "6A4E38", 6)
    cone(Vector3(0.36, 1.90, 0.20), Vector3(0.50, 2.16, 0.18), 0.022, 0.016, "7A5A42", 6)
    cone(Vector3(-0.016, 1.66, -0.010), Vector3(-0.32, 2.04, -0.24), 0.030, 0.020, "5C4030", 6)
    cone(Vector3(-0.32, 2.04, -0.24), Vector3(-0.44, 2.26, -0.30), 0.020, 0.015, "7A5A42", 6)


func add_leaf(attach: Vector3, yaw: float, pitch: float, pet_len: float, leaf_scale: float, tone_i: int) -> void:
    var out: Vector3 = Vector3(cos(yaw), pitch, sin(yaw)).normalized()
    var tip: Vector3 = attach + out * pet_len
    var pet_hex: String = "B84A3C"
    if tone_i % 2 == 0:
        pet_hex = "C45A48"
    if tone_i % 3 == 0:
        pet_hex = "9A3C32"
    rod(attach, tip, 0.018, pet_hex, 6)
    var side: Vector3 = out.cross(Vector3.UP)
    if side.length() < 0.08:
        side = Vector3.RIGHT
    side = side.normalized()
    var nrm: Vector3 = side.cross(out).normalized()
    var hub: Vector3 = tip + out * 0.022
    for k: int in range(7):
        var ang: float = (float(k) - 3.0) * 0.46
        var droop: float = 0.05 * absf(float(k) - 3.0)
        var along: Vector3 = (out * cos(ang) + side * sin(ang) + nrm * 0.07 - Vector3.UP * droop).normalized()
        var lobe_side: Vector3 = nrm.cross(along)
        if lobe_side.length() < 0.08:
            lobe_side = side
        lobe_side = lobe_side.normalized()
        var leng: float = leaf_scale * (1.04 - absf(float(k) - 3.0) * 0.10)
        var half_w: float = 0.036 + 0.006 * (1.0 - absf(float(k) - 3.0) * 0.12)
        var tone_a: String = "3D6B38"
        var tone_b: String = "5C8A46"
        if (tone_i + k) % 3 == 0:
            tone_a = "4A7A40"
            tone_b = "6B9A4C"
        if (tone_i + k) % 3 == 1:
            tone_a = "2F5A32"
            tone_b = "528244"
        if (tone_i + k) % 4 == 0:
            tone_b = "7A9A48"
        finger_lobe(hub, along, lobe_side, nrm, leng, half_w, tone_a, tone_b)
    var mid_along: Vector3 = (out + nrm * 0.10).normalized()
    beam(hub + nrm * 0.014, hub + mid_along * (leaf_scale * 0.90) + nrm * 0.010, 0.020, "4A7A40")


func finger_lobe(hub: Vector3, along: Vector3, side: Vector3, nrm: Vector3, leng: float, half_w: float, tone_a: String, tone_b: String) -> void:
    var p0: Vector3 = hub + nrm * 0.010
    var p1: Vector3 = hub + along * (leng * 0.20) - side * (half_w * 0.50) + nrm * 0.012
    var p2: Vector3 = hub + along * (leng * 0.20) + side * (half_w * 0.50) + nrm * 0.012
    var p3: Vector3 = hub + along * (leng * 0.52) - side * half_w + nrm * 0.016
    var p4: Vector3 = hub + along * (leng * 0.52) + side * half_w + nrm * 0.016
    var p5: Vector3 = hub + along * (leng * 0.80) - side * (half_w * 0.40) + nrm * 0.006
    var p6: Vector3 = hub + along * (leng * 0.80) + side * (half_w * 0.40) + nrm * 0.006
    var p7: Vector3 = hub + along * leng + nrm * (-0.022)
    tri(p0, p1, p2, tone_a)
    tri(p1, p3, p4, tone_b)
    tri(p1, p4, p2, tone_a)
    tri(p3, p5, p6, tone_a)
    tri(p3, p6, p4, tone_b)
    tri(p5, p7, p6, tone_b)
