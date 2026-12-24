extends "res://render_3d/joinery.gd"

func build() -> void:
    body_mass()
    head_mass()
    legs_all()
    tail_mass()
    markings()

func body_mass() -> void:
    box(Vector3(0.000, 0.028, 0.118), Vector3(0.086, 0.040, 0.100), "B8893E")
    box(Vector3(0.003, 0.026, 0.018), Vector3(0.098, 0.042, 0.118), "C49A48")
    box(Vector3(-0.002, 0.025, -0.078), Vector3(0.090, 0.038, 0.086), "B3843A")
    box(Vector3(0.001, 0.014, 0.020), Vector3(0.078, 0.022, 0.200), "D4B56C")
    box(Vector3(0.000, 0.030, 0.176), Vector3(0.058, 0.032, 0.048), "C09040")

func head_mass() -> void:
    box(Vector3(0.005, 0.036, 0.228), Vector3(0.064, 0.040, 0.072), "C9A04C")
    cone(Vector3(0.005, 0.032, 0.258), Vector3(0.008, 0.026, 0.322), 0.030, 0.014, "BE9644", 7)
    box(Vector3(0.006, 0.022, 0.246), Vector3(0.048, 0.020, 0.070), "D2B068")
    cone(Vector3(-0.026, 0.044, 0.232), Vector3(-0.048, 0.046, 0.244), 0.016, 0.013, "3A2814", 7)
    cone(Vector3(0.030, 0.044, 0.230), Vector3(0.052, 0.046, 0.242), 0.016, 0.013, "3A2814", 7)
    cone(Vector3(-0.028, 0.045, 0.234), Vector3(-0.050, 0.047, 0.246), 0.013, 0.011, "E8A020", 7)
    cone(Vector3(0.032, 0.045, 0.232), Vector3(0.054, 0.047, 0.244), 0.013, 0.011, "F0B030", 7)
    box(Vector3(0.004, 0.048, 0.214), Vector3(0.050, 0.020, 0.028), "A67C38")

func legs_all() -> void:
    for n: int in range(2):
        var side: float = -1.0 if n == 0 else 1.0
        var reach: float = 0.006 if n == 0 else 0.000
        sprawl(Vector3(side * 0.040, 0.020, 0.128 + reach), Vector3(side * 0.094, 0.016, 0.160 + reach), Vector3(side * 0.120, 0.012, 0.178 + reach), side, 1.0)
        sprawl(Vector3(side * 0.042, 0.020, -0.062), Vector3(side * 0.102, 0.016, -0.094), Vector3(side * 0.126, 0.012, -0.120), side, -1.0)

func sprawl(hip: Vector3, knee: Vector3, foot: Vector3, side: float, face: float) -> void:
    beam(hip, knee, 0.024, "A67C38")
    beam(knee, foot, 0.020, "B8893E")
    box(Vector3(foot.x, 0.012, foot.z), Vector3(0.038, 0.020, 0.042), "C49A48")
    for t: int in range(4):
        var spread: float = (float(t) - 1.5) * 0.020
        var tip: Vector3 = Vector3(foot.x + side * 0.012 + spread * 0.35, 0.010, foot.z + face * 0.030 + spread * face * 0.20)
        beam(Vector3(foot.x, 0.012, foot.z), tip, 0.020, "8F6A30")

func tail_mass() -> void:
    var tones: Array[String] = ["B8893E", "C49A48", "B3843A", "BE9040"]
    var a: Vector3 = Vector3(-0.002, 0.020, -0.118)
    var r: float = 0.026
    for i: int in range(12):
        var u: float = float(i + 1) / 12.0
        var kink: float = 0.018 if i >= 7 else 0.000
        var b: Vector3 = Vector3(0.016 + sin(u * 2.35) * 0.072 + kink, 0.016 - u * 0.004, -0.118 - u * 0.242)
        var r2: float = 0.026 * (1.0 - u) + 0.010
        var hex: String = tones[i % 4]
        if i >= 7:
            hex = "A88848"
        cone(a, b, r, r2, hex, 6)
        a = b
        r = r2
    box(Vector3(0.010, 0.028, -0.168), Vector3(0.024, 0.020, 0.028), "E4D09A")
    box(Vector3(-0.006, 0.027, -0.214), Vector3(0.022, 0.020, 0.026), "DCC88A")

func markings() -> void:
    for s: int in range(2):
        var side: float = -1.0 if s == 0 else 1.0
        box(Vector3(side * 0.052, 0.030, 0.108), Vector3(0.020, 0.022, 0.078), "3A2814")
        box(Vector3(side * 0.054, 0.028, 0.022), Vector3(0.020, 0.022, 0.086), "2E2010")
        box(Vector3(side * 0.050, 0.027, -0.070), Vector3(0.020, 0.022, 0.070), "3A2814")
        box(Vector3(side * 0.034, 0.034, 0.176), Vector3(0.020, 0.020, 0.040), "2E2010")
    for row: int in range(2):
        for col: int in range(6):
            var x: float = -0.018 + float(row) * 0.036 + 0.004 * float(col % 2)
            var z: float = 0.142 - float(col) * 0.040
            var hex: String = "E8D4A4" if (row + col) % 2 == 0 else "DCC88A"
            box(Vector3(x, 0.050, z), Vector3(0.024, 0.020, 0.026), hex)
    box(Vector3(0.002, 0.049, -0.086), Vector3(0.024, 0.020, 0.026), "E4D09A")
    box(Vector3(-0.016, 0.048, -0.048), Vector3(0.022, 0.020, 0.024), "DCC88A")
    box(Vector3(0.018, 0.048, 0.006), Vector3(0.022, 0.020, 0.024), "E8D4A4")
