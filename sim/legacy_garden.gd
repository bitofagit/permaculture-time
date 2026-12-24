extends RefCounted
## Turn-based garden studies. Deliberately separate from the farm's weather
## clock, forecasts, money and plots. A turn is a teaching season. The small
## integer stores are game counters, never real soil or climate measurements.
const PLACE:=["Upper dale","Drâa oasis","WA wheatbelt","Bahia"]
const TREE:=["Apple","Date palm","Mallee","Inga"]
const CROP:=["Hay","Pomegranate","Saltbush","Cacao"]
const WOOD:=["orchard","flora_date_palm","flora_mallee","flora_inga"]
const UNDER:=["hay","flora_pomegranate","flora_saltbush","flora_cacao"]
const BRIEF:=[
    "The beck flooded the bottom row. Lift a bed or wait for it to drain. Establish a tree and a hay plot.",
    "The last beds get very little water. Bank rain, then shelter a pomegranate beside a palm.",
    "Salt marks the hollows. Give the low ground to saltbush and establish mallee on a high bank.",
    "An exposed clearing. Establish inga first, then raise cacao in its shade. Keep both plots moist."]
const TITLE:=["The last apple","A table for two","One more spring"]
const PERSON:=["Ada","Arthur","Rose"]
const WISH:=[
    "“They made me into compost, just as I asked. I’d like to be an apple tree. Somewhere above the flood, love.”",
    "“That urn is me. Save me a seat under a tree, next to a scrap of meadow for my bees.”",
    "“I asked for the orchard too. Could you bring back the little wood where we used to dance?”"]
const THANKS:=[
    "Ada tries an apple. It falls straight through her. She laughs so hard that three more fall off.",
    "Arthur listens to the bees. “I hadn’t realised how much I missed a sound.”",
    "The dancers leave no footprints. In the morning there are flowers between every tree."]
# Four steps of deliberately stylised rainfall, evaporation and wet spells.
const RAIN:=[[2,0,1,3],[1,0,0,1],[2,1,0,0],[2,1,0,2]]
const DRAW:Array[int]=[1,2,1,2]
const N:=12
const WORM:=4
const MAKER:=5
const COOP:=6
const GOALS:=["Mixed pair","Three trees","Three crops","Shared harvest"]
const GROUND:=["Hollow","Level","Bank"]
const LEVELS:=["Gentle","Ordinary","Harsh"]
# One authored chapter = region, goal, drought, work budget, community,
# night watch, then twelve triples (height, moisture, initial fertility).
const HEADER:=6
const BASE:=[2,2,1,2,1,1,1,1,0,0,0,0]
var pages:Array[PackedInt32Array]=[]
var mode:=0
var chapter:=0
var selected:=5
var turn:=0
var labour:=4
var tank:=5
var chips:=2
var meal:=0
var coal:=0
var warm:=false
var help:=false
var planted:=-1
var watch:=0
var watch_round:=0
var watch_tool:=0
var aim:=0
var completed:=false
var editing:=false
var ask:=""
var msg:=""
var file:=""
var warning:=""
var revision:=0
var effect:=""
var pulse:=0
var shot_hit:=false
# Each parcel packs height, water, humus, occupant, age, trial. No hidden
# neighbours outside this board, even across opposite ends of a row.
var plots:Array[PackedInt32Array]=[]

func layout(region:int,goal:int)->PackedInt32Array:
    var a:=PackedInt32Array([region,goal,1,4,0,0])
    for i:int in N:
        var height:int=BASE[i]
        var wet:=3
        if region==0 and height==0:wet=6
        if region==1:wet=2 if i%4<2 else 0
        if region==3:wet=4
        a.append_array(PackedInt32Array([height,wet,0 if (i+region)%3==0 else 1]))
    return a

func open(kind:int,folder:String)->void:
    mode=kind
    file="" if folder.is_empty() else folder.path_join("garden-%d.cfg"%mode)
    warning=""
    pages.clear()
    for i:int in (3 if mode in [WORM,MAKER] else 1):
        var region:=mode if mode<4 else (i if mode==MAKER else 0)
        var a:=layout(region,3 if mode==COOP else 0)
        if mode==WORM or mode==COOP:a[4]=1
        if mode==WORM:a[5]=1
        pages.append(a)
    chapter=0
    editing=mode==MAKER
    reset_board()
    if file!="" and FileAccess.file_exists(file):
        var rec:=ConfigFile.new()
        if rec.load(file)!=OK or not unpack(rec):
            warning="Old record kept. This session won’t save."
            file=""

