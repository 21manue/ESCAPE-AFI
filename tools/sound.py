"""Original toy percussion, bass and mallet loops. Requires numpy (bundled with Blender)."""
import numpy as np,wave
from pathlib import Path
src=Path(__file__).resolve().parents[1]/'assets/audio'
src.mkdir(exist_ok=True)
sr=24000
rng=np.random.default_rng(216)
def clock(d):return np.arange(round(sr*d))/sr
def write(name,data):
 with wave.open(str(src/(name+'.wav')),'w') as f:
  f.setparams((1,2,sr,0,'NONE','NONE'))
  f.writeframes((np.clip(data,-.91,.91)*32000).astype('<i2').tobytes())
def pluck(freq,d=.36):
 t=clock(d);p=t*freq*2*np.pi
 return (.7*np.sin(p)+.17*np.sin(2*p)+.13*np.sin(3.017*p))*np.exp(-5*t/d)*np.minimum(1,270*t)
def hiss(t,n):
 return np.convolve(rng.standard_normal(len(t)),np.ones(n)/np.sqrt(n),'same')
def effect(name,begin,end,d,noise,taps=1):
 t=clock(d)
 p=2*np.pi*(t*begin+(end-begin)*t*t/(2*d))
 v=(np.sin(p)*.71+.2*np.sin(p*1.98)+.09*np.sin(p*2.99))*(1-noise)+hiss(t,6)*noise*.53
 v*=np.exp(-3.8*t/d)*np.minimum(1,440*t)*np.minimum(1,(d-t)*300)
 write(name,np.concatenate([v*(.76**i) for i in range(taps)])*.67)
for name,a,b,d,n,k in [('step',165,48,.119,.45,1),('run',201,64,.091,.5,1),('land',116,36,.221,.64,1),('hop',312,942,.244,.04,1),('fall',655,121,.58,.03,1),('ouch',184,338,.141,.02,2),('take',537,1142,.152,.02,1),('drop',369,121,.15,.41,1),('throw',860,126,.23,.61,1),('metal',929,512,.216,.33,2),('tray',449,166,.14,.37,2),('plastic',342,95,.156,.35,1),('cardboard',159,54,.213,.74,1),('chair',381,595,.112,.38,1),('wheels',287,244,.066,.79,5),('click',794,480,.071,.0,1),('pause',445,221,.146,.0,1),('slip',1132,309,.312,.021,1)]:effect(name,a,b,d,n,k)
def hz(m):return 440*2**((m-69)/12)
def note(track,at,v,level):
 i=round(at*sr)
 track[i:i+len(v)]+=v[:len(track)-i]*level
for name,seq in [('done',[72,76,79]),('victory',[67,72,76,79,76,79,84,88,91])]:
 u=clock(.11*len(seq)+.8)*0
 for j,m in enumerate(seq):note(u,.11*j,pluck(hz(m),.65),.52)
 write(name,u)
beat=.5
song=clock(beat*32)*0
for j,ch in enumerate([[48,52,55,59],[45,52,55,60],[41,48,52,57],[43,50,53,59],[48,52,55,57],[45,48,52,55],[41,48,52,57],[43,50,53,59]]):
 for i in range(4):
  at=(j*4+i)*beat
  note(song,at,pluck(hz(ch[0]-12+(7 if i==2 else 0)),.45),.36 if i%2==0 else .18)
  for m in ch[1:]:note(song,at+.255,pluck(hz(m+12),.223),.093)
  th=clock(.14)
  note(song,at,(np.sin(2*np.pi*(115*th-230*th**2)) if i%2==0 else hiss(th,3)*.51)*np.exp(-th*32),.153)
  if (i+j)%3 and j not in [3,6]:
   note(song,at+.064,pluck(hz(ch[1+(i+j)%3]+24),.4),.183)
write('music',song)
t=clock(12)
u=hiss(t,92)*.031+np.sin(2*np.pi*90*t)*.012
for j in range(42):
 at=rng.uniform(0,11.3)
 f=rng.uniform(124,330)
 v=clock(.5)
 note(u,at,np.sin(np.pi*v*2)**2*np.sin(v*f*2*np.pi+np.sin(v*18)*3.1),.027)
for j in [1.32,1.42,5.4,8.33,8.49,10.3]:note(u,j,pluck(rng.uniform(1100,1750)),.047)
write('mall',u*np.minimum(1,t*3)*np.minimum(1,(12-t)*3))
for args in [('whiff',233,62,.21,.6,1),('sweep',643,87,.294,.85,1),('bonk',222,72,.19,.32,1),('squirt',466,1310,.194,.31,1),('splash',1509,163,.243,.84,1),('bubble',622,1178,.084,.085,6),('dry',188,124,.082,.39,1),('snack',476,236,.124,.39,3),('bag',331,712,.135,.21,1),('swap',388,592,.118,.24,1),('thump',98,42,.299,.54,1),('air',710,1667,.207,.04,1)]:effect(*args)
# Window shatter: a bright crack, a noise burst and a rain of glass tinkles.
t=clock(1.1)
u=hiss(t,2)*np.exp(-t*9)*.62
for j in range(34):
 at=rng.uniform(0,.75)**1.6
 v=clock(.16)
 f=rng.uniform(2300,5600)
 note(u,at,np.sin(2*np.pi*f*v)*np.exp(-v*38)*np.minimum(1,v*4000),rng.uniform(.06,.2)*(1-at))
c=clock(.05)
note(u,0,np.sin(2*np.pi*(1900*c-9000*c*c))*np.exp(-c*70),.55)
write('shatter',u*np.minimum(1,(1.1-t)*20))
