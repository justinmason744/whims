/* ================= mount ================= */
document.getElementById('wrap').innerHTML=r8intro+r8chars.replace('</section>',r8motion+'</section>')+r8onboarding+r8todaySec+r8notes+cards+r8code+r8youSec+r8asks+lock+homes;

/* ================= interactions ================= */
/* word swap */
const WCOL={dare:'#E8452A',hello:'#1F4FE0',favor:'#7A3FD6',challenge:'#D62E5C',adventure:'#C2410C'};
document.querySelectorAll('.swapw').forEach(el=>{const words=el.dataset.words.split('|');let i=0;const useCol=!!el.dataset.color;
 const set=(w,enter)=>{el.innerHTML=[...w].map(c=>`<span class="ch">${c}</span>`).join('');el.style.fontWeight='700';if(useCol)el.style.color=WCOL[w]||'';
   if(enter&&!reduce)[...el.children].forEach((s,j)=>s.animate([{transform:'translateY(.42em)',filter:'blur(6px)',opacity:0},{transform:'none',filter:'blur(0)',opacity:1}],{duration:420,delay:j*22,easing:'cubic-bezier(.2,1.25,.4,1)',fill:'backwards'}))};
 set(words[0]);
 setInterval(()=>{const kids=[...el.children];if(reduce){i=(i+1)%words.length;set(words[i]);return}
   const w0=el.getBoundingClientRect().width;kids.forEach((s,j)=>s.animate([{transform:'none',filter:'blur(0)',opacity:1},{transform:'translateY(-.42em)',filter:'blur(6px)',opacity:0}],{duration:240,delay:j*16,easing:'cubic-bezier(.5,0,.75,0)',fill:'forwards'}));
   setTimeout(()=>{i=(i+1)%words.length;el.style.width='';set(words[i],true);const w1=el.getBoundingClientRect().width;el.animate([{width:w0+'px'},{width:w1+'px'}],{duration:380,easing:'cubic-bezier(.16,1,.3,1)'})},240+kids.length*16)},2400)});
/* swipe demo */
(()=>{const d=document.getElementById('swipeDemo');if(!d)return;let s=0;setInterval(()=>{s^=1;const a=d.querySelector('.sw1'),b=d.querySelector('.sw2');const [o,n]=s?[a,b]:[b,a];
 o.animate([{transform:'none',opacity:1},{transform:'translateX(-24px)',opacity:0}],{duration:320,easing:'cubic-bezier(.16,1,.3,1)',fill:'forwards'});
 n.animate([{transform:'translateX(24px)',opacity:0},{transform:'none',opacity:1}],{duration:420,delay:90,easing:'cubic-bezier(.16,1,.3,1)',fill:'forwards'});
 const dots=d.querySelectorAll('.dots i');dots[0].classList.toggle('on',!s);dots[1].classList.toggle('on',!!s)},2600)})();