func page()->PackedInt32Array:return pages[chapter]
func region()->int:return page()[0]
func goal()->int:return page()[1]
func village()->bool:return page()[4]==1
func night()->bool:return page()[5]==1
func ghost()->bool:return mode==WORM
func slot()->String:return str(chapter+1)+" / "+str(pages.size())
func tree()->String:return TREE[region()]
func crop()->String:return CROP[region()]
func rain()->int:return rain_for(turn)
func storm()->bool:return village() and turn%4==2
func heading()->String:
    if ghost():return TITLE[chapter]
    if mode==COOP:return "The village winter"
    if mode==MAKER:return ("Draw a garden" if editing else "Your garden")+"   /   "+str(PLACE[region()])
    return PLACE[region()]

func intro()->String:
    if editing:return "Choose a plot and change its ground. Set the rules for each chapter, then play all three in order."
    if ghost():return PERSON[chapter]+"    "+str(WISH[chapter])
    if mode==COOP:return "Share two crops with the village and keep a tree standing. Try a kiln bed beside an untreated one."
    if mode==MAKER:return "Make a "+str(GOALS[goal()]).to_lower()+" in "+str(PLACE[region()])+". "+local_tip()
    return BRIEF[region()]

func local_tip()->String:
    return ["Wet hollows drain slowly.","Shade slows drying.","Saltbush fits the hollow. Plant mallee on a bank.","Cacao needs an established tree next door."][region()]

func reset_board()->void:
    var a:=page()
    plots.clear()
    for i:int in N:
        var k:=HEADER+3*i
        plots.append(PackedInt32Array([a[k],a[k+1],a[k+2],0,0,0]))
    selected=5
    turn=0
    labour=a[3]
    tank=5
    chips=2
    meal=0
    coal=0
    warm=false
    help=false
    planted=-1
    watch=0
    watch_round=0
    watch_tool=0
    aim=0
    completed=false
    ask=""
    msg=intro()
    revision+=1
    effect=""

func near(i:int,j:int)->bool:
    return absi(i%4-j%4)+absi(floori(i/4.)-floori(j/4.))==1

func shade(i:int)->bool:
    for j:int in N:
        if near(i,j) and plots[j][3]==1 and plots[j][4]>=1:return true
    return false

func site(i:int)->String:
    var p:=plots[i]
    return str(GROUND[p[0]])+("  ·  salty" if region()==2 and p[0]==0 else "")+("  ·  shade" if shade(i) else "  ·  open")+("  ·  char" if p[5] else "")

func snag(i:int,kind:int)->String:
    var p:=plots[i]
    if p[2]==0:return "Bare and exhausted. Add mulch or a trial portion."
    if region()==2 and kind==1 and p[0]!=2:return "Try the mallee on an upper bank."
    if region()==3 and kind==2 and not shade(i):return "Too exposed for cacao. Grow an inga beside it first."
    if p[1]>=6:return "Waterlogged. Raise the plot or wait for drainage."
    if p[1]<=0:return "Dry roots. Water here before the next season."
    return ""

func count(kind:int)->int:
    var total:=0
    for p:PackedInt32Array in plots:
        if p[3]==kind and p[4]>=3:total+=1
    return total

func paired()->bool:
    for i:int in N:
        var p:=plots[i]
        if p[3]!=2 or p[4]<3:continue
        if region()==2 and p[0]!=0:continue
        if region() in [1,3] and not shade(i):continue
        if ghost() and not near(i,planted):continue
        return true
    return false

func won()->bool:
    var trees:=count(1)
    if ghost():
        if planted<0 or plots[planted][4]<3:return false
        return [true,paired(),trees>=3][chapter]
    match goal():
        0:return trees>0 and paired()
        1:return trees>=3
        2:return count(2)>=3
        _:return trees>0 and meal>=2

func objective()->String:
    var trees:=count(1)
    var crops:=count(2)
    if ghost():
        var prefix:="Return the urn to a plot" if planted<0 else "Memorial tree %d/3"%plots[planted][4]
        if chapter==1:return prefix+"   +   mature hay next door"
        if chapter==2:return prefix+"   +   three trees in all"
        return prefix
    match goal():
        0:return "%s %d/1    +    %s %d/1%s"%[tree(),mini(1,trees),crop(),int(paired()),[""," in shade"," low"," in shade"][region()]]
        1:return "%s    ·    %d/3 mature trees"%[tree(),trees]
        2:return "%s    ·    %d/3 mature plots"%[crop(),crops]
        _:return "One mature tree %d/1    +    %d/2 shared harvests"%[mini(1,trees),meal]

