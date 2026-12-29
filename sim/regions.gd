extends RefCounted
## Short restoration cases. The two decisions change the outcome of this
## visit only. Never silently substitute Pennine weather for a local model.
# Keep the same region at the same index throughout the tables. Read one column from
# its opening predicament through both choices before editing its text.
const TITLES:Array[String]=["Yorkshire","Morocco","Australia","Brazil","Old works"]
const MODEL:Array[String]=["dales","oasis","wheat","bahia","site"]
const SITE:Array[String]=["Upper dale  /  flooded pasture","Drâa oasis  /  scarce shared water","WA wheatbelt  /  rising salt","Bahia  /  exposed old pasture","Mill paddock  /  unknown pollution"]
const START:Array[String]=[
    "Yesterday the beck left silt on the flats. A worn gateway is still under water. Where will the flock spend tonight?",
    "The last beds wilt first. Families share short irrigation turns. What will you learn before adding new palms?",
    "White crust follows the low line. Young crops fail there after rain. How do you separate the cause from the symptom?",
    "A former grazing field has little shade. A neighbour offers cacao seedlings. What goes in first?",
    "A historic spill upstream may have left PFAS. A neighbour wants the plot for vegetables. What can you offer today?"]
const CHOICES:=[
    [["Use the dry paddock","Graze the wet gate"],["Protect a rough margin","Bare the whole bank"]],
    [["Extend every bed","Check flow and salt"],["Stage layers in shade","Sow one thirsty crop"]],
    [["Map water table & salt","Add more fertiliser"],["Plant low ground only","Treat recharge too"]],
    [["Cacao in full exposure","Trial nurse shade"],["Retain native canopy","Clear for uniformity"]],
    [["Pause harvest & test","Offer the harvest"],["Trust one fungus","Get specialist review"]]]
const BEST:=[[0,0],[1,0],[0,1],[1,0],[0,1]]
const WHY:=[
    [["Fewer hoof marks on soft ground.","Hooves churn the wet approach."],["Roots hold the margin and leave cover.","The next shower carries bare soil away."]],
    [["Expansion divides the same water further.","You find a leak and a saltier tail bed."],["Palms cast high shade over a trial of fruit and forage.","One thirsty crop puts every bed at risk together."]],
    [["You distinguish saline low ground from upslope recharge.","Plant food alone leaves the salt problem."],["Saltbush gives cover but upslope leakage persists.","Saltbush below and perennial cover upslope address different jobs."]],
    [["Tender plants wilt on exposed ground.","A small banana nurse plot shades the first seedlings."],["Native shade trees diversify the future cacao stand.","The shelter and habitat disappear."]],
    [["The crop stays out of the food chain pending local assessment.","Appearance cannot establish food safety."],["Fungal growth is no proof of PFAS destruction.","An accredited investigation can inform restrictions. Keep the plot closed."]]]
const NEXT:Array[String]=[
    "A second storm is forecast. What will you leave between the field and the beck?",
    "A repaired channel now reaches the middle beds. How do you spend the next irrigation turn?",
    "The low line stays saline. Higher ground still leaks winter rain down the slope. Where do perennial roots go?",
    "The first seedlings are taller. What will shelter the cacao when the short-lived nurse plants decline?",
    "Someone offers a mushroom kit to clean the site. What counts as evidence that it is safe?"]
const LIBRARY:=[
    ["fig","carob","argan","macadamia"],
    ["date_palm","pomegranate","barley","alfalfa"],
    ["saltbush","mallee","tagasaste"],
    ["banana","cacao","inga","bamboo","cassava"],[]]
const PURPOSE:={
    "date_palm":"Long-lived upper shade. Palms still need a water budget.",
    "pomegranate":"Fruit at middle height. Check light below the palms.",
    "barley":"A seasonal grain and straw crop for a bright strip.",
    "alfalfa":"Lucerne. Repeated forage cuts carry nutrients off the bed.",
    "saltbush":"Tolerates some salt. Match the site and plan for grazing.",
    "mallee":"Woody perennial for selected upslope recharge areas.",
    "tagasaste":"Fodder shrub for suitable free-draining sites, away from the wet salt line.",
    "cacao":"A patient crop under managed shade. Watch humidity and airflow.",
    "banana":"Fast nurse shade. Return chopped residues as soil cover.",
    "inga":"A leguminous shade tree. Prunings can return nutrients.",
    "bamboo":"A possible pole crop. Check local species and spread first.",
    "cassava":"Starchy roots for a sunny gap. Cover the soil after harvest.",
    "fig":"Dry-summer fruit tree. Compare a warm wall with the exposed dale.",
    "carob":"Slow evergreen of Mediterranean climates. Frost limits siting.",
    "argan":"A dryland tree of south-west Morocco, far from this Yorkshire site.",
    "macadamia":"An Australian subtropical nut tree. A poor fit for a cold upland."}
var site:=0
var stage:=0
var score:=0
var specimen:=-1
var last:=""
func reset(i:int)->void:
    site=clampi(i,0,4)
    stage=0
    score=0
    last=""
    specimen=-1
func item()->String:
    if specimen<0:return "province_"+str(MODEL[site])
    return "flora_"+str(LIBRARY[site][specimen])
func choose(id:String)->void:
    if id.begins_with("site"):reset(id.trim_prefix("site").to_int())
    elif id=="retry":reset(site)
    elif id=="plant":
        var list:Array=LIBRARY[site]
        specimen=posmod(specimen+2,list.size()+1)-1
    elif stage<2 and id in ["a","b"]:
        var k:=int(id=="b")
        last=str(WHY[site][stage][k])
        if k==BEST[site][stage]:score+=1
        stage+=1
