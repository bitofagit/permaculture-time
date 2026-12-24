extends "res://render_3d/joinery.gd"


func build()->void:
    bank()
    _earthworks()
    _water()
    _rim()
    _habitats()
    _flora()
    _story()


# Feather a level bank into the existing hillside, keeping the saved
# rain-field grid untouched. This wildlife scrape is not irrigation stock.
const V:=preload("res://sim/valley.gd")
const H:=preload("res://sim/holding.gd")
func lip(i:int,outer:bool)->Vector3:
    var a:=TAU*i/32.
    var p:=Vector2(cos(a),sin(a))*(3.12+.22*sin(a*3.) if outer else 1.91)
    var q:=H.MERE+p
    var level:=V.height(q.x,q.y)-H.bank_y()-.095 if outer else .144
    return Vector3(p.x,level,p.y)

func bank()->void:
    for i:int in 32:
        var a:=lip(i,false)
        var b:=lip(i,true)
        var c:=lip(i+1,true)
        var d:=lip(i+1,false)
        tri(a,c,b,"667543")
        tri(a,d,c,"757e45" if i%4 else "706b47")

func _earthworks() -> void:
    # An open ring leaves the water visible from above.
    for i:int in 32:
        var a:=lip(i,false)
        var b:=lip(i+1,false)
        var c:=Vector3(a.x*.845,.05,a.z*.845)
        var d:=Vector3(b.x*.845,.05,b.z*.845)
        tri(a,b,c,"5b6c39")
        tri(b,d,c,"5c5648")
    rod(Vector3(0.0, 0.042, 0.0), Vector3(0.0, 0.054, 0.0), 1.66, "3D4A46", 14)
    for i: int in range(12):
        var a: float = float(i) * TAU / 12.0 + 0.11
        var r: float = 2.12 + 0.05 * sin(float(i) * 1.9)
        var y: float = 0.032 + 0.01 * cos(float(i) * 2.3)
        var moss: String = "4E6A38"
        if i % 3 == 0:
            moss = "6A624C"
        box(Vector3(cos(a) * r, y, sin(a) * r), Vector3(0.22, 0.05, 0.16), moss)


func _water() -> void:
    # Offset shallow patches leave the centre free of concentric steps.
    rod(Vector3(0.,.07,0.),Vector3(0.,.095,0.),1.645,"397c7b",32)
    for j:int in 24:
        var a:=j*TAU/24.
        var b:=(j+1)*TAU/24.
        var p:=Vector3(sin(a),0.,cos(a))
        var q:=Vector3(sin(b),0.,cos(b))
        var edge:=p*1.63+Vector3.UP*.098
        var next:=q*1.63+Vector3.UP*.098
        var rad:=1.33+.17*sin(a*3.)
        var r:=p*rad+Vector3.UP*.098
        var t:=q*(1.33+.17*sin(b*3.))+Vector3.UP*.098
        tri(edge,r,t,"346e66")
        tri(edge,t,next,"346e66")
    for i:int in 13:
        var v:=Vector3(sin(i*16.)*.81,.102,cos(i*1.44)*1.04)
        beam(v,v+Vector3(.083+.04*(i%4),0,.017),.012,"8ebdb0")

func _rim() -> void:
    for i: int in range(16):
        var a: float = float(i) * TAU / 16.0 + 0.04 * sin(float(i) * 1.3)
        var r: float = 1.91 + 0.03 * sin(float(i) * 2.1)
        var tang: Vector3 = Vector3(-sin(a), 0.0, cos(a))
        var mid: Vector3 = Vector3(cos(a) * r, 0.165 + 0.012 * sin(float(i) * 1.7), sin(a) * r)
        var half: float = 0.12 + 0.02 * cos(float(i) * 1.4)
        beam(mid - tang * half, mid + tang * half, 0.09 + 0.012 * sin(float(i)), _stone_hex(i))
        if i % 2 == 0:
            box(mid + Vector3(0.0, 0.052, 0.0), Vector3(0.12, 0.04, 0.10), "4A6B36")


func _stone_hex(i: int) -> String:
    var k: int = i % 6
    if k == 0:
        return "6E6C5A"
    if k == 1:
        return "7A7564"
    if k == 2:
        return "5C5A4C"
    if k == 3:
        return "8A8472"
    if k == 4:
        return "64685A"
    return "736E5C"


func _habitats() -> void:
    for i: int in range(10):
        var a: float = float(i) * TAU / 10.0 + 0.28
        var r: float = 2.16 + 0.04 * sin(float(i) * 2.6)
        var p: Vector3 = Vector3(cos(a) * r, 0.05, sin(a) * r)
        var sx: float = 0.16 + 0.04 * sin(float(i) * 1.8)
        var sz: float = 0.13 + 0.03 * cos(float(i) * 2.2)
        box(p, Vector3(sx, 0.08, sz), _stone_hex(i + 2))
        if i % 3 == 1:
            box(p + Vector3(0.03, 0.07, -0.02), Vector3(sx * 0.7, 0.07, sz * 0.7), _stone_hex(i + 4))
            box(p + Vector3(0.02, 0.12, -0.01), Vector3(0.10, 0.035, 0.09), "4E7038")
        if i % 4 == 0:
            beam(p + Vector3(-0.08, 0.05, 0.04), p + Vector3(0.10, 0.07, -0.05), 0.05, "5A3C26")