func explain(i:int)->String:
    var p:=plots[i]
    if p[3]==0:
        if ghost() and planted<0:return "Choose Return urn on an empty plot. The village sends a tree with it."
        if region()==2 and p[0]==0:return "Salt at the foot of the slope. Trial saltbush here."
        return local_tip() if p[2]>0 else "Roots need cover. Spend one bundle on mulch."
    if p[4]==3:
        if p[3]==2:return "Ready to share. Cutting a crop sets it back two stages." if village() else "This crop has established. Leave it in place to count towards your goal."
        return "This tree shades neighbouring beds. Healthy roots help it return prunings."
    var block:=snag(i,p[3])
    if block!="":return block
    return "Roots look settled. End the season to add growth. Check the water again afterwards."

# The forecast and the next turn share the same drying and runoff rules.
# Growth reads the same pre-season canopy for every plot. Drainage moves
# one unit south if the next parcel is lower. Apply inflows in a second
# pass so water cannot cross two edges in a single season by array order.
func loss(i:int)->int:
    var p:=plots[i]
    return maxi(0,DRAW[region()]+page()[2]-1-int(shade(i))-int(p[2]>=2)-p[5])

func runs(i:int)->bool:
    return i<8 and plots[i][1]+rain()>4 and plots[i+4][0]<plots[i][0]

func balance(i:int)->String:
    var p:=plots[i]
    var arriving:=int(i>=4 and runs(i-4))
    var drain:=int(p[1]+rain()>4)
    var result:=clampi(p[1]+rain()+arriving-loss(i)-drain,0,6)
    var worker:="Rain +%d"%rain()
    if arriving:worker+="   Run-on +1"
    worker+="   Drying −%d"%loss(i)
    if drain:worker+="   Drain −1"
    return worker+"    →    %d/6"%result

func advance()->void:
    var inc:=PackedInt32Array()
    inc.resize(N)
    var grew:=0
    var blocked:=0
    var returned:=0
    var first_why:=""
    for i:int in N:
        var p:=plots[i]
        var draw:=loss(i)
        var water:=p[1]+rain()
        var drain:=int(water>4)
        inc[i]+=rain()-draw-drain
        if runs(i):inc[i+4]+=1
        if p[3]==0:continue
        if p[4]==3:
            if p[3]==1 and snag(i,1)=="":returned+=1
            continue
        if snag(i,p[3])=="":grew|=1<<i
        else:
            blocked+=1
            if first_why=="":first_why="Plot %02d. "%(i+1)+snag(i,p[3])
    var total:=0
    for i:int in N:
        var p:=plots[i]
        if grew&(1<<i):
            p[4]+=1
            total+=1
        p[1]=clampi(p[1]+inc[i],0,6)
    chips=mini(9,chips+1+returned)
    tank=mini(9,tank+1+rain()*2)
    turn+=1
    labour=page()[3]+int(help)
    help=false
    warm=false
    msg="%d grew. %d held back. "%[total,blocked]+(first_why if blocked else "Check the next water balance before planting.")
    if storm():msg="Dry lightning. Kiln closed. "+(first_why if blocked else "%d grew."%total)
    effect="rain" if rain_for(turn-1)>0 else "grow"

func rain_for(t:int)->int:return RAIN[region()][posmod(t,4)]

