extends SceneTree
const Field:=preload("res://sim/rain_field.gd")
const V:=preload("res://sim/valley.gd")

func arrays_equal(a:Field,b:Field) -> bool:
    return (a.surface==b.surface and a.absorbed==b.absorbed and a.peak==b.peak
        and a.transport==b.transport and a.target==b.target and a.flow==b.flow
        and a.tick==b.tick and a.strongest==b.strongest and a.stored_ml==b.stored_ml
        and a.input_ml==b.input_ml and a.exported_ml==b.exported_ml)

func valid(f:Field) -> bool:
    var absorbed:=0
    for i:int in V.COUNT:
        if f.surface[i]<0 or f.absorbed[i]<0 or f.peak[i]<f.surface[i]:return false
        absorbed+=f.absorbed[i]
    return f.stored_ml==absorbed and f.balance_error()==0 and f.exported_ml>=0

func _initialize() -> void:
    var a:=Field.new()
    var b:=Field.new()
    for step:int in 38:b.advance()
    b.reset()
    var start:=Time.get_ticks_msec()
    for step:int in Field.END:
        a.advance()
        b.advance()
        if not valid(a) or not valid(b) or not arrays_equal(a,b):
            printerr("Mismatch at step ",step+1)
            quit(1)
            return
    print("PASS identical at ",a.tick," ticks, residual ",a.balance_error()," mL. Time ",Time.get_ticks_msec()-start," ms")
    print("rain=",a.input_ml," into soil=",a.stored_ml," runoff=",a.exported_ml," standing=",a.standing()," peak=",a.peak[a.strongest]," at ",V.position_of(a.strongest))
    for p:Vector2 in [Vector2(0,23),Vector2(0,11),Vector2(7,14),Vector2(-5,8),V.HOLLOW,Vector2(2,-5),Vector2(0,0),Vector2(0,-4)]:
        var i:=V.cell(p)
        print(p," peak=",a.peak[i]," soil=",a.absorbed[i]," transport=",a.transport[i]," surface=",a.surface[i])
    a.advance()
    # Unworked ground, remeasured against the 0.2.49 valley and paved courtyard.
    var ok:=arrays_equal(a,b) and a.input_ml==243721467 and a.stored_ml==163627778 and a.exported_ml==35339591 and a.standing()==44754098
    ok=ok and a.peak[a.strongest]==1285397 and a.strongest==V.cell(Vector2(2,-5))
    ok=ok and a.drainage[V.cell(V.SPAWN)]==27
    quit(0 if ok else 2)