func _flora() -> void:
    for i: int in range(12):
        var a: float = float(i) * TAU / 12.0 + 0.19
        if i == 2 or i == 8:
            continue
        var r: float = 1.76 + 0.04 * sin(float(i) * 1.5)
        var base: Vector3 = Vector3(cos(a) * r, 0.11, sin(a) * r)
        _sedge(base, a, i)
    _iris_clump(Vector3(0.55, 0.11, 1.58), 0.4)
    _iris_clump(Vector3(-0.70, 0.11, 1.46), -0.3)
    _iris_clump(Vector3(1.40, 0.11, 0.76), 1.1)
    _bulrush(Vector3(-1.32, 0.10, -0.90), 0)
    _bulrush(Vector3(-1.50, 0.10, -0.60), 1)
    _bulrush(Vector3(-1.16, 0.10, -1.16), 2)
    _bulrush(Vector3(0.40, 0.10, -1.64), 3)


func _sedge(base: Vector3, a: float, i: int) -> void:
    for b: int in range(3):
        var twist: float = a + 0.38 * float(b) - 0.38
        var lean: float = 0.07 + 0.02 * float(b)
        var h: float = 0.30 + 0.05 * sin(float(i + b) * 1.6)
        var tip: Vector3 = base + Vector3(cos(twist) * lean, h, sin(twist) * lean)
        var hex: String = "5A7A38"
        if b % 2 == 0:
            hex = "6B8A42"
        beam(base + Vector3(0.025 * float(b), 0.0, 0.018 * float(b - 1)), tip, 0.022, hex)


func _iris_clump(base: Vector3, yaw: float) -> void:
    for b: int in range(4):
        var twist: float = yaw + 0.30 * float(b) - 0.45
        var tip: Vector3 = base + Vector3(cos(twist) * 0.09, 0.44 + 0.04 * float(b % 3), sin(twist) * 0.09)
        beam(base + Vector3(0.028 * float(b - 1), 0.0, 0.012 * float(b)), tip, 0.026, "3D6B38")
    rod(base + Vector3(0.0, 0.0, 0.02), base + Vector3(0.02, 0.52, 0.03), 0.014, "4A7A40", 5)
    cone(base + Vector3(0.02, 0.50, 0.03), base + Vector3(0.02, 0.60, 0.03), 0.048, 0.018, "D4B03A", 6)
    cone(base + Vector3(0.05, 0.48, 0.01), base + Vector3(0.09, 0.54, 0.00), 0.032, 0.014, "C49A28", 6)


func _bulrush(base: Vector3, i: int) -> void:
    var lean: Vector3 = Vector3(0.04 * sin(float(i) * 1.7), 0.0, 0.03 * cos(float(i)))
    var top: Vector3 = base + Vector3(lean.x, 0.78 + 0.06 * float(i % 3), lean.z)
    rod(base, top, 0.018, "6A5A34", 6)
    cone(top, top + Vector3(lean.x * 0.3, 0.16, lean.z * 0.3), 0.034, 0.028, "4A3020", 7)
    beam(base + Vector3(0.04, 0.0, -0.02), base + Vector3(0.11, 0.48, -0.05), 0.024, "5A7A38")


func _story() -> void:
    box(Vector3(1.52, 0.09, 0.22), Vector3(0.28, 0.07, 0.22), "7A7564")
    box(Vector3(1.36, 0.082, 0.08), Vector3(0.24, 0.06, 0.20), "6E6C5A")
    box(Vector3(1.20, 0.078, -0.06), Vector3(0.22, 0.05, 0.18), "8A8472")
    beam(Vector3(-0.35, 0.16, 1.86), Vector3(0.42, 0.18, 1.80), 0.07, "5C3A24")
    rod(Vector3(1.86, 0.10, -0.55), Vector3(1.98, 0.10, -0.55), 0.035, "8A7A48", 8)
    cone(Vector3(1.98, 0.10, -0.55), Vector3(2.06, 0.08, -0.55), 0.04, 0.03, "6A7A52", 8)
    box(Vector3(-1.92, 0.06, 0.85), Vector3(0.20, 0.09, 0.16), "64685A")
    box(Vector3(-1.86, 0.12, 0.82), Vector3(0.14, 0.05, 0.12), "4A6B36")
    for i: int in range(6):
        var gx: float = 0.92 + 0.09 * float(i % 3)
        var gz: float = 1.18 - 0.08 * float(i / 3)
        box(Vector3(gx, 0.078, gz), Vector3(0.08, 0.04, 0.07), _stone_hex(i + 1))
