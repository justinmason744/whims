
/* ================= characters =================
   Squigglevision: every line is redrawn 4 times a second from one of 3 seeds, so it boils.
   Lines wobble, change width along their length, and close imperfectly (overshoot or a small gap).
   Each kind has its own face. */
function rng(s){return()=>{s=(s*16807)%2147483647;return(s-1)/2147483646}}
const INK='#16171C';
function smooth(c,pts,closed){c.beginPath();const n=pts.length;const P=i=>pts[(i+n)%n];
  if(closed){c.moveTo((P(0)[0]+P(1)[0])/2,(P(0)[1]+P(1)[1])/2);for(let i=1;i<=n;i++){const a=P(i),b=P(i+1);c.quadraticCurveTo(a[0],a[1],(a[0]+b[0])/2,(a[1]+b[1])/2)}c.closePath()}
  else{c.moveTo(pts[0][0],pts[0][1]);for(let i=1;i<n-1;i++)c.quadraticCurveTo(pts[i][0],pts[i][1],(pts[i][0]+pts[i+1][0])/2,(pts[i][1]+pts[i+1][1])/2);c.lineTo(pts[n-1][0],pts[n-1][1])}}
function flat(pts){const n=pts.length;if(n<3)return pts.slice();const out=[pts[0]];let cur=pts[0];
  for(let i=1;i<n-1;i++){const cp=pts[i],end=[(pts[i][0]+pts[i+1][0])/2,(pts[i][1]+pts[i+1][1])/2];
    for(let k=1;k<=6;k++){const u=k/6,a=(1-u)*(1-u),b=2*(1-u)*u,d=u*u;out.push([a*cur[0]+b*cp[0]+d*end[0],a*cur[1]+b*cp[1]+d*end[1]])}cur=end}
  out.push(pts[n-1]);return out}
/* the line: wobble, varied width, imperfect closure, a faint second pass for ink build-up */
function mk(c,pts,r,w,closed,col){col=col||INK;const J=w*.62;const j=pts.map(p=>[p[0]+(r()-.5)*J,p[1]+(r()-.5)*J]);
  if(closed){const n=j.length;if(r()<.6){j.push([j[0][0]+(r()-.5)*w*.9,j[0][1]+(r()-.5)*w*.9]);const a=j[0],b=j[1];j.push([a[0]+(b[0]-a[0])*.5+w*.55,a[1]+(b[1]-a[1])*.5+w*.65])}
    else j.push([(j[n-1][0]*.6+j[0][0]*.4)+(r()-.5)*w,(j[n-1][1]*.6+j[0][1]*.4)+(r()-.5)*w])}
  const P=flat(j),ph=r()*6,ph2=r()*6;c.lineCap='round';c.lineJoin='round';c.strokeStyle=col;
  for(let i=1;i<P.length;i++){c.lineWidth=Math.max(.8,w*(.82+.3*Math.sin(i*.2+ph)+.12*Math.sin(i*.63+ph2)));c.beginPath();c.moveTo(P[i-1][0],P[i-1][1]);c.lineTo(P[i][0],P[i][1]);c.stroke()}
  c.globalAlpha=.26;c.lineWidth=w*.66;c.beginPath();c.moveTo(P[0][0]+w*.16,P[0][1]+w*.1);for(let i=1;i<P.length;i++)c.lineTo(P[i][0]+w*.16,P[i][1]+w*.1);c.stroke();c.globalAlpha=1}
function line(c,a,r,w,col){mk(c,a,r,w,false,col)}
function curve(c,x1,y1,cx,cy,x2,y2,r,w,col){mk(c,[[x1,y1],[(x1+cx)/2,(y1+cy)/2],[cx,cy],[(cx+x2)/2,(cy+y2)/2],[x2,y2]],r,w,false,col)}
function dot(c,x,y,z,r,col){c.beginPath();c.ellipse(x+(r()-.5)*z*.2,y+(r()-.5)*z*.2,z*(.86+r()*.18),z*(1.04+r()*.22),(r()-.5)*.6,0,7);c.fillStyle=col||INK;c.fill()}
function blush(c,x,y,z){c.fillStyle='rgba(255,96,110,.24)';c.beginPath();c.ellipse(x,y,z,z*.56,0,0,7);c.fill()}
function bbox(p){let a=1e9,b=1e9,C=-1e9,d=-1e9;p.forEach(q=>{a=Math.min(a,q[0]);b=Math.min(b,q[1]);C=Math.max(C,q[0]);d=Math.max(d,q[1])});return [a,b,C-a,d-b]}
function squircle(x,y,w,h,n,N){N=N||72;const p=[];for(let i=0;i<N;i++){const a=i/N*Math.PI*2,ca=Math.cos(a),sa=Math.sin(a);p.push([x+w/2+w/2*Math.sign(ca)*Math.pow(Math.abs(ca),2/n),y+h/2+h/2*Math.sign(sa)*Math.pow(Math.abs(sa),2/n)])}return p}
function splotch(pts,cx,cy,s,seed){const R=rng(seed);const ph=[R()*6,R()*6,R()*6];
  return pts.map(p=>{const dx=p[0]-cx,dy=p[1]-cy,a=Math.atan2(dy,dx);const k=1.0+.06*Math.sin(a*2+ph[0])+.04*Math.sin(a*3+ph[1])+.025*Math.sin(a*5+ph[2]);return [cx+dx*k+s*.06,cy+dy*k+s*.065]})}
