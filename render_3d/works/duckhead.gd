extends "res://render_3d/joinery.gd"

func build()->void:
    _neck()
    _head()
    _bill()
    _eyes()
    _tufts()

func _neck()->void:
    var pts: Array[Vector3] = [
        Vector3(0.000, 0.000, 0.000),
        Vector3(0.008, 0.038, -0.014),
        Vector3(0.006, 0.078, -0.028),
        Vector3(-0.005, 0.118, -0.020),
        Vector3(-0.003, 0.154, 0.006),
        Vector3(0.000, 0.186, 0.036)
    ]
    var rads: Array[float] = [0.052, 0.048, 0.044, 0.041, 0.038, 0.036]
    var cols: Array[String] = ["EFE8DC", "E6DDD0", "F3EEE4", "E4DCCC", "EDE6D8"]
    for i: int in range(pts.size() - 1):
        var a: Vector3 = pts[i]
        var b: Vector3 = pts[i + 1]
        var r1: float = rads[i]
        var r2: float = rads[i + 1]
        var hex: String = cols[i]
        cone(a, b, r1, r2, hex, 8)
    var ruff_y: Array[float] = [0.032, 0.068, 0.104, 0.142]
    var ruff_z: Array[float] = [-0.008, -0.022, -0.018, 0.002]
    var ruff_w: Array[float] = [0.078, 0.074, 0.070, 0.066]
    var ruff_c: Array[String] = ["E8E0D2", "F0EADF", "E2D8C8", "EBE3D6"]
    for j: int in range(ruff_y.size()):
        var lean: float = 0.004 if j % 2 == 0 else -0.003
        box(Vector3(lean, ruff_y[j], ruff_z[j]), Vector3(ruff_w[j], 0.024, 0.038), ruff_c[j])
    rod(Vector3(0.000, 0.000, 0.000), Vector3(0.002, 0.028, -0.006), 0.046, "E4DCCC", 8)

func _head()->void:
    box(Vector3(0.000, 0.240, 0.070), Vector3(0.128, 0.118, 0.112), "F3EEE4")
    box(Vector3(-0.003, 0.248, 0.086), Vector3(0.112, 0.096, 0.078), "EFE8DC")
    box(Vector3(0.004, 0.292, 0.058), Vector3(0.096, 0.050, 0.086), "F7F3EA")
    box(Vector3(-0.056, 0.234, 0.064), Vector3(0.034, 0.076, 0.072), "E8E0D2")
    box(Vector3(0.058, 0.232, 0.060), Vector3(0.032, 0.072, 0.070), "E4DCCC")
    box(Vector3(0.000, 0.206, 0.042), Vector3(0.088, 0.046, 0.068), "D8D0C2")
    box(Vector3(0.000, 0.262, 0.112), Vector3(0.076, 0.044, 0.038), "F3EEE4")
    box(Vector3(-0.002, 0.222, 0.108), Vector3(0.070, 0.036, 0.034), "E8E0D2")
    cone(Vector3(0.000, 0.246, 0.012), Vector3(-0.004, 0.250, -0.028), 0.050, 0.030, "E8E0D2", 8)
    cone(Vector3(0.000, 0.286, 0.048), Vector3(0.002, 0.318, 0.042), 0.042, 0.024, "F7F3EA", 8)
    box(Vector3(0.000, 0.198, 0.078), Vector3(0.062, 0.028, 0.040), "E6DDD0")

func _bill()->void:
    box(Vector3(0.002, 0.228, 0.168), Vector3(0.076, 0.028, 0.094), "E0892A")
    box(Vector3(0.000, 0.208, 0.160), Vector3(0.068, 0.024, 0.082), "C46E1C")
    box(Vector3(0.001, 0.234, 0.150), Vector3(0.070, 0.018, 0.030), "D47822")
    cone(Vector3(0.002, 0.224, 0.210), Vector3(0.000, 0.220, 0.250), 0.034, 0.020, "F0A03C", 7)
    cone(Vector3(0.000, 0.208, 0.196), Vector3(0.000, 0.210, 0.236), 0.028, 0.016, "C96A18", 7)
    box(Vector3(-0.020, 0.230, 0.186), Vector3(0.024, 0.014, 0.038), "C96A18")
    box(Vector3(0.022, 0.229, 0.184), Vector3(0.022, 0.014, 0.036), "D0701A")
    box(Vector3(0.000, 0.216, 0.214), Vector3(0.048, 0.012, 0.028), "B86214")

func _eyes()->void:
    box(Vector3(-0.068, 0.254, 0.076), Vector3(0.024, 0.026, 0.026), "2A2420")
    box(Vector3(0.070, 0.251, 0.074), Vector3(0.024, 0.025, 0.025), "241E1A")
    box(Vector3(-0.064, 0.268, 0.078), Vector3(0.030, 0.016, 0.028), "E4DCCC")
    box(Vector3(0.066, 0.266, 0.076), Vector3(0.028, 0.016, 0.026), "E8E0D2")
    rod(Vector3(-0.070, 0.254, 0.076), Vector3(-0.082, 0.254, 0.078), 0.012, "1C1814", 8)
    rod(Vector3(0.072, 0.251, 0.074), Vector3(0.084, 0.250, 0.076), 0.012, "1A1612", 8)

func _tufts()->void:
    var tx: Array[float] = [-0.036, -0.016, 0.004, 0.024, 0.040]
    var ty: Array[float] = [0.306, 0.312, 0.308, 0.314, 0.304]
    var tz: Array[float] = [0.040, 0.052, 0.036, 0.048, 0.042]
    var tc: Array[String] = ["F7F3EA", "F3EEE4", "EFE8DC", "F7F3EA", "E8E0D2"]
    for k: int in range(tx.size()):
        box(Vector3(tx[k], ty[k], tz[k]), Vector3(0.022, 0.028, 0.024), tc[k])
    box(Vector3(-0.018, 0.300, 0.028), Vector3(0.026, 0.024, 0.022), "EDE6D8")
    box(Vector3(0.016, 0.298, 0.030), Vector3(0.024, 0.022, 0.022), "E4DCCC")
    cone(Vector3(-0.028, 0.188, 0.018), Vector3(-0.034, 0.168, 0.006), 0.018, 0.012, "E8E0D2", 7)
    cone(Vector3(0.026, 0.186, 0.020), Vector3(0.032, 0.166, 0.008), 0.016, 0.012, "E4DCCC", 7)
