extends Node
## Shared offline MIDI reader. The optional garden.mid still uses the
## player's C4 and drum. The parlour supplies its own pitched sample bank.
## Merge type 0/1 tracks in ticks, then integrate a shared tempo map once.
const LIMIT:=8192
var tape:=PackedByteArray()
var at:=0
var stop:=0
var bad:=false
var events:Array[Vector4i]=[]
var times:=PackedFloat64Array()
var pitched:AudioStreamWAV
var octaves:Array[AudioStreamWAV]=[]
var hit:AudioStreamWAV
var voices:Array[AudioStreamPlayer]=[]
var playing:=false
var cursor:=0
var elapsed:=0.
var keys:=PackedInt32Array()
var levels:=PackedFloat32Array()

func read(n:int)->int:
    if at+n>stop:
        bad=true
        return 0
    var result:=0
    for j:int in n:
        result=(result<<8)|tape[at]
        at+=1
    return result

func variable()->int:
    var number:=0
    for j:int in 4:
        var b:=read(1)
        number=(number<<7)|(b&127)
        if b<128:return number
    bad=true
    return 0

func decode(data:PackedByteArray)->bool:
    bad=false
    events.clear()
    times.clear()
    tape=data
    at=0
    stop=tape.size()
    if read(4)!=0x4d546864 or read(4)!=6 or read(2)>1:return false
    var tracks:=read(2)
    var ticks:=read(2)
    if tracks<1 or tracks>32 or ticks<1 or ticks>=32768:return false
    for track:int in tracks:
        stop=tape.size()
        if read(4)!=0x4d54726b:return false
        var length:=read(4)
        if length<=0 or length>stop-at:return false
        stop=at+length
        var t:=0
        var status:=0
        while at<stop and not bad:
            t+=variable()
            if t>30000000 or at>=stop or events.size()>=LIMIT:return false
            if tape[at]>=128:status=read(1)
            if status==255:
                var meta:=read(1)
                var n:=variable()
                if meta==81 and n==3:events.append(Vector4i(t,-1,read(3),0))
                else:at+=n
                status=0
            elif status==240 or status==247:
                var skip:=variable()
                at+=skip
                status=0
            elif status<128 or status>239:return false
            else:
                var k:=read(1)
                var kind:=status>>4
                var v:=0 if kind in [12,13] else read(1)
                if k>=128 or v>=128:return false
                if kind in [8,9]:events.append(Vector4i(t,status&15,k,v if kind==9 else 0))
        if bad or at!=stop:return false
    # Stable per-track ordering at a repeated tick preserves retriggers.
    var order:Array[int]=[]
    for j:int in events.size():order.append(j)
    order.sort_custom(func(a:int,b:int)->bool:return events[a].x<events[b].x or (events[a].x==events[b].x and a<b))
    var tempo:=500000
    var last:=0
    var seconds:=0.
    var notes:Array[Vector4i]=[]
    for j:int in order:
        var e:=events[j]
        seconds+=(e.x-last)*float(tempo)/(ticks*1000000.)
        if seconds>600.:return false
        last=e.x
        if e.y<0:
            if e.z<=0:return false
            tempo=e.z
        else:
            notes.append(e)
            times.append(seconds)
    events=notes
    return not events.is_empty()

func setup(folder:String)->bool:
    var path:=folder.path_join("garden.mid")
    if not FileAccess.file_exists(path):return false
    var f:=FileAccess.open(path,FileAccess.READ)
    if not f or f.get_length()>524288 or not decode(f.get_buffer(f.get_length())):return false
    for name:String in ["C4.wav","drum.wav"]:
        var source:=folder.path_join(name)
        if not FileAccess.file_exists(source):continue
        var file:=FileAccess.open(source,FileAccess.READ)
        if not file or file.get_length()>12582912:continue
        var sample:=AudioStreamWAV.load_from_file(source)
        if not sample:continue
        sample.loop_mode=AudioStreamWAV.LOOP_DISABLED
        if name=="C4.wav":pitched=sample
        else:hit=sample
    if not pitched and not hit:return false
    make_voices()
    return true

func make_voices()->void:
    for i:int in 16:
        var v:=AudioStreamPlayer.new()
        add_child(v)
        voices.append(v)
        keys.append(-1)
        levels.append(0.)

func begin()->void:
    cursor=0
    elapsed=0.
    playing=true

func mix(dt:float,gain:float)->void:
    if not playing:return
    elapsed+=dt
    while cursor<events.size() and times[cursor]<=elapsed:
        var e:=events[cursor]
        cursor+=1
        var key:=e.y*128+e.z
        var i:=keys.find(key)
        if e.w==0:
            if i>=0 and (e.y!=9 or not octaves.is_empty()):levels[i]=0.
            continue
        var sample:=hit if e.y==9 else pitched
        var root:=60
        if not octaves.is_empty():
            # Stay within eight semitones of a sampled string. This keeps
            # the lowest notes from turning into long, slowed-down thumps.
            var band:=clampi(roundi((e.z-32)/16.),0,octaves.size()-1)
            root=32+16*band
            sample=octaves[band]
        if not sample:continue
        if i<0:i=keys.find(-1)
        if i<0:i=cursor%voices.size()
        var v:=voices[i]
        v.stream=sample
        v.pitch_scale=1. if e.y==9 and octaves.is_empty() else 2.**((e.z-root)/12.)
        keys[i]=key
        levels[i]=e.w/127.
        # Give very short notes a real attack even at low frame rates.
        v.volume_linear=levels[i]*gain*.18 if not octaves.is_empty() else .00056
        v.play()
    var live:=false
    for i:int in voices.size():
        var v:=voices[i]
        if not v.playing:
            keys[i]=-1
            continue
        live=true
        v.volume_linear=lerpf(v.volume_linear,levels[i]*gain*.18,1.-exp(-dt*17.))
        if v.volume_linear<.0004 and (levels[i]==0. or gain==0.):v.stop()
    if cursor>=events.size() and not live:playing=false
