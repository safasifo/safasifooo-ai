import {build,THREE,EffectComposer,RenderPass,UnrealBloomPass,OutputPass,V} from './scene.js';
const w=innerWidth,h=innerHeight;const r=new THREE.WebGLRenderer({antialias:true,preserveDrawingBuffer:true});r.setSize(w,h,false);r.toneMapping=THREE.ACESFilmicToneMapping;r.toneMappingExposure=1.05;document.body.appendChild(r.domElement);
const K=build({renderer:r,hero:true});const {scene,curve,slope}=K;
// light trails
function trail(x,y,c,rad,za=30,zb=-1100){const p=[];for(let z=za;z>zb;z-=9){const s=slope(z),L=Math.hypot(1,s);p.push(V(curve(z)+x/L,y,z+x*s/L))}const g=new THREE.TubeGeometry(new THREE.CatmullRomCurve3(p),260,rad,5);const m=new THREE.Mesh(g,new THREE.MeshBasicMaterial({color:c,transparent:true,opacity:.95,fog:false}));scene.add(m)}
let sd=5;const R=()=>{sd=(sd*16807)%2147483647;return sd/2147483647};
for(let i=0;i<30;i++){const lane=Math.floor(R()*2),x=-6.6+lane*3.4+R()*2.2;trail(x,.35+R()*.9,['#37f0cf','#8dfbe6','#1fb9a4','#d6fff6'][R()*4|0],.018+R()*.045)}
for(let i=0;i<34;i++){const lane=Math.floor(R()*2),x=1.0+lane*3.5+R()*2.3;trail(x,.35+R()*.9,['#ff6a3c','#ff8f5a','#ff3b2a','#ffc08a'][R()*4|0],.018+R()*.05)}
const P=JSON.parse(new URLSearchParams(location.search).get('c')||'[7,15,34,-60,8,-300]');const cam=new THREE.PerspectiveCamera(+(P[6]||60),w/h,.5,9000);cam.position.set(P[0],P[1],P[2]);cam.lookAt(P[3],P[4],P[5]);cam.updateProjectionMatrix();
const c=new EffectComposer(r);c.addPass(new RenderPass(scene,cam));c.addPass(new UnrealBloomPass(new THREE.Vector2(w/2,h/2),.42,.55,.82));c.addPass(new OutputPass());c.render();window.READY=1;
