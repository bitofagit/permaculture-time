class_name FieldInk
extends Control
const INK:=Color("112d2b")
const NIGHT:=Color("0d2424ed")
const SNOW:=Color("fff9e6")
const BRASS:=Color("ffda82")
const BRONZE:=Color("af7238")
const MINT:=Color("97ecdf")
const PALE:=Color("dce9d9")
var display:=FontVariation.new()
var ui:=FontVariation.new()
var bold:=FontVariation.new()
var caps:=FontVariation.new()
var hits:Dictionary[Key,Rect2]={}
var styles:Dictionary[String,StyleBoxFlat]={}

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    var weight:=TextServerManager.get_primary_interface().name_to_tag("wght")
    display.base_font=preload("res://art/Fraunces.ttf")
    display.variation_opentype={weight:590.}
    for f:FontVariation in [ui,bold,caps]:
        f.base_font=preload("res://art/DMSans.ttf")
        f.variation_opentype={weight:520. if f==ui else 730.}
    caps.spacing_glyph=2

func panel(r:Rect2,tone:Color=NIGHT,rad:int=16,edge:Color=Color.TRANSPARENT) -> void:
    var key:=tone.to_html()+str(rad)+edge.to_html()
    if not styles.has(key):
        var style:=StyleBoxFlat.new()
        style.set_corner_radius_all(rad)
        style.bg_color=tone
        style.border_color=edge
        if edge.a>0.:style.set_border_width_all(1)
        style.corner_detail=10
        styles[key]=style
    draw_style_box(styles[key],r)

func txt(p:Vector2,msg:String,px:int=20,tone:Color=SNOW,font:Font=ui,align:HorizontalAlignment=HORIZONTAL_ALIGNMENT_LEFT,w:float=-1.) -> void:
    draw_string(font,p,msg,align,w,px,tone)

func centre(p:Vector2,msg:String,px:int,tone:Color=SNOW,font:Font=bold) -> void:
    txt(p-Vector2(250,0),msg,px,tone,font,HORIZONTAL_ALIGNMENT_CENTER,500)

func legend(p:Vector2,key:Key,cap:String,msg:String,main:bool=false) -> float:
    var width:=ceilf(bold.get_string_size(cap,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x)+18
    var full:=width+ceilf(ui.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x)+10
    var hit:=Rect2(p-Vector2(5,29),Vector2(full+12,44))
    hits[key]=hit
    var hover:=hit.has_point(get_local_mouse_position())
    var colour:=BRASS if main else PALE
    if hover:colour=MINT
    panel(Rect2(p-Vector2(0,23),Vector2(width,31)),colour,7)
    centre(p+Vector2(width*.5,-1),cap,17,INK)
    txt(p+Vector2(width+9,0),msg,18,colour if hover or main else SNOW,ui)
    return full+23.

func roundel(p:Vector2,r:float) -> void:
    draw_circle(p,r+3,Color("132d2b"),true,-1,true)
    draw_circle(p,r,BRONZE,true,-1,true)
    draw_arc(p,r-1.,-PI,.1,48,BRASS,2.8,true)
    draw_circle(p,r-4,INK,true,-1,true)
    draw_arc(p,r-7.,0.,TAU,64,Color("917249"),1,true)

func drop(p:Vector2,r:float,tone:Color) -> void:
    var vertices:=PackedVector2Array([p+Vector2(0,-r*1.65)])
    for i:int in 25:
        vertices.append(p+Vector2.from_angle(-.56+i*(PI+1.12)/24.)*r)
    draw_colored_polygon(vertices,tone)
    draw_arc(p,r*.62,1.9,2.95,18,INK,maxf(1.5,r*.14),true)

func goggles(p:Vector2) -> void:
    draw_line(p-Vector2(32,0),p+Vector2(32,0),BRONZE,7,true)
    for s:float in [-1.,1.]:
        var c:=p+Vector2(14*s,0)
        draw_circle(c,12.,BRASS,true,-1,true)
        draw_circle(c,9.,Color("246e77"),true,-1,true)
        draw_arc(c,6.,3.4,4.95,16,SNOW,2,true)

func mood(p:Vector2,wet:bool) -> void:
    if wet:
        for x:int in [-12,0,12]:
            draw_circle(p+Vector2(x,-5 if x!=0 else -11),8. if x else 11.,SNOW,true,-1,true)
            draw_line(p+Vector2(x,7),p+Vector2(x-4,16),MINT,3,true)
    else:
        draw_circle(p,11.,BRASS,true,-1,true)
        for k:int in 8:
            var v:=Vector2.from_angle(k*PI*.25)
            draw_line(p+v*15,p+v*21,BRASS,2.5,true)