/* watercolor: three translucent washes with rough, human edges, pigment pooled at the rim, a few lighter blooms, paper grain */
function rough(pts,cx,cy,s,seed,amp){const R=rng(seed);const ph=[R()*6,R()*6,R()*6,R()*6];
  return pts.map((p,i)=>{const dx=p[0]-cx,dy=p[1]-cy,a=Math.atan2(dy,dx);const k=1+amp*(.55*Math.sin(a*7+ph[0])+.35*Math.sin(a*11+ph[1])+.25*Math.sin(a*17+ph[2])+.4*(R()-.5));return [cx+dx*k,cy+dy*k]})}
let GRAIN=null;function grain(){if(GRAIN)return GRAIN;const g=document.createElement('canvas');g.width=g.height=96;const x=g.getContext('2d');const R=rng(99);
  for(let i=0;i<1300;i++){x.fillStyle=`rgba(0,0,0,${.15+R()*.5})`;const z=.4+R()*1.1;x.fillRect(R()*96,R()*96,z,z)}
  for(let i=0;i<14;i++){x.strokeStyle='rgba(0,0,0,.22)';x.lineWidth=.5;x.beginPath();const a=R()*96,b=R()*96;x.moveTo(a,b);x.lineTo(a+(R()-.5)*14,b+(R()-.5)*14);x.stroke()}
  GRAIN=g;return g}
function paint(c,pts,pal,t,seed,o){o=o||{};const [x,y,w,h]=bbox(pts);const cx=x+w/2,cy=y+h/2,s=Math.max(w,h);const P=PAL[pal]||PAL.stranger;
  const sc=o.scale==null?1:o.scale,al=o.alpha==null?1:o.alpha;if(al<=0)return;
  const T=q=>q.map(p=>[cx+(p[0]-cx)*sc,cy+(p[1]-cy)*sc]);
  const layers=[[0,.03,.6],[1,.045,.45],[2,.022,.38]];
  c.save();c.globalAlpha=al;
  layers.forEach(([i,amp,a],n)=>{const L=T(rough(pts,cx,cy,s,seed*7+i*31,amp));const off=n===1?[s*.018,-s*.012]:n===2?[-s*.01,s*.016]:[0,0];
    c.save();c.translate(off[0],off[1]);smooth(c,L,true);c.clip();c.globalAlpha=al*a;paintMesh(c,pal,x-8,y-8,w+16,h+16,t,{seed:seed+i});c.restore()});
  const E=T(rough(pts,cx,cy,s,seed*7,.026));
  /* bleed: a faint feathered halo where the wet edge crept into the paper */
  c.save();c.globalAlpha=al*.22;c.filter='blur('+Math.max(1.5,s*.03).toFixed(1)+'px)';smooth(c,T(rough(pts,cx,cy,s*1.04,seed*5,.05)),true);c.fillStyle=P.ramp[2];c.fill();c.filter='none';c.restore();
  c.save();smooth(c,E,true);c.clip();
  /* pooled pigment along the edge */
  c.globalAlpha=al*.5;c.strokeStyle=P.ramp[1];c.lineWidth=s*.035;c.filter='blur('+Math.max(.8,s*.01).toFixed(1)+'px)';smooth(c,E,true);c.stroke();c.filter='none';
  const R=rng(seed*3);c.globalCompositeOperation='destination-out';
  /* one side thins toward the paper */
  const ang=R()*Math.PI*2,gx=Math.cos(ang)*s*.5,gy=Math.sin(ang)*s*.5;const lg=c.createLinearGradient(cx-gx,cy-gy,cx+gx,cy+gy);lg.addColorStop(0,'rgba(0,0,0,0)');lg.addColorStop(.55,'rgba(0,0,0,.08)');lg.addColorStop(1,'rgba(0,0,0,.55)');c.globalAlpha=al;c.fillStyle=lg;c.fillRect(x-10,y-10,w+20,h+20);
  /* blooms */
  for(let i=0;i<4;i++){const bx=cx+(R()-.5)*w*.55,by=cy+(R()-.5)*h*.55,br=s*(.08+R()*.12);const g=c.createRadialGradient(bx,by,0,bx,by,br);g.addColorStop(0,'rgba(0,0,0,.32)');g.addColorStop(.75,'rgba(0,0,0,.14)');g.addColorStop(.86,'rgba(0,0,0,0)');c.fillStyle=g;c.fillRect(bx-br,by-br,br*2,br*2)}
  /* paper grain */
  c.globalAlpha=al*.3;c.fillStyle=c.createPattern(grain(),'repeat');c.fillRect(x-10,y-10,w+20,h+20);
  c.restore();c.restore()}