/* onboarding loops: bars, line draws, tiles */
const st=document.createElement('style');st.textContent=`
.bar{width:0;animation:bar 6s calc(var(--d,0s) - 2.4s) infinite cubic-bezier(.16,1,.3,1)}
@keyframes bar{0%{width:0}14%{width:var(--w)}88%{width:var(--w);opacity:1}96%{width:var(--w);opacity:0}100%{width:0;opacity:0}}
.draw{stroke-dashoffset:1;animation:draw 6s calc(var(--d,0s) - 2.6s) infinite cubic-bezier(.16,1,.3,1)}
path.draw[stroke-dasharray="2 8"]{stroke-dashoffset:0;animation:fadein 6s calc(var(--d,0s) - 2.6s) infinite ease-out}
path.draw:not([stroke-dasharray="2 8"]){stroke-dasharray:1}
@keyframes draw{0%{stroke-dashoffset:1}22%{stroke-dashoffset:0}88%{stroke-dashoffset:0;opacity:1}96%,100%{stroke-dashoffset:0;opacity:0}}
@keyframes fadein{0%{opacity:0}16%,88%{opacity:1}96%,100%{opacity:0}}
.tile .lit{opacity:0;animation:lit 6s calc(var(--d,0s) - 2.5s) infinite cubic-bezier(.16,1,.3,1)}
@keyframes lit{0%{opacity:0;transform:scale(.9)}8%{opacity:1;transform:scale(1.06)}14%{transform:scale(1)}88%{opacity:1}96%,100%{opacity:0}}
canvas[data-rise]{animation:fadein 6s -1.4s infinite ease-out;opacity:0}
.hop{animation:hop .6s cubic-bezier(.34,1.56,.64,1)}
@keyframes hop{0%{transform:scale(1,.92)}35%{transform:translateY(-14px) scale(.98,1.04)}70%{transform:translateY(0) scale(1.02,.98)}100%{transform:none}}
@keyframes shake{0%,100%{transform:none}25%{transform:translateX(-4px)}75%{transform:translateX(4px)}}
.prev .t.shk{animation:shake .28s 2 ease-in-out}`;document.head.appendChild(st);
/* burst strokes */
function drawBurst(c,W,H,ph,k,r){const cx=W/2,cy=H/2;const cols=[KCOL[k][1],KCOL[k][0],INK];
 for(let i=0;i<11;i++){const a=i/11*Math.PI*2-.4;const ex=Math.cos(a),ey=Math.sin(a);if(ey>.72)continue;const r0=60+ph*36,r1=r0+16*(1-ph)+9;
   c.globalAlpha=Math.max(0,1-ph*1.1);mk(c,[[cx+ex*r0,cy+ey*r0],[cx+ex*(r0+r1)/2+ey*2,cy+ey*(r0+r1)/2-ex*2],[cx+ex*r1,cy+ey*r1]],r,3.2,false,cols[i%3])}c.globalAlpha=1}
SCENES.burst=(c,W,H,t,r,cv)=>{if(cv.dataset.frozen){drawBurst(c,W,H,.35,cv.dataset.kind,r);return}if(cv._ph!=null)drawBurst(c,W,H,cv._ph,cv.dataset.kind,r)};
/* hold engine */
const ease=x=>{/* cubic-bezier(.65,0,.35,1), solved */let t=x;for(let i=0;i<6;i++){const cx=3*.65*t*(1-t)*(1-t)+3*.35*t*t*(1-t)+t*t*t-x;const d=3*.65*(1-t)*(1-3*t)+3*.35*(2*t-3*t*t)+3*t*t;if(Math.abs(d)<1e-6)break;t-=cx/d;t=Math.min(1,Math.max(0,t))}return 3*t*t*(1-t)+t*t*t};
document.querySelectorAll('.hold.live').forEach(b=>{const k=b.dataset.kind;const peb=b.querySelector('.peb'),prog=b.querySelector('.prog'),flood=b.querySelector('.flood i'),glyph=b.querySelector('.glyph'),lab=b.querySelector('.lab'),flash=b.querySelector('.flash'),cv=b.querySelector('canvas.burst');
 const scope=b.closest('.ph')||b.closest('.demo');const charCv=scope&&scope.querySelector('canvas[data-k]');const hopw=charCv&&charCv.parentElement;
 let st0=0,raf=0,p=0,state='idle';const idleGlyph=glyph.innerHTML;
 const render=()=>{prog.style.strokeDashoffset=1-p;flood.style.transform=`scale(${p})`;flood.style.opacity=Math.min(1,p*1.4);glyph.style.color=p>.5?'#fff':'';peb.style.transform=`scale(${.94+.06*Math.max(0,(p-.7)/.3)})`};
 const down=e=>{if(state!=='idle')return;e.preventDefault();b.setPointerCapture&&b.setPointerCapture(e.pointerId);state='charge';b.classList.remove('idle');st0=performance.now();if(charCv){charCv.dataset.mood='1';frame(charCv,performance.now()/1000)}
   const tick=now=>{if(state!=='charge')return;const raw=Math.min(1,(now-st0)/1000);p=ease(raw);render();if(raw>=1){release();return}raf=requestAnimationFrame(tick)};raf=requestAnimationFrame(tick)};
 const up=()=>{if(state!=='charge')return;state='drain';cancelAnimationFrame(raf);const p0=p,t0=performance.now();const dr=now=>{const u=Math.min(1,(now-t0)/250);p=p0*Math.pow(1-u,3);render();if(u<1)requestAnimationFrame(dr);else{state='idle';b.classList.add('idle');peb.style.transform='';if(charCv){charCv.dataset.mood='0';frame(charCv,performance.now()/1000)}}};requestAnimationFrame(dr)};
 const release=()=>{state='done';setTimeout(()=>{ /* 60 ms hit-stop, then flash, overshoot, burst */
   flash.animate([{opacity:.95},{opacity:0}],{duration:200,easing:'cubic-bezier(.16,1,.3,1)'});peb.animate([{transform:'scale(1.12)'},{transform:'scale(1)'}],{duration:560,easing:'cubic-bezier(.34,1.56,.64,1)',fill:'forwards'});
   glyph.innerHTML=IC.check.replace('<svg','<svg class="fp" style="stroke-width:2.6"');glyph.animate([{transform:'scale(.4) rotate(-12deg)',opacity:0},{transform:'none',opacity:1}],{duration:420,easing:'cubic-bezier(.34,1.56,.64,1)'});lab.textContent='Done';b.classList.add('done');
   if(charCv){charCv.dataset.mood='2';frame(charCv,performance.now()/1000);if(hopw){hopw.classList.remove('hop');void hopw.offsetWidth;hopw.classList.add('hop')}}
   const t0=performance.now();const bu=now=>{const u=Math.min(1,(now-t0)/480);cv._ph=1-Math.pow(1-u,3);frame(cv,now/1000);if(u<1)requestAnimationFrame(bu);else{cv._ph=null;frame(cv,now/1000)}};requestAnimationFrame(bu);
   setTimeout(()=>{state='idle';p=0;glyph.innerHTML=idleGlyph;lab.textContent='I did it';b.classList.remove('done');b.classList.add('idle');render();peb.getAnimations().forEach(a=>a.cancel());peb.style.transform='';if(charCv){charCv.dataset.mood='0';frame(charCv,performance.now()/1000)}},2600)},60)};
 b.addEventListener('pointerdown',down);b.addEventListener('pointerup',up);b.addEventListener('pointercancel',up);b.addEventListener('pointerleave',up)});
