extends "res://render_3d/joinery.gd"

func build() -> void:
    _plinth()
    _ground()
    _erosion()
    _pasture()
    _forest()
    _cacao_row()
    _bananas()
    _buildings()
    _clutter()

func _plinth() -> void:
    box(Vector3(0.0, -0.348, 0.0), Vector3(7.0, 0.064, 7.0), "16110E")
    box(Vector3(0.0, -0.302, 0.0), Vector3(7.06, 0.026, 7.06), "9A7E48")
    box(Vector3(0.0, -0.246, 0.0), Vector3(6.98, 0.086, 6.98), "8C3424")
    box(Vector3(0.0, -0.164, 0.0), Vector3(7.0, 0.078, 7.0), "C24E30")
    box(Vector3(0.0, -0.09, 0.0), Vector3(6.96, 0.07, 6.96), "A33C28")
    box(Vector3(0.0, -0.03, 0.0), Vector3(7.0, 0.05, 7.0), "6E4A2C")
    box(Vector3(0.0, -0.008, 0.0), Vector3(6.98, 0.016, 6.98), "5A4A28")

func _ground() -> void:
    box(Vector3(-0.15, 0.012, 1.55), Vector3(6.55, 0.024, 3.55), "8E7A36")
    box(Vector3(-1.55, 0.018, 1.85), Vector3(3.35, 0.02, 2.55), "A33A26")
    box(Vector3(-2.05, 0.022, 0.95), Vector3(2.15, 0.018, 1.45), "C4522C")
    box(Vector3(0.55, 0.014, -1.35), Vector3(5.35, 0.028, 3.85), "245428")
    box(Vector3(-0.85, 0.016, -2.15), Vector3(3.15, 0.022, 2.15), "1E4A24")
    box(Vector3(1.95, 0.02, 0.35), Vector3(2.35, 0.02, 2.05), "3A6A30")
    box(Vector3(-0.35, 0.018, -0.15), Vector3(2.25, 0.02, 1.55), "4A6A32")

func _erosion() -> void:
    for i: int in range(6):
        box(Vector3(-2.45 + float(i) * 0.28, 0.03, 2.35 - float(i) * 0.32), Vector3(1.25, 0.028, 0.32), "B43C24")
        box(Vector3(-2.25 + float(i) * 0.22, 0.036, 2.15 - float(i) * 0.3), Vector3(0.24, 0.02, 0.95), "7A2A1C")
        box(Vector3(-1.85 + float(i) * 0.18, 0.026, 1.55 - float(i) * 0.22), Vector3(0.85, 0.018, 0.22), "D46A3A")

func _pasture() -> void:
    for i: int in range(8):
        cone(Vector3(-2.85 + float(i % 4) * 0.62, 0.02, 2.55 - float(i / 4) * 0.55), Vector3(-2.82 + float(i % 4) * 0.62, 0.15 + float(i % 3) * 0.03, 2.52 - float(i / 4) * 0.55), 0.07, 0.02, "7A7434", 5)
        cone(Vector3(-0.55 + float(i % 4) * 0.48, 0.02, 2.65 - float(i / 4) * 0.42), Vector3(-0.52 + float(i % 4) * 0.48, 0.12, 2.62 - float(i / 4) * 0.42), 0.06, 0.018, "8A7A38", 5)
    for i: int in range(4):
        beam(Vector3(-3.15, 0.22, 2.85 - float(i) * 0.62), Vector3(-1.05, 0.2, 2.78 - float(i) * 0.62), 0.034, "6A4A2C")
        rod(Vector3(-3.15, 0.02, 2.85 - float(i) * 0.62), Vector3(-3.15, 0.38, 2.85 - float(i) * 0.62), 0.028, "5A3C22", 5)
    rod(Vector3(-1.05, 0.02, 2.85), Vector3(-1.05, 0.36, 2.85), 0.028, "5A3C22", 5)
    rod(Vector3(-1.05, 0.02, 0.99), Vector3(-1.05, 0.34, 0.99), 0.028, "5A3C22", 5)
    box(Vector3(-2.95, 0.08, 0.35), Vector3(0.38, 0.12, 0.28), "6A5A48")
    box(Vector3(-2.55, 0.07, -0.15), Vector3(0.32, 0.1, 0.26), "5A5044")
    box(Vector3(-3.05, 0.06, 1.15), Vector3(0.28, 0.08, 0.22), "4A6A38")