function lerpPts(a,b,n){const o=[];for(let i=0;i<n;i++){const u=i/n;o.push([a[0]+(b[0]-a[0])*u,a[1]+(b[1]-a[1])*u])}return o}
function polyPts(vs,per){let o=[];for(let i=0;i<vs.length;i++)o=o.concat(lerpPts(vs[i],vs[(i+1)%vs.length],per));return o}

/* SHARE character options: gift (recommended), cup, cookie */
let SHARE='gift';
function body(k,cx,cy,s,v){const p=[];
 if(k==='reach'){for(let i=0;i<30;i++){const a=i/30*Math.PI*2;if(a>2.0&&a<2.5){if(i===Math.round(2.25/(Math.PI*2)*30))p.push([cx-s*.47,cy+s*.47]);continue}p.push([cx+Math.cos(a)*s*.47*(1+.03*Math.sin(a*3)),cy-s*.04+Math.sin(a)*s*.36])}}
 if(k==='say'){for(let i=0;i<36;i++){const a=i/36*Math.PI*2;let x=16*Math.pow(Math.sin(a),3),y=-(13*Math.cos(a)-5*Math.cos(2*a)-2*Math.cos(3*a)-Math.cos(4*a));
   const wob=1+.08*Math.sin(a*3+.7)+.05*Math.sin(a*5+2.1);if(x<0){x*=1.2;if(y<0)y*=1.18}else{x*=.86;if(y<0)y*=.84}if(y>0)x+=y*.26;if(y>14)y+=(y-14)*.6;const rt=.12,X=x*Math.cos(rt)-y*Math.sin(rt),Y=x*Math.sin(rt)+y*Math.cos(rt);p.push([cx+X*s*.029*wob,cy+Y*s*.029*wob+s*.05])}}
 if(k==='stranger'){const tilt=-.15;for(let i=0;i<36;i++){const a=i/36*Math.PI*2;const rr=s*(.27+.25*Math.pow(Math.abs(Math.cos(2*a)),2.2))*(1+.04*Math.sin(a*3));p.push([cx+Math.cos(a+tilt)*rr,cy+Math.sin(a+tilt)*rr])}}
 if(k==='share'){v=v||SHARE;
   if(v==='gift'){const L=cx-s*.42,R=cx+s*.42,bl=cx-s*.35,br=cx+s*.35,T=cy-s*.3,M=cy-s*.13,B=cy+s*.4;
     return polyPts([[L,T],[R,T+s*.01],[R,M],[br,M],[br+s*.01,B],[bl,B+s*.01],[bl,M],[L,M]],4)}
   if(v==='cup'){return polyPts([[cx-s*.3,cy-s*.28],[cx+s*.31,cy-s*.27],[cx+s*.21,cy+s*.42],[cx-s*.22,cy+s*.42]],5)}
   if(v==='cookie'){for(let i=0;i<26;i++){const a=i/26*Math.PI*2;const rr=s*.4*(1+.05*Math.sin(a*4+1)+.03*Math.sin(a*7));p.push([cx+Math.cos(a)*rr,cy+Math.sin(a)*rr])}}}
 if(k==='wander'){for(let i=0;i<24;i++){const a=i/24*Math.PI*2;const rr=s*.35*(1+.04*Math.sin(a*3+1)+.02*Math.sin(a*5));p.push([cx+Math.cos(a)*rr,cy+Math.sin(a)*rr])}}
 return p}
