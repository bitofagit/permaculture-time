"""Two voices for the cob's alternating hoofbeats and a short fiddle answer.
The soundscape controls gain and playback. No samples or external assets.
"""
from pathlib import Path
exec(Path(__file__).with_name('score.py').read_text().split('def winds(')[0])
for i in range(2):
    buf=bed(.24)
    for offset,pan in [(0,-.23),(.078,.29)]:
        t=np.arange(int(HZ*.15))/HZ
        env=(1-np.exp(-2700*t))*np.exp(-39*t)
        taps=sum(np.sin(2*np.pi*f*t*(1.03-.1*t))*np.exp(-6*j*t) for j,f in enumerate((139+i*19,292+i*22,664,1109)))
        add(buf,env*(.28*taps+.18*noise(len(t),270,2500)),offset,pan)
    write('trot'+str(i),buf,.5)
buf=bed(4.5)
for n,key in enumerate([62,66,69,74,73,71,69,66,64,62,64,66,69,71,69,74]):
    t=np.arange(int(HZ*(.32 if n<15 else .69)))/HZ
    phase=np.cumsum((440*2**((key-69)/12))*2*np.pi/HZ*(1+.003*np.sin(31*t)))
    voice=sum(np.sin(j*phase+.21*j)/j**1.24 for j in range(1,9))
    add(buf,voice*np.minimum(1,t*24)*np.minimum(1,(t[-1]-t)*8)*.36,n*.24,.12)
    if n%2==0:tone(buf,n*.24,[50,57,55,50,45,52,45,50][n//2],.6,.68,-.3)
write('supper',buf,.47)