document.querySelectorAll('.prev .t').forEach(t=>t.addEventListener('click',()=>{t.classList.remove('shk');void t.offsetWidth;t.classList.add('shk')}));

const st8=document.createElement('style');st8.textContent=`.lgs{background:linear-gradient(160deg,rgba(255,255,255,.62),rgba(236,240,250,.5))!important;-webkit-backdrop-filter:blur(30px) saturate(1.8);backdrop-filter:blur(30px) saturate(1.8);box-shadow:inset 0 1px 0 rgba(255,255,255,.95),inset 0 0 0 .6px rgba(255,255,255,.7),inset 1.5px 2px 0 -1px rgba(255,255,255,.8),0 -4px 30px rgba(20,30,60,.08)!important}
.orb{animation:orb 5s ease-in-out infinite}.orb:nth-child(2){animation-delay:-1.2s}.orb:nth-child(3){animation-delay:-2.6s}.orb:nth-child(4){animation-delay:-3.7s}
@keyframes orb{0%,100%{transform:translateY(0)}50%{transform:translateY(-6px)}}
.wallc{position:absolute;inset:0;width:100%;height:100%;z-index:0}
.soft{color:rgba(21,22,26,.7)}
.r8edge{position:absolute;inset:0;z-index:38;pointer-events:none;opacity:0;border-radius:inherit;background:radial-gradient(115% 85% at 50% 52%,rgba(143,168,255,0) 40%,rgba(143,168,255,.7) 70%,rgba(160,140,255,1) 100%);-webkit-backdrop-filter:blur(10px);backdrop-filter:blur(10px);-webkit-mask:radial-gradient(115% 85% at 50% 52%,transparent 45%,#000 85%);mask:radial-gradient(115% 85% at 50% 52%,transparent 45%,#000 85%)}
.ph3d{perspective:1100px}.ph3d .body{position:absolute;transform-style:preserve-3d}
.fscroll{display:flex;gap:4px;overflow:hidden;-webkit-mask:linear-gradient(90deg,transparent,#000 6%,#000 86%,transparent);mask:linear-gradient(90deg,transparent,#000 6%,#000 86%,transparent);padding:4px 14px}.wk{color:#050507;font-weight:650}
.once .pA,.once .pB{transform:scale(.2);opacity:0}.once.go .pA{animation:grow9 .9s .2s cubic-bezier(.34,1.4,.64,1) forwards}.once.go .pB{animation:grow9 1.1s .9s cubic-bezier(.34,1.4,.64,1) forwards}
@keyframes grow9{to{transform:none;opacity:1}}
.once .st{opacity:0;transform:translateY(14px) scale(.8)}.once.go .st{animation:grow9 .6s calc(.2s + var(--i)*.22s) cubic-bezier(.34,1.5,.64,1) forwards}
.once .fd{opacity:1}.once.go .fd{animation:fade9 .6s calc(.4s + var(--i)*.22s) ease-out forwards}@keyframes fade9{to{opacity:var(--o)}}
.orbit{position:absolute;left:0;top:0;animation:orb9 var(--d) linear infinite;transform:rotate(var(--a)) translateX(var(--r)) rotate(calc(-1*var(--a)))}
.orbit-in{transform:translate(-50%,-50%)}
@keyframes orb9{from{transform:rotate(var(--a)) translateX(var(--r)) rotate(calc(-1*var(--a)))}to{transform:rotate(calc(var(--a) + 360deg)) translateX(var(--r)) rotate(calc(-1*var(--a) - 360deg))}}
@media (prefers-reduced-motion:reduce){.orbit{animation:none}}

.r8hold canvas{animation:breathe8 3.2s ease-in-out infinite}@keyframes breathe8{0%,100%{transform:scale(1)}50%{transform:scale(1.025,.975)}}`;document.head.appendChild(st8);
/* come alive: paint, outline, face */
function alive(cv,dur){dur=dur||1100;if(reduce){cv._rv=null;frame(cv,performance.now()/1000);return}const t0=performance.now();const f=now=>{const u=Math.min(1,(now-t0)/dur);cv._rv=u;frame(cv,now/1000);if(u<1)requestAnimationFrame(f);else cv._rv=null};requestAnimationFrame(f)}
/* onboarding word + character, in a fixed slot */
(()=>{const ph=document.getElementById('ob1live');if(!ph||location.hash==='#still')return;const w=ph.querySelector('.obword'),cv=ph.querySelector('canvas[data-role=obchar]');let i=0;
 setInterval(()=>{i=(i+1)%WORDS.length;const [word,k]=WORDS[i];
  w.animate([{transform:'none',opacity:1},{transform:'translateY(-14px)',opacity:0}],{duration:200,easing:'cubic-bezier(.5,0,.75,0)',fill:'forwards'}).onfinish=()=>{w.textContent=word;w.animate([{transform:'translateY(14px)',opacity:0},{transform:'none',opacity:1}],{duration:360,easing:'cubic-bezier(.2,.9,.3,1)',fill:'forwards'})};
  cv.animate([{opacity:1},{opacity:0}],{duration:160,fill:'forwards'}).onfinish=()=>{cv.dataset.k=k;cv.getAnimations().forEach(a=>a.cancel());alive(cv)}},2600)})();
