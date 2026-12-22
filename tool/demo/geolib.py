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
