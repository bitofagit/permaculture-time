extends "res://render_3d/joinery.gd"


func build() -> void:
    for i: int in range(7):
        var a: float = float(i) * 0.897 + 0.31
        var r: float = 0.05 + 0.025 * float(i % 3)
        var cx: float = cos(a) * r
        var cz: float = sin(a) * r
        var h: float = 0.16 + 0.04 * float(i % 2)
        var w: float = 0.24 + 0.05 * float((i + 1) % 3)
        var hex: String = "6A5344"
        if i % 3 == 1:
            hex = "5A4638"
        if i % 3 == 2:
            hex = "7A624C"
        box(Vector3(cx, h * 0.5, cz), Vector3(w, h, w * 0.88), hex)
    for s: int in range(7):
        _grow_stem(s)
    for s: int in range(7):
        _crown(s)


func _grow_stem(s: int) -> void:
    for i: int in range(4):
        var a: float = float(s) * 0.897 + 0.22
        var spread: float = 0.07 + 0.03 * float(s % 3)
        var lean: float = 0.14 + 0.045 * float((s + 1) % 4)
        var height: float = 2.12 + 0.1 * float(s % 4)
        if s == 2:
            height = 2.62
        var base: Vector3 = Vector3(cos(a) * spread, 0.14, sin(a) * spread)
        var tip: Vector3 = Vector3(cos(a) * (spread + lean), height, sin(a) * (spread + lean * 0.84))
        var r0: float = 0.058 + 0.007 * float(s % 3)
        var r1: float = 0.024
        var t0: float = float(i) / 4.0
        var t1: float = float(i + 1) / 4.0
        var p0: Vector3 = base.lerp(tip, t0)
        var p1: Vector3 = base.lerp(tip, t1)
        p0.x += sin(t0 * 5.8 + float(s)) * 0.02
        p1.x += sin(t1 * 5.8 + float(s)) * 0.02
        var ra: float = lerpf(r0, r1, t0)
        var rb: float = lerpf(r0, r1, t1)
        var hex: String = "D8C8AE"
        if i == 0:
            hex = "6B5344"
        elif i % 2 == 1:
            hex = "C4B49A"
        cone(p0, p1, ra, rb, hex, 7)
    for k: int in range(4):
        var a: float = float(s) * 0.897 + 0.22
        var spread: float = 0.07 + 0.03 * float(s % 3)
        var lean: float = 0.14 + 0.045 * float((s + 1) % 4)
        var height: float = 2.12 + 0.1 * float(s % 4)
        if s == 2:
            height = 2.62
        var base: Vector3 = Vector3(cos(a) * spread, 0.14, sin(a) * spread)
        var tip: Vector3 = Vector3(cos(a) * (spread + lean), height, sin(a) * (spread + lean * 0.84))
        var radius: float = 0.058 + 0.007 * float(s % 3)
        var t: float = 0.16 + 0.16 * float(k)
        var p: Vector3 = base.lerp(tip, t)
        var ang: float = float(s) * 0.7 + float(k) * 1.35
        var ox: float = cos(ang) * (radius + 0.024)
        var oz: float = sin(ang) * (radius + 0.024)
        var hang: float = 0.18 + 0.06 * float(k % 3)
        var start: Vector3 = Vector3(p.x + ox, p.y, p.z + oz)
        var end: Vector3 = Vector3(p.x + ox * 1.85, maxf(p.y - hang, 0.22), p.z + oz * 1.85)
        var hex: String = "E6D8C0"
        if k % 3 == 1:
            hex = "CDBBA0"
        if k % 3 == 2:
            hex = "B7A890"
        beam(start, end, 0.026, hex)
        var curl: Vector3 = Vector3(end.x + cos(ang) * 0.07, maxf(end.y - 0.06, 0.18), end.z + sin(ang) * 0.07)
        beam(end, curl, 0.022, hex)
    for b: int in range(3):
        var a: float = float(s) * 0.897 + 0.22
        var spread: float = 0.07 + 0.03 * float(s % 3)
        var lean: float = 0.14 + 0.045 * float((s + 1) % 4)
        var height: float = 2.12 + 0.1 * float(s % 4)
        if s == 2:
            height = 2.62
        var base: Vector3 = Vector3(cos(a) * spread, 0.14, sin(a) * spread)
        var tip: Vector3 = Vector3(cos(a) * (spread + lean), height, sin(a) * (spread + lean * 0.84))
        var t: float = 0.48 + 0.14 * float(b)
        var origin: Vector3 = base.lerp(tip, t)
        var ang: float = float(s) * 0.9 + float(b) * 2.05 + 0.35
        var reach: float = 0.36 + 0.08 * float((s + b) % 3)
        var rise: float = 0.14 + 0.06 * float(b % 2)
        var end: Vector3 = Vector3(origin.x + cos(ang) * reach, origin.y + rise, origin.z + sin(ang) * reach)
        var hex: String = "C9B89A"
        if b % 2 == 1:
            hex = "B5A488"
        rod(origin, end, 0.022, hex, 6)


