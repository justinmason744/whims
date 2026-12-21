
/* ================= ROUND 8 ================= */
const ICI=S('<circle cx="12" cy="12" r="8.5"/><path d="M12 11v5M12 8h.01"/>');
const gear=S('<circle cx="12" cy="12" r="2.8"/><path d="M10.4 3.6h3.2l.5 2.3 1.6.9 2.2-.8 1.6 2.8-1.7 1.6v1.8l1.7 1.6-1.6 2.8-2.2-.8-1.6.9-.5 2.3h-3.2l-.5-2.3-1.6-.9-2.2.8-1.6-2.8 1.7-1.6v-1.8L4.5 8.8l1.6-2.8 2.2.8 1.6-.9z"/>');
const R8W='Compliment someone\'s pet.';

/* ---------- onboarding ---------- */
const WORDS=[['dare','stranger'],['hello','reach'],['favor','share'],['compliment','say'],['adventure','wander']];
const obTop=(n,info)=>`${STAT()}<div class="abs" style="left:24px;right:24px;top:62px;display:flex;gap:6px;z-index:5">${[1,2,3,4,5,6].map(i=>`<i style="flex:1;height:3px;border-radius:2px;background:${i<=n?'var(--ink)':'rgba(60,60,67,.14)'}"></i>`).join('')}</div>
 ${info?`<span class="abs qinfo" style="left:14px;top:74px;width:44px;height:44px;display:grid;place-items:center;color:rgba(60,60,67,.38);z-index:5" aria-label="About the research">${ICI.replace('<svg','<svg style="width:22px;height:22px"')}</span>`:''}
 ${n>1?`<span class="abs" style="right:20px;top:74px;font-size:17px;color:var(--ink);font-weight:500;z-index:5;height:44px;display:flex;align-items:center">Skip</span>`:''}`;
const obHead=(t,top)=>`<div class="abs" style="left:32px;right:32px;top:${top||560}px;text-align:center"><p class="h1" style="font-size:26px">${t}</p></div>`;
const obNext=(l)=>`<div class="abs" style="left:20px;right:20px;bottom:44px"><span class="btn lg" style="color:var(--ink)">${l||'Next'}</span></div>`;
const r8ob1=phone(`${obTop(1)}
 <div class="abs" style="left:24px;right:24px;top:228px;text-align:center"><p class="h1" style="font-size:28px">A whim is a small</p></div>
 <div class="abs wslot" style="left:0;right:0;top:274px;height:250px;display:flex;flex-direction:column;align-items:center">
  <div style="position:relative;width:200px;height:150px">${ch('stranger',0,92,200,150,'left:0;top:0','data-rv="1" data-role="obchar"')}</div>
  <div style="height:56px;width:100%;position:relative;overflow:hidden"><p class="h1 obword" style="position:absolute;left:0;right:0;top:6px;text-align:center;font-size:34px;font-weight:700">dare</p></div>
 </div>
 <div class="abs" style="left:24px;right:24px;top:484px;text-align:center"><p class="h1" style="font-size:28px">that makes someone's day, including yours.</p></div>
 ${obNext()}${HI()}`,null,'ob1live');

/* 2: reaching out. Two paint pools: the one you expect is small, the real one spills over. */
const pool=(k,sz,cap,mood,extra)=>`<div style="display:grid;justify-items:center;gap:6px;${extra||''}"><div style="position:relative;width:${sz}px;height:${sz}px"><canvas class="cv" data-scene="pool" data-pal="${k}" style="position:absolute;inset:0;width:100%;height:100%"></canvas>${mood!=null?ch('reach',mood,sz*.42,sz,sz,'left:0;top:0','data-fill="none"'):''}</div><span style="font-size:15px;font-weight:600;letter-spacing:-.01em;text-align:center;max-width:150px;line-height:1.25">${cap}</span></div>`;
const r8ob2=(sheet)=>phone(`${obTop(2,1)}
 <div class="abs" style="left:20px;right:20px;top:170px;height:340px;display:flex;align-items:flex-end;justify-content:center;gap:14px">
  ${pool('fine',118,'How glad you think they\'ll be',0,'margin-bottom:22px')}${pool('reach',214,'How glad they are',2)}
 </div>
 ${obHead('People like hearing from you more than you think.',548)}${obNext()}
 ${sheet?`<div class="dim" style="background:rgba(20,26,40,.16)"></div><div class="sheet lgs" style="top:476px;gap:10px;padding:22px 26px 30px"><div class="grab"></div>
  <p class="h2" style="font-size:21px;margin:6px 0 2px">Studies show people like hearing from you more than you think.</p>
  <p style="margin:0;font-size:16px;line-height:1.42;letter-spacing:-.01em">Across experiments with thousands of people, those who sent a quick "thinking of you" or a thank-you guessed the other person would barely care. The people who got them were much happier, and far less awkward about it, than the senders expected.</p>
  <span style="display:flex;align-items:center;gap:6px;font-size:15px;font-weight:600;color:#2F6FE4;margin-top:6px">Sources are in Settings → References</span></div>`:''}${HI()}`);