if(location.hash!=='#still')document.querySelectorAll('canvas[data-role=revealdemo]').forEach(cv=>{const ks=['wander','reach','stranger','share','say'];let i=-1;const go=()=>{i=(i+1)%ks.length;cv.dataset.k=ks[i];alive(cv,1400)};go();setInterval(go,2800)});
/* the hold: paint fills the pebble, the character crouches, then a full-screen bloom */
const easeH=x=>x<.5?2*x*x*(1.2-.4*x):1-Math.pow(-2*x+2,2.2)/2;
document.querySelectorAll('.r8hold.live').forEach(b=>{const ph=b.closest('.scr');const peb=b.querySelector('canvas'),lab=b.querySelector('.r8lab');const chv=ph.querySelector('canvas[data-role=todaychar]'),hw=chv&&chv.parentElement;
 const bloom=ph.querySelector('.r8bloom'),cele=ph.querySelector('.r8cele'),cc=cele.querySelector('canvas'),after=ph.querySelector('.r8after'),note=ph.querySelector('.r8note');let p=0,st='idle',raf=0,t0=0;
 const edge=ph.querySelector('.r8edge');const draw=()=>{peb._p=p;frame(peb,performance.now()/1000);if(edge)edge.style.opacity=Math.min(1,p*1.25);if(hw){const tr=p>.82?Math.sin(performance.now()*.09)*1.6:0;hw.style.transform=`translate(${tr}px,${p*8}px) scale(${1+p*.07},${1-p*.12})`;hw.style.transformOrigin='50% 100%'}};
 const down=e=>{if(st!=='idle')return;e.preventDefault();st='fill';if(chv){chv.dataset.mood='1'}t0=performance.now();const tick=now=>{if(st!=='fill')return;const u=Math.min(1,(now-t0)/1200);p=easeH(u);draw();if(u>=1){done();return}raf=requestAnimationFrame(tick)};raf=requestAnimationFrame(tick)};
 const up=()=>{if(st!=='fill')return;st='drain';cancelAnimationFrame(raf);if(performance.now()-t0<260){const ts=performance.now(),p0=p;if(hw)hw.animate([{transform:'rotate(0)'},{transform:'rotate(-7deg)'},{transform:'rotate(6deg)'},{transform:'rotate(-3deg)'},{transform:'none'}],{duration:560,easing:'ease-out'});
   const te=now=>{const e=now-ts;p=e<220?p0+(.3-p0)*(1-Math.pow(1-e/220,3)):e<420?.3:.3*Math.pow(1-Math.min(1,(e-420)/480),3);draw();if(e<900)requestAnimationFrame(te);else{p=0;draw();st='idle';if(chv)chv.dataset.mood='0';hw&&(hw.style.transform='')}};requestAnimationFrame(te);return}
 const p0=p,ts=performance.now();const dr=now=>{const u=Math.min(1,(now-ts)/320);p=p0*Math.pow(1-u,3);draw();if(u<1)requestAnimationFrame(dr);else{st='idle';if(chv)chv.dataset.mood='0';hw&&(hw.style.transform='')}};requestAnimationFrame(dr)};
 const done=()=>{st='done';setTimeout(()=>{if(hw){hw.style.transform='';hw.animate([{transform:'translateY(6px) scale(1.06,.88)'},{transform:'translateY(-40px) scale(.94,1.08)'},{transform:'none'}],{duration:620,easing:'cubic-bezier(.34,1.56,.64,1)'})}if(chv)chv.dataset.mood='2';
   const ts=performance.now();const bl=now=>{const u=Math.min(1,(now-ts)/900);bloom._b=1-Math.pow(1-u,3);bloom._a=1;frame(bloom,now/1000);if(u<1)requestAnimationFrame(bl)};requestAnimationFrame(bl);
   setTimeout(()=>{cele.animate([{opacity:0,transform:'scale(.92)'},{opacity:1,transform:'none'}],{duration:420,easing:'cubic-bezier(.34,1.56,.64,1)',fill:'forwards'});alive(cc,600)},260);
   setTimeout(()=>{cele.animate([{opacity:1},{opacity:0}],{duration:500,easing:'ease-in',fill:'forwards'});const ts2=performance.now();const fo=now=>{const u=Math.min(1,(now-ts2)/500);bloom._a=1-u;frame(bloom,now/1000);if(u<1)requestAnimationFrame(fo);else{bloom._b=null;frame(bloom,now/1000)}};requestAnimationFrame(fo);
     p=1;draw();note.style.opacity=1;const sh=note.querySelector('.sheet');sh.animate([{transform:'translateY(110%)'},{transform:'none'}],{duration:560,easing:'cubic-bezier(.2,.9,.3,1)',fill:'forwards'});note.querySelector('.dim').animate([{opacity:0},{opacity:1}],{duration:400,fill:'forwards'})},2100);
   setTimeout(()=>{after.animate([{opacity:0},{opacity:1}],{duration:10,fill:'forwards'});const sh=note.querySelector('.sheet');sh.animate([{transform:'none'},{transform:'translateY(110%)'}],{duration:420,easing:'cubic-bezier(.4,0,.6,1)',fill:'forwards'});note.querySelector('.dim').animate([{opacity:1},{opacity:0}],{duration:420,fill:'forwards'})},5600);
   setTimeout(()=>{after.animate([{opacity:1},{opacity:0}],{duration:400,fill:'forwards'});note.style.opacity=0;st='idle';p=0;draw();if(chv)chv.dataset.mood='0'},9000)},80)};
 b.addEventListener('pointerdown',down);b.addEventListener('pointerup',up);b.addEventListener('pointercancel',up);b.addEventListener('pointerleave',up)});
