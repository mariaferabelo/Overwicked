"""Sintetiza os sons e músicas das memórias (easter eggs) do Over Wicked."""
import numpy as np, subprocess, os, wave
from scipy.signal import fftconvolve, butter, lfilter
SR = 32000
SFX = "Assets/sfx"; MUS = "Assets/music"
os.makedirs(SFX, exist_ok=True); os.makedirs(MUS, exist_ok=True)
rng = np.random.default_rng(11)

def t_(d): return np.arange(int(SR*d))/SR
def env(n, a=0.005, d=0.1, s=0.6, r=0.1):
    na=min(int(a*SR),n); nd=min(int(d*SR),n-na); nr=min(int(r*SR),n)
    e=np.ones(n)
    if na>0: e[:na]=np.linspace(0,1,na)
    if nd>0: e[na:na+nd]=np.linspace(1,s,nd)
    e[na+nd:]=s
    if nr>0: e[-nr:]*=np.linspace(1,0,nr)
    return e
def lp(x,f,o=2): b,a=butter(o,f/(SR/2),'low'); return lfilter(b,a,x)
def hp(x,f,o=2): b,a=butter(o,f/(SR/2),'high'); return lfilter(b,a,x)
def tone(f,d,kind='sine',a=0.005,dec=0.1,s=0.6,r=0.1):
    t=t_(d); ph=2*np.pi*f*t
    if kind=='sine': y=np.sin(ph)
    elif kind=='tri': y=2/np.pi*np.arcsin(np.sin(ph))
    elif kind=='bell': y=np.sin(ph)+0.5*np.sin(2.76*ph)*np.exp(-t*6)+0.25*np.sin(5.4*ph)*np.exp(-t*10)
    elif kind=='saw': y=2*((f*t)%1)-1
    return y*env(len(t),a,dec,s,r)
def noise(d): return rng.standard_normal(int(SR*d))
def mix(*a):
    n=max(len(x) for x in a); o=np.zeros(n)
    for x in a: o[:len(x)]+=x
    return o
def put(buf,x,at):
    i=int(at*SR)
    if i>=len(buf) or i<0: return
    e=min(len(buf),i+len(x)); buf[i:e]+=x[:e-i]
def reverb(x,sec=1.5,wet=0.3):
    n=int(SR*sec); ir=rng.standard_normal(n)*np.exp(-np.linspace(0,6,n)); ir=lp(ir,4500)
    y=fftconvolve(x,ir)[:len(x)+n]; y/=(np.abs(y).max()+1e-9)
    xx=np.pad(x,(0,len(y)-len(x)))
    return xx*(1-wet)+y*wet*np.abs(x).max()*1.4