/* 3: strangers. A wobbly drawn road; what you expect sags, what you feel climbs. */
const r8ob3=phone(`${obTop(3,1)}
 <div class="abs" style="left:0;right:0;top:150px;height:360px"><canvas class="cv" data-scene="road" style="position:absolute;inset:0;width:100%;height:100%"></canvas>
  <span class="abs" style="right:22px;top:330px;font-size:15px;font-weight:500;opacity:.6">What you expect</span>
  <span class="abs" style="right:22px;top:112px;font-size:15px;font-weight:600">How it feels</span></div>
 ${obHead('Talking to strangers feels better than we think.',548)}${obNext()}${HI()}`);

/* 4: variety. The same act every day fades; a different one keeps lifting you. */
const r8ob4=phone(`${obTop(4,1)}
 <div class="abs" style="left:20px;right:20px;top:160px;height:360px">
  <div class="abs" style="left:0;right:0;top:0;height:150px">
   ${KINDS.map((k,i)=>ch(k,i===4?2:0,44,70,70,`left:${4+i*68}px;top:${90-i*22}px`,'data-stair="'+i+'"')).join('')}
  </div>
  <div class="abs" style="left:0;right:0;top:226px;height:90px">
   ${[0,1,2,3,4].map(i=>ch('share',0,44,70,70,`left:${4+i*68}px;top:${4+i*6}px;opacity:${(1-i*.19).toFixed(2)}`,'data-fill="'+(i>2?'none':'')+'"')).join('')}
  </div>
  <span class="abs" style="left:4px;top:172px;font-size:15px;font-weight:600">A different one each day</span>
  <span class="abs" style="right:0;top:338px;font-size:15px;font-weight:500;opacity:.55">The same one every day</span>
 </div>
 ${obHead('Small kind acts lift your mood most when they change from day to day.',548)}${obNext()}${HI()}`);

const r8ob5=phone(`${obTop(5)}
 <div class="abs" style="left:24px;right:24px;top:190px;display:grid;justify-items:center;gap:18px">
  <div style="position:relative;width:200px;height:150px">${ch('stranger',0,90,200,150,'left:0;top:0')}</div>
  <p class="whim" style="text-align:center;max-width:280px">${R8W}</p>
  <div style="display:flex;align-items:center;gap:0;margin-top:14px">${['Maya','Jordan','Sam','Priya'].map((n,i)=>`<span style="margin-left:${i?-10:0}px">${av(n,36,2.5)}</span>`).join('')}<span style="margin-left:12px;font-size:15px;font-weight:500">41,208 people did it today</span></div>
 </div>
 ${obHead('Everyone gets the same whim each day.',548)}${obNext("See today's whim")}${HI()}`);

