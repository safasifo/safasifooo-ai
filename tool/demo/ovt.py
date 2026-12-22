import pyarrow.parquet as pq,pyarrow.fs as fs,pyarrow as pa,sys,json
from concurrent.futures import ThreadPoolExecutor as P
s=fs.S3FileSystem(anonymous=True,region='us-west-2')
R='overturemaps-us-west-2/release/2026-12-16.0/theme='
BB={'dubai':(54.95,24.95,55.50,25.36),'toronto':(-79.52,43.755,-79.42,43.83)}
def scan(theme):
    fl=[f.path for f in s.get_file_info(fs.FileSelector(R+theme)) if f.path.endswith('parquet')]
    out={k:[] for k in BB}
    def one(p):
        f=pq.ParquetFile(p,filesystem=s,pre_buffer=False); md=f.metadata; r=[]
        names=[md.schema.column(i).path for i in range(md.num_columns)]
        ix={n:names.index('bbox.'+n) for n in('xmin','xmax','ymin','ymax')}
        for g in range(md.num_row_groups):
            G=md.row_group(g); st={n:G.column(i).statistics for n,i in ix.items()}
            for k,(a,b,c,d) in BB.items():
                if st['xmin'].min<=c and st['xmax'].max>=a and st['ymin'].min<=d and st['ymax'].max>=b: r.append((p,g,k))
        return r
    with P(24) as ex: hits=[h for r in ex.map(one,fl) for h in r]
    def rd(h):
        p,g,k=h; f=pq.ParquetFile(p,filesystem=s); a,b,c,d=BB[k]
        cols=[c for c in COLS[theme] if c.split('.')[0] in f.schema_arrow.names]
        t=f.read_row_group(g,columns=cols+['bbox'])
        import pyarrow.compute as pc
        bx=t['bbox'].combine_chunks()
        m=pc.and_(pc.and_(pc.less_equal(bx.field('xmin'),c),pc.greater_equal(bx.field('xmax'),a)),pc.and_(pc.less_equal(bx.field('ymin'),d),pc.greater_equal(bx.field('ymax'),b)))
        return k,t.filter(m)
    with P(8) as ex:
        for k,t in ex.map(rd,hits): out[k].append(t)
    for k,l in out.items():
        if l: t=pa.concat_tables(l,promote_options='default'); pq.write_table(t,f"ov_{k}_{theme.split('=')[-1]}.parquet"); print(theme,k,len(hits),t.num_rows,flush=True)
COLS={'divisions/type=division':['id','geometry','subtype','class','names.primary','names'],'transportation/type=segment':['id','geometry','class','subtype','names.primary','road_flags','sources'],'base/type=water':['id','geometry','subtype','class','names.primary'],'base/type=land':['id','geometry','subtype','class'],'base/type=land_use':['id','geometry','subtype','class','names.primary'],'places/type=place':['id','geometry','names.primary','confidence','categories.primary'],'buildings/type=building':['id','geometry','height']}
for t in sys.argv[1:]: scan(t)