def norm(x,p=0.8): return x/(np.abs(x).max()+1e-9)*p
def save_wav(name,x):
    pcm=(np.clip(x,-1,1)*32767).astype(np.int16)
    w=wave.open(f"{SFX}/{name}.wav","wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes()); w.close()
def save_ogg(name,x):
    pcm=(np.clip(x,-1,1)*32767).astype(np.int16)
    tmp=f"/tmp/{name}.wav"; w=wave.open(tmp,"wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes()); w.close()
    subprocess.run(["ffmpeg","-y","-loglevel","error","-i",tmp,"-c:a","libvorbis","-q:a","4",f"{MUS}/{name}.ogg"],check=True)
N=lambda n: 440*2**((n-69)/12)

# ---------- efeitos ----------
save_wav("mem_type", norm(tone(1500,0.03,'tri',0.001,0.01,0.2,0.015),0.4))
b=np.zeros(int(SR*2.6))
for i,n in enumerate([72,76,79,84,88]): put(b,tone(N(n),1.6,'bell',0.004,0.4,0.4,1.0)*0.6,i*0.12)
save_wav("mem_chime", reverb(norm(b,0.7),1.6,0.4))
b=np.zeros(int(SR*3.4))
for i,n in enumerate([60,67,72,76,79,84]): put(b,tone(N(n),2.4,'bell',0.01,0.5,0.4,1.4)*0.55,i*0.2)
put(b,hp(noise(1.6),4500)*np.exp(-t_(1.6)*2.5)*0.12,0)
save_wav("mem_card", reverb(norm(b,0.7),2.2,0.45))
d=0.45; s=lp(hp(noise(d),1500),6000)*np.sin(np.linspace(0,np.pi,int(SR*d)))**1.5
save_wav("mem_page", norm(s,0.55))
q=np.zeros(int(SR*1.6))
for k in range(9):
    d=rng.uniform(0.06,0.14); put(q,hp(lp(noise(d),5000),1800)*np.sin(np.linspace(0,np.pi,int(SR*d)))*0.8,k*0.16+rng.uniform(0,0.04))
save_wav("mem_quill", norm(q,0.4))
g=np.zeros(int(SR*2.0))
for i in range(22): put(g,tone(N(int(rng.integers(88,100))),0.4,'bell',0.001,0.1,0.2,0.3)*0.25,rng.uniform(0,1.5))
save_wav("mem_shimmer", reverb(norm(g,0.6),1.2,0.4))
c=np.zeros(int(SR*2.2)); put(c,hp(noise(0.12),2500)*np.exp(-t_(0.12)*35),0.0); put(c,tone(180,0.5,'sine',0.001,0.1,0.2,0.3)*0.6,0.0)
for i in range(4): put(c,tone(N(96+i*3),0.7,'bell',0.001,0.2,0.2,0.5)*0.35,0.05+i*0.09)
save_wav("mem_ice", reverb(norm(c,0.7),1.4,0.35))
f=lp(noise(1.6),1200)*np.sin(np.linspace(0,np.pi,int(SR*1.6)))**2
for i in range(26): put(f,hp(noise(0.03),3000)*np.exp(-t_(0.03)*100)*0.5,rng.uniform(0,1.5))
save_wav("mem_fire", norm(f,0.6))
gl=np.zeros(int(SR*1.4)); put(gl,tone(N(100),1.2,'bell',0.001,0.1,0.2,0.8)*0.7,0); put(gl,tone(N(107),1.0,'bell',0.001,0.1,0.2,0.7)*0.4,0.03)
save_wav("mem_glass", reverb(norm(gl,0.6),0.9,0.3))
bl=np.zeros(int(SR*1.8))
for i in range(5): put(bl,tone(N(91+(i%2)*5),0.5,'bell',0.001,0.15,0.2,0.3)*0.5,i*0.17)
save_wav("mem_bell", reverb(norm(bl,0.6),0.8,0.25))
save_wav("mem_wind", norm(lp(noise(3.0),700)*(0.6+0.4*np.sin(np.linspace(0,2*np.pi,int(SR*3.0)))),0.35))
hb=np.zeros(int(SR*1.2)); put(hb,tone(60,0.25,'sine',0.005,0.08,0.1,0.15)*0.9,0.0); put(hb,tone(54,0.3,'sine',0.005,0.1,0.1,0.18)*0.8,0.28)
save_wav("mem_heart", norm(hb,0.8))
o=np.zeros(int(SR*3.5)); p=np.concatenate([tone(N(45),3.0,'sine',1.2,0.5,0.8,1.0)*0.5]); put(o,p,0)
put(o,tone(N(57),3.0,'sine',1.5,0.5,0.6,1.0)*0.3,0.2); put(o,hp(noise(2.5),3000)*np.sin(np.linspace(0,np.pi,int(SR*2.5)))*0.07,0.4)
save_wav("mem_open", reverb(norm(o,0.7),2.0,0.4))
sp=reverb(norm(np.concatenate([tone(N(93),0.08,'bell'),tone(N(100),0.4,'bell')]),0.5),0.8,0.3); save_wav("mem_sparkle",sp)

# ---------- músicas ----------
def music(bpm,bpb,chords,mel,bars,pad='sine',pg=0.35,bg=0.25,bell=0.5,wet=0.5,tail=3.0):
    beat=60/bpm; total=bars*bpb*beat; buf=np.zeros(int(SR*(total+tail)))
    for bar,ch in enumerate(chords):
        t0=bar*bpb*beat
        for n in ch: put(buf,tone(N(n),bpb*beat*0.99,pad,0.35,0.3,0.6,0.8)*pg/len(ch)*1.6,t0)
        put(buf,tone(N(ch[0]-12),bpb*beat,'sine',0.2,0.3,0.7,0.6)*bg,t0)
    for (bt,dur,n) in mel:
        if n: put(buf,tone(N(n),dur*beat*2.0,'bell',0.004,0.4,0.3,dur*beat)*bell,bt*beat)
    buf=reverb(buf,2.2,wet); n=int(SR*total); out=buf[:n].copy(); tl=buf[n:n+int(SR*tail)]; out[:len(tl)]+=tl
    return norm(out,0.7)
# memória: sonhadora, lenta (Dó menor -> Mi bemol)
Cm=[48,55,63]; Ab=[44,51,60]; Eb=[51,58,67]; Bb=[46,53,62]; Fm=[53,60,68]; G=[43,50,59]
ch=[Cm,Ab,Eb,Bb, Cm,Fm,G,Cm, Ab,Eb,Bb,Fm, Cm,Ab,G,Cm]
mel=[(0,3,79),(4,3,75),(8,3,77),(12,3,74),(16,3,79),(20,2,82),(22,2,80),(24,3,75),(28,4,74),
     (32,3,80),(36,3,77),(40,3,79),(44,3,75),(48,3,82),(52,2,84),(54,2,82),(56,3,79),(60,4,75)]
save_ogg("memoria_pad", music(60,4,ch,mel,16))
# final: mais calorosa e esperançosa (Dó maior), cresce
C=[48,55,64]; F=[41,57,65]; Am=[45,57,64]; G2=[43,55,62]; Em=[52,59,64]
ch=[C,Am,F,G2, C,Em,F,G2, Am,F,C,G2, F,G2,C,C]
mel=[(0,3,79),(4,3,76),(8,3,77),(12,3,74),(16,3,84),(20,3,83),(24,3,81),(28,3,79),
     (32,3,76),(36,3,79),(40,3,81),(44,3,83),(48,4,84),(52,3,88),(56,4,86),(60,4,84)]
save_ogg("memoria_final", music(64,4,ch,mel,16,'sine',0.38,0.28,0.55,0.55))
print("ok")