/* 6: add the widget (Locket's page) */
const r8ob6=phone(`${obTop(6)}
 <div class="abs" style="left:58px;right:58px;top:130px;height:400px;border-radius:44px;overflow:hidden;transform:rotate(-4deg);box-shadow:0 0 0 7px #1d1e22,0 30px 60px -30px rgba(20,30,50,.5)">
  <img src="p1035.jpg" alt="" style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;transform:scale(1.3)"><div style="position:absolute;inset:0;background:rgba(10,14,22,.22)"></div>
  <div style="position:absolute;left:18px;top:40px;width:128px;height:128px;border-radius:26px;overflow:hidden;background:rgba(255,255,255,.86);-webkit-backdrop-filter:blur(14px);backdrop-filter:blur(14px);padding:12px;display:flex;flex-direction:column;justify-content:space-between">
   <div style="position:relative;width:44px;height:40px">${ch('stranger',0,28,44,40,'left:0;top:0')}</div><p style="margin:0;font-size:14px;font-weight:600;line-height:1.18;letter-spacing:-.01em">${R8W}</p></div>
  <div style="position:absolute;right:16px;top:40px;display:grid;grid-template-columns:repeat(2,44px);gap:16px 14px">${['#61C554','#3A8EF6','#F5C342','#ECECEC'].map(c=>`<i style="width:44px;height:44px;border-radius:12px;background:${c};display:block;opacity:.92"></i>`).join('')}</div>
  <div style="position:absolute;left:18px;right:16px;top:196px;display:grid;grid-template-columns:repeat(4,44px);justify-content:space-between;gap:16px">${['#FF6B57','#FFFFFF','#8E8EF0','#2C2C2E','#4CD3C4','#F59AC0','#FFFFFF','#FFB13D'].map(c=>`<i style="width:44px;height:44px;border-radius:12px;background:${c};display:block;opacity:.9"></i>`).join('')}</div>
 </div>
 ${obHead('Keep your whim on your Home Screen.',590)}
 <div class="abs" style="left:20px;right:20px;bottom:44px;display:grid;gap:6px"><span class="btn" style="background:var(--ink);color:#fff">Add the widget</span><span class="btn plain" style="color:var(--ink);height:44px">Not now</span></div>${HI()}`);

const r8onboarding=sec('Onboarding','Six screens. The first says what a whim is, with the word and the character changing together. Three research screens use drawn, painted pictures instead of charts. Each has a quiet info button at top left that opens a short glass sheet; sources live in Settings. The last screen asks for the widget, like Locket.',
row(ref('r_locket_widget.webp','Locket','"Add the widget!" as its own onboarding page: a tilted phone showing the widget, one button, Not now.')+ref('r_breathwrk.webp','Breathwrk','One picture, one sentence. We keep the pacing and drop the chart.',MOB('15d3796d-cae1-4514-b233-a0c4b1184c7b')),
 item(r8ob1,'1. What a whim is','The word sits on its own line in a fixed slot, so nothing else moves. Each word brings its own character: dare, hello, favor, compliment, adventure. Paint splashes in, the outline draws, then the face pops on.')
 +item(r8ob2(),'2. Reaching out','Two paint pools. The one you expect is small; the real one is big enough for the character to stand in.')
 +item(r8ob2(1),'2b. The info sheet','The info button at top left opens this. "Studies show…", a plain summary, and where the sources are.')
 +item(r8ob3,'3. Strangers','A hand-drawn road. The path you expect sags, the one you feel climbs, and the character rides it up.')
 +item(r8ob4,'4. Variety','Five different characters climb a step each day. The same gift box, repeated, fades away.')
 +item(r8ob5,'5. Same whim for everyone','Real friends\' faces and a live count.')
 +item(r8ob6,'6. Add the widget','Locket\'s page, in our style. The button shows how to add it in two steps.')));

/* ---------- the hold ---------- */
/* A soft, hand-drawn pebble. Holding pours watercolor into it from the bottom; the character crouches.
   At full, paint blooms across the whole screen and the character jumps. */
const r8hold=(id,o)=>{o=o||{};return `<div class="r8hold${o.live?' live':''}" ${id?`id="${id}"`:''} data-kind="stranger" style="position:relative;width:230px;height:92px;touch-action:none;cursor:pointer">
 <canvas class="cv" data-scene="pebble" data-p="${o.p||0}" style="position:absolute;left:-14px;top:-14px;width:258px;height:120px"></canvas>
 <span class="r8lab" style="position:absolute;inset:0;display:grid;place-items:center;font-size:18px;font-weight:600;letter-spacing:-.02em;color:var(--ink)">I did it</span></div>`};