/* play-once visuals: start the first time each screen scrolls into view */
function playOnce(el){const kind=el.dataset.once;if(kind!=='road'){el.classList.add('once');el.classList.remove('go');void el.offsetWidth}
 if(kind==='road'){const t0=performance.now();const f=now=>{const u=Math.min(1,(now-t0)/1600);el._dp=1-Math.pow(1-u,3);frame(el,now/1000);if(u<1)requestAnimationFrame(f);else el._dp=null};el._dp=0;requestAnimationFrame(f)}
 else{el.classList.add('go');if(kind==='pools'){const sp=el.querySelector('canvas[data-scene=sparks]');sp._g=0;setTimeout(()=>{const t0=performance.now();const f=now=>{const u=Math.min(1,(now-t0)/500);sp._g=1-Math.pow(1-u,3);frame(sp,now/1000);if(u<1)requestAnimationFrame(f)};requestAnimationFrame(f)},1700)}}}
const onceIO=new IntersectionObserver(es=>es.forEach(e=>{if(!e.isIntersecting)return;onceIO.unobserve(e.target);playOnce(e.target)}),{threshold:.6});
const STILL=location.hash==='#still';
if(STILL)document.querySelectorAll('.once').forEach(el=>el.classList.remove('once'));
else document.querySelectorAll('[data-once]').forEach(el=>{if(el.dataset.once==='road')el._dp=0;onceIO.observe(el)});
/* splash into the first Today (board demo loops it) */
(()=>{const ph=document.getElementById('splash');if(!ph||location.hash==='#still'){if(ph){const c=ph.querySelector('.spl-ch'),w=ph.querySelector('.spl-w');c.style.transform='translateY(-44px) scale(.75)';w.style.transform='translateY(-150px)'}return}const q=c=>ph.querySelector(c);const cv=q('canvas[data-role=splchar]'),hold=q('.spl-h'),w=q('.spl-w'),d=q('.spl-l1'),chw=q('.spl-ch');
 const run=()=>{[w,d,hold,chw].forEach(e=>e.getAnimations().forEach(a=>a.cancel()));[w,d,hold].forEach(e=>e.style.opacity=0);chw.style.transform='';cv._rv=0;frame(cv,performance.now()/1000);
  d.animate([{opacity:0},{opacity:.6}],{duration:500,delay:200,fill:'forwards'});
  setTimeout(()=>alive(cv,1100),600);
  setTimeout(()=>w.animate([{opacity:0,transform:'translateY(16px)'},{opacity:1,transform:'none'}],{duration:600,easing:'cubic-bezier(.2,.9,.3,1)',fill:'forwards'}),1700);
  setTimeout(()=>{chw.animate([{transform:'none'},{transform:'translateY(-44px) scale(.75)'}],{duration:700,easing:'cubic-bezier(.4,0,.2,1)',fill:'forwards'});w.animate([{transform:'none'},{transform:'translateY(-150px)'}],{duration:700,easing:'cubic-bezier(.4,0,.2,1)',fill:'forwards'});hold.animate([{opacity:0,transform:'scale(.85)'},{opacity:1,transform:'none'}],{duration:600,delay:300,easing:'cubic-bezier(.34,1.4,.64,1)',fill:'forwards'})},2900)};
 window._splashRun=run;const io=new IntersectionObserver(es=>{if(es[0].isIntersecting){io.disconnect();run()}},{threshold:.6});io.observe(ph);[w,d,hold].forEach(e=>e.style.opacity=0)})();
