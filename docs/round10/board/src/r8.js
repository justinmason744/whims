
/* ================= ROUND 8 ================= */
const ICI=S('<circle cx="12" cy="12" r="8.5"/><path d="M12 11v5M12 8h.01"/>');
const gear=S('<circle cx="12" cy="12" r="2.8"/><path d="M10.4 3.6h3.2l.5 2.3 1.6.9 2.2-.8 1.6 2.8-1.7 1.6v1.8l1.7 1.6-1.6 2.8-2.2-.8-1.6.9-.5 2.3h-3.2l-.5-2.3-1.6-.9-2.2.8-1.6-2.8 1.7-1.6v-1.8L4.5 8.8l1.6-2.8 2.2.8 1.6-.9z"/>');
const R8W='Compliment someone\'s pet.';

/* ---------- onboarding ---------- */
const r8hold=(id,o)=>{o=o||{};return `<div class="r8hold${o.live?' live':''}" ${id?`id="${id}"`:''} data-kind="stranger" style="position:relative;width:230px;height:92px;touch-action:none;cursor:pointer">
 <canvas class="cv" data-scene="pebble" data-p="${o.p||0}" style="position:absolute;left:-14px;top:-14px;width:258px;height:120px"></canvas>
 <span class="r8lab" style="position:absolute;inset:0;display:grid;place-items:center;font-size:18px;font-weight:600;letter-spacing:-.02em;color:var(--ink)">I did it</span></div>`};

const WORDS=[['dare','stranger'],['hello','reach'],['favor','share'],['compliment','say'],['adventure','wander']];
const obTop=(n,info)=>`${STAT()}<div class="abs" style="left:24px;right:24px;top:62px;display:flex;gap:6px;z-index:5">${[1,2,3,4,5,6].map(i=>`<i style="flex:1;height:3px;border-radius:2px;background:${i<=n?'var(--ink)':'rgba(60,60,67,.14)'}"></i>`).join('')}</div>
 ${info?`<span class="abs qinfo" style="left:14px;top:74px;width:44px;height:44px;display:grid;place-items:center;color:rgba(60,60,67,.38);z-index:5" aria-label="About the research">${ICI.replace('<svg','<svg style="width:22px;height:22px"')}</span>`:''}
 ${n>1?`<span class="abs" style="right:20px;top:74px;font-size:17px;color:var(--ink);z-index:5;height:44px;display:flex;align-items:center">Skip</span>`:''}`;
const obHead=(t,top)=>`<div class="abs" style="left:32px;right:32px;top:${top||560}px;text-align:center"><p class="h1" style="font-size:26px">${t}</p></div>`;
const obNext=(l)=>`<div class="abs" style="left:20px;right:20px;bottom:44px"><span class="btn lg" style="color:var(--ink)">${l||'Next'}</span></div>`;
const WK=`<b class="wk">whim</b>`;
const r8ob1=phone(`${obTop(1)}
 <div class="abs" style="left:24px;right:24px;top:228px;text-align:center"><p class="h1 soft" style="font-size:28px">A ${WK} is a small</p></div>
 <div class="abs wslot" style="left:0;right:0;top:274px;height:210px;display:flex;flex-direction:column;align-items:center">
  <div style="position:relative;width:200px;height:150px">${ch('stranger',0,92,200,150,'left:0;top:0','data-rv="1" data-role="obchar"')}</div>
  <div style="height:56px;width:100%;position:relative;overflow:hidden"><p class="h1 obword" style="position:absolute;left:0;right:0;top:6px;text-align:center;font-size:30px;font-weight:650;color:#050507">dare</p></div>
 </div>
 <div class="abs" style="left:24px;right:24px;top:484px;text-align:center"><p class="h1 soft" style="font-size:28px">that makes someone's day, including yours.</p></div>
 ${obNext()}${HI()}`,null,'ob1live');

/* 2: others are gladder than you think. Plays once when it first appears. */
const r8ob2=(sheet)=>phone(`${obTop(2,1)}
 <div class="abs once" data-once="pools" style="left:20px;right:20px;top:170px;height:340px">
  <div class="abs pA" style="left:6px;bottom:60px;width:120px;height:120px"><canvas class="cv" data-scene="pool" data-pal="grey" style="position:absolute;inset:0;width:100%;height:100%"></canvas>${ch('say',1,44,120,120,'left:0;top:0','data-fill="none" data-col="#8A8D96"')}</div>
  <div class="abs pB" style="right:0;bottom:40px;width:220px;height:220px"><canvas class="cv" data-scene="pool" data-pal="reach" style="position:absolute;inset:0;width:100%;height:100%"></canvas>${ch('reach',2,96,220,220,'left:0;top:0','data-fill="none"')}<canvas class="cv" data-scene="sparks" style="position:absolute;inset:-30px;width:280px;height:280px"></canvas></div>
  <span class="abs" style="left:0;bottom:4px;width:140px;text-align:center;font-size:15px;font-weight:500;opacity:.55;white-space:nowrap">You expect a shrug</span>
  <span class="abs" style="right:0;bottom:4px;width:220px;text-align:center;font-size:15px;font-weight:600">They light up</span>
 </div>
 ${obHead('People want to hear from you more than you think.',548)}${obNext()}
 ${sheet?`<div class="dim" style="background:rgba(20,26,40,.16)"></div><div class="sheet lgs" style="top:476px;gap:10px;padding:22px 26px 30px"><div class="grab"></div>
  <p class="h2" style="font-size:21px;margin:6px 0 2px">Studies show people want to hear from you more than you think.</p>
  <p style="margin:0;font-size:16px;line-height:1.42">Across experiments with thousands of people, those who sent a quick "thinking of you" or a thank-you guessed it would barely matter. The people who got them were much happier, and far less awkward about it, than the senders expected.</p>
  <span style="font-size:15px;font-weight:500;color:#2F6FE4;margin-top:6px">Sources are in Settings → References</span></div>`:''}${HI()}`);

/* 3: it lifts you too. The two paths draw in once. */
const r8ob3=phone(`${obTop(3,1)}
 <div class="abs" style="left:0;right:0;top:150px;height:360px"><canvas class="cv once" data-once="road" data-scene="road" style="position:absolute;inset:0;width:100%;height:100%"></canvas>
  <span class="abs lbl2" style="right:22px;top:330px;font-size:15px;font-weight:500;opacity:.55">A regular day</span>
  <span class="abs lbl1" style="right:22px;top:132px;font-size:15px;font-weight:600">A day with a whim</span></div>
 ${obHead('Small kind acts make your own day better, too.',548)}${obNext()}${HI()}`);

/* 4: variety. New characters step up one by one; the repeated gift fades. */
const r8ob4=phone(`${obTop(4,1)}
 <div class="abs once" data-once="steps" style="left:20px;right:20px;top:170px;height:340px">
  ${KINDS.map((k,i)=>`<div class="abs st" style="--i:${i};left:${4+i*68}px;top:${90+(i%2)*10}px;width:70px;height:70px">${ch(k,i===4?2:0,44,70,70,'left:0;top:0')}</div>`).join('')}
  <span class="abs" style="left:0;right:0;text-align:center;top:336px;font-size:15px;font-weight:500;opacity:.55">The same thing every day</span>
  ${[0,1,2,3,4].map(i=>`<div class="abs fd" style="--i:${i};--o:${(1-i*.2).toFixed(2)};left:${4+i*68}px;top:${240+i*5}px;width:70px;height:70px">${ch('share',0,44,70,70,'left:0;top:0',i>2?'data-fill="none"':'')}</div>`).join('')}
 </div>
 ${obHead('Every morning, a new whim for everyone.',548)}${obNext()}${HI()}`);