const r8today=(o)=>{o=o||{};return phone(`${STAT()}${NAV(DATE,pinBtn())}
 <div class="abs" style="left:24px;right:24px;top:${o.top||206}px;display:flex;flex-direction:column;align-items:center;text-align:center">
  <div class="hopw" style="position:relative;width:180px;height:136px;${o.p?`transform:translateY(${o.p*8}px) scale(${1+o.p*.07},${1-o.p*.12});transform-origin:50% 100%`:''}">${ch('stranger',o.mood||0,72,180,136,'left:0;top:0','data-role="todaychar"')}</div>
  <p class="whim" style="max-width:300px;margin:12px auto 0">${R8W}</p>
  <div class="dots" style="margin-top:14px"><i class="on"></i><i></i></div>
 </div>
 ${o.friends||''}
 <div class="abs" style="left:0;right:0;bottom:122px;display:flex;justify-content:center">${r8hold(null,{live:o.live,p:o.p})}</div>
 <canvas class="cv r8bloom" data-scene="bloom" style="position:absolute;inset:0;width:100%;height:100%;z-index:40;pointer-events:none"></canvas>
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
const fB=`<div class="abs" style="left:0;right:0;top:190px;height:180px;pointer-events:none">
 ${[['Maya',52,26,40],['Jordan',300,10,34],['Sam',318,124,30],['Priya',30,150,28]].map(a=>`<span class="abs orb" style="left:${a[1]}px;top:${a[2]}px">${av(a[0],a[3],2.5)}</span>`).join('')}
</div><p class="abs" style="left:0;right:0;bottom:232px;text-align:center;margin:0;font-size:15px;font-weight:500">4 friends did this today</p>`;
const fC=`<div class="abs" style="left:0;right:0;bottom:224px;display:flex;flex-direction:column;align-items:center;gap:8px">
 <div style="position:relative;width:132px;height:96px"><canvas class="cv" data-scene="envelope" style="position:absolute;inset:0;width:100%;height:100%"></canvas>
  <span class="abs" style="right:-6px;top:-8px;display:flex">${['Maya','Jordan','Sam'].map((n,i)=>`<span style="margin-left:${i?-9:0}px">${av(n,26,2)}</span>`).join('')}</span></div>
 <span style="font-size:15px;font-weight:500">3 notes from friends open when you're done</span></div>`;
const fD=`<div class="abs" style="left:24px;right:24px;bottom:238px;display:flex;align-items:center;justify-content:center;gap:10px">
 <div style="display:flex">${['Maya','Jordan','Sam'].map((n,i)=>`<span style="margin-left:${i?-8:0}px">${av(n,24,2)}</span>`).join('')}</div>
 <span style="font-size:15px;font-weight:500">Maya, Jordan and Sam did it</span></div>`;

/* ---------- done ---------- */
const post=(n,time,img,line,o)=>{o=o||{};return `<div style="display:grid;gap:10px">
 <div style="display:flex;align-items:center;gap:10px">${av(n,34)}<div style="flex:1;display:flex;align-items:baseline;gap:8px"><b style="font-size:16px;font-weight:600;letter-spacing:-.01em">${n==='Alex'?'You':n}</b><span style="font-size:14px;opacity:.5">${time}</span></div>${o.share?`<span class="btn lg" style="height:34px;padding:0 14px;font-size:15px;gap:6px">${IC.share.replace('<svg','<svg style="width:16px;height:16px"')}Share</span>`:''}</div>
 ${line?`<p style="margin:0;font-size:18px;line-height:1.3;letter-spacing:-.015em;font-weight:500">${line}</p>`:''}
 ${img?sq(img,353,'',''):''}
 ${o.react?`<div style="display:flex;gap:8px">${`<span class="btn lg" style="height:36px;width:48px;padding:0" aria-label="Like">${IC.heart.replace('<svg','<svg style="width:19px;height:19px"')}</span><span class="btn lg" style="height:36px;padding:0 14px;font-size:15px;gap:6px">${IC.reply.replace('<svg','<svg style="width:17px;height:17px"')}Reply</span>`}</div>`:''}
</div>`};
const r8head=`<div style="display:flex;align-items:center;gap:6px"><div style="position:relative;width:64px;height:58px;flex:none;margin-left:-8px">${ch('stranger',2,40,64,58,'left:0;top:0')}</div><p class="whim" style="font-size:21px;text-align:left">${R8W}</p></div>`;
const r8doneInner=(scroll)=>`${STAT()}${NAV(DATE,pinBtn())}
 <div class="abs" style="left:20px;right:20px;top:${scroll?-300:112}px;display:grid;gap:26px">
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
const r8todaySec=sec('Today and the hold','The whim, the character and one hand-drawn button. Hold it and paint pours in from the bottom while the character crouches like it is about to jump. At full, the paint blooms across the whole screen, the character leaps, and the screen settles into your done Today. No orange, no fingerprint, no ring.',
row(ref('r_flo.webp','Flo','Hold to commit, with the press itself as the feedback.',MOB('bc3e4b21-fe1b-4ce9-a8b5-90e01a4b3e2f'))+ref('r_open_cele.webp','Open','A full-screen moment after finishing, with one big shape in the middle.','https://mobbin.com/screens/6cd0d1d8-bdfa-4933-8d30-c9e2bd21ed28'),
 item(r8today({live:1,id:'r8live',friends:fC}),'Try the hold','Press and keep holding. Let go early and the paint drains back out.')
 +item(r8today({p:.62,mood:1,friends:fC}),'Mid-hold','The pebble is two-thirds full. The character squeezes its eyes and crouches.')
 +item(r8done(),'Done','Your note is a post like your friends\'. Sam has no note, so he gets one line. No section header, no extra check.')
 +item(r8pinMenu,'The corner button','Tap it for two choices: keep today\'s whim on the Lock Screen, or show your code.')+item(r8done(1),'Scrolled','Photos are square with smooth corners. The line sits above the photo so it never gets lost.'))
+`<div class="sh" style="margin-top:56px"><h3 class="h2" style="font-size:22px">Friends who already did it: four layouts</h3><p>The old row of three blurred tiles felt flat. Each of these says the same thing, "your friends did it, you'll see theirs after yours", in a different way. I'd go with C.</p></div>`
+row('',item(r8today({friends:fA}),'A. A hand of photos','Three blurred square photos fanned like cards, each with its owner\'s face.')
 +item(r8today({friends:fB}),'B. Faces around the whim','Friends\' faces float softly around the character. The quietest option.')
 +item(r8today({friends:fC}),'C. Sealed notes (recommended)','A drawn envelope with their faces. It opens when you\'re done, so finishing has a small reward waiting.')
 +item(r8today({friends:fD}),'D. One line','Just faces and names. The least special, but takes no space.')));

/* ---------- note sheet ---------- */
const r8feel=(on)=>`<div style="display:flex;gap:2px;align-items:flex-end">${['nervous','fine','glad','proud'].map(f=>`<span style="display:grid;justify-items:center;gap:0;width:58px;${on&&on!==f?'opacity:.55':''}"><span style="width:50px;height:50px;position:relative;${on===f?'transform:translateY(-4px) scale(1.18)':''}">${ch('stranger',0,34,50,50,'left:0;top:0','data-feel="'+f+'"')}</span><span style="font-size:12px;font-weight:${on===f?700:500}">${f[0].toUpperCase()+f.slice(1)}</span></span>`).join('')}</div>`;
const r8card=(o)=>`<div style="width:353px;border-radius:30px;background:#fff;position:relative;box-shadow:0 0 0 .5px rgba(0,0,0,.06),0 16px 36px -28px rgba(20,30,50,.4);padding:12px 12px 18px;display:grid;gap:12px">
 <div style="position:relative">${o.photo?sq('p237.jpg',329,'Your photo of a black puppy'):sqBox(`<div style="position:absolute;inset:0;background:rgba(118,128,150,.1)"></div><div class="abs" style="inset:0;display:grid;place-items:center;font-size:15px;font-weight:600;gap:8px;align-content:center;justify-items:center">${IC.camera.replace('<svg','<svg style="width:26px;height:26px"')}Add a photo</div>`,329)}
  <div style="position:absolute;right:-10px;bottom:-22px;width:96px;height:86px">${ch('stranger',o.feel?0:2,58,96,86,'left:0;top:0',o.feel?'data-feel="'+o.feel+'"':'')}</div></div>
 <div style="padding:0 8px;display:grid;gap:4px"><span style="font-size:13px;font-weight:600">${R8W.replace('.','')}</span>
 <p style="margin:0;font-size:19px;font-weight:600;line-height:1.24;letter-spacing:-.015em;color:${o.line?'var(--ink)':'rgba(60,60,67,.36)'};max-width:280px">${o.line||'Whose pet was it?'}${o.caret?'<span style="display:inline-block;width:2px;height:1.05em;background:#3478F6;vertical-align:-3px;margin-left:1px"></span>':''}</p></div></div>`;
const r8sheet=(o)=>phone(`${STAT()}${NAV(DATE,pinBtn())}<div class="abs" style="left:20px;right:20px;top:112px">${r8head}</div><div class="dim"></div>
 <div class="sheet lgs" style="top:${o.kb?60:182}px;padding:14px 12px 22px;gap:14px"><div class="grab"></div>
  <div style="display:flex;justify-content:space-between;align-items:center;padding:0 6px"><span class="gc lg" aria-label="Close without a note">${IC.x}</span><span style="font-size:17px;font-weight:600">Add a note</span><span class="gc" style="background:var(--ink);color:#fff" aria-label="Save note">${IC.check}</span></div>
  <div style="display:flex;justify-content:center">${r8card(o)}</div>
  ${o.kb?'':`<div style="display:flex;justify-content:space-between;align-items:center;padding:4px 8px 0"><span class="btn lg" style="height:36px;padding:0 12px;font-size:14px;gap:5px">${IC.people.replace('<svg','<svg style="width:16px;height:16px"')}Friends</span>${r8feel(o.feel)}</div>`}
 </div>${o.kb?KB:''}${HI()}`);
const r8notes=sec('Note sheet','Photo and character together: the character sits on the photo\'s corner, never inside it. The card is nearly full width so the line has room. X closes without a note, the check saves. The "Brave move." title is gone; the sheet just says Add a note. The feeling faces are the day\'s own character.',
row(ref('r_retro.webp','Retro','"Add to your week": X on the left, check on the right, the photo as the big thing.','https://mobbin.com/screens/08a06068-a1fb-4fbd-a890-11ba8ab07de1'),
 item(r8sheet({}),'Opens after the hold','Tap the photo area to take one. The character waves from the corner.')
 +item(r8sheet({photo:1,line:'Told a man his greyhound looked like a movie star. He said she knows.',caret:1,kb:1}),'Typing','The keyboard covers the feelings; they come back when you\'re done typing.')
 +item(r8sheet({photo:1,line:'Told a man his greyhound looked like a movie star. He said she knows.',feel:'glad'}),'With a feeling','"Glad" swaps the character\'s face. The feeling is never shown as a score.')));

/* ---------- You ---------- */
const CAL=(()=>{const d={1:'p1025',2:'k:reach',4:'p837',5:'k:share',6:'p1062',8:'k:say',9:'p1011',11:'k:wander',12:'p1080',13:'k:stranger',15:'p237',16:'k:reach',18:'p1035',20:'p237'};let h='';
 h+=['S','M','T','W','T','F','S'].map(d=>`<span style="text-align:center;font-size:12px;font-weight:600;opacity:.45">${d}</span>`).join('')+'<div></div><div></div>';for(let i=1;i<=31;i++){const v=d[i];const z=44;h+=`<div style="display:grid;justify-items:center;gap:3px"><div style="width:${z}px;height:${z}px;position:relative">${v?(v[0]==='p'?sq(v+'.jpg',z):ch(v.slice(2),2,30,z,z,'left:0;top:0')):''}</div><span style="font-size:12px;font-weight:${i===20?700:500};opacity:${v?1:.4}">${i}</span></div>`}return h})();
const r8you=phone(`${STAT()}<div class="nav"><span class="gc lg" aria-label="Settings">${gear}</span><span class="tt"></span><span class="gc lg" aria-label="Friends" style="position:relative">${IC.people}<i style="position:absolute;right:6px;top:6px;width:9px;height:9px;border-radius:5px;background:#E5484D;box-shadow:0 0 0 2px #fff"></i></span></div>
 <div class="abs" style="left:20px;right:20px;top:118px;display:grid;gap:18px">
  <div style="display:flex;align-items:center;gap:12px">${av('Alex',52)}<div><b style="font-size:22px;letter-spacing:-.02em">Alex</b></div></div>
  <div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:20px;letter-spacing:-.02em">December</b><span style="font-size:15px;opacity:.55">14 whims</span></div>
  <div style="display:grid;grid-template-columns:repeat(7,1fr);row-gap:10px">${'<div></div>'.repeat(0)}${CAL}</div>
 </div>${TABS('You')}${HI()}`);
const r8friends=phone(`${STAT()}${NAV('Friends',`<span class="gc lg" aria-label="Invite friends">${S('<path d="M12 5v14M5 12h14"/>')}</span>`,`<span class="gc lg">${IC.back}</span>`)}
 <div class="abs" style="left:16px;right:16px;top:118px;display:grid;gap:22px">
  <div class="grp" style="padding:14px 16px;display:grid;gap:12px"><div style="display:flex;align-items:center;gap:12px">${av('Priya',44)}<div style="flex:1"><b style="font-size:16px;font-weight:600">Priya</b> <span style="font-size:15px">scanned your code today</span></div></div>
   <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px"><span class="btn" style="height:42px;font-size:16px;background:var(--ink);color:#fff">Accept</span><span class="btn lg" style="height:42px;font-size:16px">Ignore</span></div></div>
  <div class="grp">${['Maya','Jordan','Sam'].map((n,i)=>`<div style="display:flex;align-items:center;gap:12px;padding:10px 16px;${i?'border-top:.5px solid rgba(60,60,67,.12)':''}">${av(n,40)}<span style="flex:1;font-size:17px">${n}</span>${IC.chev}</div>`).join('')}</div>
  <span class="btn lg" style="gap:8px">${IC.msg.replace('<svg','<svg style="width:19px;height:19px"')}Invite friends</span>
 </div>${HI()}`);
const r8settings=phone(`${STAT()}${NAV('Settings','',`<span class="gc lg">${IC.back}</span>`)}
 <div class="abs" style="left:16px;right:16px;top:118px;display:grid;gap:22px">
  ${[[['Daily whim','8:00 AM'],['Who sees my notes','Friends']],[['Home Screen widget',''],['References','']],[['Account','alex@icloud.com']]].map(g=>`<div class="grp">${g.map((r,i)=>`<div style="display:flex;align-items:center;padding:14px 16px;gap:10px;${i?'border-top:.5px solid rgba(60,60,67,.12)':''}"><span style="flex:1;font-size:17px">${r[0]}</span><span style="font-size:17px;opacity:.5">${r[1]}</span>${IC.chev}</div>`).join('')}</div>`).join('')}
 </div>${HI()}`);
const ia=`<div class="note" style="max-width:720px;display:grid;gap:6px;font-size:15px;line-height:1.5">
 <div><b>Today</b> (tab): the whim, the hold, then your note and friends' notes. Pin to Lock Screen, top right. Your code opens from the widget, the Live Activity, or the pin's menu.</div>
 <div><b>You</b> (tab): your month, a photo or character on each day you did a whim. Tap a day to see that note.</div>
 <div>From You: <b>Friends</b> (top right, red dot for a request) holds requests, your friends and Invite. <b>Settings</b> (top left) holds the reminder time, who sees your notes, the widget how-to, References and your account.</div></div>`;
const r8youSec=sec('You, Friends and Settings','Two tabs, no more. Friends and Settings hang off You. The calendar is back with a photo or the day\'s character on each day, like Instagram\'s archive.',
 ia+row(ref('r_ig_archive.webp','Instagram','Stories archive: a month grid with a round photo on each day that has one.','https://mobbin.com/screens/85dd8f5d-d1d9-4567-bb75-7ed72ebeb7e5'),
 item(r8you,'You','Days with a photo show it; days without show that day\'s character. No streak number.')
 +item(r8friends,'Friends','Requests on top. A QR scan makes a request; Invite links make friends straight away.')
 +item(r8settings,'Settings','References lives here, where every info sheet points.')));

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
<div class="row" style="margin-top:24px"><div class="demo"><h3>Coming to life</h3><div style="position:relative;width:220px;height:180px">${ch('say',0,104,220,180,'left:0;top:0','data-role="revealdemo" data-rv="1"')}</div><p>A splash of paint, the outline draws itself, then the face pops on. 700 ms total. Used when a new character appears.</p></div></div>`);
const r8motion=`<div class="tw" style="margin-top:28px"><table class="tok"><tr><th>Token</th><th>Curve</th><th>Used for</th></tr>
<tr><td>swap.word</td><td>Old word slides up 14 pt and fades in 200 ms; new word rises from 14 pt below, 360 ms, <code>cubic-bezier(.2,.9,.3,1)</code>. Fixed slot, one color, nothing reflows.</td><td>Onboarding word</td></tr>
<tr><td>come.alive</td><td>Paint 0–260 ms <code>ease-out-cubic</code> with a small swell; outline draws 210–510 ms; face pops 500–700 ms with a slight overshoot</td><td>Any new character</td></tr>
<tr><td>hold.fill</td><td>1200 ms, <code>cubic-bezier(.45,0,.2,1)</code>; paint rises and swells; character squash grows with it; light haptic ticks that speed up</td><td>The I did it pebble</td></tr>
<tr><td>hold.bloom</td><td>80 ms freeze, then paint blooms from the pebble to the full screen, 900 ms <code>cubic-bezier(.16,1,.3,1)</code>; character springs up (response .5, damping .5) with ink sparks and paint drops; holds 1.2 s; fades into Done over 500 ms</td><td>Finishing</td></tr>
</table></div>`;

/* ---------- intro + decisions ---------- */
const r8intro=`<header class="intro"><h1>Whims, round 8</h1>
 <p>Your notes on round 7, worked through one by one. The type is Allo now: barely rounded, with varied stroke thickness and tight tracking, the characters are painted, and the ground is a soft cool mesh instead of flat grey.</p>
 <div class="changes">
  <div class="chg"><b>Onboarding word in a fixed slot</b>"A whim is a small / dare / that makes someone's day." The word and its character change together; nothing else moves or changes color.</div>
  <div class="chg"><b>No charts, no citations</b>Painted pictures instead. A quiet info button opens a "Studies show…" sheet that points to Settings → References.</div>
  <div class="chg"><b>A new I did it</b>A hand-drawn pebble that fills with paint, then a full-screen bloom. The character reacts the whole way.</div>
  <div class="chg"><b>Friends who did it: four layouts</b>Shown side by side. I recommend the sealed envelope.</div>
  <div class="chg"><b>A cleaner Done</b>Square photos with smooth corners, profile photos, no header, no white tiles.</div>
  <div class="chg"><b>Note sheet, You, Add the widget</b>Photo and character together, the photo calendar back, a clear map of the pages, and a Locket-style widget page.</div>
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
   <div style="width:40px;height:40px;position:relative">${ch('stranger',0,30,40,40,'left:0;top:0')}</div>
   <div style="display:grid;gap:2px"><b style="font-size:15px;font-weight:600">Whims</b><span style="font-weight:600;font-size:19px;line-height:1.22;letter-spacing:-.015em;margin-top:2px">Say good morning to someone you pass.</span></div>
   <span style="font-size:13px;opacity:.5">8:00 AM</span></div>
  <p class="h2" style="margin:22px 0 14px;font-size:23px">Get the whim each morning?</p>
  <div style="display:flex;justify-content:space-between;align-items:center;padding:12px 16px;border-radius:18px;background:rgba(255,255,255,.75);font-size:17px">Time<span style="background:rgba(118,118,128,.12);padding:6px 11px;border-radius:9px">8:00 AM</span></div>
  <div style="flex:1"></div><span class="btn" style="background:var(--ink);color:#fff">Turn on</span><span class="btn plain" style="height:44px;margin-top:4px">Not now</span>
 </div>${HI()}`);
const r8asks=sec('Sign in and notifications','Both come after the first done, never at launch. Sign in also shows the first time you tap Invite friends. Widgets work without an account.',
row(ref('r_calai.webp','Cal AI','A short sheet: title, Apple in black, Google in white with a border.',MOB('8c9a9d91-341f-4c2d-875d-ee50364437d2')),
 item(r8signIn,'Sign in, once, after the first done','One sentence says what you get. Apple first, Google second, Not now.')+item(r8notif,'Morning notification','The preview shows tomorrow\'s whim, so you see exactly what arrives at 8.')));