/* step 5: a loose constellation of people; responds to tilt and shake */
document.querySelectorAll('[data-orbit]').forEach(box=>{const its=[...box.querySelectorAll('.orb2')].map(el=>({el,z:+el.dataset.z||40,a:+el.dataset.a,rx:+el.dataset.rx,ry:+el.dataset.ry,d:+el.dataset.d,ph:Math.random()*6}));
 let th=0,tx=0,ty=0,gx=0,gy=0,vx=0,vy=0,ox=0,oy=0,last=performance.now();
 const ph=box.closest('.scr');
 window.addEventListener('deviceorientation',e=>{if(e.gamma==null)return;gx=Math.max(-1,Math.min(1,e.gamma/30));gy=Math.max(-1,Math.min(1,(e.beta-45)/30))});
 window.addEventListener('devicemotion',e=>{const a=e.acceleration;if(a&&Math.hypot(a.x||0,a.y||0)>14)kick()});
 ph.addEventListener('pointermove',e=>{const r=ph.getBoundingClientRect();gx=((e.clientX-r.left)/r.width-.5)*2;gy=((e.clientY-r.top)/r.height-.5)*2});
 ph.addEventListener('pointerleave',()=>{gx=0;gy=0});
 const kick=()=>{its.forEach(o=>{const a=Math.random()*6.28,m=500+Math.random()*700;o.vx=(o.vx||0)+Math.cos(a)*m;o.vy=(o.vy||0)+Math.sin(a)*m})};box._kick=kick;
 ph.addEventListener('pointerdown',()=>{const D=window.DeviceOrientationEvent;if(D&&typeof D.requestPermission==='function')D.requestPermission().catch(()=>{})},{once:true});
 const step=now=>{const dt=Math.min(.05,(now-last)/1000);last=now;if(!reduce)th+=dt*.16;
  tx+=(gx-tx)*Math.min(1,dt*3);ty+=(gy-ty)*Math.min(1,dt*3);
  vx+=-ox*40*dt;vy+=-oy*40*dt;vx*=Math.pow(.04,dt);vy*=Math.pow(.04,dt);ox+=vx*dt;oy+=vy*dt;
  its.forEach(o=>{o.ox=o.ox||0;o.oy=o.oy||0;o.vx=o.vx||0;o.vy=o.vy||0;o.vx+=-o.ox*30*dt;o.vy+=-o.oy*30*dt;o.vx*=Math.pow(.05,dt);o.vy*=Math.pow(.05,dt);o.ox+=o.vx*dt;o.oy+=o.vy*dt;const w=reduce?0:Math.sin(now/1000*(.5+o.d*.4)+o.ph);const ang=o.a+th+w*.06;const x=Math.cos(ang)*(o.rx+w*10)+tx*22*o.d+o.ox,y=Math.sin(ang)*(o.ry+w*8)+ty*18*o.d+o.oy;const lim=196-o.z/2-12;const cx=Math.max(-lim,Math.min(lim,x));o.el.style.transform=`translate(${cx.toFixed(1)}px,${y.toFixed(1)}px)`});
  requestAnimationFrame(step)};requestAnimationFrame(step)});