/* 5: everyone, same whim. Friends' faces orbit with an ink ring. */
const orb2=(inner,z,a,rx,ry,d)=>`<div class="orb2" data-z="${z}" data-a="${a}" data-rx="${rx}" data-ry="${ry}" data-d="${d}" style="position:absolute;left:0;top:0;will-change:transform"><div style="position:relative;width:${z}px;height:${z}px;margin:${-z/2}px 0 0 ${-z/2}px">${inner(z)}<canvas class="cv" data-scene="ring" style="position:absolute;inset:-4px;width:${z+8}px;height:${z+8}px"></canvas></div></div>`;
const facePic=n=>z=>`<img src="${AV[n]}" alt="" style="position:absolute;inset:3px;width:${z-6}px;height:${z-6}px;border-radius:50%;object-fit:cover">`;
const faceChar=k=>z=>`<div style="position:absolute;inset:3px;border-radius:50%;overflow:hidden;background:rgba(255,255,255,.5)">${ch(k,2,z*.5,z-6,z-6,'left:0;top:0')}</div>`;
const CONST=[[facePic('Maya'),52,.1,112,104,1],[faceChar('reach'),30,.55,188,150,.5],[facePic('Jordan'),40,1.0,150,132,1.2],[faceChar('say'),34,1.55,104,128,.6],[facePic('Sam'),46,2.35,176,120,.9],[faceChar('share'),28,2.9,120,96,.7],[facePic('Priya'),56,3.5,196,150,1.1],[faceChar('wander'),32,4.2,130,148,.5],[facePic('Alex'),38,4.75,108,116,.8],[faceChar('stranger'),30,5.5,184,134,.6]];
const r8ob5=phone(`${obTop(5)}
 <div class="abs" data-orbit style="left:0;right:0;top:146px;height:350px">
  <div class="abs" style="left:50%;top:50%;width:0;height:0">${CONST.map(c=>orb2(c[0],c[1],c[2],c[3],c[4],c[5])).join('')}</div>
  <div class="abs" style="left:50%;top:50%;margin:-56px 0 0 -76px;width:152px;height:112px">${ch('stranger',0,72,152,112,'left:0;top:0')}</div>
 </div>
 <div class="abs" style="left:32px;right:32px;top:528px;text-align:center;display:grid;gap:10px;justify-items:center"><p class="h1" style="font-size:26px">You're never doing it alone.</p><span style="display:inline-flex;align-items:center;gap:7px;font-size:15px;color:rgba(21,22,26,.62)"><i style="width:7px;height:7px;border-radius:4px;background:#30B45A;box-shadow:0 0 0 3px rgba(48,180,90,.18)"></i>41,208 people did it today</span></div>
 ${obNext()}${HI()}`);

/* 6: the widget, on a real-looking Home Screen */
const miniHome=`<div style="position:absolute;inset:0;transform:scale(.6);transform-origin:0 0;width:393px;height:852px">
 <img src="p1035.jpg" alt="" style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;transform:scale(1.35);transform-origin:50% 15%"><div style="position:absolute;inset:0;background:linear-gradient(rgba(10,14,22,.36),rgba(10,14,22,.2) 40%,rgba(10,14,22,.34))"></div>
 <div style="position:absolute;left:14px;right:14px;top:70px;display:grid;grid-template-columns:170px 1fr;gap:24px">
  <div>${wSmall()}<div class="wlab">Whims</div></div>
  <div style="display:grid;grid-template-columns:1fr 1fr;gap:18px 10px">${['calendar','photos','weather','clock'].map(n=>`<div style="display:grid;justify-items:center">${appIcon(n)}<div class="wlab">${n[0].toUpperCase()+n.slice(1)}</div></div>`).join('')}</div>
 </div>
 <div style="position:absolute;left:14px;right:14px;top:300px;display:grid;grid-template-columns:repeat(4,1fr);gap:18px 10px">${['maps','notes','settings','whims'].map(n=>`<div style="display:grid;justify-items:center">${appIcon(n)}<div class="wlab">${n[0].toUpperCase()+n.slice(1)}</div></div>`).join('')}</div>
 <div class="lgd" style="position:absolute;left:12px;right:12px;bottom:12px;height:94px;border-radius:38px;display:flex;justify-content:space-around;align-items:center;-webkit-backdrop-filter:blur(18px);backdrop-filter:blur(18px)">${['phone','safari','messages','music'].map(n=>appIcon(n)).join('')}</div></div>`;
const homeScr=`<div style="position:absolute;inset:0;overflow:hidden;border-radius:46px"><canvas class="wallc" data-wall="wall10" data-seed="4" data-t="2"></canvas>
  <div style="position:absolute;left:30px;top:16px;font-size:15px;font-weight:600;color:#fff">9:41</div><div style="position:absolute;left:50%;top:11px;width:96px;height:28px;margin-left:-48px;border-radius:14px;background:#000"></div>
  <div style="position:absolute;left:18px;right:18px;top:60px;display:grid;gap:18px">${wMed()}
   <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:14px 8px">${['calendar','photos','weather','clock','maps','notes','settings','whims'].map(n=>`<div style="display:grid;justify-items:center">${appIcon(n,58)}<div class="wlab">${n[0].toUpperCase()+n.slice(1)}</div></div>`).join('')}</div></div></div>`;
const phone3d=(top)=>`<div class="abs ph3d" style="left:0;right:0;top:${top}px;height:480px;overflow:hidden;-webkit-mask:linear-gradient(#000 70%,transparent);mask:linear-gradient(#000 70%,transparent)">
 <div class="body" style="left:30px;top:30px;width:390px;height:800px;transform:rotateX(30deg) rotateY(-14deg) rotateZ(-12deg) translateZ(40px)">
  ${[12,10,8,6,4,2].map(z=>`<div style="position:absolute;inset:0;border-radius:58px;background:linear-gradient(135deg,#e4e6ea,#a4a8b0 40%,#f1f2f5 62%,#9a9ea7);transform:translate(${z*.5}px,${z*.9}px) translateZ(-${z}px)"></div>`).join('')}
  <div style="position:absolute;left:-3px;top:150px;width:4px;height:34px;border-radius:2px;background:#a7aab2;transform:translateZ(-6px)"></div><div style="position:absolute;left:-3px;top:200px;width:4px;height:58px;border-radius:2px;background:#a7aab2;transform:translateZ(-6px)"></div>
  <div style="position:absolute;inset:0;border-radius:58px;transform:translate(26px,40px) translateZ(-30px);background:rgba(20,30,50,.28);filter:blur(26px)"></div>
  <div style="position:absolute;inset:0;border-radius:58px;background:#0c0d10;padding:9px;box-shadow:inset 0 0 0 1.5px #c9ccd3,inset 0 0 0 3px #2a2c31"><div style="position:relative;width:100%;height:100%">${homeScr}<div style="position:absolute;inset:0;border-radius:46px;background:linear-gradient(115deg,rgba(255,255,255,0) 30%,rgba(255,255,255,.22) 42%,rgba(255,255,255,0) 52%);pointer-events:none"></div></div></div>
 </div>
</div>`;
const r8ob6=phone(`${obTop(6)}${phone3d(104)}
 ${obHead('Keep your whim on your Home Screen.',600)}
 <div class="abs" style="left:20px;right:20px;bottom:34px;display:grid;gap:4px"><span class="btn" style="background:var(--ink);color:#fff">Add the widget</span><span class="btn plain" style="color:var(--ink);height:40px">Not now</span></div>${HI()}`);
const r8ob6b=phone(`${obTop(6)}${phone3d(104)}
 <div class="dim" style="background:rgba(20,26,40,.18)"></div>
 <div class="sheet lgs" style="top:430px;gap:16px;padding:22px 24px 30px"><div class="grab"></div>
  <p class="h2" style="font-size:22px;margin:4px 0 4px">Add it in three steps</p>
  ${[['1','Touch and hold an empty spot on your Home Screen.'],['2','Tap Edit, then Add Widget.'],['3','Search for Whims and pick a size.']].map(a=>`<div style="display:flex;gap:14px;align-items:center"><span style="width:30px;height:30px;border-radius:15px;background:var(--ink);color:#fff;display:grid;place-items:center;font-size:15px;font-weight:500;flex:none">${a[0]}</span><span style="font-size:17px;line-height:1.3">${a[1]}</span></div>`).join('')}
  <span class="btn" style="background:var(--ink);color:#fff;margin-top:6px">Go to Home Screen</span></div>${HI()}`);

