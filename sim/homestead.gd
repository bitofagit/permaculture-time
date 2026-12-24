extends RefCounted
## Fictional watt-hour ledger. The same clock-aligned samples are used by
## daily outlooks, detailed minutes and time pins. No energy during menus.
const Climate:=preload("res://sim/climate.gd")
const CAPACITY:=600
const PANEL_COST:=20
const LAPTOP:=5
const PASS:=3
var charge:=360
var panels:=true
var lightning:=false
var swap:=-1
var convergence:=-1
var mentor:=false
var challenge:=false

func pack() -> Array:
    return [charge,panels,lightning,swap,convergence,mentor,challenge]

static func valid(raw:Variant) -> bool:
    if not raw is Array:return false
    var a:Array=raw
    if a.size()!=7:return false
    for i:int in [0,3,4]:
        if not a[i] is int:return false
    for i:int in [1,2,5,6]:
        if not a[i] is bool:return false
    return a[0]>=0 and a[0]<=CAPACITY and a[3]>=-1 and a[4]>=-1

func restore(a:Array) -> void:
    charge=a[0]
    panels=a[1]
    lightning=a[2]
    swap=a[3]
    convergence=a[4]
    mentor=a[5]
    challenge=a[6]

static func storm(t:int,seed_value:int,air:Climate.Air) -> bool:
    # A seeded, invented storm signal, never a real weather warning.
    var hour:=floori(t/60.)
    return air.temp>=12. and air.cloud>.54 and air.gust>19. and Climate.roll(seed_value,hour,713)>.72

func advance(t:int,minutes:int,climate:Climate,seed_value:int) -> void:
    if charge>=CAPACITY or not (panels or lightning):return
    while minutes>0:
        var count:=mini(60-posmod(t,60),minutes)
        var air:=climate.at(t,seed_value)
        var daylight:=absf(12.-floorf(posmod(t,1440)/60.)-.5)<air.day_length*.5
        if panels and daylight:charge+=count*(1 if air.cloud>.52 else 2)
        if lightning and posmod(t,60)==0 and storm(t,seed_value,air):charge+=150
        charge=mini(charge,CAPACITY)
        minutes-=count
        t+=count
