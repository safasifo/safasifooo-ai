import * as THREE from 'three';
import {EffectComposer} from 'three/addons/postprocessing/EffectComposer.js';
import {RenderPass} from 'three/addons/postprocessing/RenderPass.js';
import {UnrealBloomPass} from 'three/addons/postprocessing/UnrealBloomPass.js';
import {OutputPass} from 'three/addons/postprocessing/OutputPass.js';
let seed=11;const R=()=>{seed=(seed*16807)%2147483647;return seed/2147483647};const rr=(a,b)=>a+(b-a)*R();
const V=(x,y,z)=>new THREE.Vector3(x,y,z);
function canvas(w,h,f){const c=document.createElement('canvas');c.width=w;c.height=h;f(c.getContext('2d'),w,h);const t=new THREE.CanvasTexture(c);t.colorSpace=THREE.SRGBColorSpace;t.anisotropy=8;return t}
// --- road centreline: x offset as function of z (driving towards -z)
let curve=z=>0;
export function build(opt){
  const scene=new THREE.Scene();
  const hero=opt.hero;
  curve=hero?(z=>{const d=-z;return d<0?0:-0.00115*d*d*(d<420?1:0)-(d>=420?(203+ (d-420)*0.97):0)}):(z=>18*Math.sin(-z/420)+ (-z>900? 0:0));
  const slope=z=>(curve(z-1)-curve(z+1))/2;
  // sky
  const sky=canvas(1024,1024,(g,w,h)=>{const G=g.createLinearGradient(0,0,0,h);
    [[0,'#071a38'],[.25,'#12305c'],[.48,'#34477c'],[.64,'#70608f'],[.77,'#b98295'],[.88,'#e6a78f'],[1,'#f0bd92']].forEach(([p,c])=>G.addColorStop(p,c));g.fillStyle=G;g.fillRect(0,0,w,h);
    for(let i=0;i<170;i++){const y=h*rr(.4,.97),x=rr(0,w),L=rr(80,420),H=rr(2,10);const a=rr(.03,.13);const q=g.createRadialGradient(0,0,0,0,0,1);const c=y>h*.75?'255,190,170':'200,140,190';q.addColorStop(0,`rgba(${c},${a})`);q.addColorStop(1,`rgba(${c},0)`);g.save();g.translate(x,y);g.scale(L,H);g.fillStyle=q;g.beginPath();g.arc(0,0,1,0,7);g.fill();g.restore()}});
  sky.wrapS=THREE.RepeatWrapping;
  const dome=new THREE.Mesh(new THREE.CylinderGeometry(5200,5200,2600,48,1,true),new THREE.MeshBasicMaterial({map:sky,side:THREE.BackSide,fog:false,depthWrite:false}));dome.position.y=1180;sky.repeat.x=3;scene.add(dome);
  const cap=new THREE.Mesh(new THREE.CircleGeometry(5300,48),new THREE.MeshBasicMaterial({color:'#071a38',side:THREE.DoubleSide,fog:false}));cap.rotation.x=Math.PI/2;cap.position.y=2470;scene.add(cap);
  scene.fog=new THREE.Fog('#7d6a90',400,hero?5600:4600);
  scene.add(new THREE.HemisphereLight('#7f8fc4','#2c2a30',1.0));
  const sun=new THREE.DirectionalLight('#ffb48f',.8);sun.position.set(-600,240,-900);scene.add(sun);
  const fill=new THREE.DirectionalLight('#a8bcf0',.8);fill.position.set(200,400,700);scene.add(fill);
  const envS=new THREE.Scene();envS.add(new THREE.Mesh(new THREE.SphereGeometry(50,32,16),new THREE.MeshBasicMaterial({map:canvas(64,256,(g,w,h)=>{const G=g.createLinearGradient(0,0,0,h);[[0,'#1c3160'],[.3,'#57538c'],[.44,'#e7a98f'],[.5,'#ffd0a0'],[.53,'#2a2733'],[1,'#17171d']].forEach(([p,c])=>G.addColorStop(p,c));g.fillStyle=G;g.fillRect(0,0,w,h)}),side:THREE.BackSide})));
  const pm=new THREE.PMREMGenerator(opt.renderer);scene.environment=pm.fromScene(envS).texture;scene.environmentIntensity=.6;
  // ground
  const ground=new THREE.Mesh(new THREE.PlaneGeometry(9000,9000),new THREE.MeshStandardMaterial({color:'#3a3436',roughness:1}));ground.rotation.x=-Math.PI/2;ground.position.set(0,-.12,-3000);scene.add(ground);
  // ribbons along the road
  const Z0=60,Z1=hero?-1500:-3400,ST=6;
  function ribbon(x0,x1,y,mat,vrep=1/12,za=Z0,zb=Z1,y1=y){const p=[],u=[],ix=[];let n=0;const st=Math.min(ST,(za-zb)/2);for(let z=za;z>=zb-1e-6;z-=st){const c=curve(z),s=slope(z),L=Math.hypot(1,s);for(const [k,x] of [[0,x0],[1,x1]]){p.push(c+x/L,k?y1:y,z+x*s/L);u.push(k,-z*vrep)}n++}for(let i=0;i<n-1;i++){const a=i*2;ix.push(a,a+1,a+2,a+1,a+3,a+2)}const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(p,3));g.setAttribute('uv',new THREE.Float32BufferAttribute(u,2));g.setIndex(ix);g.computeVertexNormals();const m=new THREE.Mesh(g,mat);scene.add(m);return m}
  const asph=canvas(512,512,(g,w,h)=>{g.fillStyle='#4a4850';g.fillRect(0,0,w,h);for(let i=0;i<26000;i++){const v=60+R()*34|0;g.fillStyle=`rgba(${v},${v-1},${v+6},.55)`;g.fillRect(R()*w,R()*h,1.6,1.6)}for(let k=0;k<8;k++){g.fillStyle='rgba(20,20,26,.10)';g.fillRect(w*(k/8+.02),0,w*.03,h);g.fillRect(w*(k/8+.075),0,w*.03,h)}});asph.wrapS=asph.wrapT=THREE.RepeatWrapping;
  const side=new THREE.MeshStandardMaterial({map:asph,roughness:.95,metalness:0,side:THREE.DoubleSide});
  const W=3.7,N=4; // four lanes
  const xl=-N*W/2-1,xr=N*W/2+1.6;
  ribbon(xl,xr,0,side);ribbon(xl-20,xl-4,0,side);
  const white=new THREE.MeshStandardMaterial({color:'#f4f1ea',roughness:.7,emissive:'#8d8a88',emissiveIntensity:.35,side:THREE.DoubleSide});
  const yellow=new THREE.MeshStandardMaterial({color:'#f2b632',roughness:.7,emissive:'#8a5d10',emissiveIntensity:.4,side:THREE.DoubleSide});
  ribbon(-N*W/2-.35,-N*W/2-.17,.02,yellow);ribbon(N*W/2+.12,N*W/2+.3,.02,yellow);
  for(let k=1;k<N;k++){const x=-N*W/2+k*W;for(let z=40;z>Z1;z-=12){const m=ribbon(x-.08,x+.08,.02,white,1,z,z-4.5)}}
  for(let k=1;k<4;k++){const x=xl-20+k*4;for(let z=40;z>-900;z-=12)ribbon(x-.08,x+.08,.02,white,1,z,z-4.5)}
  const conc=new THREE.MeshStandardMaterial({color:'#8d8890',roughness:.9,side:THREE.DoubleSide});
  ribbon(xl-4,xl-.0,.18,new THREE.MeshStandardMaterial({color:'#5b5560',roughness:1,side:THREE.DoubleSide}));
  ribbon(xl-.05,xl,.0,conc,1,Z0,Z1,.95);ribbon(xl-.35,xl-.05,.95,conc);
  ribbon(xr,xr+.3,.16,conc);ribbon(xr+.3,xr+5,.16,new THREE.MeshStandardMaterial({color:'#77707a',roughness:.95,side:THREE.DoubleSide}));ribbon(xr+5,xr+40,.05,new THREE.MeshStandardMaterial({color:'#39443a',roughness:1,side:THREE.DoubleSide}));
  // buildings
  const wins=[...Array(9)].map((_,k)=>{const styles=[['#2a3b57','#3b4f72'],['#33415a','#50607e'],['#4c4a5c','#6a6678'],['#24344e','#2f4a6b'],['#5b5560','#777080']];const [a,b]=styles[k%5];return canvas(256,512,(g,w,h)=>{g.fillStyle=a;g.fillRect(0,0,w,h);const nx=k%3==0?16:k%3==1?24:12,ny=64;const cw=w/nx,ch=h/ny;for(let y=0;y<ny;y++)for(let x=0;x<nx;x++){const l=R();g.fillStyle=l>.78?`rgba(255,${190+R()*50|0},${120+R()*70|0},${rr(.45,1)})`:l>.7?'rgba(180,220,255,.6)':b;const pad=k%2?.25:.12;g.globalAlpha=l>.7?1:.55;g.fillRect(x*cw+cw*pad,y*ch+ch*.22,cw*(1-2*pad),ch*.62)}g.globalAlpha=1;if(k%4==1)for(let x=0;x<nx;x+=4){g.fillStyle='rgba(200,215,240,.35)';g.fillRect(x*cw,0,2,h)}})});
  const emis=[...Array(9)].map((_,k)=>canvas(256,512,(g,w,h)=>{g.fillStyle='#000';g.fillRect(0,0,w,h);const nx=k%3==0?16:k%3==1?24:12,ny=64,cw=w/nx,ch=h/ny;for(let y=0;y<ny;y++)for(let x=0;x<nx;x++){if(R()>.78){g.fillStyle=`rgba(255,${185+R()*50|0},${110+R()*80|0},${rr(.35,1)})`;g.fillRect(x*cw+cw*.18,y*ch+ch*.22,cw*.64,ch*.6)}}}));
  const mats=wins.map((t,i)=>{t.wrapS=t.wrapT=emis[i].wrapS=emis[i].wrapT=THREE.RepeatWrapping;return new THREE.MeshStandardMaterial({map:t,emissiveMap:emis[i],emissive:'#ffcf9a',emissiveIntensity:.9,roughness:.62,metalness:.15})});
  const roof=new THREE.MeshStandardMaterial({color:'#454653',roughness:.9});
  function box(x,y,z,w,h,d,mi,ry=0){const g=new THREE.BoxGeometry(w,h,d);const uv=g.attributes.uv;for(let i=0;i<uv.count;i++){const f=i/4|0;const sx=(f<2?d:w)/28,sy=h/(64*3.4);uv.setXY(i,uv.getX(i)*sx,uv.getY(i)*sy)}const M=mats[mi];const m=new THREE.Mesh(g,[M,M,roof,roof,M,M]);m.position.set(x,y+h/2,z);m.rotation.y=ry;scene.add(m);return m}
  const crown=new THREE.MeshBasicMaterial({color:'#fff0d8'});
  function tower(x,z,h,w,d){const mi=R()*9|0,t=R(),ry=rr(-.12,.12);if(t<.35){box(x,0,z,w,h,d,mi,ry)}else if(t<.62){box(x,0,z,w,h*.72,d,mi,ry);box(x,h*.72,z,w*.72,h*.2,d*.72,mi,ry);box(x,h*.92,z,w*.42,h*.08,d*.42,mi,ry)}else if(t<.8){box(x,0,z,w,h*.86,d,mi,ry);const p=new THREE.Mesh(new THREE.ConeGeometry(w*.6,h*.16,4),mats[mi]);p.rotation.y=Math.PI/4+ry;p.position.set(x,h*.94,z);scene.add(p);const s=new THREE.Mesh(new THREE.CylinderGeometry(.3,.6,h*.14),roof);s.position.set(x,h*1.07,z);scene.add(s)}else{box(x-w*.18,0,z,w*.55,h,d,mi,ry);box(x+w*.24,0,z,w*.5,h*.84,d*.9,(mi+1)%9,ry)}
    if(R()>.6){const c=new THREE.Mesh(new THREE.BoxGeometry(w*1.01,.7,d*1.01),crown);c.position.set(x,h*(t<.35?1:.72),z);c.rotation.y=ry;scene.add(c)}}
  if(hero){for(let i=0;i<150;i++){const x=rr(-1700,900),z=rr(-1900,-950);if(Math.abs(x-120)<85)continue;const near=1-Math.abs(x+100)/1500;tower(x,z,rr(50,130)+Math.max(0,near)*rr(10,230),rr(24,44),rr(24,44))}
    for(let i=0;i<60;i++)tower(rr(-1500,1000),rr(-900,-780),rr(16,60),rr(26,60),20)}
  else{for(let z=-60;z>-3300;z-=52){const c=curve(z);if(z<-1500){tower(c-rr(72,96),z,rr(60,150),30,30);continue}const f=Math.min(1,.45+(-z)/1500);tower(c+rr(52,74)+(z<-700?34:0),z,rr(70,250)*f,rr(26,36),rr(26,38));if(R()>.25)tower(c+rr(100,170),z-20,rr(110,320)*f,rr(28,44),rr(28,44));tower(c-rr(72,96),z,rr(60,240)*f,rr(26,38),rr(26,38));if(R()>.25)tower(c-rr(125,200),z-20,rr(120,300)*f,rr(28,44),rr(28,44))}
    for(let i=0;i<46;i++)tower(rr(-900,900)+(R()>.5?250:-250),rr(-3900,-3300),rr(80,260),rr(30,46),30)}
  // Burj Khalifa inspired tower: 27 setbacks spiralling round three wings
  function burj(X,Z,S){const g=new THREE.Group();const m=new THREE.MeshStandardMaterial({map:wins[3],emissiveMap:emis[1],emissive:'#ffdcae',emissiveIntensity:1.1,color:'#c4cde6',roughness:.25,metalness:.6});
    const lev=[0,0,0].map(()=>0);const steps=27;for(let k=0;k<3;k++){for(let j=0;j<9;j++){const r=30-j*3.1,h=120+ (j*3+k)*21;const w=11.5-j*.55;const a=k*2*Math.PI/3+.35;const geo=new THREE.CylinderGeometry(w,w,h,14);const uv=geo.attributes.uv;for(let i=0;i<uv.count;i++)uv.setXY(i,uv.getX(i)*2,uv.getY(i)*h/220);const c=new THREE.Mesh(geo,m);const rad=r*1.15*(1-j/9.5);c.position.set(Math.cos(a)*rad,h/2,Math.sin(a)*rad);
        g.add(c);const e=new THREE.Mesh(new THREE.CylinderGeometry(w*1.02,w*1.02,1.4,14),crown);e.position.set(c.position.x,h,c.position.z);g.add(e)}}
    const core=new THREE.Mesh(new THREE.CylinderGeometry(7,11,640,14),m);core.position.y=320;g.add(core);
    const s1=new THREE.Mesh(new THREE.CylinderGeometry(3.2,6.5,90,12),m);s1.position.y=685;g.add(s1);const s2=new THREE.Mesh(new THREE.CylinderGeometry(.6,2.8,110,10),new THREE.MeshBasicMaterial({color:'#dfe6ff'}));s2.position.y=780;g.add(s2);
    g.position.set(X,0,Z);g.scale.setScalar(S);scene.add(g)}
  if(hero)burj(120,-1500,1.08);else burj(58,-1900,.6);
  if(hero){for(let i=0;i<120;i++){const x=rr(20,700),z=rr(-760,-180);if(x<40-z*.12)continue;box(x,0,z,rr(12,30),rr(5,16),rr(12,24),R()*9|0,rr(-.4,.4))}}
  // glow sprite
  const glowT=canvas(128,128,(g)=>{const q=g.createRadialGradient(64,64,0,64,64,64);q.addColorStop(0,'rgba(255,255,255,1)');q.addColorStop(.18,'rgba(255,255,255,.45)');q.addColorStop(1,'rgba(255,255,255,0)');g.fillStyle=q;g.fillRect(0,0,128,128)});
  const glow=(c,s,o=1)=>{const p=new THREE.Sprite(new THREE.SpriteMaterial({map:glowT,color:c,blending:THREE.AdditiveBlending,depthWrite:false,transparent:true,opacity:o,fog:false}));p.scale.set(s,s,1);return p};
  // metro viaduct on the left
  const vx=xl-32;const deck=new THREE.MeshStandardMaterial({color:'#a39a9c',roughness:.85,side:THREE.DoubleSide});
  const vy=hero?17:9.5;
  ribbon(vx-5,vx+5,vy,deck);ribbon(vx+5,vx+5.01,vy-1.8,deck,1,Z0,Z1,vy+1.1);ribbon(vx+2,vx+5,vy-1.8,deck);ribbon(vx-5,vx+2,vy-1.8,deck);
  for(let z=20;z>-1500;z-=32){const c=curve(z);const p=new THREE.Mesh(new THREE.CylinderGeometry(1.05,1.25,vy-1.8,16),deck);p.position.set(c+vx,(vy-1.8)/2,z);scene.add(p);const h=new THREE.Mesh(new THREE.BoxGeometry(8,1,2.2),deck);h.position.set(c+vx,vy-2.2,z);scene.add(h);const g=glow('#ffbf73',1.8,.6);g.position.set(c+vx+5.4,vy+1.3,z);scene.add(g)}
  if(hero)for(let i=0;i<260;i++){const x=rr(14,520),z=rr(-740,-30);const q=glow(R()>.3?'#ffb765':'#9fe8ff',rr(1.2,2.6),.7);q.position.set(x-z*.06,rr(.8,5),z);scene.add(q)}
  // lamps and palms
  const pole=new THREE.MeshStandardMaterial({color:'#6e6a72',roughness:.5,metalness:.6});
  function lamp(x,z,arm){const g=new THREE.Group();const p=new THREE.Mesh(new THREE.CylinderGeometry(.09,.16,11,8),pole);p.position.y=5.5;g.add(p);for(const a of arm){const b=new THREE.Mesh(new THREE.BoxGeometry(3,.1,.12),pole);b.position.set(a*1.5,10.9,0);g.add(b);const l=new THREE.Mesh(new THREE.BoxGeometry(.9,.12,.36),new THREE.MeshBasicMaterial({color:'#fff0cc'}));l.position.set(a*2.8,10.8,0);g.add(l);const s=glow('#ffb765',hero?3.4:2.6,.8);s.position.set(a*2.8,10.7,0);g.add(s)}g.position.set(x,0,z);scene.add(g)}
  const frT=canvas(64,256,(g,w,h)=>{g.clearRect(0,0,w,h);g.strokeStyle='#6d8a4c';for(let i=0;i<60;i++){const y=h*(i/60);const L=30*Math.sin(Math.PI*Math.min(1,(i+6)/62));g.lineWidth=2.3;g.strokeStyle=i%2?'#516e3c':'#7f9a55';g.beginPath();g.moveTo(32,y);g.lineTo(32-L,y+16);g.moveTo(32,y);g.lineTo(32+L,y+16);g.stroke()}g.fillStyle='#7c7a4a';g.fillRect(30.5,0,3,h)});
  const fM=new THREE.MeshStandardMaterial({map:frT,alphaTest:.35,side:THREE.DoubleSide,roughness:.9,emissive:'#5a4320',emissiveIntensity:.25});const tM=new THREE.MeshStandardMaterial({color:'#75604f',roughness:1});
  const fg=new THREE.PlaneGeometry(1.5,4,1,8);{const p=fg.attributes.position;for(let i=0;i<p.count;i++){const t=(2-p.getY(i))/4;/*0 tip..*/const s=1-t;p.setXYZ(i,p.getX(i),0,0);const r=(1-t)*0+ t*0; const u=1-(p.getY(i)+0);void r;void u}const q=new THREE.PlaneGeometry(1.5,4,1,8).attributes.position;for(let i=0;i<p.count;i++){const t=(2-q.getY(i))/4;p.setXYZ(i,q.getX(i),1.15*Math.sin(t*2.2)-t*t*2.1,t*3.5)}fg.computeVertexNormals()}
  function palm(x,z,h=8){const g=new THREE.Group();const t=new THREE.Mesh(new THREE.CylinderGeometry(.2,.32,h,8),tM);t.position.y=h/2;g.add(t);for(let i=0;i<17;i++){const f=new THREE.Mesh(fg,fM);f.position.y=h-.1;f.rotation.order='YXZ';f.rotation.y=i*2.399;f.rotation.x=(i%3-1)*.42;g.add(f)}g.position.set(x,0,z);g.rotation.y=R()*6;scene.add(g);if(R()>.4){const s=glow('#ffad55',2.2,.3);s.position.set(x,1.2,z);scene.add(s)}}
  for(let z=10;z>(hero?-700:-2600);z-=hero?30:38){const c=curve(z);lamp(c+xl-2,z,[-1,1]);if(!hero||z<-60)lamp(c+xr+3.2,z-15,[-1]);palm(c+xr+rr(6.5,8),z-6,rr(6.5,9));if(R()>.3){palm(c+xr+rr(11,16),z-22,rr(6,9));if(hero)for(let q=0;q<3;q++)palm(c+xr+rr(18,60),z-rr(0,30),rr(6,9))}if(z>-1300){palm(c+xl-26.5,z-10,rr(6,8));}}
  return {scene,curve,slope,W,N,xl,xr,glow,canvas,ribbon,pole,palm}
}
// ---------- vehicles (length along z, front towards -z)
const rubber=new THREE.MeshStandardMaterial({color:'#0c0c0f',roughness:.85}),rim=new THREE.MeshStandardMaterial({color:'#aeb2ba',metalness:.85,roughness:.3}),glass=new THREE.MeshStandardMaterial({color:'#0d131c',roughness:.08,metalness:.65}),dark=new THREE.MeshStandardMaterial({color:'#15161a',roughness:.6}),chrome=new THREE.MeshStandardMaterial({color:'#d8dbe2',metalness:1,roughness:.18});
const tail=new THREE.MeshStandardMaterial({color:'#ff2a1c',emissive:'#ff1a0a',emissiveIntensity:2.0});const plateM=new THREE.MeshStandardMaterial({color:'#f2f2ec',roughness:.5,emissive:'#666',emissiveIntensity:.5});
function rounded(w,h,r){const s=new THREE.Shape();s.moveTo(-w/2+r,-h/2);s.lineTo(w/2-r,-h/2);s.quadraticCurveTo(w/2,-h/2,w/2,-h/2+r);s.lineTo(w/2,h/2-r);s.quadraticCurveTo(w/2,h/2,w/2-r,h/2);s.lineTo(-w/2+r,h/2);s.quadraticCurveTo(-w/2,h/2,-w/2,h/2-r);s.lineTo(-w/2,-h/2+r);s.quadraticCurveTo(-w/2,-h/2,-w/2+r,-h/2);return s}
// Lofted body: cross-sections along length [z,halfWidth,yBottom,yShoulder,halfTop,yTop]
function loft(secs,mat,cut){const p=[],ix=[];const M=20;secs.forEach(([z,hw,y0,ys,ht,yt])=>{const pts=[[-hw*.96,y0],[-hw,y0+(ys-y0)*.35],[-hw,y0+(ys-y0)*.7],[-hw*.965,ys-.03],[-hw*.93,ys],[-(hw*.93+ht)/2,(ys+yt)/2],[-ht,yt-.05],[-ht*.86,yt-.005],[-ht*.4,yt+.02],[0,yt+.025]];const full=[...pts,...pts.slice(0,-1).reverse().map(([a,b])=>[-a,b])];full.push([0,y0]);full.forEach(q=>p.push(q[0],q[1],z))});const n=20;for(let i=0;i<secs.length-1;i++)for(let j=0;j<n;j++){const a=i*n+j,b=i*n+(j+1)%n,c=a+n,d=b+n;ix.push(a,b,c,b,d,c)}
  for(const e of [0,secs.length-1]){const o=p.length/3;let cy=0;for(let j=0;j<n;j++)cy+=p[(e*n+j)*3+1]/n;p.push(0,cy,secs[e][0]);for(let j=0;j<n;j++){const a=e*n+j,b=e*n+(j+1)%n;e?ix.push(o,a,b):ix.push(o,b,a)}}
  const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(p,3));g.setIndex(ix);g.computeVertexNormals();const m=new THREE.Mesh(g,mat);mat.side=THREE.DoubleSide;return m}