/* the first whim: a short splash between onboarding and Today */
const r8splash=phone(`${STAT()}
 <div class="abs spl-ch" style="left:0;right:0;top:232px;display:flex;justify-content:center"><div style="position:relative;width:240px;height:190px">${ch('stranger',0,112,240,190,'left:0;top:0','data-role="splchar" data-rv="1"')}</div></div>
 <p class="abs spl-l1" style="left:0;right:0;top:200px;text-align:center;margin:0;font-size:17px;opacity:.6">Sunday, December 20</p>
 <p class="abs whim spl-w" style="left:40px;right:40px;top:478px;text-align:center">${R8W}</p>
 <div class="abs spl-h" style="left:0;right:0;bottom:122px;display:flex;justify-content:center">${r8hold()}</div>
 ${HI()}`,null,'splash');

const r8onboarding=sec('Onboarding','Six screens, then a short splash into your first Today. Each visual plays once, the first time the screen opens; nothing loops. The research screens now make three different points: other people, you, and variety.',
row(ref('r_locket_widget.webp','Locket','"Add the widget!" as its own page: a tilted phone, one button, Not now.')+ref('r_breathwrk.webp','Breathwrk','One picture, one sentence.',MOB('15d3796d-cae1-4514-b233-a0c4b1184c7b')),
 item(r8ob1,'1. What a whim is','"whim" is a touch darker and heavier than the words around it. The word and its character change together in a fixed slot.')
 +item(r8ob2(),'2. Other people','A grey, nervous heart in a small puddle; a bright speech bubble in a big splash with sparks. Both grow in once when the screen opens.')
 +item(r8ob2(1),'2b. The info sheet','"Studies show…", a short summary, and where the sources are.')
 +item(r8ob3,'3. You','The two paths draw out from the left when the screen opens. A day with a whim climbs; a regular day sags.')
 +item(r8ob4,'4. Variety','Shorter. New characters step up one at a time; the same gift box fades out step by step.')
 +item(r8ob5,'5. Everyone','A loose crowd of people and characters drifts around the whim on uneven paths, spaced so nobody overlaps. Tilt the phone and they lean that way; shake it and they scatter and settle. On the board, move your pointer over the phone to tilt.')
 +item(r8ob6,'6. Add the widget','A real-looking phone at an angle, cropped close so the widget is the thing you see. Asked once more on day 3 if you skipped it, and always in Settings → Home Screen widget.')
 +item(r8ob6b,'6b. After tapping Add the widget','Three plain steps, since iOS doesn\'t let apps add widgets for you.')
 +item(r8splash,'Into your first whim (plays)','After "See today\'s whim": the date, then the character comes to life, the whim rises under it, and the hold pebble draws itself in. Then it is simply Today.')));

/* ---------- the hold ---------- */
/* A soft, hand-drawn pebble. Holding pours watercolor into it from the bottom; the character crouches.
   At full, paint blooms across the whole screen and the character jumps. */
const FEELS=['brave','giddy','lucky','proud','awkward','relieved'];
const r8feel=(on)=>`<div class="fscroll"><span style="display:grid;justify-items:center;width:62px;flex:none"><span style="width:44px;height:44px;margin:3px;border-radius:22px;border:1.5px dashed rgba(21,22,26,.35);display:grid;place-items:center;font-size:22px;font-weight:300">+</span><span style="font-size:13px">Your own</span></span>${FEELS.map(f=>`<span style="display:grid;justify-items:center;width:62px;flex:none;${on&&on!==f?'opacity:.45':''}"><span style="width:50px;height:50px;position:relative;${on===f?'transform:translateY(-3px) scale(1.15)':''}">${ch('stranger',0,33,50,50,'left:0;top:0','data-feel="'+f+'"')}</span><span style="font-size:13px;font-weight:${on===f?600:400}">${f[0].toUpperCase()+f.slice(1)}</span></span>`).join('')}</div>`;
const r8noteBody=(o)=>`<div class="grab"></div>
  <div style="display:flex;justify-content:space-between;align-items:center;padding:0 6px"><span class="gc lg" aria-label="Close without a note">${IC.x}</span><span style="font-size:17px;font-weight:500">Add a note</span><span class="gc" style="background:var(--ink);color:#fff" aria-label="Save note">${IC.check}</span></div>
  <div style="position:relative;margin:6px auto 0;width:345px">${o.photo?sq('p237.jpg',345,'Your photo of a black puppy'):sqBox(`<div style="position:absolute;inset:0;border-radius:inherit;border:1.5px dashed rgba(21,22,26,.28)"></div><div class="abs" style="inset:0;display:grid;place-items:center;font-size:16px;gap:8px;align-content:center;justify-items:center">${IC.camera.replace('<svg','<svg style="width:26px;height:26px"')}Add a photo</div>`,345)}
   <div style="position:absolute;right:-6px;bottom:-26px;width:100px;height:90px">${ch('stranger',o.feel?0:2,60,100,90,'left:0;top:0',o.feel?'data-feel="'+o.feel+'"':'')}</div></div>
  <p style="margin:18px 12px 0;font-size:21px;font-weight:500;line-height:1.25;letter-spacing:-.015em;max-width:300px;color:${o.line?'var(--ink)':'rgba(60,60,67,.36)'}">${o.line||'Whose pet was it?'}${o.caret?'<span style="display:inline-block;width:2px;height:1.05em;background:#3478F6;vertical-align:-3px;margin-left:1px"></span>':''}</p>
  ${o.kb?'':`<div style="flex:1"></div>${r8feel(o.feel)}`}`;
const r8today=(o)=>{o=o||{};return phone(`${STAT()}${NAV(DATE,pinBtn())}
 <div class="abs" style="left:24px;right:24px;top:${o.top||206}px;display:flex;flex-direction:column;align-items:center;text-align:center">
  <div class="hopw" style="position:relative;width:180px;height:136px;${o.p?`transform:translateY(${o.p*8}px) scale(${1+o.p*.07},${1-o.p*.12});transform-origin:50% 100%`:''}">${ch('stranger',o.mood||0,72,180,136,'left:0;top:0','data-role="todaychar"')}</div>
  <p class="whim" style="max-width:300px;margin:12px auto 0">${R8W}</p>
  <div class="dots" style="margin-top:14px"><i class="on"></i><i></i></div>
 </div>
 ${o.friends||''}
 <div class="abs" style="left:0;right:0;bottom:122px;display:flex;justify-content:center">${r8hold(null,{live:o.live,p:o.p})}</div>
 <div class="r8edge" style="${o.p?'opacity:'+Math.min(1,o.p*1.25).toFixed(2):''}"></div>
 <canvas class="cv r8bloom" data-scene="bloom" style="position:absolute;inset:0;width:100%;height:100%;z-index:40;pointer-events:none"></canvas>
 ${o.live?`<div class="r8note" style="position:absolute;inset:0;z-index:45;pointer-events:none;opacity:0"><div class="dim"></div><div class="sheet lgs" style="top:70px;padding:14px 12px 26px;gap:12px">${r8noteBody({})}</div></div>`:''}
 ${o.live?`<div class="r8after" style="position:absolute;inset:0;z-index:39;opacity:0;pointer-events:none"><canvas class="wallc" data-wall="ground" data-seed="2" data-t="3"></canvas>${r8doneInner()}</div>`:''}
 <div class="r8cele" style="position:absolute;inset:0;z-index:41;pointer-events:none;opacity:0;background:rgba(236,240,255,.9);-webkit-backdrop-filter:blur(24px);backdrop-filter:blur(24px);display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center">
  <div style="position:relative;width:300px;height:240px">${ch('stranger',2,140,300,240,'left:0;top:0','data-role="celechar"')}</div>
  <p class="h1" style="font-size:30px;margin-top:6px">You did it.</p>
 </div>
 ${TABS('Today')}${HI()}`,null,o.id)};

