extends RefCounted
## A small career lives beside the player's farms. A consultation is a
## self-contained case study. It never borrows the farm's clock or inventory.
## Each site has three pieces of evidence, two proposals and a follow-up.
const CASES: Array[Dictionary] = [
    {
        "place":"Low Beck",
        "client":"Jean  /  market garden",
        "letter":"“I spend half my summer carrying cans. Then it rains and the gate turns to soup.”",
        "sites":["Shed roof","Kitchen beds","Gate"],
        "notes":["Rain runs off the roof and straight down a bare track.","The thirsty beds sit just below the shed, a long walk from the tap.","The track ends here. Water pools in the wheel ruts after a shower."],
        "question":"Which change would you trial first?",
        "plans":["Catch roof water above the beds and plan a safe overflow.","Dig a deeper pond in the gateway to store every shower."],
        "best":0,
        "retry":"The gate is the only way in. A pond there would keep the route wet and still leave Jean carrying water uphill.",
        "result":"Jean waters the first bed by gravity. The new overflow takes rain away from the path. Her brother on the ridge wants a visit.",
        "fee":45, "course":"Read the water",
        "lesson":"Start with one small catchment. Follow each drop from its source, past where it could be used, to where excess water can safely go."
    },
    {
        "place":"Windy Bank",
        "client":"Rafi  /  orchard",
        "letter":"“Some of my young trees barely put on a leaf. Jean says you might spot what I’ve missed.”",
        "sites":["West gate","Old hedge","Saplings"],
        "notes":["The strongest gusts come through the open western boundary.","Behind this patchy hedge the leaves are intact. Enough light gets through.","Young trees in the open row are bent east. The soil dries first on this side."],
        "question":"How would you test the shelter theory?",
        "plans":["Plant a solid belt of tall firs immediately south of every row.","Trial a porous shelter on the west and compare two rows."],
        "best":1,
        "retry":"A dense southern belt would cost these trees light. The damaged leaves and the west gate suggest a more targeted trial.",
        "result":"Rafi keeps one row as a comparison. The sheltered row holds more leaves. He offers spare hedge plants to a school across the dale.",
        "fee":70, "course":"Work with the wind",
        "lesson":"Look for the direction of damage. A permeable windbreak can slow a gust while letting air through. Check the shade it will cast when fully grown."
    },
    {
        "place":"Bellflower Croft",
        "client":"Elsie  /  school garden",
        "letter":"“Rafi sent us twenty little trees. The children want herbs for lunch, but no one visits the herb beds.”",
        "sites":["Kitchen door","Playground","Far corner"],
        "notes":["A sunny strip by the kitchen tap is passed twice a day.","Children walk here every morning. The northern edge has space for a hedge.","The old herb plot is out of sight beyond the gate. Volunteers come once a week."],
        "question":"How would you lay out the new planting?",
        "plans":["Keep herbs by the kitchen and put the hedge on the north edge.","Use the sunny strip for the hedge and keep herbs in the far corner."],
        "best":0,
        "retry":"The kitchen strip would lose light. The herbs would still need a special visit every day.",
        "result":"Mint goes into pots by the tap. The children plant a hedge with Rafi. Jean brings soup for everyone and asks you to lead next year’s design walk.",
        "fee":95, "course":"Plan by frequency",
        "lesson":"Draw the routes people already walk. Place frequently harvested crops on those routes. A less visited corner may suit a planting that needs fewer visits."
    }
]
const RANKS:Array[String]=["Trainee","Field assistant","Site designer","Valley consultant"]
var done:=0
var site:=0
var seen:=0
var focus:=-1
var feedback:=""
var page:="office"
var path:=""
var warning:=""

func setup(folder:String) -> void:
    path=folder.path_join("consultant.cfg")
    done=0
    warning=""
    var record:=ConfigFile.new()
    if FileAccess.file_exists(path):
        if record.load(path)==OK:
            var result:Variant=record.get_value("career","completed",-1)
            if result is int and result in range(CASES.size()+1):
                done=result
                return
        warning="Career file unreadable. The original has been left alone."
        path=""

func earnings() -> int:
    var fees:=0
    for i:int in done:
        var fee:int=CASES[i].fee
        fees+=fee
    return fees

func qualify() -> bool:
    if site<done:return true # Reviewing a case never pays twice.
    if site!=done or not path:return false
    var record:=ConfigFile.new()
    record.set_value("career","completed",done+1)
    var tmp:=path+".tmp"
    if DirAccess.make_dir_recursive_absolute(path.get_base_dir())!=OK or record.save(tmp)!=OK or DirAccess.rename_absolute(tmp,path)!=OK:
        warning="Couldn’t save this report. Check the drive and try again."
        return false
    done+=1
    warning=""
    return true

func action(id:String) -> void:
    if id=="office":
        page="office"
        return
    if id.begins_with("case") and page=="office":
        var index:=id.trim_prefix("case").to_int()
        if index<0 or index>=CASES.size() or index>done:return
        site=index
        focus=-1
        seen=0
        feedback=""
        page="visit"
    elif id=="course" and page=="visit":page="course"
    elif id=="visit" and page in ["course","proposal"]:page="visit"
    elif id.begins_with("spot") and page=="visit":
        var i:=id.trim_prefix("spot").to_int()
        if i not in range(3):return
        seen|=1<<i
        focus=i
    elif id=="advise" and page=="visit" and seen==7:
        feedback=""
        page="proposal"
    elif id in ["plan0","plan1"] and page=="proposal" and seen==7:
        if id=="plan"+str(CASES[site].best):
            if qualify():page="report"
        else:feedback=CASES[site].retry
