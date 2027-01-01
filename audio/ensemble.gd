extends "res://audio/field_player.gd"
## An arrangement uses only the notes in the current score. Keep the piano
## present, then give bass, held harmony and the top line different colours.
const SLOTS:=[0,16,19,27,30,34,36]
const RELEASE:=[18.,11.,6.5,10.,8.,21.]
const ATTACK:=[0.,44.,7.,14.,0.,0.]
const BANK:="res://audio/parlour/"
const PRIVATE:="user://parlour_instruments/"
const ROOTS:Dictionary[String,Array]={"bass":[36,48],"strings":[48,60,72],"reed":[60,72,84],"bell":[72,84],"chip":[60,72]}
const EXTRA:Dictionary[String,Array]={"grand":[36,48,60,72,84],"mallet":[36,48,60,72],"thumb":[60,72],"byte":[60,72]}
var desk:=preload("res://audio/parlour_mixer.gd").new()
var bank:Dictionary[String,AudioStreamWAV]={}
var instruments:Array[String]=[]
var local_count:=0
var parts:=PackedInt32Array()
var shades:=PackedFloat32Array()
var section:=PackedInt32Array()
var strength:=1.
var body:=1.

func build_ensemble()->void:
    for name_id:String in ROOTS:
        for note:int in ROOTS[name_id]:
            var stem:=name_id+str(note)
            bank[stem]=load(BANK+stem+".wav") as AudioStreamWAV
    desk.prepare()
    if desk.local_enabled:
        for name_id:String in EXTRA:
            for note:int in EXTRA[name_id]:
                var stem:=name_id+str(note)
                var file:=PRIVATE+stem+".wav"
                if not FileAccess.file_exists(file):continue
                var source:=FileAccess.open(file,FileAccess.READ)
                if not source or source.get_length()>1500000:continue
                var tone:=AudioStreamWAV.load_from_file(ProjectSettings.globalize_path(file))
                if tone and tone.get_length()>.1 and tone.get_length()<10.:
                    tone.loop_mode=AudioStreamWAV.LOOP_DISABLED
                    bank[stem]=tone
                    local_count+=1
    for part:int in desk.sections.size():
        for i:int in range(SLOTS[part],SLOTS[part+1]):
            var v:=AudioStreamPlayer.new()
            v.bus=desk.sections[part]
            add_child(v)
            voices.append(v)
            section.append(part)
            keys.append(-1)
            levels.append(0.)
    print("Parlour mixer ready | ",voices.size()," voices, ",local_count," local samples")

func _exit_tree()->void:
    desk.close()

func arrange(seed_value:int)->void:
    var style:=posmod(seed_value,6)
    instruments.assign(["felt","bass","strings","reed","bell","chip"])
    if style in [1,3,5]:instruments[0]="grand"
    if style in [0,2,4]:instruments[1]="mallet"
    if style in [2,5]:instruments[3]="mallet"
    if style in [0,3,4]:instruments[4]="thumb"
    if style in [1,4]:instruments[5]="byte"
    # Pair note endings backwards. Staccato runs should not excite the
    # sustained section, even if a slow frame delivers multiple chords.
    var ends:Dictionary[int,float]={}
    var lengths:=PackedFloat32Array()
    lengths.resize(events.size())
    var count:=0
    var energy:=0.
    for i:int in range(events.size()-1,-1,-1):
        var e:=events[i]
        var key:=e.y*128+e.z
        if e.w==0:
            ends[key]=times[i]
        else:
            lengths[i]=maxf(0.,ends[key]-times[i] if ends.has(key) else .15)
            count+=1
            energy+=e.w*e.w
    # Preserve written dynamics while balancing old, often fixed-velocity
    # MIDI editions. Dense passages also get short-term gain riding in mix.
    var rms:float=sqrt(energy/maxi(1,count))
    strength=clampf(96./maxf(1.,rms),.72,1.45)
    strength*=clampf(1.08-.015*count/maxf(1.,times[-1]),.78,1.04)
    body=1.
    parts.resize(events.size())
    parts.fill(0)
    shades.resize(events.size())
    var last_bell:=-1.
    var last_chip:=-1.
    var last_low:=-1.
    var first:=0
    while first<events.size():
        var t:=times[first]
        var finish:=first
        var high:=-1
        var low:=-1
        while finish<events.size() and events[finish].x==events[first].x:
            var e:=events[finish]
            if e.w>0:
                if high<0 or e.z>events[high].z:high=finish
                if low<0 or e.z<events[low].z:low=finish
            finish+=1
        var phrase:=posmod(floori(t/13.)+style,6)
        for i:int in range(first,finish):
            var e:=events[i]
            if e.w==0:continue
            var mask:=1
            var held:=lengths[i]
            if low==i and e.z<54 and t-last_low>.115:
                mask|=2
                last_low=t
            if e.z>=43 and e.z<=82 and held>=(.24 if phrase in [1,3,5] else .43):
                mask|=4
            if high==i and e.z>=58:
                if held>.17 and phrase in [0,1,3,4] and t>.35:mask|=8
                if e.z>=65 and t-last_bell>(.55 if phrase==2 else 1.35):
                    mask|=16
                    last_bell=t
                if phrase==5 and style in [1,2,4] and held<.38 and t-last_chip>.145:
                    mask|=32
                    last_chip=t
            parts[i]=mask
            shades[i]=.86+.14*sin(t*.35+style)
        first=finish

