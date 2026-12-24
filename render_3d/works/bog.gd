extends "res://render_3d/joinery.gd"

func hummock(cx: float, cz: float, rad: float, h: float, hex: String, hex2: String) -> void:
    cone(Vector3(cx, 0.07, cz), Vector3(cx, 0.07 + h, cz), rad, rad * 0.26, hex, 7)
    cone(Vector3(cx + rad * 0.22, 0.09, cz - rad * 0.16), Vector3(cx + rad * 0.12, 0.09 + h * 0.58, cz - rad * 0.1), rad * 0.52, rad * 0.14, hex2, 6)

func cotton(cx: float, cy: float, cz: float, lean: float, tall: float, stem: String, head: String) -> void:
    rod(Vector3(cx, cy, cz), Vector3(cx + lean, cy + tall, cz + lean * 0.35), 0.013, stem, 5)
    cone(Vector3(cx + lean, cy + tall - 0.012, cz + lean * 0.35), Vector3(cx + lean * 1.2, cy + tall + 0.072, cz + lean * 0.48), 0.04, 0.016, head, 6)

func stake(x: float, z: float, lean_x: float, lean_z: float, h: float, hex: String) -> void:
    rod(Vector3(x, 0.04, z), Vector3(x + lean_x, h, z + lean_z), 0.026, hex, 6)
    rod(Vector3(x + lean_x * 0.92, h - 0.05, z + lean_z * 0.92), Vector3(x + lean_x, h + 0.028, z + lean_z), 0.03, "6A5340", 6)

func stone(cx: float, cy: float, cz: float, sx: float, sy: float, sz: float, hex: String, moss: String) -> void:
    box(Vector3(cx, cy, cz), Vector3(sx, sy, sz), hex)
    box(Vector3(cx + sx * 0.08, cy + sy * 0.42, cz - sz * 0.06), Vector3(sx * 0.62, 0.028, sz * 0.55), moss)