/* friends-preview explorations */
const fA=`<div class="abs" style="left:0;right:0;bottom:250px;height:110px;display:flex;justify-content:center">
 ${['Maya','Jordan','Sam'].map((n,i)=>`<div style="position:relative;margin:0 -14px;transform:rotate(${[-9,1,10][i]}deg) translateY(${[10,0,12][i]}px)">${sqBox(`<img src="${['p1025','p837','p1062'][i]}.jpg" alt="" style="width:100%;height:100%;object-fit:cover;filter:blur(7px);transform:scale(1.25)">`,84,'box-shadow:0 0 0 .5px rgba(0,0,0,.06)')}<span style="position:absolute;left:-6px;top:-8px">${av(n,28,2)}</span></div>`).join('')}
</div><p class="abs" style="left:0;right:0;bottom:222px;text-align:center;margin:0;font-size:15px;font-weight:500">Maya, Jordan and Sam already did it</p>`;
const inkFace=(n,z)=>`<div style="position:relative;width:${z}px;height:${z}px"><img src="${AV[n]}" alt="${n}" style="position:absolute;inset:3px;width:${z-6}px;height:${z-6}px;border-radius:50%;object-fit:cover"><canvas class="cv" data-scene="ring" style="position:absolute;inset:-4px;width:${z+8}px;height:${z+8}px"></canvas></div>`;
const fB=`<div class="abs" style="left:0;right:0;top:170px;height:220px;pointer-events:none">
 ${[['Maya',34,40,56],['Jordan',296,30,52],['Sam',300,170,50]].map((a,i)=>`<span class="abs orb" style="left:${a[1]}px;top:${a[2]}px;animation-delay:${-i*1.3}s">${inkFace(a[0],a[3])}</span>`).join('')}
</div><p class="abs" style="left:0;right:0;bottom:232px;text-align:center;margin:0;font-size:15px;font-weight:500">Maya, Jordan and Sam did it today</p>`;
const fC=`<div class="abs" style="left:0;right:0;bottom:224px;display:flex;flex-direction:column;align-items:center;gap:8px">
 <div style="position:relative;width:132px;height:96px"><canvas class="cv" data-scene="envelope" style="position:absolute;inset:0;width:100%;height:100%"></canvas>
  <span class="abs" style="right:-6px;top:-8px;display:flex">${['Maya','Jordan','Sam'].map((n,i)=>`<span style="margin-left:${i?-9:0}px">${av(n,26,2)}</span>`).join('')}</span></div>
 <span style="font-size:15px;font-weight:500">3 notes from friends open when you're done</span></div>`;
const fD=`<div class="abs" style="left:24px;right:24px;bottom:238px;display:flex;align-items:center;justify-content:center;gap:10px">
 <div style="display:flex">${['Maya','Jordan','Sam'].map((n,i)=>`<span style="margin-left:${i?-8:0}px">${av(n,24,2)}</span>`).join('')}</div>
 <span style="font-size:15px;font-weight:500">Maya, Jordan and Sam did it</span></div>`;

/* ---------- done ---------- */
const post=(n,time,img,line,o)=>{o=o||{};return `<div style="display:grid;gap:10px">
 <div style="display:flex;align-items:center;gap:10px">${av(n,34)}<div style="flex:1;display:flex;align-items:baseline;gap:8px"><b style="font-size:16px;font-weight:500;letter-spacing:-.01em">${n==='Alex'?'You':n}</b><span style="font-size:14px;opacity:.5">${time}</span></div>${o.share?`<span class="gc lg" style="width:36px;height:36px" aria-label="Share">${IC.share.replace('<svg','<svg style="width:18px;height:18px"')}</span>`:''}</div>
 ${line?`<p style="margin:0;font-size:18px;line-height:1.3;letter-spacing:-.015em;font-weight:500">${line}</p>`:''}
 ${img?sq(img,353,'',''):''}
 ${o.react?`<div style="display:flex;gap:8px">${`<span class="btn lg" style="height:36px;width:48px;padding:0" aria-label="Like">${IC.heart.replace('<svg','<svg style="width:19px;height:19px"')}</span><span class="btn lg" style="height:36px;padding:0 14px;font-size:15px;gap:6px">${IC.reply.replace('<svg','<svg style="width:17px;height:17px"')}Reply</span>`}</div>`:''}
</div>`};
const r8head=`<div style="display:flex;align-items:center;gap:6px"><div style="position:relative;width:64px;height:58px;flex:none;margin-left:-8px">${ch('stranger',2,40,64,58,'left:0;top:0')}</div><p class="whim" style="font-size:21px;text-align:left">${R8W}</p></div>`;
const r8doneInner=(scroll)=>`${STAT()}${NAV(DATE,pinBtn())}
 <div class="abs" style="left:20px;right:20px;top:${scroll?-470:112}px;display:grid;gap:26px">
  ${r8head}
  ${post('Alex','9:12','p237.jpg','A puppy named Bean outside the laundromat.',{share:1})}
  <div style="display:flex;align-items:center;gap:10px">${av('Sam',34)}<span style="font-size:16px"><b style="font-weight:600">Sam</b> did it, no note</span><div style="position:relative;width:40px;height:34px;margin-left:auto">${ch('stranger',2,24,40,34,'left:0;top:0')}</div></div>
  ${post('Maya','2h','p1025.jpg','Asked if I could say hi to her pug. His name is Waffles.',{react:1})}
  ${post('Jordan','1h','p837.jpg','The bulldog at the bus stop. His owner looked so proud.',{react:1})}
 </div>
 <div class="abs" style="left:0;right:0;top:0;height:124px;z-index:9;-webkit-backdrop-filter:blur(14px);backdrop-filter:blur(14px);-webkit-mask-image:linear-gradient(#000 62%,transparent);mask-image:linear-gradient(#000 62%,transparent);background:rgba(240,243,247,.82);${scroll?'':'display:none'}"></div>
 <div class="abs" style="left:0;right:0;bottom:0;height:150px;z-index:9;-webkit-backdrop-filter:blur(8px);backdrop-filter:blur(8px);-webkit-mask-image:linear-gradient(transparent,#000 55%);mask-image:linear-gradient(transparent,#000 55%);background:rgba(240,243,247,.7)"></div>
 ${TABS('Today')}`;
const r8done=(scroll)=>phone(`${r8doneInner(scroll)}${HI()}`);

const r8pinMenu=phone(`${STAT()}${NAV(DATE,pinBtn())}
 <div class="abs" style="left:24px;right:24px;top:206px;display:flex;flex-direction:column;align-items:center;text-align:center;filter:blur(3px);opacity:.6"><div style="position:relative;width:180px;height:136px">${ch('stranger',0,72,180,136,'left:0;top:0')}</div><p class="whim" style="max-width:300px;margin:12px auto 0">${R8W}</p></div>
 <div class="abs lgs" style="right:14px;top:108px;width:246px;border-radius:26px;z-index:30;padding:6px;display:grid">${[[IC.pin,'Keep on Lock Screen'],[IC.qr,'Show my code']].map((a,i)=>`<div style="display:flex;align-items:center;gap:12px;padding:12px 14px;font-size:17px;${i?'border-top:.5px solid rgba(60,60,67,.14)':''}">${a[0].replace('<svg','<svg style="width:20px;height:20px"')}${a[1]}</div>`).join('')}</div>
 ${TABS('Today')}${HI()}`);
const r8todaySec=sec('Today and the hold','The whim, the character and one hand-drawn button. Hold it and paint pours in from the bottom while the character crouches like it is about to jump. At full, the paint blooms across the whole screen, the character leaps, and the note sheet slides up. No orange, no fingerprint, no ring.',
row(ref('r_flo.webp','Flo','Hold to commit, with the press itself as the feedback.',MOB('bc3e4b21-fe1b-4ce9-a8b5-90e01a4b3e2f'))+ref('r_open_cele.webp','Open','A full-screen moment after finishing, with one big shape in the middle.','https://mobbin.com/screens/6cd0d1d8-bdfa-4933-8d30-c9e2bd21ed28'),
 item(r8today({live:1,id:'r8live',friends:fB}),'Try the hold','Friends who already did it float around the whim with ink rings. Press and keep holding; let go early and the paint drains back out. At full, it celebrates and the note sheet slides up.')
 +item(r8today({p:.62,mood:1,friends:fB}),'Mid-hold','The pebble is two-thirds full and the character crouches. The edges of the screen start to blur and fill with the same paint, so the whole page leans into the bloom before it happens.')
 +item(r8done(),'Done','Your note is a post like your friends\'. Sam has no note, so he gets one line. No section header, no extra check.')
 +item(r8pinMenu,'The corner button','Tap it for two choices: keep today\'s whim on the Lock Screen, or show your code.')+item(r8done(1),'Scrolled','Photos are square with smooth corners. The line sits above the photo so it never gets lost.'))
);