func apply(id:String)->String:
    var p:=plots[selected]
    var answer:=""
    match id:
        "urn","tree","crop":
            if p[3]!=0:return "There’s something growing here already. Choose an empty plot."
            if id=="urn":
                if not ghost() or planted>=0:return "The memorial is already planted."
                planted=selected
                p[2]=2
            p[3]=2 if id=="crop" else 1
            answer=explain(selected)
            if id=="urn":answer="Fungal threads carry "+str(PERSON[chapter])+"’s gift to the roots. "+explain(selected)
        "lift":
            if p[0]==2:return "Already on high ground."
            if p[3]!=0:return "Raise empty ground before planting."
            if region()==2 and goal()==0 and p[0]==0:
                var lows:=0
                for bed:PackedInt32Array in plots:
                    if bed[0]==0:lows+=1
                if lows==1:return "Keep this last hollow for saltbush."
            p[0]+=1
            p[1]=maxi(0,p[1]-2)
            answer="A higher bed. Up to two water counters drain away."
        "mulch":
            if p[2]>=2:return "The mulch is already thick."
            if chips<1:return "Wait for the next bundle of prunings."
            chips-=1
            p[2]+=1
            answer="Surface covered. A second layer reduces drying."
        "water":
            if tank==0:return "The tank is empty. Wait for rain or the shared water turn."
            if p[1]>=5:return "Already wet. Leave room for air."
            var qty:=mini(2,mini(tank,5-p[1]))
            p[1]+=qty
            tank-=qty
            answer="Moved %d from tank to soil. %d left in store."%[qty,tank]
        "clear":
            if selected==planted:return "The memorial stays here. You can look after its neighbours."
            if p[3]==0:return "Already empty."
            chips=mini(9,chips+1)
            p[3]=0
            p[4]=0
            answer="Cleared. The cuttings go back to the pile."
        "kindle","kiln","trial":
            if not village():return "No co-op here."
            if id=="trial":
                if coal==0 or p[5]:return "Use a fresh plot and one finished trial portion."
                coal-=1
                p[5]=1
                p[2]=maxi(1,p[2])
                answer="This trial bed dries a little more slowly. Compare its neighbour after a turn."
            elif storm():return "Dry lightning forecast. The co-op has closed the kiln."
            elif id=="kindle":
                if warm:return "Already alight. Take its glow to the kiln."
                warm=true
                answer="Village hearth lit. Bring a shared ember to the kiln this turn to save a bundle."
            else:
                var cost:=1 if warm else 2
                if chips<cost or coal>=2:return "You need enough cuttings and space for a trial portion."
                chips-=cost
                coal+=1
                answer="The co-op ran a batch using "+("your shared ember." if warm else "two bundles.")+" Try it on one plot."
                warm=false
        "share":
            if not village() or p[3]!=2 or p[4]<3:return "Select a mature "+crop().to_lower()+" plot to share its harvest."
            p[4]=1
            meal+=1
            help=true
            answer="A neighbour will help next season. One extra action, even if you share twice."
        _:return ""
    labour-=1
    effect=id
    return answer

func edit(id:String)->void:
    var a:=page()
    var k:=HEADER+3*selected
    match id:
        "next","prev":
            chapter=posmod(chapter+(1 if id=="next" else -1),pages.size())
            reset_board()
            return
        "land":a[k]=(a[k]+1)%3
        "wet":a[k+1]=(a[k+1]+1)%7
        "soil":a[k+2]=(a[k+2]+1)%3
        "region":a[0]=(a[0]+1)%4
        "goal":
            a[1]=(a[1]+1)%4
            if a[1]==3:a[4]=1
        "cost":a[2]=(a[2]+1)%3
        "budget":a[3]=2+posmod(a[3]-1,5)
        "village":
            a[4]=1-a[4]
            if not village() and goal()==3:a[1]=0
        "magic":a[5]=1-a[5]
        "play":
            for j:int in pages.size():
                var plan:=pages[j]
                if plan[0]!=2 or plan[1]!=0:continue
                var low:=false
                for idx:int in N:
                    if plan[HEADER+3*idx]==0:low=true
                if not low:
                    msg="Chapter %d needs a hollow for saltbush. Select a plot and change its height."%(j+1)
                    return
            editing=false
            chapter=0
            reset_board()
            return
        _:return
    var keep:=selected
    reset_board()
    selected=keep
    msg=local_tip()+" Changes are kept in this campaign."

# A short, optional ghost story diversion. The player picks a lane and
# times a shot at a moving painted apparition. Never touches valley fauna.
func watch_lane()->int:return posmod(2*watch_round+turn+chapter,3)
func watch_name()->String:return "Straw zombie" if watch_round%2 else "Grain rat"
func kit()->String:return ["Pebble","Sling","Bow","Ghost shotgun"][watch_tool]
func watch_action(id:String)->void:
    if id=="leave":
        watch=0
        msg=intro()
    elif id=="tool":
        watch_tool=(watch_tool+1)%(4 if chapter>0 or turn>=3 else 3)
    elif id.begins_with("lane") and id.length()==5 and id.right(1) in ["0","1","2"]:
        aim=id.right(1).to_int()
        effect="shot"
        shot_hit=aim==watch_lane()
        if not shot_hit:
            msg="The spectre dodged. Aim at the lane it’s in."
            return
        watch_round+=1
        msg="The apparition vanishes in a cloud of petals."
        if watch_round>=4:
            watch=0
            chips=mini(9,chips+2)
            help=true
            msg="Night watch over. Two bundles saved. A neighbour will help next turn."
    elif id=="bell":
        watch=0
        watch_round=4
        msg="The bell sends everyone home. A neighbour will help next turn."
        help=true