func build() -> void:
    box(Vector3(0.02, 0.035, 0.0), Vector3(2.92, 0.07, 2.88), "3A2E22")
    box(Vector3(-0.18, 0.055, 0.22), Vector3(2.55, 0.05, 2.42), "433628")
    box(Vector3(0.28, 0.062, -0.18), Vector3(2.38, 0.048, 2.28), "3E3226")
    box(Vector3(-0.92, 0.09, 0.08), Vector3(0.92, 0.08, 2.35), "4A3C2A")
    box(Vector3(0.98, 0.088, -0.06), Vector3(0.88, 0.076, 2.28), "463828")
    box(Vector3(0.04, 0.048, -0.08), Vector3(0.46, 0.036, 2.62), "2C241C")
    box(Vector3(0.02, 0.042, 0.55), Vector3(0.52, 0.028, 1.18), "32281E")
    box(Vector3(-0.06, 0.078, 0.62), Vector3(1.22, 0.022, 0.92), "1A2428")
    box(Vector3(-0.18, 0.086, 0.58), Vector3(0.58, 0.02, 0.38), "243238")
    box(Vector3(0.22, 0.084, 0.72), Vector3(0.34, 0.02, 0.22), "2A3A40")
    box(Vector3(0.08, 0.05, -0.95), Vector3(0.38, 0.024, 0.72), "2A2218")
    var di: int = 0
    while di < 9:
        var u: float = float(di) / 8.0
        var dx: float = -1.08 + u * 2.16
        var dz: float = 0.18 + 0.26 * sin(u * PI)
        var dh: float = 0.2 + 0.07 * sin(u * PI * 2.0 + 0.35)
        var peat: String = "4A3424"
        if di % 3 == 0:
            peat = "3C2A1C"
        elif di % 3 == 1:
            peat = "523828"
        box(Vector3(dx, 0.05 + dh * 0.5, dz), Vector3(0.3, dh, 0.26), peat)
        box(Vector3(dx + 0.04, 0.08 + dh, dz - 0.02), Vector3(0.22, 0.05, 0.2), "5A4030")
        di += 1
    stake(-0.92, 0.22, -0.04, 0.03, 0.36, "5A3C28")
    stake(-0.62, 0.38, 0.03, -0.02, 0.4, "4E3422")
    stake(-0.28, 0.44, -0.02, 0.04, 0.34, "624430")
    stake(0.06, 0.42, 0.04, 0.02, 0.38, "543826")
    stake(0.38, 0.36, -0.03, -0.03, 0.33, "5C4030")
    stake(0.7, 0.28, 0.02, 0.04, 0.37, "4A3220")
    stake(1.02, 0.2, -0.05, 0.02, 0.35, "5A3A26")
    stake(-0.46, 0.32, 0.05, 0.01, 0.31, "634832")
    stake(0.54, 0.3, -0.04, -0.02, 0.29, "503624")
    beam(Vector3(-0.88, 0.28, 0.26), Vector3(-0.22, 0.3, 0.42), 0.034, "5A4030")
    beam(Vector3(0.18, 0.27, 0.4), Vector3(0.96, 0.26, 0.22), 0.032, "4E3828")
    hummock(-1.12, 0.72, 0.34, 0.2, "4E6A38", "6A7A3A")
    hummock(-0.78, -0.42, 0.3, 0.18, "3F5A32", "5C7A42")
    hummock(-1.18, -0.88, 0.28, 0.16, "5A6B38", "7A5A38")
    hummock(1.08, 0.58, 0.32, 0.19, "4A6836", "6B7A40")
    hummock(0.86, -0.52, 0.29, 0.17, "3D5A30", "5A7840")
    hummock(1.16, -0.92, 0.26, 0.15, "62743C", "8A6A3C")
    hummock(-0.7, 1.08, 0.24, 0.14, "54703A", "6A8044")
    hummock(0.62, 1.12, 0.22, 0.13, "4C6A36", "7A6240")
    hummock(-1.22, 0.12, 0.2, 0.12, "3A5630", "5C7040")
    hummock(1.2, 0.08, 0.21, 0.12, "456434", "6A5A38")
    cone(Vector3(-0.95, 0.1, 0.55), Vector3(-0.9, 0.26, 0.52), 0.16, 0.05, "6B8A48", 6)
    cone(Vector3(0.92, 0.1, 0.4), Vector3(0.96, 0.24, 0.38), 0.15, 0.048, "5A7A40", 6)
    cone(Vector3(-0.55, 0.1, -1.12), Vector3(-0.52, 0.22, -1.1), 0.14, 0.04, "708848", 6)
    cotton(-1.08, 0.24, 0.7, 0.04, 0.22, "6A7844", "EDE8DC")
    cotton(-1.16, 0.22, 0.62, -0.03, 0.2, "627240", "E4E0D4")
    cotton(-0.74, 0.22, -0.4, 0.05, 0.24, "6E7C48", "F0ECE2")
    cotton(-0.82, 0.2, -0.48, -0.04, 0.18, "667644", "E8E4D8")
    cotton(-1.14, 0.2, -0.86, 0.03, 0.21, "6A7844", "EDE8DC")
    cotton(1.04, 0.24, 0.56, -0.04, 0.23, "627240", "F0ECE2")
    cotton(1.12, 0.22, 0.48, 0.03, 0.19, "6E7C48", "E4E0D4")
    cotton(0.82, 0.22, -0.5, -0.05, 0.22, "667644", "E8E4D8")
    cotton(0.9, 0.2, -0.58, 0.04, 0.18, "6A7844", "EDE8DC")
    cotton(1.12, 0.2, -0.9, -0.03, 0.2, "627240", "F0ECE2")
    cotton(-0.66, 0.2, 1.06, 0.04, 0.19, "6E7C48", "E4E0D4")
    cotton(0.58, 0.2, 1.1, -0.04, 0.21, "667644", "E8E4D8")
    cotton(-0.48, 0.16, 0.92, 0.03, 0.17, "6A7844", "EDE8DC")
    cotton(0.42, 0.16, 0.98, -0.03, 0.16, "627240", "F0ECE2")
    cotton(-1.18, 0.18, 0.14, 0.02, 0.18, "6E7C48", "E4E0D4")
    cotton(1.16, 0.18, 0.1, -0.02, 0.17, "667644", "E8E4D8")
    stone(-1.28, 0.12, 0.42, 0.22, 0.12, 0.18, "6A6458", "4A6836")
    stone(1.26, 0.118, -0.28, 0.2, 0.11, 0.16, "5E5A50", "3F5A32")
    stone(-0.38, 0.09, -1.22, 0.18, 0.08, 0.14, "646056", "54703A")
    stone(0.34, 0.088, 1.28, 0.16, 0.07, 0.13, "6A665C", "4E6A38")
    stone(-1.3, 0.11, -0.55, 0.14, 0.09, 0.12, "58544C", "5A6B38")
    box(Vector3(-0.22, 0.1, 1.18), Vector3(0.2, 0.08, 0.14), "4A3424")
    box(Vector3(1.22, 0.28, -0.08), Vector3(0.07, 0.48, 0.07), "5A3C28")
    rod(Vector3(1.22, 0.5, -0.08), Vector3(1.22, 0.56, -0.08), 0.038, "8A7A48", 7)
    box(Vector3(1.22, 0.4, -0.02), Vector3(0.09, 0.07, 0.028), "3A6A62")
    cone(Vector3(-1.02, 0.12, 1.22), Vector3(-1.02, 0.2, 1.22), 0.055, 0.048, "C8D0C4", 7)
    rod(Vector3(-1.02, 0.2, 1.22), Vector3(-1.02, 0.214, 1.22), 0.05, "3A6A62", 7)
    box(Vector3(0.18, 0.07, -0.42), Vector3(0.16, 0.04, 0.12), "3E2C1E")
    tri(Vector3(-0.42, 0.09, 0.48), Vector3(-0.18, 0.092, 0.7), Vector3(-0.5, 0.09, 0.78), "2A3A40")
    tri(Vector3(0.12, 0.09, 0.5), Vector3(0.38, 0.091, 0.66), Vector3(0.08, 0.09, 0.8), "243238")
