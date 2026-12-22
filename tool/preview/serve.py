"""Shows the browser preview on this computer: python serve.py [folder]
Then open http://127.0.0.1:8099. Python's own server cannot seek in video."""
import http.server,os,sys,re
root=sys.argv[1] if len(sys.argv)>1 else os.path.join(os.path.dirname(os.path.abspath(__file__)),'web')
class H(http.server.SimpleHTTPRequestHandler):
    protocol_version='HTTP/1.1'
    extensions_map={**http.server.SimpleHTTPRequestHandler.extensions_map,'.mjs':'text/javascript','.wasm':'application/wasm'}
    def __init__(s,*a,**k): super().__init__(*a,directory=root,**k)
    def end_headers(s):
        s.send_header('Cross-Origin-Opener-Policy','same-origin');s.send_header('Cross-Origin-Embedder-Policy','require-corp');s.send_header('Accept-Ranges','bytes');s.send_header('Cache-Control','no-store');super().end_headers()
    def do_GET(s):
        r=s.headers.get('Range');p=s.translate_path(s.path)
        if not r or not os.path.isfile(p): return super().do_GET()
        n=os.path.getsize(p);a,b=re.match(r'bytes=(\d+)-(\d*)',r).groups();a=int(a);b=int(b) if b else n-1
        s.send_response(206);s.send_header('Content-Type',s.guess_type(p));s.send_header('Content-Range',f'bytes {a}-{b}/{n}');s.send_header('Content-Length',str(b-a+1));s.end_headers()
        with open(p,'rb') as f:
            f.seek(a);
            try: s.wfile.write(f.read(b-a+1))
            except Exception: pass
    def log_message(s,*a): pass
print('Open http://127.0.0.1:8099')
http.server.ThreadingHTTPServer(('127.0.0.1',8099),H).serve_forever()