export function car(color,type,glow,onc){const g=new THREE.Group();const paint=new THREE.MeshPhysicalMaterial({color,metalness:.35,roughness:.32,clearcoat:1,clearcoatRoughness:.08});
  const suv=type==='suv',H=suv?1.72:1.46,L=suv?4.75:4.85,hw=suv?.96:.92,sh=suv?1.06:.93,f=L/2;
  // z: rear = +f, front = -f
  g.add(loft([[f-.02,hw*.86,.36,suv?.98:.86,hw*.7,suv?1.02:.92],[f-.12,hw*.96,.28,sh,hw*.78,sh+.06],[f-.6,hw,.24,sh+.02,hw*.8,sh+.08],[.4,hw,.22,sh,hw*.8,sh+.05],[-.9,hw,.22,sh-.03,hw*.8,sh+.02],[-f+.7,hw*.98,.24,sh-.12,hw*.78,sh-.08],[-f+.12,hw*.88,.3,sh-.26,hw*.7,sh-.24],[-f,hw*.78,.36,sh-.36,hw*.6,sh-.34]],paint));
  // cabin glass then roof skin
  const cab=suv?[[f-.16,hw*.84,sh,sh+.05,hw*.76,sh+.08],[f-.42,hw*.85,sh,sh+.1,hw*.7,H-.06],[f-1.1,hw*.86,sh,sh+.1,hw*.71,H-.02],[.2,hw*.86,sh,sh+.1,hw*.71,H],[-.55,hw*.86,sh,sh+.08,hw*.68,H-.1],[-1.45,hw*.84,sh-.04,sh,hw*.7,sh+.02]]:[[f-.62,hw*.82,sh,sh+.04,hw*.74,sh+.07],[f-1.35,hw*.84,sh,sh+.08,hw*.64,H-.08],[f-1.9,hw*.85,sh,sh+.08,hw*.66,H-.01],[-.1,hw*.85,sh,sh+.08,hw*.66,H],[-.65,hw*.85,sh,sh+.06,hw*.64,H-.1],[-1.6,hw*.83,sh-.05,sh,hw*.7,sh+.02]];
  g.add(loft(cab,glass.clone()));
  const r0=suv?f-.36:f-1.42,r1=-.62;const rf=loft([[r0,hw*.735*(suv?1:.92),H-.09,H-.05,hw*.66*(suv?1:.95),H-.025],[r0-.5,hw*.74*(suv?1:.93),H-.06,H-.03,hw*.68*(suv?1:.95),H+.012],[-.1,hw*.74*(suv?1:.93),H-.06,H-.02,hw*.68*(suv?1:.95),H+.02],[r1,hw*.72*(suv?1:.93),H-.13,H-.1,hw*.65*(suv?1:.95),H-.07]],paint);g.add(rf);
  // C pillars
  for(const s of[-1,1]){const a=new THREE.Mesh(new THREE.BoxGeometry(.05,suv?.62:.12,.34),paint);a.position.set(s*hw*.775,sh+(suv?.33:.1),suv?f-.5:f-1.0);a.rotation.z=s*.2;g.add(a)}
  // rear details
  const add=(geo,m,x,y,z,ry=0)=>{const q=new THREE.Mesh(geo,m);q.position.set(x,y,z);q.rotation.y=ry;g.add(q);return q};
  const ly=suv?1.0:.84;const lg=new THREE.ExtrudeGeometry(rounded(suv?.3:.46,suv?.34:.19,.06),{depth:.06,bevelEnabled:false});
  for(const s of[-1,1]){add(lg,tail,s*hw*.72,ly,f-.05,s*.18);const q=glow('#ff2010',.75,.55);q.position.set(s*hw*.72,ly,f+.12);g.add(q);const rf=add(new THREE.BoxGeometry(.18,.05,.03),tail,s*hw*.72,.42,f);rf.material=tail}
  add(new THREE.BoxGeometry(hw*1.0,.035,.03),chrome,0,ly+.02,f+.0);add(new THREE.BoxGeometry(.54,.15,.03),plateM,0,suv?.78:.68,f+.015);
  add(new THREE.ExtrudeGeometry(rounded(hw*1.72,.24,.08),{depth:.1,bevelEnabled:true,bevelSize:.03,bevelThickness:.03,bevelSegments:3}),dark,0,.4,f-.1);
  add(new THREE.BoxGeometry(.22,.07,.05),chrome,-hw*.6,.33,f+.02);add(new THREE.BoxGeometry(.22,.07,.05),chrome,hw*.6,.33,f+.02);
  if(suv){const w=add(new THREE.PlaneGeometry(hw*1.32,.46),glass,0,1.36,f-.235);w.rotation.x=-.42;for(const s of[-1,1])add(new THREE.BoxGeometry(.05,.05,2.4),chrome,s*hw*.62,H+.05,.3)}
  for(const s of[-1,1])add(new THREE.BoxGeometry(.2,.14,.1),paint,s*(hw+.1),sh+.1,-1.0);
  const wg=new THREE.CylinderGeometry(.345,.345,.23,24);wg.rotateZ(Math.PI/2);const rg=new THREE.CylinderGeometry(.21,.21,.24,16);rg.rotateZ(Math.PI/2);
  for(const z of[-L*.31,L*.3])for(const s of[-1,1]){add(wg,rubber,s*(hw-.1),.345,z);add(rg,rim,s*(hw-.1),.345,z)}
  shadow(g,hw*2.3,L*1.1);
  // headlights for oncoming use
  const hl=new THREE.MeshBasicMaterial({color:'#fffbe8'});for(const s of[-1,1]){add(new THREE.BoxGeometry(.36,.12,.05),hl,s*hw*.62,.64,-f+.06);if(onc){const q=glow('#fff3d0',2.0,.9);q.position.set(s*hw*.62,.64,-f-.15);g.add(q)}}
  return g}