func nearest(notes:Array,pitch:int)->int:
    var lo:int=notes[0]
    var hi:int=notes[-1]
    return clampi(roundi(pitch/12.)*12,lo,hi)

func trigger(part:int,e:Vector4i,colour:float,gain:float)->void:
    var key:=e.y*128+e.z
    var slot:int=SLOTS[part]
    var quietest:=10.
    for j:int in range(SLOTS[part],SLOTS[part+1]):
        if keys[j]==key:
            slot=j
            break
        var amp:=voices[j].volume_linear if keys[j]>=0 else -1.
        if amp<quietest:
            quietest=amp
            slot=j
    var base:String=["felt","bass","strings","reed","bell","chip"][part]
    var patch:=instruments[part]
    var tone:AudioStreamWAV
    var root:=0
    if EXTRA.has(patch):
        root=nearest(EXTRA[patch],e.z)
        var stem:=patch+str(root)
        if bank.has(stem):tone=bank[stem]
    if not tone:
        if part==0:
            var band:=clampi(roundi((e.z-32)/16.),0,octaves.size()-1)
            root=32+16*band
            tone=octaves[band]
        else:
            root=nearest(ROOTS[base],e.z)
            tone=bank[base+str(root)]
    if not tone:return
    var voice:=voices[slot]
    voice.stream=tone
    voice.pitch_scale=2.**((e.z-root)/12.)
    keys[slot]=key
    levels[slot]=e.w/127.*strength*(1. if part==0 else colour)
    voice.volume_linear=levels[slot]*gain*body*.18 if ATTACK[part]==0. else 0.
    voice.play()

func mix(dt:float,gain:float)->void:
    if not playing:return
    elapsed+=dt
    # Start each voice at the current ducked gain, including the first
    # frame after a skip. The score clock never follows simulation speed.
    var active:=0
    for i:int in 16:
        if levels[i]>.01 and voices[i].playing:active+=1
    var density:float=sqrt(4./maxi(4,active))
    body=lerpf(body,density,1.-exp(-dt*(14. if density<body else 2.5)))
    while cursor<events.size() and times[cursor]<=elapsed:
        var e:=events[cursor]
        if e.w==0:
            var key:=e.y*128+e.z
            for i:int in keys.size():
                if keys[i]==key:levels[i]=0.
        else:
            var mask:=parts[cursor]
            for part:int in 6:
                if mask & (1<<part):trigger(part,e,shades[cursor],gain)
        cursor+=1
    var live:=false
    for i:int in voices.size():
        var voice:=voices[i]
        if not voice.playing:
            keys[i]=-1
            levels[i]=0.
            continue
        live=true
        var part:=section[i]
        var target:=levels[i]*gain*body*.18
        var speed:float=RELEASE[part] if target<voice.volume_linear else ATTACK[part]
        voice.volume_linear=lerpf(voice.volume_linear,target,1.-exp(-dt*speed)) if speed>0. else target
        if voice.volume_linear<.0004 and (levels[i]==0. or gain==0.):voice.stop()
    if cursor>=events.size() and not live:playing=false
