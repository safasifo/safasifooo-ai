import json,cv2,os,sys
sys.path.insert(0,'.')
W='/home/user/work/';A='/home/user/safasifooo_ai/assets/demo/'
det=json.load(open(W+'boreas/det.json'));ts=sorted(int(k) for k in det);t0=1628184886438099
sg=[[t for t in ts if t-t0<400e6],[t for t in ts if t-t0>=400e6]]
for name in('dubai','toronto'):
    m=json.load(open(W+f'demo/{name}.json'));n=0
    if name=='toronto': [s.__setitem__('haccM',0.1) for s in m['segments']]
    keep=[]
    for t in m['tracks']:
        if t['hits']<2 or t['score']<.4: continue
        if name=='dubai': im=cv2.imread(W+f"three/fr/{round(t['repUs']*15/1e6):04d}.jpg")
        else:
            i=int(t['segment'][-1]);im=cv2.imread(W+f"boreas/fr/{sg[i][0]+t['repUs']}.jpg")
        x,y,w,h=t['box'];cx,cy=(x+w/2)*1280,(y+h/2)*720;bw,bh=w*1280,h*720
        H=max(bh*1.35,bw*1.35/1.62,40);Wd=H*1.62;x0=int(min(max(0,cx-Wd/2),1280-Wd));y0=int(min(max(0,cy-H/2),720-H)) if H<720 else 0
        c=im[y0:y0+int(H),x0:x0+int(Wd)];c=cv2.resize(c,(260,160),interpolation=cv2.INTER_CUBIC if H<160 else cv2.INTER_AREA)
        cv2.imwrite(A+f"{name}/{t['id']}.jpg",c,[1,84]);keep.append(t['id']);n+=1
    m['thumbs']=keep
    json.dump(m,open(A+f'{name}.json','w'),separators=(',',':'));print(name,n,os.path.getsize(A+f'{name}.json')/1e6)
cv2.imwrite(A+'dubai/cover.jpg',cv2.resize(cv2.imread(W+'three/fr/0690.jpg'),(640,360),interpolation=cv2.INTER_AREA),[1,85])
cv2.imwrite(A+'toronto/cover.jpg',cv2.resize(cv2.imread(W+f'boreas/fr/{sg[0][60]}.jpg'),(640,360),interpolation=cv2.INTER_AREA),[1,85])
