extends "res://render_3d/joinery.gd"

func puff(c: Vector3, axis: Vector3, r0: float, r1: float, hex: String) -> void:
    cone(c - axis, c + axis, r0, r1, hex, 8)

func tuft(root: Vector3, tip: Vector3, r: float, hex: String) -> void:
    cone(root, tip, r, r * 0.22, hex, 7)

func build() -> void:
    var ink: String = "1C1816"
    var soot: String = "2B2521"
    var coal: String = "3C342E"
    var cream: String = "F3EBDD"
    var wool: String = "E6DACA"
    var linen: String = "D4C6B2"
    var rust: String = "8C302A"
    var enamel: String = "A43A32"
    var brass: String = "B8924A"
    var patina: String = "7A6236"
    var iris: String = "6B4324"
    var pupil: String = "241810"
    var glint: String = "F7F1E6"
    var nose_c: String = "161210"
    var tongue_c: String = "C86A70"
    var inner: String = "B88878"
    puff(Vector3(0.0, 0.528, -0.24), Vector3(0.0, 0.012, 0.13), 0.108, 0.120, ink)
    puff(Vector3(0.0, 0.536, -0.04), Vector3(0.0, 0.008, 0.12), 0.122, 0.128, soot)
    puff(Vector3(0.0, 0.522, 0.16), Vector3(0.0, -0.010, 0.12), 0.130, 0.118, ink)
    puff(Vector3(0.0, 0.468, 0.22), Vector3(0.0, -0.028, 0.09), 0.102, 0.086, coal)
    puff(Vector3(0.0, 0.492, -0.30), Vector3(0.0, 0.018, 0.08), 0.092, 0.078, soot)
    puff(Vector3(0.0, 0.455, -0.02), Vector3(0.0, 0.0, 0.16), 0.078, 0.072, linen)
    puff(Vector3(-0.12, 0.50, 0.24), Vector3(0.02, -0.04, 0.04), 0.062, 0.050, ink)
    puff(Vector3(0.125, 0.498, 0.235), Vector3(-0.018, -0.038, 0.042), 0.060, 0.048, soot)
    puff(Vector3(-0.118, 0.50, -0.24), Vector3(0.016, -0.036, -0.03), 0.058, 0.046, ink)
    puff(Vector3(0.122, 0.502, -0.245), Vector3(-0.014, -0.034, -0.028), 0.056, 0.044, coal)
    puff(Vector3(0.0, 0.575, 0.28), Vector3(0.0, 0.055, 0.07), 0.092, 0.078, soot)
    puff(Vector3(0.0, 0.628, 0.34), Vector3(0.0, 0.042, 0.05), 0.076, 0.068, ink)
    puff(Vector3(0.0, 0.455, 0.30), Vector3(0.0, -0.02, 0.04), 0.070, 0.058, cream)
    for i: int in range(7):
        var t: float = float(i) / 6.0
        var x: float = -0.078 + t * 0.156
        var z: float = 0.318 + absf(t - 0.5) * 0.028
        var y: float = 0.438 - absf(t - 0.5) * 0.018
        var hex_f: String = cream
        if i == 1 or i == 5:
            hex_f = wool
        elif i == 3:
            hex_f = linen
        tuft(Vector3(x * 0.55, 0.50, 0.27), Vector3(x, y, z), 0.028, hex_f)
    puff(Vector3(0.0, 0.688, 0.40), Vector3(0.0, 0.018, 0.055), 0.092, 0.086, ink)
    puff(Vector3(0.0, 0.702, 0.455), Vector3(0.0, 0.006, 0.042), 0.084, 0.070, soot)
    puff(Vector3(-0.062, 0.668, 0.455), Vector3(-0.012, -0.008, 0.02), 0.042, 0.034, coal)
    puff(Vector3(0.064, 0.666, 0.452), Vector3(0.010, -0.006, 0.018), 0.040, 0.032, ink)
    puff(Vector3(0.0, 0.658, 0.50), Vector3(0.0, -0.012, 0.055), 0.048, 0.036, cream)
    puff(Vector3(0.0, 0.648, 0.555), Vector3(0.0, -0.008, 0.032), 0.034, 0.026, wool)
    puff(Vector3(0.0, 0.732, 0.455), Vector3(0.0, 0.0, 0.048), 0.022, 0.016, cream)
    puff(Vector3(0.0, 0.688, 0.505), Vector3(0.0, -0.01, 0.038), 0.018, 0.014, wool)
    cone(Vector3(0.0, 0.642, 0.582), Vector3(0.0, 0.638, 0.608), 0.024, 0.018, nose_c, 8)
    box(Vector3(0.0, 0.628, 0.548), Vector3(0.046, 0.022, 0.028), soot)
    tuft(Vector3(0.012, 0.622, 0.552), Vector3(0.028, 0.598, 0.578), 0.016, tongue_c)
    for s: int in range(2):
        var side: float = -1.0 if s == 0 else 1.0
        var ex: float = side * 0.054
        var ez: float = 0.498 if s == 0 else 0.502
        rod(Vector3(ex, 0.708, ez), Vector3(ex, 0.708, ez + 0.028), 0.024, iris, 8)
        rod(Vector3(ex, 0.708, ez + 0.018), Vector3(ex, 0.708, ez + 0.032), 0.012, pupil, 7)
        cone(Vector3(ex + side * 0.008, 0.718, ez + 0.026), Vector3(ex + side * 0.010, 0.724, ez + 0.034), 0.010, 0.006, glint, 6)
        var ear_x: float = side * 0.078
        var tip_x: float = side * (0.118 if s == 0 else 0.108)
        var tip_z: float = 0.368 if s == 0 else 0.382
        cone(Vector3(ear_x, 0.768, 0.408), Vector3(tip_x, 0.920, tip_z), 0.046, 0.012, ink, 6)
        cone(Vector3(ear_x + side * 0.006, 0.778, 0.418), Vector3(tip_x * 0.92, 0.888, tip_z + 0.012), 0.028, 0.008, inner, 6)
        tuft(Vector3(side * 0.04, 0.742, 0.39), Vector3(side * 0.07, 0.80, 0.36), 0.022, coal)
    tuft(Vector3(-0.03, 0.748, 0.40), Vector3(-0.02, 0.812, 0.37), 0.020, soot)
    tuft(Vector3(0.028, 0.746, 0.398), Vector3(0.036, 0.808, 0.368), 0.018, ink)
    for i: int in range(12):
        var a0: float = TAU * float(i) / 12.0
        var a1: float = TAU * float(i + 1) / 12.0
        var y0: float = 0.612 + sin(a0) * 0.012
        var y1: float = 0.612 + sin(a1) * 0.012
        var p0: Vector3 = Vector3(cos(a0) * 0.078, y0, 0.318 + sin(a0) * 0.018)
        var p1: Vector3 = Vector3(cos(a1) * 0.078, y1, 0.318 + sin(a1) * 0.018)
        var hex_c: String = rust if i % 2 == 0 else enamel
        rod(p0, p1, 0.014, hex_c, 6)
    box(Vector3(0.0, 0.572, 0.352), Vector3(0.028, 0.034, 0.022), brass)
    box(Vector3(0.0, 0.548, 0.358), Vector3(0.022, 0.024, 0.016), patina)
    rod(Vector3(0.0, 0.598, 0.348), Vector3(0.0, 0.572, 0.354), 0.008, brass, 6)
    for i: int in range(8):
        var u: float = float(i) / 7.0
        var bx: float = -0.09 + u * 0.18
        var bz: float = -0.28 + u * 0.46
        var by: float = 0.638 + sin(u * PI) * 0.018
        var hex_b: String = ink
        if i % 3 == 0:
            hex_b = coal
        elif i % 3 == 1:
            hex_b = soot
        tuft(Vector3(bx * 0.4, 0.62, bz), Vector3(bx, by + 0.028, bz - 0.02), 0.020, hex_b)
    tuft(Vector3(-0.05, 0.60, -0.34), Vector3(-0.07, 0.64, -0.39), 0.022, soot)
    tuft(Vector3(0.04, 0.598, -0.33), Vector3(0.06, 0.636, -0.385), 0.020, ink)
    puff(Vector3(0.0, 0.545, -0.36), Vector3(0.0, 0.01, 0.03), 0.048, 0.036, coal)

static func bell()->ArrayMesh:
    var m:=preload("res://render_3d/joinery.gd").new()
    m.rod(Vector3(0,.545,.17),Vector3(0,.56,.26),.174,"156157",10)
    m.rod(Vector3(0,.55,.188),Vector3(0,.55,.205),.18,"f9ca54",10)
    for x:float in [-.172,.172]:
        var top:=Vector3(x,.59,.235)
        m.cone(top,top+Vector3.DOWN*.119,.04,.083,"d3902f")
        m.rod(top+Vector3.DOWN*.119,top+Vector3.DOWN*.142,.091,"fee897",9)
    return m.bake()
