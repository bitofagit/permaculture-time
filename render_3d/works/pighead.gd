extends "res://render_3d/joinery.gd"

func _tone(i: int) -> String:
    var tones: Array[String] = ["E8A090", "F0B8A8", "D9897A", "E09A8C", "C97B6E", "F2C4B4", "D48478"]
    return tones[i % 7]

func build() -> void:
    cone(Vector3(0.000, 0.000, -0.055), Vector3(0.000, 0.028, 0.058), 0.108, 0.140, "C97B6E", 8)
    var zs: Array[float] = [0.028, 0.078, 0.128, 0.178]
    var ys: Array[float] = [0.030, 0.078, 0.112, 0.092]
    var rs: Array[float] = [0.138, 0.162, 0.170, 0.148]
    for i: int in range(3):
        cone(Vector3(0.000, ys[i], zs[i] - 0.018), Vector3(0.000, ys[i + 1], zs[i + 1] + 0.012), rs[i], rs[i + 1], _tone(i), 8)
    cone(Vector3(0.000, 0.078, 0.168), Vector3(0.000, 0.048, 0.232), 0.150, 0.118, _tone(2), 8)
    cone(Vector3(0.000, -0.018, 0.072), Vector3(0.000, -0.088, 0.198), 0.128, 0.102, _tone(4), 8)
    cone(Vector3(0.000, 0.038, 0.214), Vector3(0.000, -0.028, 0.292), 0.116, 0.080, _tone(3), 8)
    cone(Vector3(0.000, -0.042, 0.274), Vector3(0.000, -0.108, 0.352), 0.082, 0.062, _tone(0), 8)
    cone(Vector3(0.000, -0.118, 0.338), Vector3(0.000, -0.150, 0.390), 0.064, 0.054, _tone(5), 8)
    rod(Vector3(0.000, -0.150, 0.376), Vector3(0.000, -0.152, 0.408), 0.056, "C97B6E", 8)
    cone(Vector3(0.000, -0.072, 0.228), Vector3(0.000, -0.128, 0.312), 0.072, 0.048, _tone(6), 7)
    cone(Vector3(0.000, 0.108, 0.148), Vector3(0.000, 0.128, 0.198), 0.092, 0.070, _tone(1), 7)
    for n: int in range(2):
        var nx: float = -0.024 if n == 0 else 0.023
        var ny: float = -0.141 if n == 0 else -0.149
        rod(Vector3(nx, ny, 0.398), Vector3(nx, ny - 0.004, 0.422), 0.013, "2A2220", 6)
    for c: int in range(2):
        var cs: float = -1.0 if c == 0 else 1.0
        var cx: float = 0.176 * cs + (0.010 if c == 1 else 0.000)
        var cy: float = -0.018 if c == 0 else -0.006
        var cz: float = 0.152 if c == 0 else 0.170
        cone(Vector3(0.068 * cs, 0.038, 0.118), Vector3(cx, cy, cz), 0.080, 0.054, _tone(c + 2), 7)
    for e: int in range(2):
        var es: float = -1.0 if e == 0 else 1.0
        var ey: float = 0.110 if e == 0 else 0.102
        var ez: float = 0.170 if e == 0 else 0.182
        var look: float = 0.008 if e == 0 else -0.005
        rod(Vector3(0.116 * es, ey, ez), Vector3(0.144 * es, ey + 0.004, ez + 0.020), 0.030, "F4E8D6", 7)
        rod(Vector3(0.138 * es, ey + 0.002, ez + 0.018), Vector3(0.152 * es, ey + 0.006, ez + 0.030), 0.018, "5A3A28", 7)
        rod(Vector3(0.148 * es + look, ey + 0.004, ez + 0.028), Vector3(0.158 * es + look, ey + 0.006, ez + 0.038), 0.012, "1A1412", 6)
    for a: int in range(2):
        var asd: float = -1.0 if a == 0 else 1.0
        var lift: float = 0.000 if a == 0 else 0.016
        var reach: float = 0.000 if a == 0 else 0.024
        cone(Vector3(0.088 * asd, 0.188 + lift, 0.068), Vector3(0.152 * asd, 0.128 + lift, 0.122 + reach), 0.050, 0.074, _tone(a), 7)
        cone(Vector3(0.142 * asd, 0.138 + lift, 0.108 + reach), Vector3(0.184 * asd, 0.028 + lift, 0.172 + reach), 0.076, 0.060, _tone(a + 1), 7)
        cone(Vector3(0.174 * asd, 0.046 + lift, 0.158 + reach), Vector3(0.196 * asd, -0.052 + lift, 0.198 + reach), 0.062, 0.044, _tone(a + 3), 7)
        cone(Vector3(0.098 * asd, 0.172 + lift, 0.084), Vector3(0.148 * asd, 0.098 + lift, 0.138 + reach), 0.030, 0.042, "D47870", 6)
    rod(Vector3(0.166, 0.062, 0.176), Vector3(0.190, 0.054, 0.190), 0.032, "3E3C44", 7)
