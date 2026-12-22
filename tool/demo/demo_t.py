import json,glob,os,csv,math,subprocess,bisect,cv2
det=json.load(open('boreas/det.json'));ts=sorted(int(k) for k in det)
t0=1628184886438099
segs=[[t for t in ts if t-t0<400e6],[t for t in ts if t-t0>=400e6]]
gps=[]
for r in csv.DictReader(open('boreas/gps.csv')):
    gps.append((float(r['GPSTime']),math.degrees(float(r['latitude'])),math.degrees(float(r['longitude'])),float(r['altitude']),math.hypot(float(r['vel_east']),float(r['vel_north'])),math.degrees(math.atan2(float(r['vel_east']),float(r['vel_north'])))%360))
gt=[g[0] for g in gps]; out={'segments':[]}
os.makedirs('demo',exist_ok=True)
for i,s in enumerate(segs):
    f0=s[0]; end=s[-1]+100000
    fixes=[];sec=math.ceil(f0/1e6)
    # one fix per second, on the receiver's own whole seconds
    while sec*1e6<end:
        g=gps[min(range(max(0,(k:=bisect.bisect_left(gt,sec))-1),min(len(gt),k+1)),key=lambda j:abs(gt[j]-sec))]
        assert abs(g[0]-sec)<.01
        us=round(g[0]*1e6)-f0
        fixes.append([us,round(g[2],7),round(g[1],7),round(g[3],1),round(g[4],3),round(g[5],1) if g[4]>.5 else None]);sec+=1
    fr=[]
    for a,b in zip(s,s[1:]+[end]): fr.append([a-f0,b-a,det[str(a)]])
    out['segments'].append({'id':f'toronto-{i}','utc':f0,'durationUs':end-f0,'media':f'assets/demo/toronto_{i}.mp4','width':1280,'height':720,'fixes':fixes,'frames':fr})
    with open(f'demo/l{i}.txt','w') as f:
        for a,b in zip(s,s[1:]+[end]): f.write(f"file '/home/user/work/boreas/fr/{a}.jpg'\nduration {(b-a)/1e6:.6f}\n")
        f.write(f"file '/home/user/work/boreas/fr/{s[-1]}.jpg'\n")
    d=[b-a for a,b in zip(s,s[1:])]; print(i,len(s),min(d),max(d),(end-f0)/1e6,len(fixes),max(x[4] for x in fixes)*3.6)
json.dump(out,open('demo/toronto_raw.json','w'),separators=(',',':'))

import av
from fractions import Fraction
from concurrent.futures import ProcessPoolExecutor
def enc(i):
    s=segs[i]; c=av.open(f'demo/toronto_{i}.mp4','w',options={'movflags':'+faststart','video_track_timescale':'90000'})
    st=c.add_stream('libx264',rate=10);st.width,st.height,st.pix_fmt=1280,720,'yuv420p'
    st.time_base=Fraction(1,90000);st.codec_context.time_base=Fraction(1,90000)
    st.options={'crf':'29','preset':'slow','g':'10','bf':'0'}
    def frames():
        for t in s+[None]:
            tt=t if t else s[-1]
            f=av.VideoFrame.from_ndarray(cv2.imread(f'boreas/fr/{tt}.jpg'),format='bgr24')
            f.time_base=Fraction(1,90000); f.pts=round(((t if t else s[-1]+50000)-s[0])*9/100); yield f
    for f in frames():
        for p in st.encode(f): c.mux(p)
    for p in st.encode(): c.mux(p)
    c.close()
if __name__=='__main__':
    with ProcessPoolExecutor(2) as p: list(p.map(enc,[0,1]))