func _forest() -> void:
    for i: int in range(7):
        _canopy(-2.55 + float(i % 4) * 1.55 + float(i % 2) * 0.16, -2.55 + float(i / 4) * 1.05, 2.42 + float(i % 3) * 0.2, i)
    for i: int in range(4):
        _canopy(-1.85 + float(i) * 1.35, -1.35 + float(i % 2) * 0.22, 2.05 + float(i % 3) * 0.12, i + 3)

func _canopy(x: float, z: float, h: float, k: int) -> void:
    rod(Vector3(x, 0.02, z), Vector3(x + 0.05 * float(k % 3 - 1), h * 0.5, z + 0.03), 0.078, "4A3220", 6)
    cone(Vector3(x, h * 0.36, z), Vector3(x + 0.04, h * 0.7, z - 0.03), 0.68, 0.34, "1A4A22", 6)
    cone(Vector3(x - 0.06, h * 0.58, z + 0.05), Vector3(x + 0.03, h * 0.9, z), 0.52, 0.14, "2E6A2C", 6)
    cone(Vector3(x + 0.08, h * 0.72, z - 0.06), Vector3(x, minf(h, 3.18), z + 0.02), 0.36, 0.07, "3C7A32", 6)
    box(Vector3(x + 0.2, h * 0.6, z + 0.16), Vector3(0.5, 0.14, 0.38), "245828")

func _cacao_row() -> void:
    for i: int in range(7):
        _cacao(-0.55 + float(i % 4) * 0.82, -1.75 + float(i / 4) * 0.88 + float(i % 2) * 0.18, i)

func _cacao(x: float, z: float, k: int) -> void:
    rod(Vector3(x, 0.02, z), Vector3(x + 0.03, 1.12 + float(k % 3) * 0.07, z), 0.052, "5A3A24", 6)
    cone(Vector3(x, 0.82, z), Vector3(x, 1.42, z), 0.46, 0.12, "2A5C28", 6)
    box(Vector3(x - 0.1, 1.18, z + 0.07), Vector3(0.52, 0.13, 0.4), "347034")
    cone(Vector3(x + 0.055, 0.4, z + 0.045), Vector3(x + 0.055, 0.6, z + 0.045), 0.052, 0.028, "C88828", 5)
    cone(Vector3(x - 0.048, 0.56, z - 0.04), Vector3(x - 0.048, 0.76, z - 0.04), 0.048, 0.026, "B83228", 5)
    if k % 2 == 0:
        cone(Vector3(x + 0.038, 0.7, z - 0.048), Vector3(x + 0.038, 0.88, z - 0.048), 0.046, 0.024, "D49A30", 5)
    if k % 3 == 0:
        cone(Vector3(x - 0.04, 0.34, z + 0.05), Vector3(x - 0.04, 0.52, z + 0.05), 0.044, 0.022, "6A8A32", 5)

func _bananas() -> void:
    for i: int in range(5):
        _banana(1.55 + float(i) * 0.34, 1.15 - float(i % 2) * 0.32, i)
    _banana(0.85, 0.55, 2)
    _banana(2.55, 0.25, 4)

func _banana(x: float, z: float, k: int) -> void:
    rod(Vector3(x, 0.02, z), Vector3(x + 0.035, 1.02 + float(k % 3) * 0.09, z - 0.025), 0.058, "C4B05A", 6)
    for j: int in range(4):
        _leaf(x, z, k, j)

func _leaf(x: float, z: float, k: int, j: int) -> void:
    tri(Vector3(x, 0.92, z), Vector3(x + cos(float(j) * 1.35 + float(k) * 0.32) * 0.56, 1.16 + float(j % 2) * 0.07, z + sin(float(j) * 1.35 + float(k) * 0.32) * 0.56), Vector3(x + cos(float(j) * 1.35 + float(k) * 0.32) * 0.2, 0.7, z + sin(float(j) * 1.35 + float(k) * 0.32) * 0.2), "3A8A30")
    tri(Vector3(x, 0.92, z), Vector3(x + cos(float(j) * 1.35 + float(k) * 0.32) * 0.48, 1.22, z + sin(float(j) * 1.35 + float(k) * 0.32) * 0.48), Vector3(x + cos(float(j) * 1.35 + float(k) * 0.32) * 0.56, 0.86, z + sin(float(j) * 1.35 + float(k) * 0.32) * 0.56), "4A9A38")