function arm(c,x,y,ang,len,bend,r,w,col,s){len*=GROW;bend*=GROW;if(len<1)return;const ex=x+Math.cos(ang)*len,ey=y+Math.sin(ang)*len;const mx=(x+ex)/2+Math.cos(ang+Math.PI/2)*bend,my=(y+ey)/2+Math.sin(ang+Math.PI/2)*bend;
  curve(c,x,y,mx,my,ex,ey,r,w,col);if(GROW<.8)return;const hr=s*.046*Math.min(1,(GROW-.8)/.2+.3);const hx=ex+Math.cos(ang)*hr*.75,hy=ey+Math.sin(ang)*hr*.75;
  c.beginPath();c.ellipse(hx,hy,hr*1.05,hr*.9,ang,0,7);c.fillStyle='#fff';c.fill();
  const hp=[];for(let i=0;i<8;i++){const a=i/8*Math.PI*2;hp.push([hx+Math.cos(a+ang)*hr*1.05,hy+Math.sin(a+ang)*hr*.9])}mk(c,hp,r,w*.85,true,col)}
const POSE={ // [anchor x,y (×s), angle, length(×s), bend(×s)] per mood: waiting, holding, done
 reach:[[[.44,.05,-1.0,.26,.06]],[[.44,.02,-1.3,.3,-.05],[-.42,.1,2.6,.14,.03]],[[.44,0,-1.5,.32,.04],[-.44,0,-1.7,.28,-.05]]],
 say:[[[.4,.02,1.0,.16,-.05],[-.43,.02,2.15,.16,.05]],[[.36,.05,-.6,.2,.05],[-.38,.05,-2.5,.2,-.05]],[[.42,-.05,-1.2,.26,.05],[-.44,-.05,-1.9,.26,-.05]]],
 stranger:[[[.36,.1,.2,.18,-.05],[-.36,.12,2.9,.16,.06]],[[.4,-.05,-.4,.24,.07],[-.4,-.02,-2.8,.24,-.07]],[[.38,-.12,-1.1,.3,.06],[-.38,-.12,-2.0,.3,-.06]]],
 share:[[[.35,.14,.5,.16,-.04],[-.35,.14,2.6,.16,.05]],[[.35,.08,-.2,.22,-.05],[-.35,.08,3.3,.22,.05]],[[.36,.04,-.7,.26,.06],[-.36,.04,-2.45,.26,-.06]]],
 wander:[[[.33,.1,.6,.16,-.04]],[[-.2,-.22,-2.0,.12,-.08],[.34,.08,.3,.18,-.04]],[[.34,-.05,-1.1,.27,.05],[-.34,-.05,-2.0,.27,-.05]]]
};
function anchor(k,cx,cy,s,mood){
 if(k==='reach')return [cx+s*.03,cy-s*.08];
 if(k==='say')return [cx-s*.02,cy+s*.02];
 if(k==='stranger')return [cx,cy];
 if(k==='share')return SHARE==='gift'?[cx,cy+s*.11]:SHARE==='cup'?[cx,cy+s*.05]:[cx-s*.08,cy];
 if(k==='wander')return [cx+(mood===0?s*.06:0),cy-s*.02]}
function openMouth(c,pts,r,fw,col,tongue,tooth){c.save();smooth(c,pts,true);c.fillStyle=col||INK;c.fill();c.clip();
  if(tongue){c.fillStyle='#FF7A8C';c.beginPath();c.ellipse(tongue[0],tongue[1],tongue[2],tongue[2]*.7,0,0,7);c.fill()}
  if(tooth){c.fillStyle='#fff';c.fillRect(tooth[0],tooth[1],tooth[2],tooth[3])}c.restore();mk(c,pts,r,fw*.9,true,col)}