const shT=(()=>{let t;return ()=>t||(t=canvas(128,256,(g,w,h)=>{const q=g.createRadialGradient(0,0,0,0,0,1);q.addColorStop(0,'rgba(0,0,0,.85)');q.addColorStop(.55,'rgba(0,0,0,.6)');q.addColorStop(1,'rgba(0,0,0,0)');g.translate(w/2,h/2);g.scale(w/2,h/2);g.fillStyle=q;g.fillRect(-1,-1,2,2)}))})();
function shadow(g,w,l){const s=new THREE.Mesh(new THREE.PlaneGeometry(w,l),new THREE.MeshBasicMaterial({map:shT(),transparent:true,depthWrite:false}));s.rotation.x=-Math.PI/2;s.position.y=.03;g.add(s)}
export function bus(glow){const g=new THREE.Group();const wh=new THREE.MeshPhysicalMaterial({color:'#ece7de',roughness:.35,metalness:.1,clearcoat:.6});const L=11,W=2.5,H=3.25;
  const b=new THREE.Mesh(new THREE.ExtrudeGeometry(rounded(W,H-.45,.22),{depth:L,bevelEnabled:true,bevelSize:.05,bevelThickness:.08,bevelSegments:3}),wh);b.position.set(0,.45+(H-.45)/2,-L/2);g.add(b);
  const add=(geo,m,x,y,z)=>{const q=new THREE.Mesh(geo,m);q.position.set(x,y,z);g.add(q);return q};
  for(const s of[-1,1]){add(new THREE.BoxGeometry(.04,1.05,L*.9),glass,s*(W/2+.05),2.2,0);for(let i=1;i<7;i++)add(new THREE.BoxGeometry(.05,1.05,.07),dark,s*(W/2+.052),2.2,-L*.45+i*L*.9/7)}
  add(new THREE.ExtrudeGeometry(rounded(2.05,1.0,.14),{depth:.05,bevelEnabled:false}),glass,0,2.45,L/2+.07);add(new THREE.BoxGeometry(1.5,.24,.04),dark,0,3.12,L/2+.1);
  add(new THREE.BoxGeometry(1.7,.7,.03),new THREE.MeshStandardMaterial({color:'#c9c4bb',roughness:.6}),0,1.25,L/2+.09);for(let i=0;i<5;i++)add(new THREE.BoxGeometry(1.5,.03,.04),dark,0,1.02+i*.11,L/2+.1);
  add(new THREE.BoxGeometry(2.45,.26,.12),dark,0,.62,L/2+.06);add(new THREE.BoxGeometry(.54,.15,.03),plateM,0,.8,L/2+.12);
  for(const s of[-1,1]){for(const y of[1.05,1.32,1.6]){add(new THREE.BoxGeometry(.17,.22,.05),y==1.32?new THREE.MeshStandardMaterial({color:'#ffa030',emissive:'#ff7a00',emissiveIntensity:.8}):tail,s*1.08,y,L/2+.09)}const q=glow('#ff2010',.8,.5);q.position.set(s*1.08,1.3,L/2+.25);g.add(q)}
  const wg=new THREE.CylinderGeometry(.5,.5,.3,24);wg.rotateZ(Math.PI/2);for(const z of[-L*.32,L*.27])for(const s of[-1,1])add(wg,rubber,s*(W/2-.12),.5,z);
  shadow(g,3.4,12);return g}
