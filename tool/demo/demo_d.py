import json,math,shapely,cv2,numpy as np,av,warnings,onnxruntime as ort,sys
import pyarrow.parquet as pq
from fractions import Fraction
warnings.filterwarnings('ignore')
from shapely.ops import linemerge
d=pq.read_table('ov_dubai_segment.parquet').to_pydict();g=shapely.from_wkb(d['geometry'])
m=linemerge([x for x,c,n in zip(g,d['class'],d['names']) if n and n['primary']=='شارع الشيخ زايد' and c in('motorway','trunk','primary')])
l=[x for x in m.geoms if len(x.coords)==145][0]; C=list(l.coords)
K=math.cos(math.radians(25.2))*111320;KY=110800
# start so that the drive runs towards Downtown
st=min(range(len(C)),key=lambda i:math.hypot((C[i][0]-55.2830)*K,(C[i][1]-25.2215)*KY)); C=C[st:]; print(C[0])
def at(s):
    for a,b in zip(C,C[1:]):
        dx,dy=(b[0]-a[0])*K,(b[1]-a[1])*KY;L=math.hypot(dx,dy)
        if s<=L: f=s/L;return a[0]+(b[0]-a[0])*f,a[1]+(b[1]-a[1])*f,math.degrees(math.atan2(dx,dy))%360
        s-=L
tel=json.load(open('three/telemetry.json'));U=1766419200000000
fx=[]
for t,s,v in tel[:60]:
    x,y,c=at(s);fx.append([t*1000000,round(x,7),round(y,7),5.0,round(v,3),round(c,1)])
S=ort.InferenceSession('model/yolo11n.onnx');KEEP={0,1,2,3,5,7,9,10,11,13};fr=[]
from collections import Counter;cn=Counter()
c=av.open('demo/dubai_0.mp4','w',options={'movflags':'+faststart'});sv=c.add_stream('libx264',rate=15);cc=sv.codec_context;cc.width,cc.height,cc.pix_fmt=1280,720,'yuv420p';cc.time_base=sv.time_base=Fraction(1,90000);cc.options={'crf':'29','preset':'medium','g':'15','bf':'0'}
for i in range(901):
    im=cv2.imread(f'three/fr/{min(i,899):04d}.jpg');f=av.VideoFrame.from_ndarray(im,format='bgr24');f.time_base=Fraction(1,90000);f.pts=i*6000 if i<900 else 899*6000+3000
    for p in cc.encode(f): p.stream=sv;c.mux(p)
    if i==900: break
    t=round(i*1e6/15);nx=round((i+1)*1e6/15)
    if i%2: continue   # the detector is run on alternate frames, like a phone would
    lb=np.full((640,640,3),114,np.uint8);lb[140:500]=cv2.resize(im,(640,360),interpolation=cv2.INTER_AREA)
    y=S.run(None,{'images':(lb[:,:,::-1].transpose(2,0,1)[None]/255).astype(np.float32)})[0][0].T
    sc=y[:,4:];k=sc.argmax(1);p=sc.max(1);mm=p>=.25;b=y[mm,:4];k=k[mm];p=p[mm];r=[]
    if len(b):
        xy=np.c_[b[:,:2]-b[:,2:]/2,b[:,2:]]
        for j in np.array(cv2.dnn.NMSBoxesBatched(xy.tolist(),p.tolist(),k.tolist(),.25,.7)).ravel():
            X,Y,W,H=xy[j];X/=640;W/=640;Y=(Y-140)/360;H/=360;x2,y2=min(1,X+W),min(1,Y+H);X,Y=max(0,X),max(0,Y)
            if x2>X and y2>Y and int(k[j]) in KEEP and p[j]: r.append([int(k[j]),round(float(p[j]),4)]+[round(float(q),5) for q in(X,Y,x2-X,y2-Y)]);cn[int(k[j])]+=p[j]>=.5
    fr.append([t,nx-t,r])
for p in cc.encode(): p.stream=sv;c.mux(p)
c.close();print(cn)
json.dump({'segments':[{'id':'dubai-0','utc':U,'durationUs':60000000,'media':'assets/demo/dubai_0.mp4','width':1280,'height':720,'fixes':[[a,b,cc_,5.0,v,cr] for a,b,cc_,_,v,cr in fx],'frames':fr}]},open('demo/dubai_raw.json','w'),separators=(',',':'))
