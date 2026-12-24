extends "res://render_3d/joinery.gd"


func urn_r(y: float) -> float:
    if y < 0.22:
        return lerpf(0.205, 0.248, clampf((y - 0.12) / 0.10, 0.0, 1.0))
    if y < 0.40:
        return lerpf(0.248, 0.365, (y - 0.22) / 0.18)
    if y < 0.58:
        return lerpf(0.365, 0.382, (y - 0.40) / 0.18)
    if y < 0.76:
        return lerpf(0.382, 0.292, (y - 0.58) / 0.18)
    if y < 0.92:
        return lerpf(0.292, 0.162, (y - 0.76) / 0.16)
    return lerpf(0.162, 0.188, clampf((y - 0.92) / 0.10, 0.0, 1.0))


func leaf(root: Vector3, dir: Vector3, side: Vector3, hex: String) -> void:
    var tip: Vector3 = root + dir
    var mid: Vector3 = root + dir * 0.42
    var left: Vector3 = mid + side
    var right: Vector3 = mid - side
    tri(root, left, tip, hex)
    tri(root, tip, right, hex)


func toadstool(foot: Vector3, h: float, cap: float, stem_hex: String, cap_hex: String, tilt: Vector3) -> void:
    var head: Vector3 = foot + Vector3(tilt.x, h, tilt.z)
    rod(foot, head, 0.032, stem_hex, 6)
    cone(head + Vector3(0.0, -0.01, 0.0), head + Vector3(tilt.x * 0.3, 0.064, tilt.z * 0.3), cap, 0.03, cap_hex, 7)


