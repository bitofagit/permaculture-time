extends SceneTree
## Bake the immutable relief once with Godot --headless --script
## res://tools/survey_relief.gd. Rebuild after a new valley sculpt.
## North is +Z, east is -X. The pixel centres are one metre apart.
## This texture supplies colour only. Pins never snap to these samples.
const V:=preload("res://sim/valley.gd")
const R:=V.Reach
const N:=int(R.T.LIMIT*2.)
func _initialize()->void:
    var heights:=PackedFloat32Array()
    heights.resize(N*N)
    for row:int in N:
        for col:int in N:
            heights[row*N+col]=V.height(R.MAX.x-col-.5,R.MAX.y-row-.5)
    var paper:=Image.create(N,N,false,Image.FORMAT_RGB8)
    var rng:=RandomNumberGenerator.new()
    rng.seed=3221
    var moss:=Color("AFBD87")
    var meadow:=Color("D4D39C")
    var hill:=Color("E6CD94")
    var top:=Color("B59872")
    for row:int in N:
        for col:int in N:
            var i:=row*N+col
            var h:=heights[i]
            var left:=heights[maxi(col-1,0)+row*N]
            var up:=heights[col+N*maxi(row-1,0)]
            var c:=moss.lerp(meadow,smoothstep(-6.,11.,h)).lerp(hill,smoothstep(11.,26.,h)).lerp(top,smoothstep(26.,55.,h))
            var light:=1.+.18*clampf(h*2.-left-up,-1.,1.)+rng.randf_range(-.022,.022)
            if floori(h/5.)!=floori(left/5.) or floori(h/5.)!=floori(up/5.):light-=.137
            paper.set_pixel(col,row,Color(c.r*light,c.g*light,c.b*light))
    var ok:=paper.save_png("res://art/parish_relief.png")
    print("SURVEY RELIEF ",ok)
    quit(ok)
