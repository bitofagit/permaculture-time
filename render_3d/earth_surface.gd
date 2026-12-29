extends RefCounted
## GPU window follows the active camera. Repaint at most 36 small image
## blocks on a crossing. No terrain mesh, collision rebuild or per-step node.
const Earth:=preload("res://sim/earth.gd")
const N:=6
const SIDE:=Earth.SIDE
var photo:=Image.create(N*SIDE,N*SIDE,false,Image.FORMAT_L8)
var age:=Image.create(N,N,false,Image.FORMAT_L8)
var feed:=ImageTexture.new()
var wear:=ImageTexture.new()
var centre:=Vector2i(9999,9999)
var revision:=-1
var surfaces:Array[ShaderMaterial]=[]
var delay:=0.
var film:=-1.
var count:=0

func setup(ground:ShaderMaterial,valley:ShaderMaterial,grass:ShaderMaterial)->void:
    surfaces=[ground,valley,grass]
    photo.fill(Earth.FLAT)
    feed=ImageTexture.create_from_image(photo)
    wear=ImageTexture.create_from_image(age)
    for mat:ShaderMaterial in surfaces:
        mat.set_shader_parameter("tread_map",feed)
        mat.set_shader_parameter("tread_age",wear)

func sync(soil:Earth,p:Vector2,dt:float,high:bool,immediate:bool)->void:
    var wet:=snappedf(clampf(soil.film/9500.,0.,1.),.025)
    if wet!=film:
        film=wet
        for mat:ShaderMaterial in surfaces:mat.set_shader_parameter("rain_film",film)
    var key:=Earth.square(p)
    delay-=dt
    if key==centre:
        if revision==soil.version:return
        if delay>0. and not immediate:return
    delay=.042 if high else .095
    revision=soil.version
    centre=key
    var origin:=centre-Vector2i(3,3)
    photo.fill(Earth.FLAT)
    age.fill(Color.BLACK)
    for x:int in N:
        for z:int in N:
            var k:=origin+Vector2i(x,z)
            if not soil.tiles.has(k):continue
            photo.blit_rect(soil.tiles[k],Rect2i(0,0,SIDE,SIDE),Vector2i(x,z)*SIDE)
            age.set_pixel(x,z,Color(soil.strength(k),0,0))
    feed.update(photo)
    wear.update(age)
    count+=1
    for mat:ShaderMaterial in surfaces:mat.set_shader_parameter("tread_origin",Vector2(origin*Earth.M))