func action(id:String)->void:
    effect=""
    if ask!="":
        if id=="yes":
            editing=ask=="edit"
            if ask=="again":chapter=0
            reset_board()
        elif id=="no":ask=""
        else:return
    elif watch:watch_action(id)
    elif id=="edit" and mode==MAKER and not editing:ask="edit"
    elif id=="retry" and not editing:ask="retry"
    elif completed:
        if id=="next" and chapter+1<pages.size():
            chapter+=1
            reset_board()
        elif id=="again":ask="again"
        else:return
    elif id.begins_with("plot") and id.substr(4).is_valid_int():
        selected=clampi(id.substr(4).to_int(),0,N-1)
        msg=local_tip() if editing else explain(selected)
    elif editing:edit(id)
    elif id=="season":
        advance()
        watch_round=0
    elif id=="watch" and night() and turn%3==1 and watch_round<4:
        watch=1
        msg="Pick the lane with the apparition. Ring the bell any time for a peaceful ending."
    elif id=="story":msg=intro()
    elif labour<=0:msg="No actions left. End the season for another turn."
    else:
        var report:=apply(id)
        if report=="":return
        msg=report
    if not editing and not completed and won():
        completed=true
        msg=THANKS[chapter] if ghost() else "The garden holds. "+local_tip()
        effect="bloom"
    if effect!="":pulse+=1
    revision+=1
    if not id.begins_with("plot") and id not in ["story","no","edit","retry","again"]:save()

# Versioned, bounded, data-only snapshots. A bad file is kept for recovery.
func save()->void:
    if file=="":return
    var rec:=ConfigFile.new()
    rec.set_value("garden","v",1)
    rec.set_value("garden","state",PackedInt32Array([mode,chapter,selected,turn,labour,tank,chips,meal,coal,int(warm),int(help),planted,watch,watch_round,watch_tool,aim,int(completed),int(editing)]))
    for i:int in pages.size():rec.set_value("plans",str(i),pages[i])
    for i:int in N:rec.set_value("soil",str(i),plots[i])
    warning="Couldn’t save this turn."
    if DirAccess.make_dir_recursive_absolute(file.get_base_dir())!=OK:return
    if rec.save(file+".new")==OK and DirAccess.rename_absolute(file+".new",file)==OK:warning=""

func check_data(value:Variant,limits:Array)->bool:
    if not value is PackedInt32Array:return false
    var data:PackedInt32Array=value
    if data.size()!=limits.size():return false
    for i:int in data.size():
        var low:=-1 if i==11 and limits.size()==18 else 0
        var high:int=limits[i]
        if data[i]<low or data[i]>high:return false
    return true

func unpack(rec:ConfigFile)->bool:
    if rec.get_value("garden","v",0)!=1:return false
    var data:Variant=rec.get_value("garden","state",null)
    if not check_data(data,[mode,pages.size()-1,N-1,100000000,7,9,9,100000000,2,1,1,N-1,1,4,3,2,1,1]):return false
    var s:PackedInt32Array=data
    if s[0]!=mode or (s[17] and mode!=MAKER):return false
    var plans:Array[PackedInt32Array]=[]
    var soil:Array[PackedInt32Array]=[]
    var limits:=[3,3,2,6,1,1]
    for i:int in N:limits.append_array([2,6,2])
    for i:int in pages.size():
        var item:Variant=rec.get_value("plans",str(i),null)
        if not check_data(item,limits):return false
        var a:PackedInt32Array=item
        if a[3]<2 or (a[1]==3 and not a[4]):return false
        plans.append(a)
    for i:int in N:
        var item:Variant=rec.get_value("soil",str(i),null)
        if not check_data(item,[2,6,2,2,3,1]):return false
        var p:PackedInt32Array=item
        soil.append(p)
    if s[11]>=0 and (not ghost() or soil[s[11]][3]!=1):return false
    pages=plans
    plots=soil
    chapter=s[1]
    selected=s[2]
    turn=s[3]
    labour=s[4]
    tank=s[5]
    chips=s[6]
    meal=s[7]
    coal=s[8]
    warm=bool(s[9])
    help=bool(s[10])
    planted=s[11]
    watch=s[12]
    watch_round=s[13]
    watch_tool=s[14]
    aim=s[15]
    completed=bool(s[16])
    editing=bool(s[17])
    msg=intro() if not completed else (str(THANKS[chapter]) if ghost() else "The garden holds.")
    revision+=1
    return true
