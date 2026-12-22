import pyarrow.parquet as pq,shapely,json,sys,os,collections
from shapely.geometry import box,mapping,shape
from shapely.ops import linemerge,unary_union
import numpy as np
BB={'dubai':(55.00,25.00,55.45,25.34),'toronto':(-79.505,43.765,-79.43,43.822)}
def rd(k,t): 
    tb=pq.read_table(f'ov_{k}_{t}.parquet'); return tb.to_pydict()
def r5(g,p=5):
    return shapely.set_precision(g,10**-p)
def dump(fs,fn):
    json.dump({'type':'FeatureCollection','features':fs},open(fn,'w'),separators=(',',':')); print(fn,len(fs),os.path.getsize(fn)/1e6)
def gj(g):
    m=shapely.geometry.mapping(g)
    def rr(c): return [round(c[0],5),round(c[1],5)] if isinstance(c[0],(int,float)) else [rr(x) for x in c]
    return {'type':m['type'],'coordinates':rr(m['coordinates'])}
os.makedirs('maps',exist_ok=True)
for k,bb in BB.items():
    B=box(*bb); big=k=='dubai'
    d=rd(k,'segment'); g=shapely.from_wkb(d['geometry'])
    cl=[c for c in d['class']]
    print(k,collections.Counter(cl).most_common(20)); print(list(d.keys()))
    lv={'motorway':0,'trunk':1,'primary':1,'secondary':2,'tertiary':3,'residential':4,'unclassified':4,'living_street':4}
    by=collections.defaultdict(list); names=[]
    nm=d.get('names.primary') or [n['primary'] if n else None for n in d['names']] if 'names' in d else [None]*len(g)
    for i,x in enumerate(g):
        if cl[i] in lv and x.intersects(B): by[lv[cl[i]]].append(x)
    fs=[]
    for l,xs in sorted(by.items()):
        m=linemerge(unary_union(xs)); m=m.intersection(B)
        tol={0:4e-5,1:4e-5,2:5e-5,3:6e-5,4:9e-5}[l] if big else 1e-5
        m=m.simplify(tol)
        gs=[q for q in getattr(m,'geoms',[m]) if q.geom_type=='LineString' and q.length>(6e-4 if big and l==4 else 1e-4)]
        for a in range(0,len(gs),400):
            fs.append({'type':'Feature','properties':{'l':l},'geometry':gj(shapely.MultiLineString(gs[a:a+400]))})
    dump(fs,f'maps/{k}_roads.geojson')
    for t in('water','land','land_use'):
        d=rd(k,t); g=shapely.from_wkb(d['geometry']); print(t,collections.Counter(zip(d['subtype'],d['class'],[x.geom_type for x in g])).most_common(14))
