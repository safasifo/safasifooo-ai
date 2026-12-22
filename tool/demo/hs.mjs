import p from 'puppeteer-core';import fs from 'fs';
const b=await p.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox','--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist'],protocolTimeout:600000});
const g=await b.newPage();await g.setViewport({width:2580,height:3500});await g.goto('file:///home/user/work/three/out/hero.html?c=[7,12,34,-52,44,-300,60]');await g.waitForFunction('window.READY',{timeout:300000});await g.screenshot({path:'hero_big.png'});await b.close();
