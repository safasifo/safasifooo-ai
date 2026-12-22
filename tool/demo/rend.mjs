import p from 'puppeteer-core';import fs from 'fs';const k=+process.argv[2],n=+process.argv[3];
const b=await p.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox','--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist'],protocolTimeout:600000});
const g=await b.newPage();await g.setViewport({width:1280,height:720});await g.goto('file:///home/user/work/three/out/drive.html');await g.waitForFunction('window.READY',{timeout:300000});
if(k==0)fs.writeFileSync('telemetry.json',JSON.stringify(await g.evaluate(()=>telemetry())));
for(let i=k;i<900;i+=n){const f=`fr/${String(i).padStart(4,'0')}.jpg`;if(fs.existsSync(f))continue;const d=await g.evaluate(t=>{frame(t);return document.querySelector('canvas').toDataURL('image/jpeg',.95)},i/15);fs.writeFileSync(f,Buffer.from(d.split(',')[1],'base64'))}
await b.close();
