import {build,car,bus,trafficLight,stopSign,THREE,EffectComposer,RenderPass,UnrealBloomPass,OutputPass,V} from './scene.js';
const w=1280,h=720;const r=new THREE.WebGLRenderer({antialias:true,preserveDrawingBuffer:true});r.setSize(w,h,false);r.toneMapping=THREE.ACESFilmicToneMapping;r.toneMappingExposure=1.05;document.body.appendChild(r.domElement);
const K=build({renderer:r,hero:false});const {scene,curve,slope,W}=K;
const lane=k=>-2*W+W*(k+.5);
function put(o,x,z,rev){const s=slope(z);o.position.set(curve(z)+x,0,z);o.rotation.y=Math.atan(s)*-1*-1+(rev?Math.PI:0);scene.add(o)}
// speed profile m/s, piecewise linear in time; s(t) by integration
const SP=[[0,13.3],[8,17.8],[16,17.8],[21,9],[24,4],[27,4],[32,12],[40,18.5],[50,16.5],[56,8],[60,5]];
export const speed=t=>{for(let i=1;i<SP.length;i++)if(t<=SP[i][0]){const [a,b]=SP[i-1],[c,d]=SP[i];return b+(d-b)*(t-a)/(c-a)}return 5};
const DT=.02,S=[0];for(let i=1;i<=61/DT;i++)S.push(S[i-1]+speed((i-.5)*DT)*DT);const dist=t=>{const i=Math.min(S.length-2,t/DT|0);return S[i]+(S[i+1]-S[i])*(t/DT-i)};
window.telemetry=()=>[...Array(61)].map((_,t)=>[t,dist(t),speed(t)]);
// actors: gap(t) ahead of camera in metres
const lerp=(P,t)=>{if(t<=P[0][0])return P[0][1];for(let i=1;i<P.length;i++)if(t<=P[i][0]){const [a,b]=P[i-1],[c,d]=P[i];const f=(t-a)/(c-a);return b+(d-b)*(f*f*(3-2*f))}return P[P.length-1][1]};
const G=K.glow;const A=[
 {o:car('#3f434b','sedan',G),l:0,p:[[0,15],[10,20],[18,38],[24,80],[60,300]]},
 {o:car('#efefec','suv',G),l:2,p:[[0,17],[12,24],[20,17],[27,13],[34,19],[46,42],[60,60]]},
 {o:bus(G),l:3,p:[[0,33],[14,27],[22,55],[30,90],[38,46],[48,24],[56,19],[60,17]]},
 {o:car('#8a1f22','sedan',G),l:1,p:[[0,48],[20,58],[30,24],[40,17],[50,27],[60,22]]},
 {o:car('#d9dbe0','sedan',G),l:1,p:[[0,85],[24,64],[26,52],[40,58],[60,70]]},
 {o:car('#1f2b44','suv',G),l:0,p:[[0,140],[25,120],[34,40],[44,20],[52,15],[60,30]]},
 {o:car('#b9a98c','suv',G),l:3,p:[[0,80],[20,110],[40,85],[60,52]]},
 {o:car('#6b7079','sedan',G),l:2,p:[[0,120],[30,75],[60,130]]},
];
const on=[];const cols=['#e8e8e6','#2b2e36','#8d929b','#50282a','#c9c5bb','#1f2c40'];for(let i=0;i<14;i++)on.push({o:car(cols[i%6],i%3?'sedan':'suv',G,true),x:K.xl-18+4*(i%4),z0:-60-i*95});
for(const [d,x,s] of [[330,K.xr+2.2,2],[362,K.xl-2,2],[640,K.xr+2.2,2]]){const t=trafficLight(s,K);put(t,x,-d)}
for(const d of[395,840])put(stopSign(K),K.xr+1.7,-d);
const zebra=new THREE.MeshStandardMaterial({color:'#efece6',roughness:.8,emissive:'#777',emissiveIntensity:.25,side:THREE.DoubleSide});for(let x=K.xl+.6;x<K.xr-.4;x+=1.2)K.ribbon(x,x+.6,.025,zebra,1,-324,-330);
// dashboard hood
const hood=new THREE.Mesh(new THREE.SphereGeometry(1.5,48,16,0,Math.PI*2,0,Math.PI/2),new THREE.MeshStandardMaterial({color:'#0a1322',roughness:.55,metalness:0}));hood.scale.set(1.5,.11,1);
const cam=new THREE.PerspectiveCamera(42,w/h,.1,9000);cam.add(hood);hood.position.set(0,-.95,-1.75);scene.add(cam);
const c=new EffectComposer(r);c.addPass(new RenderPass(scene,cam));const bl=new UnrealBloomPass(new THREE.Vector2(w/2,h/2),.22,.4,.92);c.addPass(bl);c.addPass(new OutputPass());
for(const a of A)scene.add(a.o);for(const a of on)scene.add(a.o);
window.frame=t=>{const d=dist(t),z=-d;const s=slope(z-6);cam.position.set(curve(z)+lane(1)+.9+.0,1.42+.006*Math.sin(t*9),z);cam.lookAt(curve(z-60)+lane(1)+1.4,2.75,z-60);
 for(const a of A){const zz=z-lerp(a.p,t);const s=slope(zz);a.o.position.set(curve(zz)+lane(a.l),0,zz);a.o.rotation.y=-Math.atan(s)}
 for(const a of on){let zz=a.z0+t*15;const span=1330;while(zz>z+20)zz-=span;while(zz<z-span+20)zz+=span;const s=slope(zz);a.o.position.set(curve(zz)+a.x,0,zz);a.o.rotation.y=Math.PI-Math.atan(s)}
 c.render()};
window.READY=1;
