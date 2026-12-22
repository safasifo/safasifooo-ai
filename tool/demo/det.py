# run YOLO11n ONNX over cropped Boreas frames; crop hood+sky to 16:9
import cv2,numpy as np,onnxruntime as ort,json,glob,os
from concurrent.futures import ThreadPoolExecutor as P
so=ort.SessionOptions();so.intra_op_num_threads=4
S=ort.InferenceSession('model/yolo11n.onnx',so);print([(i.name,i.shape) for i in S.get_inputs()],[(o.name,o.shape) for o in S.get_outputs()])
os.makedirs('boreas/fr',exist_ok=True)
KEEP={0,1,2,3,5,7,9,10,11,13}
fs=sorted(glob.glob('boreas/png/*.png'))
def load(f):
    im=cv2.imread(f); im=im[430:430+1377]; return cv2.resize(im,(1280,720),interpolation=cv2.INTER_AREA)
out={}
with P(3) as ex:
    for f,im in zip(fs,ex.map(load,fs)):
        t=os.path.basename(f)[:-4]; cv2.imwrite(f'boreas/fr/{t}.jpg',im,[1,95])
        lb=np.full((640,640,3),114,np.uint8);lb[140:500]=cv2.resize(im,(640,360),interpolation=cv2.INTER_AREA)
        x=lb[:,:,::-1].transpose(2,0,1)[None].astype(np.float32)/255
        y=S.run(None,{S.get_inputs()[0].name:x})[0][0].T
        sc=y[:,4:];c=sc.argmax(1);p=sc.max(1);m=p>=.25;b=y[m,:4];c=c[m];p=p[m]
        xy=np.stack([b[:,0]-b[:,2]/2,b[:,1]-b[:,3]/2,b[:,2],b[:,3]],1)
        r=[]
        if len(xy):
            k=cv2.dnn.NMSBoxesBatched(xy.tolist(),p.tolist(),c.tolist(),.25,.7)
            for i in np.array(k).ravel():
                X,Y,W,H=xy[i]; X/=640;W/=640;Y=(Y-140)/360;H/=360
                x2,y2=min(1,X+W),min(1,Y+H);X,Y=max(0,X),max(0,Y)
                if x2>X and y2>Y and int(c[i]) in KEEP: r.append([int(c[i]),round(float(p[i]),4),round(float(X),5),round(float(Y),5),round(float(x2-X),5),round(float(y2-Y),5)])
        out[t]=r
json.dump(out,open('boreas/det.json','w'))
from collections import Counter
print(len(out),Counter(d[0] for r in out.values() for d in r if d[1]>=.5))
