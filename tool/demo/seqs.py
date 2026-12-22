import urllib.request as u,re,subprocess
from concurrent.futures import ThreadPoolExecutor as P
B='https://boreas.s3.amazonaws.com/'
x=u.urlopen(B+'?list-type=2&delimiter=/').read().decode()
s=[p[:-1] for p in re.findall('<Prefix>(boreas-20[^<]*/)</Prefix>',x)]
s=[q for q in s if q[7:11] in('2020','2021')]
def f(q):
    try:
        l=re.findall('<Key>([^<]*png)',u.urlopen(B+f'?list-type=2&prefix={q}/camera/&max-keys=1').read().decode())
        if not l: return q,None
        t=int(re.findall(r'(\d+)\.png',l[0])[0])+330_000_000
        l=re.findall('<Key>([^<]*png)',u.urlopen(B+f'?list-type=2&prefix={q}/camera/&max-keys=1&start-after={q}/camera/{t}').read().decode())
        fn=f'th_{q}.png';open(fn,'wb').write(u.urlopen(B+l[0]).read())
        subprocess.run(['ffmpeg','-v','error','-y','-i',fn,'-vf',f"scale=320:-1,drawtext=text='{q[7:]}':fontsize=22:fontcolor=red:x=5:y=5",fn[:-3]+'jpg']);return q,1
    except Exception as e: return q,e
with P(12) as p: print([r for r in p.map(f,s) if r[1]!=1],len(s))