/* ---------- note sheet ---------- */
const r8custom=phone(`${STAT()}<div class="dim"></div>
 <div class="sheet lgs" style="top:150px;padding:16px 20px 30px;gap:18px"><div class="grab"></div>
  <div style="display:flex;justify-content:space-between;align-items:center"><span class="gc lg">${IC.x}</span><span style="font-size:17px;font-weight:500">Your own feeling</span><span class="gc" style="background:var(--ink);color:#fff">${IC.check}</span></div>
  <div style="display:grid;justify-items:center;gap:8px"><div style="position:relative;width:120px;height:110px">${ch('stranger',0,72,120,110,'left:0;top:0','data-feel="giddy" data-pal="lucky"')}</div><p style="margin:0;font-size:24px;font-weight:500;letter-spacing:-.02em;padding:8px 16px;min-width:200px;text-align:center;border-radius:14px;background:rgba(255,255,255,.7);box-shadow:inset 0 0 0 .5px rgba(60,60,67,.18)">Starstruck<span style="display:inline-block;width:2px;height:1.05em;background:#3478F6;vertical-align:-3px;margin-left:1px"></span></p></div>
  <div style="display:grid;gap:10px"><span style="font-size:15px;font-weight:500">Face</span><div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px">${FEELS.map((f,i)=>`<span style="height:66px;position:relative;border-radius:16px;background:${i===1?'rgba(255,255,255,.8)':'rgba(255,255,255,.35)'};box-shadow:${i===1?'0 0 0 2px var(--ink)':'0 0 0 .5px rgba(60,60,67,.14)'}"><span style="position:absolute;inset:0;border-radius:16px;overflow:hidden"><span style="position:absolute;left:50%;top:50%;width:150px;height:140px;margin:-74px 0 0 -75px">${ch('stranger',0,150,150,140,'left:0;top:0','data-feel="'+f+'" data-fill="none"')}</span></span></span>`).join('')}</div></div>
  <div style="display:grid;gap:10px"><span style="font-size:15px;font-weight:500">Paint</span><div style="display:flex;justify-content:space-between">${['brave','giddy','lucky','proud','awkward','relieved'].map((f,i)=>`<span style="width:40px;height:40px;border-radius:20px;background:radial-gradient(circle at 35% 30%,${PAL[f].ramp[2]},${PAL[f].ramp[0]});${i===2?'box-shadow:0 0 0 3px #fff,0 0 0 5px var(--ink)':''}"></span>`).join('')}</div></div>
 </div>${HI()}`);
const r8sheet=(o)=>phone(`${STAT()}${NAV(DATE,pinBtn())}<div class="abs" style="left:20px;right:20px;top:112px">${r8head}</div><div class="dim"></div>
 <div class="sheet lgs" style="top:70px;padding:14px 12px 26px;gap:12px">${r8noteBody(o)}</div>${o.kb?KB:''}${HI()}`);
const r8share=phone(`${r8doneInner()}<div class="dim" style="background:rgba(20,26,40,.16)"></div>
 <div class="sheet lgs" style="top:556px;gap:14px;padding:16px 20px 30px"><div class="grab"></div>
  <p class="h2" style="font-size:22px;margin:4px 4px 2px">Who sees this note?</p>
  <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">${[[IC.people,'Friends',1],[IC.lock,'Only me',0]].map(a=>`<div style="border-radius:18px;padding:16px;display:grid;gap:10px;justify-items:start;background:${a[2]?'rgba(255,255,255,.85)':'rgba(255,255,255,.35)'};box-shadow:${a[2]?'0 0 0 2px var(--ink)':'0 0 0 .5px rgba(60,60,67,.14)'}">${a[0].replace('<svg','<svg style="width:24px;height:24px"')}<span style="font-size:17px;font-weight:500">${a[1]}</span></div>`).join('')}</div>
  <span class="btn" style="background:var(--ink);color:#fff">Done</span>
</div>${HI()}`);
const r8widgetAsk=phone(`${r8doneInner()}<div class="dim" style="background:rgba(20,26,40,.16)"></div>
 <div class="sheet lgs" style="top:430px;gap:14px;padding:16px 22px 30px;align-items:center;text-align:center"><div class="grab"></div>
  <div style="width:150px;margin-top:6px;transform:rotate(-3deg);text-align:left">${wSmall()}</div>
  <p class="h2" style="font-size:22px;margin:6px 0 0">See tomorrow's whim on your Home Screen</p>
  <div style="display:grid;gap:4px;width:100%"><span class="btn" style="background:var(--ink);color:#fff">Add the widget</span><span class="btn plain" style="height:40px">Not now</span></div></div>${HI()}`);
const r8notes=sec('Note sheet','Opens right after the hold. A taller glass sheet with no card inside it: the photo sits on the sheet, your line under it. The bottom row is only feelings. The character on the photo\'s corner is the one that changes: pick a feeling and it takes that face and paint. Who sees it comes on the next sheet.',
row(ref('r_retro.webp','Retro','"Add to your week": X on the left, check on the right, the photo as the big thing.','https://mobbin.com/screens/08a06068-a1fb-4fbd-a890-11ba8ab07de1'),
 item(r8sheet({}),'Opens after the hold','No feeling picked yet: the corner character is the day\'s own, cheering.')
 +item(r8sheet({photo:1,line:'Told a man his greyhound looked like a movie star. He said she knows.',caret:1,kb:1}),'Typing','The keyboard covers the feelings until you\'re done typing.')
 +item(r8sheet({photo:1,line:'Told a man his greyhound looked like a movie star. He said she knows.',feel:'giddy'}),'Picked Giddy','Stronger feelings now: brave, giddy, lucky, proud, awkward, relieved. Your own is first; Awkward and Relieved come into view when you scroll. The corner character takes the feeling\'s face and paint.')+item(r8custom,'Your own feeling','Name it, pick a face and a paint. It\'s saved for next time.')
 +item(r8share,'Then: who sees it','Asked here instead of on the note: Friends or Only me. On Reach out and Say it days, a Send in Messages button sits next to Done so you can send it to the person it was for. Sharing anywhere else is the share icon on your post.')+item(r8widgetAsk,'Day 3, if you skipped it','Only if you skipped it in onboarding, and only on your third day, so asks never stack: day 1 asks you to sign in, day 2 asks about a morning reminder, day 3 about the widget. One ask per day at most; the widget lives in Settings after that.')));

/* ---------- You ---------- */
const calGrid=(d,z,today)=>{let h=['S','M','T','W','T','F','S'].map(x=>`<span style="text-align:center;font-size:12px;font-weight:500;opacity:.45">${x}</span>`).join('')+'<div></div><div></div>';
 for(let i=1;i<=31;i++){const v=d[i];h+=`<div style="display:grid;justify-items:center;gap:3px"><div style="width:${z}px;height:${z}px;position:relative">${v?(v[0]==='p'?sq(v+'.jpg',z):ch(v.slice(2),2,z*.68,z,z,'left:0;top:0')):''}</div><span style="font-size:12px;font-weight:${i===today?600:400};opacity:${v?1:.4}">${i}</span></div>`}
 return `<div style="display:grid;grid-template-columns:repeat(7,1fr);row-gap:10px">${h}</div>`};