export function trafficLight(state,K){const g=new THREE.Group();const p=new THREE.Mesh(new THREE.CylinderGeometry(.1,.13,3.6,12),K.pole);p.position.y=1.8;g.add(p);const body=new THREE.MeshStandardMaterial({color:'#17191c',roughness:.5});const b=new THREE.Mesh(new THREE.BoxGeometry(.62,1.7,.3),body);b.position.y=4.2;g.add(b);const bp=new THREE.Mesh(new THREE.BoxGeometry(.86,1.94,.06),new THREE.MeshStandardMaterial({color:'#e9e6df',roughness:.6,emissive:'#999',emissiveIntensity:.35}));bp.position.set(0,4.2,-.14);g.add(bp);
  ['#ff2a1a','#ffb21a','#2dff9a'].forEach((c,i)=>{const on=i===state;const y=4.74-i*.53;const l=new THREE.Mesh(new THREE.CircleGeometry(.2,24),new THREE.MeshBasicMaterial({color:on?c:['#3a0f0c','#3a2a0a','#0c2a1a'][i]}));l.position.set(0,y,.17);g.add(l);const v=new THREE.Mesh(new THREE.CylinderGeometry(.24,.24,.24,20,1,true,Math.PI/2,Math.PI),new THREE.MeshStandardMaterial({color:'#101214',side:THREE.DoubleSide}));v.rotation.x=Math.PI/2;v.position.set(0,y,.27);g.add(v);if(on){const s=K.glow(c,.85,.7);s.position.set(0,y,.4);g.add(s)}});g.scale.setScalar(1.4);return g}
export function stopSign(K){const g=new THREE.Group();const p=new THREE.Mesh(new THREE.CylinderGeometry(.05,.05,2.6,10),K.pole);p.position.y=1.3;g.add(p);
  const t=K.canvas(512,512,(c)=>{const oct=(r,f)=>{c.fillStyle=f;c.beginPath();for(let i=0;i<8;i++){const a=Math.PI/8+i*Math.PI/4;c.lineTo(256+r*Math.cos(a),256+r*Math.sin(a))}c.fill()};oct(270,'#f7f3ee');oct(245,'#c01822');c.fillStyle='#fff';c.textAlign='center';c.font='bold 150px "Noto Naskh Arabic","DejaVu Sans",Arial';c.fillText('قف',256,225);c.font='900 128px "Liberation Sans",Arial';c.fillText('STOP',256,372)});
  const f=new THREE.Mesh(new THREE.CircleGeometry(.62,8,Math.PI/8),new THREE.MeshStandardMaterial({map:t,roughness:.5,emissiveMap:t,emissive:'#fff',emissiveIntensity:.35}));f.position.set(0,2.75,.06);g.add(f);g.scale.setScalar(1.35);return g}
export {THREE,EffectComposer,RenderPass,UnrealBloomPass,OutputPass,V};
