extends "res://render_3d/joinery.gd"

func build() -> void:
    cone(Vector3(0.0, 0.0, 0.0), Vector3(0.03, 0.24, -0.02), 0.20, 0.13, "6A5344", 8)
    rod(Vector3(0.03, 0.22, -0.02), Vector3(0.06, 0.80, 0.03), 0.12, "5C4638", 8)
    cone(Vector3(0.06, 0.76, 0.03), Vector3(0.02, 1.20, 0.00), 0.11, 0.07, "6E5848", 8)
    for r: int in range(4):
        var ra: float = float(r) * 1.5708 + 0.41
        beam(Vector3(0.0, 0.05, 0.0), Vector3(cos(ra) * 0.30, 0.02, sin(ra) * 0.27), 0.07, "5A4436")
    for b: int in range(6):
        var ba: float = float(b) * 1.0472 + 0.27
        var bh: float = 0.94 + float(b % 3) * 0.11
        var reach: float = 0.70 + float(b % 2) * 0.16
        var start: Vector3 = Vector3(0.04, bh, 0.01)
        var tip: Vector3 = Vector3(cos(ba) * reach, bh + 0.36 + float(b % 3) * 0.07, sin(ba) * reach * 0.90)
        rod(start, tip, 0.046, "614A3C", 6)
        _spray(tip, (tip - start).normalized(), b)
        var sa: float = ba + 0.62
        var mid: Vector3 = start.lerp(tip, 0.62)
        var st: Vector3 = mid + Vector3(cos(sa) * 0.40, 0.20 + float(b % 2) * 0.08, sin(sa) * 0.38)
        rod(mid, st, 0.030, "6A5244", 5)
        _spray(st, (st - mid).normalized(), b + 4)
    for c: int in range(4):
        var ca: float = float(c) * 1.5708 + 0.88
        var hub: Vector3 = Vector3(cos(ca) * 0.34, 2.08 + float(c % 2) * 0.08, sin(ca) * 0.32)
        rod(Vector3(0.02, 1.18, 0.00), hub, 0.034, "5E483A", 5)
        _spray(hub, Vector3(cos(ca) * 0.35, 0.90, sin(ca) * 0.35).normalized(), c + 2)
    _spray(Vector3(0.03, 2.19, 0.01), Vector3(0.04, 1.0, -0.03).normalized(), 5)
    _raceme(Vector3(0.40, 1.30, 0.16), 0.48)
    _raceme(Vector3(-0.36, 1.38, 0.24), 0.54)
    _raceme(Vector3(0.14, 1.24, -0.44), 0.46)
    _raceme(Vector3(-0.20, 1.42, -0.32), 0.50)
    _cluster(Vector3(-0.46, 1.20, 0.10))
    _cluster(Vector3(0.34, 1.16, 0.38))
    _cluster(Vector3(0.08, 1.22, -0.48))

func _spray(origin: Vector3, dir: Vector3, tone_i: int) -> void:
    var tones: Array[String] = ["2A5230", "3B6A38", "4A7C40", "24562C", "5A8648", "356434"]
    var d: Vector3 = dir
    if d.length() < 0.01:
        d = Vector3(0.0, 1.0, 0.0)
    d = d.normalized()
    var side: Vector3 = d.cross(Vector3(0.0, 1.0, 0.0))
    if side.length() < 0.08:
        side = Vector3(1.0, 0.0, 0.0)
    side = side.normalized()
    var lift: Vector3 = side.cross(d).normalized()
    for w: int in range(3):
        var hub: Vector3 = origin + d * (0.06 + float(w) * 0.10)
        for k: int in range(3):
            var ang: float = float(k) * 2.0944 + float(w) * 0.37 + float(tone_i) * 0.11
            var out: Vector3 = (side * cos(ang) + lift * sin(ang) * 0.62 + d * 0.78).normalized()
            var llen: float = 0.30 + float((k + w + tone_i) % 3) * 0.035
            var tip: Vector3 = hub + out * llen
            var ha: String = tones[(tone_i + k + w) % 6]
            var hb: String = tones[(tone_i + k + w + 2) % 6]
            _leaf(hub, tip, 0.048 + float(k) * 0.004, ha, hb)

func _leaf(base: Vector3, tip: Vector3, half_w: float, hex_a: String, hex_b: String) -> void:
    var along: Vector3 = tip - base
    var side: Vector3 = along.cross(Vector3(0.0, 1.0, 0.0))
    if side.length() < 0.01:
        side = along.cross(Vector3(1.0, 0.0, 0.0))
    side = side.normalized() * half_w
    var mid: Vector3 = base.lerp(tip, 0.36)
    tri(base, mid + side, tip, hex_a)
    tri(base, tip, mid - side, hex_b)

func _raceme(origin: Vector3, drop: float) -> void:
    var end: Vector3 = origin + Vector3(0.03, -drop, 0.02)
    rod(origin, end, 0.022, "E8D9A4", 5)
    for k: int in range(4):
        var t: float = 0.14 + float(k) * 0.22
        var p: Vector3 = origin.lerp(end, t)
        var sway: float = 0.04 if k % 2 == 0 else -0.035
        var q: Vector3 = p + Vector3(sway, -0.058, 0.024)
        var hex: String = "F3EBD2" if k % 2 == 0 else "EFE4C0"
        cone(p, q, 0.026, 0.020, hex, 5)

func _cluster(origin: Vector3) -> void:
    rod(origin, origin + Vector3(0.02, -0.10, 0.01), 0.022, "4A3A2C", 5)
    for n: int in range(3):
        var na: float = float(n) * 2.0944 + 0.4
        var c: Vector3 = origin + Vector3(cos(na) * 0.07, -0.16 - float(n) * 0.02, sin(na) * 0.07)
        var hex: String = "3F6E34"
        if n == 1:
            hex = "4C7C3C"
        if n == 2:
            hex = "356830"
        cone(c + Vector3(0.0, -0.056, 0.0), c, 0.022, 0.052, hex, 5)
        cone(c, c + Vector3(0.0, 0.056, 0.0), 0.052, 0.022, hex, 5)