func _crown(s: int) -> void:
    for b: int in range(3):
        for n: int in range(6):
            var a: float = float(s) * 0.897 + 0.22
            var spread: float = 0.07 + 0.03 * float(s % 3)
            var lean: float = 0.14 + 0.045 * float((s + 1) % 4)
            var height: float = 2.12 + 0.1 * float(s % 4)
            if s == 2:
                height = 2.62
            var base: Vector3 = Vector3(cos(a) * spread, 0.14, sin(a) * spread)
            var tip: Vector3 = Vector3(cos(a) * (spread + lean), height, sin(a) * (spread + lean * 0.84))
            var t: float = 0.48 + 0.14 * float(b)
            var origin: Vector3 = base.lerp(tip, t)
            var ang: float = float(s) * 0.9 + float(b) * 2.05 + 0.35
            var reach: float = 0.36 + 0.08 * float((s + b) % 3)
            var rise: float = 0.14 + 0.06 * float(b % 2)
            var end: Vector3 = Vector3(origin.x + cos(ang) * reach, origin.y + rise, origin.z + sin(ang) * reach)
            var la: float = ang + float(n) * 1.047 - 0.55
            var origin_l: Vector3 = end.lerp(origin, 0.1 * float(n % 3))
            origin_l.y += 0.02 * float(n % 2)
            var dir: Vector3 = Vector3(cos(la), -0.32 - 0.05 * float(n % 3), sin(la)).normalized()
            var hex_a: String = "4F7D70"
            var hex_b: String = "6A9A88"
            if (s + b + n) % 4 == 1:
                hex_a = "3F6B60"
                hex_b = "5C8C7C"
            elif (s + b + n) % 4 == 2:
                hex_a = "5A8C7A"
                hex_b = "7AAB98"
            elif (s + b + n) % 4 == 3:
                hex_a = "4A7568"
                hex_b = "6B9A8A"
            var llen: float = 0.12 + 0.02 * float(n % 3)
            var lwid: float = 0.032 + 0.006 * float((n + s) % 2)
            _leaf(origin_l, dir, llen, lwid, hex_a, hex_b)
    for n: int in range(7):
        var a: float = float(s) * 0.897 + 0.22
        var spread: float = 0.07 + 0.03 * float(s % 3)
        var lean: float = 0.14 + 0.045 * float((s + 1) % 4)
        var height: float = 2.12 + 0.1 * float(s % 4)
        if s == 2:
            height = 2.62
        var tip: Vector3 = Vector3(cos(a) * (spread + lean), height, sin(a) * (spread + lean * 0.84))
        var la: float = float(n) * 0.897 + float(s) * 0.28
        var origin_l: Vector3 = tip + Vector3(cos(la) * 0.035, -0.03 + 0.025 * float(n % 3), sin(la) * 0.035)
        var dir: Vector3 = Vector3(cos(la) * 0.48, 0.78, sin(la) * 0.48).normalized()
        if n % 2 == 1:
            dir = Vector3(cos(la), 0.18, sin(la)).normalized()
        var hex_a: String = "568878"
        var hex_b: String = "74A494"
        if n % 2 == 1:
            hex_a = "3E6A5E"
            hex_b = "629484"
        var llen: float = 0.13
        if s == 2 and n == 0:
            llen = 0.16
        _leaf(origin_l, dir, llen, 0.034, hex_a, hex_b)


func _leaf(origin: Vector3, dir: Vector3, length: float, width: float, hex_a: String, hex_b: String) -> void:
    var side: Vector3 = dir.cross(Vector3(0.0, 1.0, 0.0))
    if side.length() < 0.15:
        side = dir.cross(Vector3(1.0, 0.0, 0.0))
    side = side.normalized()
    var mid: Vector3 = origin + dir * (length * 0.4)
    var left: Vector3 = mid + side * width
    var right: Vector3 = mid - side * width
    var tip: Vector3 = origin + dir * length
    tri(origin, left, tip, hex_a)
    tri(origin, tip, right, hex_b)