func build() -> void:
    rod(Vector3(0.0, 0.0, 0.0), Vector3(0.012, 0.09, -0.01), 0.55, "C6BCAA", 11)
    rod(Vector3(-0.008, 0.09, 0.006), Vector3(0.006, 0.125, 0.004), 0.47, "B5AD9E", 10)
    cone(Vector3(0.0, 0.028, 0.0), Vector3(0.0, 0.056, 0.0), 0.578, 0.572, "A39886", 12)
    cone(Vector3(0.0, 0.062, 0.0), Vector3(0.0, 0.088, 0.0), 0.505, 0.496, "D0C6B4", 11)
    for m: int in range(5):
        var ma: float = float(m) * 1.256 + 0.35
        var mr: float = 0.36 + float(m % 2) * 0.05
        var mp: Vector3 = Vector3(cos(ma) * mr, 0.125, sin(ma) * mr)
        cone(mp, mp + Vector3(0.0, 0.03, 0.0), 0.058, 0.032, "4E6A3C", 6)
    cone(Vector3(0.0, 0.125, 0.0), Vector3(0.0, 0.22, 0.0), 0.205, 0.248, "1A6564", 9)
    cone(Vector3(0.0, 0.22, 0.0), Vector3(0.0, 0.40, 0.0), 0.248, 0.365, "1C706E", 10)
    cone(Vector3(0.0, 0.40, 0.0), Vector3(0.0, 0.58, 0.0), 0.365, 0.382, "18706C", 10)
    cone(Vector3(0.0, 0.58, 0.0), Vector3(0.0, 0.76, 0.0), 0.382, 0.292, "1A6A68", 10)
    cone(Vector3(0.0, 0.76, 0.0), Vector3(0.0, 0.92, 0.0), 0.292, 0.162, "165E5C", 9)
    cone(Vector3(0.0, 0.92, 0.0), Vector3(0.0, 1.02, 0.0), 0.162, 0.188, "1B7470", 9)
    rod(Vector3(0.0, 1.00, 0.0), Vector3(0.0, 1.038, 0.0), 0.214, "C4A24A", 9)
    rod(Vector3(0.0, 0.955, 0.0), Vector3(0.0, 1.008, 0.0), 0.145, "143838", 8)
    for r: int in range(4):
        var ry: float = 0.30 + float(r) * 0.16
        var rr: float = urn_r(ry) + 0.024
        cone(Vector3(0.0, ry, 0.0), Vector3(0.0, ry + 0.03, 0.0), rr, rr - 0.006, "8A7340", 10)
    beam(Vector3(0.22, 0.28, 0.18), Vector3(0.08, 0.62, 0.30), 0.024, "C4A035")
    beam(Vector3(0.08, 0.62, 0.30), Vector3(-0.16, 0.90, 0.14), 0.022, "D4B24E")
    beam(Vector3(-0.26, 0.34, -0.16), Vector3(-0.10, 0.70, -0.28), 0.023, "B8922E")
    for i: int in range(16):
        var t: float = float(i) / 15.0
        var ly: float = 0.26 + t * 0.68
        var la: float = 0.55 + t * 5.1
        var lr: float = urn_r(ly) + 0.03
        var root: Vector3 = Vector3(cos(la) * lr, ly, sin(la) * lr)
        var up: Vector3 = Vector3(cos(la) * 0.014, 0.078, sin(la) * 0.014)
        var side: Vector3 = Vector3(-sin(la) * 0.034, 0.01, cos(la) * 0.034)
        var gold: String = "C9A43C"
        if i % 3 == 1:
            gold = "D4B24E"
        elif i % 3 == 2:
            gold = "B8922E"
        leaf(root, up, side, gold)
        if i % 4 == 0:
            var bud: Vector3 = root + Vector3(cos(la + 0.35) * 0.012, 0.032, sin(la + 0.35) * 0.012)
            leaf(bud, up * 0.64, side * 0.72, "E0C45A")
    var lid_lo: Vector3 = Vector3(-0.02, 1.072, 0.024)
    var lid_hi: Vector3 = Vector3(0.03, 1.142, -0.018)
    rod(lid_lo, lid_hi, 0.208, "6A4324", 9)
    rod(lid_lo + Vector3(0.0, 0.02, 0.0), lid_hi + Vector3(0.0, 0.014, 0.0), 0.17, "7A5230", 8)
    rod(lid_hi, lid_hi + Vector3(0.012, 0.052, -0.008), 0.04, "5C3A1E", 7)
    cone(lid_hi + Vector3(0.012, 0.052, -0.008), lid_hi + Vector3(0.016, 0.08, -0.01), 0.044, 0.02, "8A6238", 7)
    for s: int in range(6):
        var sa: float = float(s) * 1.047 + 0.2
        var sr: float = 0.05 + float(s % 3) * 0.025
        var s0: Vector3 = Vector3(cos(sa) * sr, 1.03, sin(sa) * sr)
        var s1: Vector3 = s0 + Vector3(cos(sa) * 0.028, 0.11 + float(s % 2) * 0.045, sin(sa) * 0.024)
        rod(s0, s1, 0.015, "9BC46E", 5)
        cone(s1, s1 + Vector3(0.01, 0.048, 0.008), 0.024, 0.013, "B4D888", 5)
    for k: int in range(11):
        var ka: float = float(k) * 0.571 + 0.18
        var kr: float = 0.50 + float(k % 3) * 0.04
        var ky: float = 0.0
        if k % 4 == 0:
            kr = 0.38
            ky = 0.125
        var foot: Vector3 = Vector3(cos(ka) * kr, ky, sin(ka) * kr)
        var mh: float = 0.11 + float(k % 4) * 0.024
        var cap: float = 0.07 + float(k % 3) * 0.014
        var stem_hex: String = "E4D6C0"
        if k % 2 == 1:
            stem_hex = "D2C4AE"
        var cap_hex: String = "8C1C1C"
        if k % 3 == 1:
            cap_hex = "A32624"
        elif k % 3 == 2:
            cap_hex = "701616"
        var tilt: Vector3 = Vector3(cos(ka) * 0.018, 0.0, sin(ka) * 0.018)
        toadstool(foot, mh, cap, stem_hex, cap_hex, tilt)
    box(Vector3(0.40, 0.04, 0.26), Vector3(0.09, 0.05, 0.07), "B0A694")
    box(Vector3(-0.36, 0.035, -0.32), Vector3(0.08, 0.046, 0.062), "C8BEAC")
    rod(Vector3(0.32, 0.0, -0.44), Vector3(0.34, 0.072, -0.42), 0.042, "5A7A40", 6)
    rod(Vector3(-0.48, 0.0, 0.22), Vector3(-0.46, 0.068, 0.24), 0.038, "6B8A48", 6)
