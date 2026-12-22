from geolib import *
for k,bb in BB.items():
    B=box(*bb);big=k=='dubai';A=(15e-9) if big else 5e-9
    def poly(xs,tol,mina):
        xs=[x for x in xs if x.geom_type in('Polygon','MultiPolygon') and x.intersects(B)]
        if not xs: return []
        m=unary_union([x.buffer(0) for x in xs]).intersection(B).simplify(tol)
        return [p for p in getattr(m,'geoms',[m]) if p.geom_type=='Polygon' and p.area>mina]
    fs=[]
    d=rd(k,'water');g=shapely.from_wkb(d['geometry'])
    for p in poly([x for x,s in zip(g,d['subtype']) if s!='human_made'],3e-5 if big else 1e-5,1e-6 if big else 1e-8): fs.append({'type':'Feature','properties':{'k':'water'},'geometry':gj(p)})
    if not big:
        for x,s in zip(g,d['subtype']):
            if x.geom_type=='LineString' and s in('river','stream') and x.intersects(B): fs.append({'type':'Feature','properties':{'k':'stream'},'geometry':gj(x.simplify(1e-5))})
    d=rd(k,'land_use');g=shapely.from_wkb(d['geometry'])
    for p in poly([x for x,s in zip(g,d['subtype']) if s in('park','golf','cemetery','protected')],4e-5 if big else 1e-5,2e-6 if big else 1e-8): fs.append({'type':'Feature','properties':{'k':'park'},'geometry':gj(p)})
    dump(fs,f'maps/{k}_areas.geojson')
    # road names: longest merged line per name -> label midpoint
    d=rd(k,'segment');g=shapely.from_wkb(d['geometry']);by={}
    for x,c,n in zip(g,d['class'],d['names']):
        nn=(n or {}).get('primary') if isinstance(n,dict) else n
        if isinstance(n,dict) and n.get('common'):
            cm=dict(n['common']); nn=cm.get('en',nn)
        if c in(('motorway','trunk','primary') if big else('motorway','trunk','primary','secondary','tertiary')) and nn and x.intersects(B): by.setdefault(nn,[]).append(x.intersection(B))
    lab=[]
    for n,xs in by.items():
        L=sum(x.length for x in xs)
        m=max((x for x in xs),key=lambda x:x.length); c=unary_union(xs).centroid; u=unary_union(xs); p=u.interpolate(u.project(c)) if u.geom_type=='LineString' else shapely.ops.nearest_points(u,c)[0]
        if p.is_empty: continue
        lab.append((L,n,round(p.x,5),round(p.y,5)))
    lab.sort(reverse=True); print(lab[:25])
    json.dump([{'n':n,'lon':x,'lat':y,'r':i} for i,(L,n,x,y) in enumerate(lab[:30])],open(f'maps/{k}_roadnames.json','w'),ensure_ascii=False)