function face(c,k,cx,cy,s,r,w,mood,col,feel){const fw=w*.86;const E=(x,y,z)=>dot(c,x,y,z,r,col);const A=anchor(k,cx,cy,s,mood);const fx=A[0],fy=A[1];
 const up=(x,y,wd,h)=>curve(c,x-wd,y,x,y-h,x+wd,y,r,fw,col),dn=(x,y,wd,h)=>curve(c,x-wd,y,x,y+h,x+wd,y,r,fw,col);
 if(feel){const sp=s*.1;
   if(feel==='nervous'){E(fx-sp,fy,s*.03);E(fx+sp,fy,s*.03);line(c,[[fx-s*.07,fy+s*.1],[fx-s*.035,fy+s*.08],[fx,fy+s*.1],[fx+s*.035,fy+s*.08],[fx+s*.07,fy+s*.1]],r,fw,col);
     const dx=fx+s*.2,dy=fy-s*.12;mk(c,[[dx,dy-s*.05],[dx+s*.03,dy+s*.01],[dx,dy+s*.035],[dx-s*.03,dy+s*.01]],r,fw*.8,true,col)}
   if(feel==='fine'){E(fx-sp,fy,s*.032);E(fx+sp,fy,s*.032);line(c,[[fx-s*.05,fy+s*.1],[fx+s*.05,fy+s*.095]],r,fw,col)}
   if(feel==='glad'){E(fx-sp,fy,s*.034);E(fx+sp,fy,s*.034);curve(c,fx-s*.07,fy+s*.08,fx,fy+s*.15,fx+s*.07,fy+s*.08,r,fw,col);blush(c,fx-s*.18,fy+s*.07,s*.04);blush(c,fx+s*.18,fy+s*.07,s*.04)}
   if(feel==='proud'){up(fx-sp,fy,s*.045,s*.04);up(fx+sp,fy,s*.045,s*.04);openMouth(c,[[fx-s*.09,fy+s*.07],[fx+s*.09,fy+s*.065],[fx+s*.05,fy+s*.16],[fx-s*.04,fy+s*.165]],r,fw,col,[fx,fy+s*.14,s*.035]);blush(c,fx-s*.2,fy+s*.07,s*.045);blush(c,fx+s*.2,fy+s*.07,s*.045)}
   if(feel==='brave'){line(c,[[fx-sp-s*.05,fy-s*.07],[fx-sp+s*.04,fy-s*.04]],r,fw,col);line(c,[[fx+sp+s*.05,fy-s*.07],[fx+sp-s*.04,fy-s*.04]],r,fw,col);E(fx-sp,fy,s*.032);E(fx+sp,fy,s*.032);curve(c,fx-s*.08,fy+s*.09,fx,fy+s*.13,fx+s*.08,fy+s*.08,r,fw,col)}
   if(feel==='giddy'){up(fx-sp,fy+s*.01,s*.045,s*.045);up(fx+sp,fy+s*.01,s*.045,s*.045);openMouth(c,[[fx-s*.08,fy+s*.07],[fx+s*.08,fy+s*.07],[fx+s*.04,fy+s*.17],[fx-s*.04,fy+s*.17]],r,fw,col,[fx,fy+s*.145,s*.035]);blush(c,fx-s*.2,fy+s*.07,s*.05);blush(c,fx+s*.2,fy+s*.07,s*.05)}
   if(feel==='lucky'){E(fx-sp,fy,s*.034);line(c,[[fx+sp-s*.045,fy+s*.005],[fx+sp+s*.045,fy-s*.005]],r,fw,col);curve(c,fx-s*.08,fy+s*.07,fx+s*.01,fy+s*.16,fx+s*.09,fy+s*.06,r,fw,col);const lx=fx+s*.24,ly=fy-s*.16,z=s*.03;[[0,-1],[1,0],[0,1],[-1,0]].forEach(d=>E(lx+d[0]*z,ly+d[1]*z,z*.8))}
   if(feel==='awkward'){E(fx-sp,fy-s*.005,s*.028);E(fx+sp+s*.01,fy+s*.01,s*.036);line(c,[[fx-s*.08,fy+s*.11],[fx-s*.03,fy+s*.09],[fx+s*.02,fy+s*.11],[fx+s*.07,fy+s*.09]],r,fw,col);const dx=fx-s*.22,dy=fy-s*.1;mk(c,[[dx,dy-s*.05],[dx+s*.03,dy+s*.01],[dx,dy+s*.035],[dx-s*.03,dy+s*.01]],r,fw*.8,true,col)}
   if(feel==='relieved'){dn(fx-sp,fy-s*.01,s*.045,s*.03);dn(fx+sp,fy-s*.01,s*.045,s*.03);curve(c,fx-s*.06,fy+s*.09,fx,fy+s*.13,fx+s*.06,fy+s*.09,r,fw,col);line(c,[[fx+s*.2,fy+s*.02],[fx+s*.27,fy+s*.0]],r,fw*.7,col);line(c,[[fx+s*.21,fy+s*.07],[fx+s*.28,fy+s*.07]],r,fw*.7,col)}
   return}
 if(k==='reach'){ /* eager: mismatched eyes, raised brows, open grin with tongue */
   if(mood===2){up(fx-s*.13,fy,s*.05,s*.05);up(fx+s*.1,fy-s*.01,s*.042,s*.045);openMouth(c,[[fx-s*.11,fy+s*.07],[fx+s*.1,fy+s*.06],[fx+s*.04,fy+s*.21],[fx-s*.05,fy+s*.21]],r,fw,col,[fx,fy+s*.18,s*.045]);blush(c,fx-s*.24,fy+s*.08,s*.045)}
   else{const lift=mood===1?s*.015:0;E(fx-s*.13,fy-lift,s*.044);E(fx+s*.1,fy-s*.02-lift,s*.031);
     line(c,[[fx-s*.19,fy-s*.1-lift],[fx-s*.08,fy-s*.125-lift]],r,fw*.85,col);line(c,[[fx+s*.05,fy-s*.115-lift],[fx+s*.15,fy-s*.1-lift]],r,fw*.85,col);
     openMouth(c,[[fx-s*.09,fy+s*.08],[fx+s*.08,fy+s*.07],[fx+s*.03,fy+s*.18],[fx-s*.04,fy+s*.18]],r,fw,col,[fx,fy+s*.16,s*.035])}}
 if(k==='say'){ /* shy: eyes cast down, tiny wobbly mouth, big blush */
   if(mood===2){up(fx-s*.12,fy,s*.045,s*.04);up(fx+s*.11,fy,s*.045,s*.04);curve(c,fx-s*.05,fy+s*.09,fx,fy+s*.14,fx+s*.05,fy+s*.09,r,fw,col)}
   else if(mood===1){E(fx-s*.1,fy+s*.01,s*.028);E(fx+s*.12,fy+s*.01,s*.028);line(c,[[fx-s*.035,fy+s*.1],[fx-s*.01,fy+s*.087],[fx+s*.015,fy+s*.104],[fx+s*.04,fy+s*.09]],r,fw,col)}
   else{E(fx-s*.13,fy+s*.025,s*.027);E(fx+s*.09,fy+s*.03,s*.027);line(c,[[fx-s*.2,fy-s*.04],[fx-s*.1,fy-s*.065]],r,fw*.8,col);line(c,[[fx+s*.06,fy-s*.06],[fx+s*.15,fy-s*.035]],r,fw*.8,col);curve(c,fx-s*.045,fy+s*.11,fx-s*.01,fy+s*.13,fx+s*.03,fy+s*.105,r,fw,col)}
   blush(c,fx-s*.22,fy+s*.07,s*.06);blush(c,fx+s*.21,fy+s*.07,s*.06)}
 if(k==='stranger'){ /* bold: one brow up, a wink, a lopsided grin with one tooth */
   line(c,[[fx-s*.17,fy-s*.13],[fx-s*.06,fy-s*.18]],r,fw,col);
   if(mood===2){up(fx-s*.11,fy-s*.05,s*.045,s*.04);up(fx+s*.1,fy-s*.05,s*.045,s*.04);openMouth(c,[[fx-s*.15,fy+s*.04],[fx+s*.15,fy+s*.01],[fx+s*.06,fy+s*.19],[fx-s*.06,fy+s*.19]],r,fw,col,[fx+s*.01,fy+s*.16,s*.045],[fx-s*.05,fy+s*.035,s*.05,s*.045])}
   else if(mood===1){E(fx-s*.11,fy-s*.05,s*.038);E(fx+s*.1,fy-s*.05,s*.038);mk(c,[[fx,fy+s*.07],[fx+s*.035,fy+s*.1],[fx,fy+s*.135],[fx-s*.035,fy+s*.1]],r,fw,true,col)}
   else{E(fx-s*.11,fy-s*.05,s*.036);up(fx+s*.1,fy-s*.05,s*.045,s*.035);openMouth(c,[[fx-s*.14,fy+s*.05],[fx+s*.13,fy+s*.02],[fx+s*.04,fy+s*.15],[fx-s*.05,fy+s*.16]],r,fw,col,null,[fx-s*.05,fy+s*.04,s*.045,s*.04])}}
 if(k==='share'){ /* generous: big sparkly eyes, soft smile */
   const sp=s*.1;
   if(mood===2){up(fx-sp,fy,s*.045,s*.04);up(fx+sp,fy,s*.045,s*.04);openMouth(c,[[fx-s*.06,fy+s*.07],[fx+s*.06,fy+s*.07],[fx+s*.03,fy+s*.14],[fx-s*.03,fy+s*.14]],r,fw,col,[fx,fy+s*.125,s*.03])}
   else{const z=mood===1?s*.05:s*.045;[-1,1].forEach(d=>{E(fx+d*sp,fy,z);c.fillStyle='#fff';c.beginPath();c.arc(fx+d*sp-z*.32,fy-z*.36,z*.32,0,7);c.fill()});
     curve(c,fx-s*.05,fy+s*.085,fx,fy+s*.125,fx+s*.05,fy+s*.085,r,fw,col)}
   blush(c,fx-s*.19,fy+s*.06,s*.04);blush(c,fx+s*.19,fy+s*.06,s*.04)}
 if(k==='wander'){ /* curious: looking off to the side, one brow up, whistling */
   if(mood===2){up(fx-s*.1,fy,s*.042,s*.04);up(fx+s*.1,fy,s*.042,s*.04);curve(c,fx-s*.08,fy+s*.09,fx,fy+s*.16,fx+s*.08,fy+s*.09,r,fw,col)}
   else{const lx=mood===0?s*.03:0;E(fx-s*.09+lx,fy-s*.01,s*.032);E(fx+s*.1+lx,fy-s*.02,s*.032);curve(c,fx+s*.05,fy-s*.1,fx+s*.1,fy-s*.135,fx+s*.15,fy-s*.11,r,fw*.85,col);
     const oz=mood===1?s*.036:s*.026;const ox=fx+s*.03+lx*.6,oy=fy+s*.11;const op=[];for(let i=0;i<10;i++){const a=i/10*Math.PI*2;op.push([ox+Math.cos(a)*oz,oy+Math.sin(a)*oz*1.25])}mk(c,op,r,fw,true,col)}}
}
function extras(c,k,cx,cy,s,r,w,col){
 if(k==='wander'){for(let i=0;i<10;i++){const a=i/10*Math.PI*2+.15,r1=s*.45,r2=s*(.45+(.11+(i%2)*.06)*GROW);if(GROW<.05)continue;line(c,[[cx+Math.cos(a)*r1,cy+Math.sin(a)*r1],[cx+Math.cos(a)*(r1+r2)/2+(r()-.5)*s*.02,cy+Math.sin(a)*(r1+r2)/2+(r()-.5)*s*.02],[cx+Math.cos(a)*r2,cy+Math.sin(a)*r2]],r,w,col)}}
 if(k==='stranger'){[[.5,-.44,.055],[-.48,.4,.042]].forEach(q=>{const x=cx+q[0]*s,y=cy+q[1]*s,z=q[2]*s*GROW;if(z<.5)return;line(c,[[x-z,y],[x+z,y]],r,w*.8,col);line(c,[[x,y-z],[x,y+z]],r,w*.8,col)})}
 if(k==='share'){
   if(SHARE==='gift'){line(c,[[cx-s*.35,cy-s*.13],[cx+s*.35,cy-s*.12]],r,w*.9,col);line(c,[[cx,cy-s*.3],[cx+s*.005,cy-s*.13]],r,w*.85,col);
     const bow=(d)=>{const bx=cx+d*s*.11,by=cy-s*.4;mk(c,[[cx,cy-s*.31],[bx,by-s*.06],[bx+d*s*.08,by+s*.02],[cx+d*s*.02,cy-s*.31]],r,w*.85,true,col)};bow(-1);bow(1)}
   if(SHARE==='cup'){line(c,[[cx-s*.31,cy-s*.18],[cx+s*.3,cy-s*.17]],r,w*.85,col);line(c,[[cx-s*.07,cy-s*.28],[cx-s*.2,cy-s*.62]],r,w,col);line(c,[[cx+s*.07,cy-s*.28],[cx+s*.21,cy-s*.6]],r,w,col)}
   if(SHARE==='cookie'){line(c,[[cx+s*.14,cy-s*.4],[cx+s*.08,cy-s*.22],[cx+s*.18,cy-s*.08],[cx+s*.1,cy+s*.08],[cx+s*.19,cy+s*.24],[cx+s*.13,cy+s*.4]],r,w*.9,col);
     [[.27,-.12],[.28,.16],[-.18,.26],[-.3,-.16]].forEach(q=>dot(c,cx+q[0]*s,cy+q[1]*s,s*.028,r,col))}}
}
/* o: mood 0 waiting | 1 holding | 2 done; fill 'none' = line only; col line color; feel overrides the face */
let GROW=1;
function drawChar(c,k,cx,cy,s,t,r,o){o=o||{};const mood=o.mood==null?0:o.mood;const w=Math.max(1.5,s*(o.w||.042));const col=o.col||INK;
 const rv=o.rv==null?1:o.rv;const cl=v=>Math.max(0,Math.min(1,v));const eo=v=>1-Math.pow(1-v,3);
 /* paint 0-.3, outline .22-.55, face .5-.72, limbs and rays grow out .66-1 */
 const pP=eo(cl(rv/.3)),pL=cl((rv-.22)/.33),pF=cl((rv-.5)/.22),pG=eo(cl((rv-.66)/.34));
 const bob=reduce?0:Math.sin(t*1.6+cx*.01)*s*.015;cy+=bob;
 const B=body(k,cx,cy,s);
 if(o.fill!=='none'&&pP>0)paint(c,splotch(B,cx,cy,s,k.length*13+7),(o.pal&&o.feel)?o.pal:(o.feel||o.pal||k),t,k.length,{scale:.55+.45*pP+.06*Math.sin(pP*Math.PI),alpha:pP});
 if(pL<=0)return;
 const step=Math.max(1,Math.round(B.length/16));const BP=B.filter((_,i)=>i%step===0);
 if(pL<1){const n=Math.max(2,Math.ceil(BP.length*pL));mk(c,BP.slice(0,n),r,w,false,col);return}
 mk(c,BP,r,w,true,col);
 const isPart=k==='share';if(isPart)extras(c,k,cx,cy,s,r,w,col);
 if(pF>0){const fs=.6+.4*eo(pF)+.12*Math.sin(pF*Math.PI);const A=anchor(k,cx,cy,s,mood);
  c.save();c.globalAlpha=Math.min(1,pF*1.6);c.translate(A[0],A[1]);c.scale(fs,fs);c.translate(-A[0],-A[1]);face(c,k,cx,cy,s,r,w,mood,o.faceCol||col,o.feel);c.restore()}
 if(pG<=0)return;
 GROW=pG;const swing=reduce?0:Math.sin(t*(k==='stranger'?3.4:2))*.1;
 (POSE[k][mood]||[]).forEach((a,i)=>arm(c,cx+a[0]*s,cy+a[1]*s,a[2]+(i===0?swing:-swing*.5),a[3]*s,a[4]*s,r,w,col,s));
 if(!isPart)extras(c,k,cx,cy,s,r,w,col);GROW=1}