regAll();document.fonts.ready.then(redrawAll);redrawAll();requestAnimationFrame(loop);addEventListener('resize',()=>{canv.forEach(c=>c._drawn=0);redrawAll()});

/* board-only replay buttons (not part of the app) */
(()=>{const st=document.createElement('style');st.textContent='.replay{margin-top:10px;justify-self:start;align-self:start;width:max-content;display:inline-flex;align-items:center;gap:6px;height:32px;padding:0 14px;border-radius:16px;border:1px solid rgba(21,22,26,.14);background:#fff;font:500 14px/1 var(--sf);color:var(--ink);cursor:pointer}.replay:hover{background:#f0f1f4}.replay svg{width:15px;height:15px}';document.head.appendChild(st);
 const add=(it,fn)=>{if(!it||it.querySelector('.replay'))return;const b=document.createElement('button');b.className='replay';b.type='button';b.innerHTML='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 12a9 9 0 1 0 3-6.7"/><path d="M3 4v5h5"/></svg>Replay';b.onclick=fn;it.querySelector('.cap').after(b)};
 document.querySelectorAll('[data-once]').forEach(el=>add(el.closest('.item'),()=>playOnce(el)));
 document.querySelectorAll('[data-orbit]').forEach(bx=>{const it=bx.closest('.item');if(!it)return;const b=document.createElement('button');b.className='replay';b.type='button';b.textContent='Shake';b.onclick=()=>bx._kick&&bx._kick();it.querySelector('.cap').after(b)});
 const sp=document.getElementById('splash');if(sp&&window._splashRun)add(sp.closest('.item'),()=>window._splashRun());
 const r=document.getElementById('r8live');})();