func _buildings() -> void:
    box(Vector3(-0.45, 0.46, 1.72), Vector3(1.18, 0.84, 0.96), "E8D8B8")
    box(Vector3(-0.45, 0.08, 1.72), Vector3(1.26, 0.12, 1.04), "6A4A30")
    tri(Vector3(-1.12, 0.9, 1.18), Vector3(0.22, 0.9, 1.18), Vector3(-0.45, 1.48, 1.72), "9A3E2A")
    tri(Vector3(-1.12, 0.9, 2.26), Vector3(0.22, 0.9, 2.26), Vector3(-0.45, 1.48, 1.72), "8A3424")
    tri(Vector3(-1.12, 0.9, 1.18), Vector3(-1.12, 0.9, 2.26), Vector3(-0.45, 1.48, 1.72), "A3442C")
    tri(Vector3(0.22, 0.9, 1.18), Vector3(0.22, 0.9, 2.26), Vector3(-0.45, 1.48, 1.72), "7A3224")
    box(Vector3(-0.45, 0.4, 2.22), Vector3(0.28, 0.52, 0.04), "3A6A78")
    box(Vector3(-0.08, 0.54, 2.22), Vector3(0.22, 0.22, 0.04), "C4A050")
    rod(Vector3(-0.88, 0.86, 1.42), Vector3(-0.88, 1.42, 1.42), 0.034, "6A5A48", 6)
    box(Vector3(-0.88, 1.44, 1.42), Vector3(0.12, 0.06, 0.12), "8A7340")
    box(Vector3(2.35, 0.38, 1.85), Vector3(0.78, 0.68, 0.7), "D8C8A0")
    box(Vector3(2.35, 0.07, 1.85), Vector3(0.86, 0.1, 0.78), "5A3A22")
    tri(Vector3(1.9, 0.74, 1.44), Vector3(2.8, 0.74, 1.44), Vector3(2.35, 1.18, 1.85), "3A6A58")
    tri(Vector3(1.9, 0.74, 2.26), Vector3(2.8, 0.74, 2.26), Vector3(2.35, 1.18, 1.85), "2E5A4A")
    tri(Vector3(1.9, 0.74, 1.44), Vector3(1.9, 0.74, 2.26), Vector3(2.35, 1.18, 1.85), "347060")
    tri(Vector3(2.8, 0.74, 1.44), Vector3(2.8, 0.74, 2.26), Vector3(2.35, 1.18, 1.85), "2A5446")
    box(Vector3(2.35, 0.32, 2.22), Vector3(0.22, 0.4, 0.04), "8A3A28")

func _clutter() -> void:
    beam(Vector3(0.45, 0.08, 0.05), Vector3(1.45, 0.09, 0.32), 0.12, "5A3A22")
    beam(Vector3(1.25, 0.07, -0.25), Vector3(2.15, 0.08, 0.08), 0.1, "4A301C")
    beam(Vector3(-0.25, 0.07, -0.45), Vector3(0.45, 0.08, -0.95), 0.09, "6A4428")
    beam(Vector3(1.85, 0.075, -0.85), Vector3(2.65, 0.08, -0.45), 0.11, "5A3820")
    for i: int in range(10):
        cone(Vector3(0.25 + float(i % 5) * 0.5, 0.02, -0.65 - float(i / 5) * 0.52), Vector3(0.27 + float(i % 5) * 0.5, 0.17 + float(i % 3) * 0.035, -0.62 - float(i / 5) * 0.52), 0.11, 0.035, "2E6A2C", 5)
        box(Vector3(1.05 + float(i % 4) * 0.4, 0.055, 0.42 + float(i / 4) * 0.26), Vector3(0.26, 0.07, 0.2), "3A7030")
        cone(Vector3(-0.15 + float(i % 5) * 0.42, 0.02, -1.95 - float(i / 5) * 0.38), Vector3(-0.13 + float(i % 5) * 0.42, 0.2, -1.92 - float(i / 5) * 0.38), 0.1, 0.03, "245828", 5)
    box(Vector3(2.75, 0.1, -2.25), Vector3(0.4, 0.16, 0.3), "5A5044")
    box(Vector3(-2.75, 0.09, -1.85), Vector3(0.34, 0.14, 0.26), "4A6A38")
    cone(Vector3(2.85, 0.02, 0.55), Vector3(2.88, 0.48, 0.52), 0.08, 0.03, "3A6A30", 5)
    box(Vector3(0.15, 0.05, 0.85), Vector3(0.42, 0.06, 0.28), "C4A050")
    rod(Vector3(-1.55, 0.04, 0.55), Vector3(-1.35, 0.05, 0.72), 0.04, "8A7340", 6)
