class_name KitchenGarden
extends RefCounted
const V:=preload("res://sim/valley.gd")
const Field:=preload("res://sim/rain_field.gd")
const TYPES:=33
const LIMIT:=96
const NAMES:Array[String]=["Orchard Trinity","Shade Garden","Three Sisters","Berry Thicket","Pioneer Blast"]
const GROUPS:Array[Array]=[["apple","broad_bean","daikon"],["lettuce","apple"],["sweetcorn","climbing_bean","squash"],["gooseberry","blackcurrant","comfrey_b14"],["white_clover","daikon","dandelion"]]
const MULT:Array[int]=[20,15,25,18,15]
const BONUS:Array[int]=[2,1,3,2,0]
const STAGES:Array[String]=["Seed","Start","Leaf","Bud","Flower","Mature"]
const PLANT:=6
const DRY:=1
const WET:=2
const DAMP:=0

class Card:
    var id:String
    var title:String
    var layer:String
    var observe:String
    var height:float
    var radius:float
    var days:int
    var minimum:int
    var maximum:int
    var units:int
    var perennial:bool
    func _init(row:Dictionary) -> void:
        id=row["id"]
        title=row["title"]
        layer=row["layer"]
        observe=row["observe"]
        height=row["height"]
        radius=row["spread"]
        days=row["days"]
        minimum=row["low"]*1000
        maximum=row["high"]*1000
        units=row["units"]
        perennial=row["perennial"]
    func span() -> int:return days*14400

static var cards:Array[Card]=[]
static var ids:Dictionary[String,int]={}
# Indices in the parallel arrays refer to individual plants, basket to species.
var kinds:=PackedInt32Array()
var sites:=PackedVector2Array()
var ages:=PackedInt32Array()
var strain:=PackedInt32Array()
var guild:=PackedInt32Array()
var basket:=PackedInt32Array()
var journal:=0

func _init(with_tree:bool=true) -> void:
    if cards.is_empty():
        var raw:Array=JSON.parse_string(FileAccess.get_file_as_string("res://data/plant_book.json"))
        for row:Dictionary in raw:
            var card:=Card.new(row)
            ids[card.id]=cards.size()
            cards.append(card)
    basket.resize(TYPES)
    if with_tree:
        plant(0,V.TREE,5)
        journal=0

static func job(kind:int,initial:int) -> int:return PLANT+kind*6+initial
static func species(code:int) -> int:return floori((code-PLANT)/6.)
static func initial_stage(code:int) -> int:return (code-PLANT)%6
static func recipe(kind:int) -> int:
    for g:int in GROUPS.size():
        if GROUPS[g][0]==cards[kind].id:return g
    return -1

func card(i:int) -> Card:return cards[kinds[i]]
func stage(i:int) -> int:return mini(5,floori(5.*ages[i]/card(i).span()))
func progress(i:int) -> int:return floori(100.*ages[i]/card(i).span())
func discoveries() -> int:
    var n:=0
    for g:int in NAMES.size():
        if journal&(1<<g):n+=1
    return n

func nearest(p:Vector2,radius:float) -> int:
    var idx:=-1
    var best:=radius*radius
    for i:int in sites.size():
        var d:=p.distance_squared_to(sites[i])
        if d<=best:
            best=d
            idx=i
    return idx

func allowed(kind:int,p:Vector2) -> bool:
    if kind<0 or kind>=TYPES or sites.size()>=LIMIT or not p.is_finite():return false
    if maxf(absf(p.x),absf(p.y))>37.:return false
    if p.distance_to(V.MINT)<.65 or p.distance_to(V.NETTLE)<.65:return false
    return nearest(p,.69)<0

static func overlap(a:int,p:Vector2,b:int,q:Vector2) -> bool:
    return p.distance_to(q)<=cards[a].radius+cards[b].radius+.00001

func has_partner(core:int,kind:int) -> bool:
    for i:int in sites.size():
        if kinds[i]==kind and stage(i)>0 and overlap(kinds[core],sites[core],kind,sites[i]):return true
    return false

func refresh() -> void:
    for i:int in sites.size():
        guild[i]=-1
        var g:=recipe(kinds[i])
        if g<0 or stage(i)==0:continue
        var complete:=true
        for j:int in range(1,GROUPS[g].size()):
            if not has_partner(i,ids[GROUPS[g][j]]):
                complete=false
                break
        if complete:
            guild[i]=g
            journal|=1<<g

func plant(kind:int,p:Vector2,initial:int) -> bool:
    if not allowed(kind,p) or initial<0 or initial>5:return false
    kinds.append(kind)
    sites.append(p)
    ages.append(cards[kind].days*2880*initial)
    strain.append(0)
    guild.append(-1)
    journal|=1<<5
    refresh()
    return true

func rate(i:int) -> int:return MULT[guild[i]] if guild[i]>=0 else 10
func yield_count(i:int) -> int:
    return card(i).units+(int(BONUS[guild[i]]) if guild[i]>=0 else 0)

func harvest(i:int) -> int:
    if i<0 or i>=sites.size() or stage(i)<5:return 0
    var amount:=yield_count(i)
    if amount<=0:return 0
    basket[kinds[i]]+=amount
    journal|=1<<6
    if card(i).perennial:
        ages[i]=card(i).days*2880*3
    else:
        kinds.remove_at(i)
        sites.remove_at(i)
        ages.remove_at(i)
        strain.remove_at(i)
        guild.remove_at(i)
    refresh()
    return amount

func condition(i:int,water:Field) -> int:
    var cell:=V.cell(sites[i])
    if water.surface[cell]>card(i).maximum:return WET
    if water.absorbed[cell]<card(i).minimum:return DRY
    return DAMP

func status(i:int,water:Field) -> String:
    if stage(i)==5:return "Ready  ·  %d units"%yield_count(i) if yield_count(i)>0 else "Mature  ·  habitat"
    match condition(i,water):
        WET:return "Standing water"
        DRY:return "Dry  ·  waiting for water"
    return "Growing  ·  %.1f×"%(rate(i)*.1)

func advance(water:Field,minutes:int=1) -> void:
    var update:=false
    for i:int in sites.size():
        var was:=stage(i)
        if was==5:continue
        var condition_now:=condition(i,water)
        if condition_now!=DAMP:
            strain[i]=mini(360,strain[i]+minutes)
            if strain[i]>=30:journal|=1<<(7 if condition_now==DRY else 8)
            continue
        if strain[i]>=30:journal|=1<<9
        strain[i]=maxi(0,strain[i]-2*minutes)
        ages[i]=mini(card(i).span(),ages[i]+rate(i)*minutes)
        if stage(i)!=was:
            journal|=1<<10
            if was==0:update=true
    if update:refresh()

func pack() -> Array:return [kinds,sites,ages,strain,guild,basket,journal]
func restore(a:Array) -> void:
    kinds=a[0]
    sites=a[1]
    ages=a[2]
    strain=a[3]
    guild=a[4]
    basket=a[5]
    journal=a[6]