const MYDAYS={1:'p1025',2:'k:reach',4:'p837',5:'k:share',6:'p1062',8:'k:say',9:'p1011',11:'k:wander',12:'p1080',13:'k:stranger',15:'p237',16:'k:reach',18:'p1035',20:'p237'};
const topR=(dot)=>`<div class="lg" style="display:flex;border-radius:22px;padding:0 4px;height:44px;align-items:center"><span style="width:40px;height:40px;display:grid;place-items:center;position:relative" aria-label="Friends">${IC.people.replace('<svg','<svg width="21" height="21"')}${dot?'<i style="position:absolute;right:5px;top:6px;width:9px;height:9px;border-radius:5px;background:#E5484D;box-shadow:0 0 0 2px #fff"></i>':''}</span><span style="width:40px;height:40px;display:grid;place-items:center" aria-label="Settings">${gear.replace('<svg','<svg width="21" height="21"')}</span></div>`;
const monthHead=(m)=>`<div style="display:flex;align-items:center;justify-content:space-between"><b style="font-size:21px;font-weight:500;letter-spacing:-.02em">${m}</b><div style="display:flex;gap:6px">${[0,1].map(f=>`<span class="gc lg" style="width:36px;height:36px" aria-label="${f?'Next month':'Previous month'}"><span style="display:grid;width:17px;height:17px;${f?'transform:scaleX(-1)':''}">${IC.back.replace('<svg','<svg width="17" height="17"')}</span></span>`).join('')}</div></div>`;
const r8you=phone(`${STAT()}<div class="nav"><span></span>${topR(1)}</div>
 <div class="abs" style="left:20px;right:20px;top:116px;display:grid;gap:22px">
  <div style="display:flex;align-items:center;gap:12px">${av('Alex',52)}<b style="font-size:22px;font-weight:500;letter-spacing:-.02em">Alex</b></div>
  ${monthHead('December')}${calGrid(MYDAYS,44,20)}
 </div>${TABS('You')}${HI()}`);
const r8day=phone(`${STAT()}${NAV('Sunday, Dec 13','',`<span class="gc lg">${IC.back}</span>`)}
 <div class="abs" style="left:20px;right:20px;top:112px;display:grid;gap:24px">
  <div style="display:flex;align-items:center;gap:6px"><div style="position:relative;width:60px;height:54px;flex:none;margin-left:-8px">${ch('stranger',2,38,60,54,'left:0;top:0')}</div><p class="whim" style="font-size:20px">Thank a worker by name.</p></div>
  ${post('Alex','8:40',null,'Thanked the crossing guard, Denise. She waved with both hands.',{})}
  ${post('Maya','Dec 13','p1080.jpg','Wrote a note for the farmers market guy.',{})}
 </div>${TABS('You')}${HI()}`);
const FRDAYS={3:'p1025',6:'k:say',7:'p1062',10:'k:share',13:'p1080',14:'k:reach',17:'p837',19:'k:wander',20:'p1025'};
const r8friend=phone(`${STAT()}${NAV('','<span class="gc lg" aria-label="More">'+IC.more+'</span>',`<span class="gc lg">${IC.back}</span>`)}
 <div class="abs" style="left:20px;right:20px;top:112px;display:grid;gap:22px">
  <div style="display:flex;align-items:center;gap:14px"><div style="position:relative;width:64px;height:64px"><img src="${AV.Maya}" alt="Maya" style="position:absolute;inset:4px;width:56px;height:56px;border-radius:50%;object-fit:cover"><canvas class="cv" data-scene="ring" style="position:absolute;inset:-3px;width:70px;height:70px"></canvas></div><b style="font-size:24px;font-weight:500;letter-spacing:-.02em">Maya</b></div>
  ${monthHead('December')}${calGrid(FRDAYS,44,20)}
 </div>
 <div class="abs lgs" style="right:14px;top:108px;width:220px;border-radius:22px;z-index:30;padding:4px;display:grid">${[['Mute','',''],['Remove friend','',''],['Block','','#D33'],['Report','','#D33']].map((a,i)=>`<div style="padding:12px 14px;font-size:17px;color:${a[2]||'inherit'};${i?'border-top:.5px solid rgba(60,60,67,.14)':''}">${a[0]}</div>`).join('')}</div>
 ${TABS('You')}${HI()}`);
const r8friends=phone(`${STAT()}${NAV('Friends',`<span class="gc lg" aria-label="Invite friends">${S('<path d="M12 5v14M5 12h14"/>')}</span>`,`<span class="gc lg">${IC.back}</span>`)}
 <div class="abs" style="left:16px;right:16px;top:118px;display:grid;gap:22px">
  <div class="grp" style="padding:14px 16px;display:grid;gap:12px"><div style="display:flex;align-items:center;gap:12px">${av('Priya',44)}<div style="flex:1"><b style="font-size:16px;font-weight:500">Priya</b> <span style="font-size:15px">wants to be friends</span></div></div>
   <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px"><span class="btn" style="height:42px;font-size:16px;background:var(--ink);color:#fff">Accept</span><span class="btn lg" style="height:42px;font-size:16px">Ignore</span></div></div>
  <div class="grp">${['Maya','Jordan','Sam'].map((n,i)=>`<div style="display:flex;align-items:center;gap:12px;padding:10px 16px;${i?'border-top:.5px solid rgba(60,60,67,.12)':''}">${av(n,40)}<span style="flex:1;font-size:17px">${n}</span>${IC.chev}</div>`).join('')}</div>
  <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px"><span class="btn lg" style="gap:8px;font-size:16px">${IC.msg.replace('<svg','<svg style="width:18px;height:18px"')}Invite</span><span class="btn lg" style="gap:8px;font-size:16px">${IC.qr.replace('<svg','<svg style="width:18px;height:18px"')}My code</span></div>
 </div>${HI()}`);
const r8settings=phone(`${STAT()}${NAV('Settings','',`<span class="gc lg">${IC.back}</span>`)}
 <div class="abs" style="left:16px;right:16px;top:112px;display:grid;gap:8px">
  ${[['',[['Daily whim','8:00 AM'],['Home Screen widget','']]],['Privacy',[['Who sees my notes','Friends'],['Who can add me','Code and invites'],['Blocked','']]],['',[['References',''],['Account','Apple']]]].map(g=>`${g[0]?`<span style="font-size:13px;opacity:.55;margin:10px 16px 0">${g[0]}</span>`:'<span style="height:6px"></span>'}<div class="grp">${g[1].map((r,i)=>`<div style="display:flex;align-items:center;padding:13px 16px;gap:10px;${i?'border-top:.5px solid rgba(60,60,67,.12)':''}"><span style="flex:1;font-size:17px">${r[0]}</span><span style="font-size:17px;opacity:.5">${r[1]}</span>${IC.chev}</div>`).join('')}</div>`).join('')}
 </div>${HI()}`);
const ia=`<div class="note" style="max-width:760px;display:grid;gap:6px;font-size:15px;line-height:1.5">
 <div><b>Today</b> is the feed, for today only: the whim, the hold, then your note and your friends' notes. There is no endless feed.</div>
 <div><b>You</b> is the past: your month (arrows or swipe to change month). Tap a day to open it: that day's whim, your note and friends' notes from that day.</div>
 <div>Top right of You: <b>Friends</b> (requests, your friends, Invite) and <b>Settings</b> (reminder time, widget, Privacy, References, account). Tap a friend to see their month of shared notes; Mute, Remove, Block and Report are in their menu.</div>
 <div><b>Privacy</b>: who sees your notes (Friends or Only me, changeable per note), who can add you (your code and invite links, or invites only), and blocked people.</div></div>`;
const r8youSec=sec('You, Friends and Settings','Two tabs. Friends and Settings share one glass button group at the top right of You. The month has arrows; tapping a day opens it. Tapping a friend opens their month.',
 ia+row(ref('r_ig_archive.webp','Instagram','Stories archive: a month grid with a photo on each day that has one.','https://mobbin.com/screens/85dd8f5d-d1d9-4567-bb75-7ed72ebeb7e5'),
 item(r8you,'You','Month arrows at the right of the month name. No count. Friends and Settings together at the top right.')
 +item(r8day,'A day','Tap the 13th: that day\'s whim, your note and friends\' notes from that day.')
 +item(r8friends,'Friends','Just a list: requests on top, then your friends. What they did today lives on Today, not here. Tap a friend to see their month. Invite and your code sit at the bottom.')
 +item(r8friend,'A friend','Maya\'s month of shared notes. Her menu has Mute, Remove friend, Block and Report.')
 +item(r8settings,'Settings','Privacy has its own group. The widget how-to and References live here too.')));

