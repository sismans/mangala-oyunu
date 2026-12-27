"""Yalnızca yeniden üretim için Python 3 ve NumPy. Oyunda hazır PCM kullanılır."""
from pathlib import Path
import wave
import numpy as np

dest = Path(__file__).resolve().parents[1] / 'assets' / 'ses'
dest.mkdir(exist_ok=True)
sr = 24000
rng = np.random.default_rng(87)

def save(name, signal):
    v = signal / max(.001, np.abs(signal).max()) * .84
    with wave.open(str(dest / (name+'.wav')), 'wb') as f:
        f.setparams((1,2,sr,len(v),'NONE','NONE'))
        f.writeframes((v * 32767).astype('<i2').tobytes())

def modes(freqs, damp, length):
    t = np.arange(round(length*sr))/sr
    sig = sum(np.sin(np.pi*2*t*f)*np.exp(-t*d)*amp
              for f,d,amp in zip(freqs,damp,[1,.78,.52,.32,.13,.11]))
    return (sig + rng.normal(size=t.size)*np.exp(-t*455)*.68)*np.minimum(1,t*3400)

def tap():
    f=rng.uniform(310,570)
    return modes([f,f*1.47,f*2.51,2148+rng.uniform(-400,400),3612,5730],
                 [38,60,85,56,49,131],.23)

for j in range(6):
    save('tap'+str(j),tap())
for name,n in [('hand',9),('pour',19)]:
    x=np.zeros(sr)
    for j in range(n):
        k=int(rng.uniform(0,.32 if n<10 else .62)*sr)
        y=tap()
        x[k:k+y.size]+=y*rng.uniform(.25,.91)
    save(name,x)
save('bell',modes([731,1474,2025,2953,4052,5902],[3,4,7,9,18,25],2))
air=rng.normal(size=sr*10)
air=np.convolve(air,np.hanning(90)/45,'same')
save('air',air*(.62+.3*np.sin(np.arange(air.size)*np.pi*4/air.size)))

# Ekli metindeki dört kısa nota dizisi. Si2 ve Do#3 için yaklaşık koma değerleri.
A,B,C,Cs,D,E,F = 0, 2-2*12/53, 3, 3+3*12/53, 5, 7, 8
tracks = [
    ('serenler',[A,B,C,D,E,F,E,D,C,B,C,B,A],[2,1,1,2,3,2,2,2,3,2,2,2,3],.345),
    ('safranbolu',[C,D,E,F,E,D,C,B,A],[1,1,1,1,2,1,1,1,3],.47),
    ('karahisar',[E,F,E,D,Cs,D,E,D,Cs,B,Cs,D,Cs,B,A],[1,1,2,2,3]*3,.265),
    ('kahta',[A,B,C,D,E,D,C,B,C,D,C,B,A],[1,1,1,1,1,1,1,1,1,1,1,1,4],.218)
]

def pluck(pitch, soft):
    f=220*2**(pitch/12)
    t=np.arange(3*sr)/sr
    y=np.zeros_like(t)
    for k in range(1,20):
        if f*k>10800:
            break
        phase=2*np.pi*f*k*(1+.000026*k*k)*(t+.00029*(1-np.exp(-t*22)))
        env=np.exp(-t*(2.36+k*(.51 if soft else .34)))
        y+=np.sin(k*.74)*env*(np.sin(phase)+.63*np.sin(phase*1.0021))/k**.71
    return (y + rng.normal(size=t.size)*.137*np.exp(-t*109))*np.minimum(t*440,1)

for name,notes,beats,pace in tracks:
    pos=.24
    x=np.zeros(round((2*sum(beats)*pace+6)*sr))
    for take in range(2):
        for i,(note,beat) in enumerate(zip(notes,beats)):
            v=pluck(note,take==1)*rng.uniform(.77,1.0)
            k=int(sr*pos)
            x[k:k+len(v)]+=v*(1 if i%4==0 else .85)
            pos+=beat*pace
        pos+=1.6
    for delay in [.037,.061,.113,.181]:
        k=int(sr*delay)
        x[k:]+=x[:-k]*.158
    save(name,x)
