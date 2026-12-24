extends "res://render_3d/joinery.gd"


func build() -> void:
    _paint_body()
    _paint_wings()
    _paint_tail()
    _paint_hints()


func _paint_body() -> void:
    box(Vector3(0.000, 0.142, 0.012), Vector3(0.172, 0.044, 0.248), "E8DCC8")
    rod(Vector3(0.000, 0.198, -0.062), Vector3(0.000, 0.192, 0.088), 0.078, "E4D6BE", 8)
    rod(Vector3(0.000, 0.252, -0.128), Vector3(0.004, 0.258, 0.092), 0.128, "F3EEE4", 9)
    cone(Vector3(0.000, 0.246, 0.048), Vector3(0.000, 0.266, 0.248), 0.122, 0.072, "F7F3EA", 8)
    cone(Vector3(0.000, 0.232, 0.176), Vector3(0.000, 0.246, 0.318), 0.080, 0.038, "F8F4EC", 8)
    cone(Vector3(0.000, 0.254, -0.088), Vector3(-0.004, 0.270, -0.228), 0.118, 0.070, "EEE6D8", 8)
    rod(Vector3(0.000, 0.318, -0.086), Vector3(0.002, 0.328, 0.048), 0.070, "F4EFE4", 8)
    cone(Vector3(0.000, 0.292, 0.068), Vector3(0.000, 0.338, 0.162), 0.082, 0.050, "F6F1E7", 8)
    rod(Vector3(-0.062, 0.214, 0.000), Vector3(-0.066, 0.200, 0.000), 0.034, "EDE4D2", 7)
    rod(Vector3(0.064, 0.214, 0.000), Vector3(0.068, 0.200, 0.000), 0.034, "E8DCC8", 7)
    rod(Vector3(-0.038, 0.298, 0.018), Vector3(-0.046, 0.290, -0.078), 0.052, "EFE8DA", 7)
    rod(Vector3(0.040, 0.302, 0.014), Vector3(0.048, 0.294, -0.074), 0.050, "F2EBDD", 7)


func _paint_wings() -> void:
    for wing_i: int in range(2):
        var sx: float = -1.0
        var lift: float = 0.000
        var cream: String = "EDE4D2"
        if wing_i == 1:
            sx = 1.0
            lift = 0.008
            cream = "E8DCC4"
        beam(Vector3(sx * 0.094, 0.286 + lift, 0.098), Vector3(sx * 0.120, 0.268 + lift, -0.148), 0.062, "F1EADF")
        beam(Vector3(sx * 0.110, 0.272 + lift, 0.068), Vector3(sx * 0.134, 0.254 + lift, -0.166), 0.048, cream)
        beam(Vector3(sx * 0.102, 0.258 + lift, 0.038), Vector3(sx * 0.126, 0.242 + lift, -0.186), 0.040, "E4D4B8")
        cone(Vector3(sx * 0.086, 0.292 + lift, 0.116), Vector3(sx * 0.108, 0.278 + lift, 0.018), 0.046, 0.034, "F6F1E7", 7)
        for feather_i: int in range(3):
            var t: float = float(feather_i)
            var z0: float = 0.038 - t * 0.054
            var z1: float = -0.088 - t * 0.046
            var y0: float = 0.276 + lift - t * 0.008
            var y1: float = 0.254 + lift - t * 0.010
            var hex: String = "F4EFE4"
            if feather_i == 1:
                hex = "EDE4D2"
            if feather_i == 2:
                hex = "E6D8C0"
            beam(Vector3(sx * (0.114 + t * 0.006), y0, z0), Vector3(sx * (0.130 + t * 0.004), y1, z1), 0.028, hex)


func _paint_tail() -> void:
    cone(Vector3(0.000, 0.286, -0.198), Vector3(0.006, 0.316, -0.246), 0.058, 0.036, "EEE6D8", 7)
    for tail_i: int in range(3):
        var sx: float = float(tail_i - 1) * 0.034
        var tip_y: float = 0.352
        var tip_z: float = -0.270
        var hex: String = "F3EEE4"
        if tail_i == 0:
            tip_y = 0.344
            tip_z = -0.262
            hex = "E8DCC8"
        if tail_i == 2:
            tip_y = 0.360
            tip_z = -0.268
            hex = "EDE4D2"
        cone(Vector3(sx * 0.55, 0.300, -0.212), Vector3(sx, tip_y, tip_z), 0.026, 0.020, hex, 6)


func _paint_hints() -> void:
    for hint_i: int in range(4):
        var z: float = -0.096 + float(hint_i) * 0.054
        var y: float = 0.346 - float(hint_i) * 0.006
        var hex: String = "EDE4D2"
        if hint_i == 1:
            hex = "E4D4B8"
        if hint_i == 3:
            hex = "E4D4B8"
        rod(Vector3(-0.026, y, z), Vector3(0.028, y - 0.004, z - 0.020), 0.022, hex, 6)
    tri(Vector3(-0.068, 0.248, 0.168), Vector3(-0.038, 0.290, 0.206), Vector3(-0.018, 0.246, 0.236), "F7F3EA")
    tri(Vector3(0.070, 0.250, 0.164), Vector3(0.036, 0.294, 0.204), Vector3(0.016, 0.248, 0.234), "F4EFE4")