/* ---------- friends widget, restyled ---------- */
const r8fw=`<div class="item"><div style="width:364px;height:170px;border-radius:24px;overflow:hidden;display:grid;grid-template-columns:1fr 1fr;gap:6px;padding:6px;background:rgba(255,255,255,.3);-webkit-backdrop-filter:blur(20px);backdrop-filter:blur(20px)">
 ${[['Maya','p1025','Said hi to Waffles.'],['Jordan','p837','The bus stop bulldog.']].map(a=>`<div style="position:relative;border-radius:19px;overflow:hidden"><img src="${a[1]}.jpg" alt="" style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover"><div style="position:absolute;inset:0;background:linear-gradient(transparent 40%,rgba(0,0,0,.55))"></div>
  <span style="position:absolute;left:8px;top:8px">${av(a[0],26,2)}</span>
  <p style="position:absolute;left:10px;right:10px;bottom:9px;margin:0;color:#fff;font-size:14px;font-weight:600;line-height:1.2;letter-spacing:-.01em">${a[2]}</p></div>`).join('')}
</div><p class="cap"><b>Friends widget, restyled</b>The grey pill is gone. Each note gets its owner's face in the corner and the line in the app's own type on a soft shade.</p></div>`;
const r8wall=`<div class="wallbox" style="max-width:820px;padding:40px;display:flex;justify-content:center"><img src="p1035.jpg" alt="" style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover"><div style="position:absolute;inset:0;background:rgba(10,14,22,.3)"></div><div style="position:relative">${r8fw}</div></div>`;

/* ---------- characters + motion ---------- */
const r8chars=sec('Characters','Same cast, now painted like real watercolor: the wash is uneven, pigment pools at the edge, one side fades toward the paper, and the paper\'s grain shows. The edges wobble a little, as if done by hand.',
`<div class="cast">${KINDS.map(k=>`<div class="ck"><div class="stage">${ch(k,0,104,200,170,'left:50%;top:0;margin-left:-100px')}</div><h3>${KN[k]}</h3></div>`).join('')}</div>
<div class="row" style="margin-top:24px"><div class="demo" style="background:transparent;box-shadow:none"><h3>Coming to life</h3><div style="position:relative;width:220px;height:180px">${ch('wander',0,104,220,180,'left:0;top:0','data-role="revealdemo" data-rv="1"')}</div><p>Paint splashes in, the outline draws itself, the face appears, then arms and sun rays grow outward from the body. 1.1 s total.</p></div></div>`);
const r8motion=`<div class="tw" style="margin-top:28px"><table class="tok"><tr><th>Token</th><th>Curve</th><th>Used for</th></tr>
<tr><td>swap.word</td><td>Old word slides up 14 pt and fades in 200 ms; new word rises from 14 pt below, 360 ms, <code>cubic-bezier(.2,.9,.3,1)</code>. Fixed slot, one color, nothing reflows.</td><td>Onboarding word</td></tr>
<tr><td>come.alive</td><td>Paint 0–330 ms <code>ease-out-cubic</code> with a small swell; outline draws 240–600 ms; face 550–790 ms with a slight overshoot; arms, rays and sparkles grow out 730–1100 ms</td><td>Any new character</td></tr>
<tr><td>hold.fill</td><td>1200 ms, <code>cubic-bezier(.45,0,.2,1)</code>; paint rises and swells; character squash grows with it; light haptic ticks that speed up</td><td>The I did it pebble</td></tr>
<tr><td>hold.bloom</td><td>80 ms freeze, then paint blooms from the pebble to the full screen, 900 ms <code>cubic-bezier(.16,1,.3,1)</code>; character springs up (response .5, damping .5) with ink sparks and paint drops; holds 1.2 s; fades into Done over 500 ms</td><td>Finishing</td></tr>
</table></div>`;

/* ---------- intro + decisions ---------- */
const r8intro=`<header class="intro"><h1>Whims, round 10</h1>
 <p>Your notes on round 8. Allo is lighter now, corners are tighter, and every onboarding picture plays once when its screen opens.</p>
 <div class="changes">
  <div class="chg"><b>Onboarding tells three different things</b>Other people want to hear from you more than you think, it lifts your own day, and a new whim each day keeps it working. Then everyone gets the same whim, with friends' faces orbiting.</div>
  <div class="chg"><b>A splash into the first whim</b>The character comes to life, the whim rises, the pebble draws in.</div>
  <div class="chg"><b>The hold opens the note sheet</b>Then the next sheet asks who sees it.</div>
  <div class="chg"><b>A simpler note sheet</b>No card inside the sheet, one row of feelings, and the corner character shows the feeling you pick.</div>
  <div class="chg"><b>A fuller You</b>Month arrows, a day view, friends' months, privacy settings.</div>
  <div class="chg"><b>Characters come alive inside out</b>Outline, then face, then arms and rays grow out.</div>
 </div></header>`;

/* ---------- round 8 scenes ---------- */
PAL.hold={ramp:['#5A78E6','#8FA8FF','#C3CEFF','#E5E9FF','#F8F9FF'],ang:.9,light:1};
(()=>{const p=PAL.hold,labs=p.ramp.map(toLab),g=[];const dx=Math.cos(p.ang),dy=Math.sin(p.ang);
 for(let y=0;y<4;y++)for(let x=0;x<4;x++){const u=x/3-.5,v=y/3-.5;let t=.5+(u*dx+v*dy)*1.05+.16*Math.sin(x*1.7+y*2.3+p.ang*3);const rib=Math.exp(-Math.pow((u*dy-v*dx)-.08,2)/.05);t=t*(1-.55*rib)+.98*.55*rib;g.push(...rampAt(labs,t))}GRID.hold=new Float32Array(g)})();
const circ=(cx,cy,rx,ry,n,R,j)=>{const o=[];for(let i=0;i<n;i++){const a=i/n*Math.PI*2;const k=1+(j||0)*(Math.sin(a*3+R)*.6+Math.sin(a*5+R*2)*.4);o.push([cx+Math.cos(a)*rx*k,cy+Math.sin(a)*ry*k])}return o};
SCENES.pool=(c,W,H,t,r,cv)=>{paint(c,circ(W/2,H/2,W*.42,H*.4,40,W%7,.05),cv.dataset.pal,t,W%9+3)};
SCENES.road=(c,W,H,t,r)=>{const x0=34,y0=H*.56;
 const up=[[x0,y0],[W*.28,y0-8],[W*.46,H*.44],[W*.62,H*.33],[W*.74,H*.26]],dn=[[x0,y0],[W*.3,y0+12],[W*.48,H*.7],[W*.62,H*.76],[W*.72,H*.79]];
 line(c,dn,r,3.2,'rgba(22,23,28,.3)');line(c,up,r,4);
 c.save();c.globalAlpha=.55;drawChar(c,'stranger',W*.82,H*.82,40,t,r,{mood:1,fill:'none',col:'#8A8D96'});c.restore();
 drawChar(c,'stranger',W*.84,H*.2,64,t,r,{mood:2})};
SCENES.envelope=(c,W,H,t,r)=>{const L=10,R=W-10,T=16,B=H-8;paint(c,[[L,T],[R,T],[R,B],[L,B]].flatMap((p,i,a)=>lerpPts(p,a[(i+1)%4],6)),'hold',t,8);
 mk(c,polyPts([[L,T],[R,T+1],[R,B],[L+1,B]],3),r,3.4,true);line(c,[[L+2,T+2],[W/2,H*.58],[R-2,T+3]],r,3);
 c.save();c.translate(W/2,H*.58);paint(c,circ(0,0,11,10,18,2,.06),'say',t,4);c.restore()};