/* canvas registry: data-k kind, data-mood, data-s size, data-feel, data-fill, data-col, data-share (variant), data-cx/cy (fractions) */
const canv=[];const vis=new Set();
const io=new IntersectionObserver(es=>es.forEach(e=>e.isIntersecting?vis.add(e.target):vis.delete(e.target)),{rootMargin:'160px'});
function regAll(root){(root||document).querySelectorAll('canvas[data-k],canvas[data-wall],canvas[data-scene]').forEach(cv=>{if(cv._reg)return;cv._reg=1;canv.push(cv);io.observe(cv)})}
function size(cv){const d=Math.min(2,devicePixelRatio||1),W=cv.clientWidth,H=cv.clientHeight;if(!W)return null;if(cv._w!==W||cv._h!==H){cv._w=W;cv._h=H;cv.width=Math.round(W*d);cv.height=Math.round(H*d)}const c=cv.getContext('2d');c.setTransform(d,0,0,d,0,0);c.clearRect(0,0,W,H);return [c,W,H]}
const SCENES={};
function frame(cv,t){
 if(cv.dataset.wall){if(cv._drawn)return;const z=size(cv);if(!z)return;paintMesh(z[0],cv.dataset.wall,0,0,z[1],z[2],+(cv.dataset.t||3),{seed:+(cv.dataset.seed||2),warp:.6,light:.5});cv._drawn=1;return}
 const z=size(cv);if(!z)return;const [c,W,H]=z;const tq=Math.floor(t*4)/4;const boil=reduce?0:Math.floor(t*4)%3;
 const key=(cv.dataset.k||cv.dataset.scene)+(cv.dataset.mood||'')+(cv.dataset.feel||'');let h=7;for(const ch of key)h=(h*31+ch.charCodeAt(0))%100000;const r=rng(1234+boil*977+h);
 if(cv.dataset.scene){SCENES[cv.dataset.scene](c,W,H,tq,r,cv);return}
 const s=+cv.dataset.s;const prev=SHARE;if(cv.dataset.share)SHARE=cv.dataset.share;
 drawChar(c,cv.dataset.k,W*(+(cv.dataset.cx||.5)),H*(+(cv.dataset.cy||.5)),s,tq,r,{mood:+(cv.dataset.mood||0),feel:cv.dataset.feel,pal:cv.dataset.pal,fill:cv.dataset.fill,col:cv.dataset.col,w:cv.dataset.w?+cv.dataset.w:null,rv:cv._rv!=null?cv._rv:(cv.dataset.rv?+cv.dataset.rv:null)});SHARE=prev}
function redrawAll(){const t=performance.now()/1000;canv.forEach(cv=>frame(cv,t))}
let last=-1;function loop(ts){const q=Math.floor(ts/250);if(q!==last){last=q;vis.forEach(cv=>frame(cv,ts/1000))}requestAnimationFrame(loop)}