const PEB=(W,H)=>{const o=[];const n=60;for(let i=0;i<n;i++){const a=i/n*Math.PI*2,ca=Math.cos(a),sa=Math.sin(a);const k=1+.035*Math.sin(a*3+1)+.02*Math.sin(a*5);o.push([W/2+(W/2-16)*Math.sign(ca)*Math.pow(Math.abs(ca),.55)*k,H/2+(H/2-16)*Math.sign(sa)*Math.pow(Math.abs(sa),.8)*k])}return o};
SCENES.pebble=(c,W,H,t,r,cv)=>{const p=cv._p!=null?cv._p:+(cv.dataset.p||0);const B=PEB(W,H);
 c.save();smooth(c,B,true);c.fillStyle='rgba(255,255,255,.62)';c.fill();c.restore();
 if(p>0){c.save();smooth(c,B,true);c.clip();const lvl=H-14-(H-28)*p;const wav=[];for(let x=-10;x<=W+10;x+=12)wav.push([x,lvl+Math.sin(x*.05+t*6)*3*(1-p)]);paint(c,[...wav,[W+10,H+10],[-10,H+10]],'hold',t,3,{scale:1});c.restore()}
 mk(c,B.filter((_,i)=>i%4===0),r,3.4,true)};
SCENES.bloom=(c,W,H,t,r,cv)=>{const b=cv._b;if(b==null||b<=0)return;const cx=W/2,cy=H-160;const R=Math.hypot(W,H)*1.05*b;
 c.globalAlpha=cv._a==null?1:cv._a;paint(c,circ(cx,cy-(cy-H/2)*b,R,R*.96,48,3,.06),'hold',t,6);
 const Rr=rng(77);for(let i=0;i<14;i++){const a=Rr()*Math.PI*2,d=(.25+Rr()*.5)*Math.min(W,H)*b;const z=(4+Rr()*10)*b;paint(c,circ(W/2+Math.cos(a)*d,H*.42+Math.sin(a)*d,z,z,14,i,.12),['say','reach','share','wander'][i%4],t,i)}
 c.globalAlpha=1};

/* ---------- code + asks, rebuilt on the round 8 screens ---------- */
const r8code=sec('Your code','For the person in front of you. Today\'s whim on top, so the code explains itself, then the QR with today\'s character in the middle and your name. Scanning sends a friend request; invite links sent in Messages make you friends right away.',
row(ref('r_lapse.webp','Lapse','QR as the hero, your name inside the same card, almost nothing else.',MOB('2d8996ab-d88d-4c88-901d-26ee1592cc7c')),
 item(codeScr,'Your code','Opens from the Live Activity, the Lock Screen circle, the widget\'s QR button or the corner menu on Today.')+item(scanCam,'Someone scans it','Their Camera offers to open Whims, or the App Store.')+item(scanOpen,'What they see first','Today\'s whim, from you, before any setup.')+item(r8friends,'After they sign in','The request waits at the top of Friends, with a red dot on the Friends button in You.')));
const r8signIn=phone(`${r8doneInner()}<div class="dim" style="background:rgba(0,0,0,.14)"></div>
 <div class="sheet lgs" style="top:536px"><div class="grab"></div>
  <p class="h2" style="margin:8px 0 22px;font-size:23px">Sign in to add friends and keep your past whims.</p>
  <div style="display:grid;gap:10px"><span class="btn" style="background:#000;color:#fff">${IC.apple}Sign in with Apple</span><span class="btn" style="background:#fff;color:#1f1f1f;box-shadow:inset 0 0 0 1px rgba(0,0,0,.14)">${IC.google}Continue with Google</span><span class="btn plain" style="height:44px">Not now</span></div>
 </div>${HI()}`);
const r8notif=phone(`${r8doneInner()}<div class="dim" style="background:rgba(0,0,0,.14)"></div>
 <div class="sheet lgs" style="top:356px"><div class="grab"></div>
  <div style="border-radius:26px;padding:14px 16px;display:grid;grid-template-columns:40px 1fr auto;gap:12px;align-items:start;background:rgba(255,255,255,.75);margin-top:4px">
   ${appIcon('whims',40)}
   <div style="display:grid;gap:2px"><b style="font-size:15px;font-weight:600">Whims</b><span style="font-weight:600;font-size:19px;line-height:1.22;letter-spacing:-.015em;margin-top:2px">Say good morning to someone you pass.</span></div>
   <span style="font-size:13px;opacity:.5">8:00 AM</span></div>
  <p class="h2" style="margin:22px 0 14px;font-size:23px">Get the whim each morning?</p>
  <div style="display:flex;justify-content:space-between;align-items:center;padding:12px 16px;border-radius:18px;background:rgba(255,255,255,.75);font-size:17px">Time<span style="background:rgba(118,118,128,.12);padding:6px 11px;border-radius:9px">8:00 AM</span></div>
  <div style="flex:1"></div><span class="btn" style="background:var(--ink);color:#fff">Turn on</span><span class="btn plain" style="height:44px;margin-top:4px">Not now</span>
 </div>${HI()}`);
const r8asks=sec('Sign in and notifications','One ask per day, never at launch: sign in after your first done, the reminder after your second day\'s done, the widget on day three. Sign in also shows the first time you tap Invite friends. Widgets work without an account.',
row(ref('r_calai.webp','Cal AI','A short sheet: title, Apple in black, Google in white with a border.',MOB('8c9a9d91-341f-4c2d-875d-ee50364437d2')),
 item(r8signIn,'Sign in, once, after the first done','One sentence says what you get. Apple first, Google second, Not now.')+item(r8notif,'Morning notification','The preview shows tomorrow\'s whim, so you see exactly what arrives at 8.')));

/* ---------- round 9 scenes ---------- */
PAL.grey={ramp:['#8D929C','#AEB2BA','#CDD0D6','#E6E8EC','#F6F7F8'],ang:.7,light:.8};
(()=>{for(const key of ['grey']){const p=PAL[key],labs=p.ramp.map(toLab),g=[];const dx=Math.cos(p.ang),dy=Math.sin(p.ang);
 for(let y=0;y<4;y++)for(let x=0;x<4;x++){const u=x/3-.5,v=y/3-.5;let t=.5+(u*dx+v*dy)*1.05+.16*Math.sin(x*1.7+y*2.3+p.ang*3);const rib=Math.exp(-Math.pow((u*dy-v*dx)-.08,2)/.05);t=t*(1-.55*rib)+.98*.55*rib;g.push(...rampAt(labs,t))}GRID[key]=new Float32Array(g)}})();
SCENES.ring=(c,W,H,t,r)=>{mk(c,circ(W/2,H/2,W/2-3,H/2-3,22,1,.02),r,2.4,true)};
SCENES.sparks=(c,W,H,t,r,cv)=>{const g=cv._g==null?1:cv._g;if(g<=0)return;const cx=W/2,cy=H/2;
 for(let i=0;i<9;i++){const a=i/9*Math.PI*2-.3;if(Math.sin(a)>.55)continue;const r0=W*.36,r1=r0+W*.08*g;line(c,[[cx+Math.cos(a)*r0,cy+Math.sin(a)*r0],[cx+Math.cos(a)*r1,cy+Math.sin(a)*r1]],r,2.6)}};
const cutPath=(pts,u)=>{if(u>=1)return pts;const n=(pts.length-1)*u;const i=Math.floor(n),f=n-i;const o=pts.slice(0,i+1);if(i<pts.length-1)o.push([pts[i][0]+(pts[i+1][0]-pts[i][0])*f,pts[i][1]+(pts[i+1][1]-pts[i][1])*f]);return o};
SCENES.road=(c,W,H,t,r,cv)=>{const u=cv&&cv._dp!=null?cv._dp:1;const x0=34,y0=H*.56;
 const up=[[x0,y0],[W*.28,y0-8],[W*.46,H*.44],[W*.62,H*.33],[W*.74,H*.26]],dn=[[x0,y0],[W*.3,y0+12],[W*.48,H*.7],[W*.62,H*.76],[W*.72,H*.79]];
 if(u>.02){line(c,cutPath(dn,u),r,3.2,'rgba(22,23,28,.3)');line(c,cutPath(up,u),r,4)}
 if(u>.85){const g=(u-.85)/.15;c.save();c.globalAlpha=.55*g;drawChar(c,'say',W*.82,H*.82,40,t,r,{mood:1,fill:'none',col:'#8A8D96'});c.restore();
  drawChar(c,'stranger',W*.84,H*.2,64,t,r,{mood:2,rv:g})}};
