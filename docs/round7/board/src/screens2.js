
/* ================= note sheet ================= */
const under=(o)=>`${STAT()}${NAV(DATE,pinBtn())}<div class="abs" style="left:20px;right:20px;top:118px;display:grid;gap:14px">${doneHead()}${myRow(o&&o.note)}<div style="font-size:20px;font-weight:700;letter-spacing:-.02em;margin-top:10px">Friends today</div></div>${TABS('Today')}`;
const FEEL={nervous:['#BFC3FF','#8C8CF2'],fine:['#AEDDE6','#6FBACB'],glad:['#FFE08A','#FFB938'],proud:['#FFB3CE','#F0568C']};
const FFACE={nervous:'<circle cx="9" cy="11" r="1.4"/><circle cx="15" cy="11" r="1.4"/><path d="M8.5 16l1.75-1 1.75 1 1.75-1 1.75 1" fill="none" stroke="#16171C" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round"/>',fine:'<circle cx="9" cy="11" r="1.4"/><circle cx="15" cy="11" r="1.4"/><path d="M9.5 15.5h5" stroke="#16171C" stroke-width="1.5" stroke-linecap="round"/>',glad:'<circle cx="9" cy="11" r="1.4"/><circle cx="15" cy="11" r="1.4"/><path d="M9 14.5q3 3 6 0" fill="none" stroke="#16171C" stroke-width="1.5" stroke-linecap="round"/>',proud:'<path d="M7.5 11.5q1.5-2 3 0M13.5 11.5q1.5-2 3 0" fill="none" stroke="#16171C" stroke-width="1.4" stroke-linecap="round"/><path d="M8.5 14h7q-.5 3.6-3.5 3.6T8.5 14z"/>'};
const feelRow=(on)=>`<div style="display:flex;gap:8px;align-items:center">${Object.keys(FEEL).map(f=>`<span aria-label="${f}" style="width:38px;height:38px;border-radius:19px;display:grid;place-items:center;background:linear-gradient(160deg,${FEEL[f][0]},${FEEL[f][1]});${on===f?'box-shadow:0 0 0 2px #fff,0 0 0 4px var(--ink)':'box-shadow:inset 0 0 0 .5px rgba(0,0,0,.08)'}"><svg viewBox="0 0 24 24" width="26" height="26" fill="#16171C">${FFACE[f]}</svg></span>`).join('')}</div>`;
const autoCard=(o)=>{o=o||{};return `<div style="width:${o.w||270}px;aspect-ratio:4/5;border-radius:26px;background:#fff;position:relative;overflow:hidden;box-shadow:0 0 0 .5px rgba(0,0,0,.06),0 16px 36px -28px rgba(20,30,50,.4)">
 ${o.photo?`<img src="p237.jpg" alt="Your photo of a black puppy" style="position:absolute;left:10px;right:10px;top:10px;width:calc(100% - 20px);height:68%;object-fit:cover;border-radius:18px"><span class="btn lgd abs" style="right:20px;top:20px;height:34px;padding:0 12px;font-size:14px;gap:6px">${IC.camera.replace('<svg','<svg style="width:16px;height:16px"')}Retake</span>`
 :`${ch('stranger',0,74,o.w||270,170,'left:0;top:24px','data-feel="'+(o.feel||'')+'"'+(o.feel?'':' data-mood="2"'))}`}
 <div style="position:absolute;left:20px;right:20px;bottom:18px;display:grid;gap:6px">
  <span style="font-size:12.5px;font-weight:600;color:var(--ink)">${WHIM.replace('.','')}</span>
  <p style="margin:0;font-family:var(--mona);font-weight:600;font-size:${o.photo?17:19}px;line-height:1.22;letter-spacing:-.015em;color:${o.line?'var(--ink)':'rgba(60,60,67,.36)'}">${o.line||'Whose pet was it?'}${o.caret?'<span style="display:inline-block;width:2px;height:1.05em;background:#3478F6;vertical-align:-3px;margin-left:1px;animation:breathe 1s steps(2) infinite"></span>':''}</p>
 </div></div>`};
const noteTool=(aud)=>`<div style="display:flex;align-items:center;justify-content:space-between;height:44px;position:relative">
 <span class="btn plain" style="height:44px;padding:0 4px;font-size:17px">Skip</span>
 <div style="display:flex;gap:8px;align-items:center"><span class="gc lg" style="width:40px;height:40px" aria-label="Who sees this note">${aud==='me'?IC.lock:IC.people}</span><span class="btn tg" style="${tint('stranger')};height:40px;padding:0 20px;font-size:16px">Save</span></div></div>`;
const noteSheet=(o)=>phone(`${under()}<div class="dim"></div>
 <div class="sheet" style="top:${o.top||150}px">${'<div class="grab"></div>'}${noteTool(o.aud)}
  <p class="h2" style="margin:14px 0 18px;text-align:center;font-size:24px">${o.title||'Brave move.'}</p>
  <div style="display:flex;justify-content:center">${autoCard(o)}</div>
  <div style="display:flex;justify-content:space-between;align-items:center;margin-top:18px;padding:0 4px">
   <span class="btn lg" style="height:40px;padding:0 14px;font-size:15px;gap:6px">${IC.photo.replace('<svg','<svg style="width:17px;height:17px"')}Add photo</span>${o.kb?'':feelRow(o.feel)}
  </div>
 </div>${o.kb?KB:''}${o.toast?`<div class="toast lg" style="bottom:${o.kb?352:100}px;z-index:70">${IC.lock.replace('<svg','<svg style="width:16px;height:16px"')}Only you will see this note</div>`:''}${HI()}`);
const kk=(l,w,dark)=>`<span style="height:44px;flex:0 0 ${w||31}px;border-radius:9px;background:${dark?'rgba(255,255,255,.42)':'#fff'};display:grid;place-items:center;font-size:${l.length>1?16:22}px;box-shadow:0 1px 0 rgba(0,0,0,.18)">${l}</span>`;
const KB=`<div class="abs" style="left:6px;right:6px;bottom:6px;height:296px;background:rgba(214,217,223,.78);-webkit-backdrop-filter:blur(24px) saturate(1.6);backdrop-filter:blur(24px) saturate(1.6);z-index:65;padding:10px 4px 0;display:grid;gap:11px;align-content:start;border-radius:30px;box-shadow:inset 0 .6px 0 rgba(255,255,255,.8)">
 <div style="display:flex;gap:6px;justify-content:center">${[...'qwertyuiop'].map(l=>kk(l)).join('')}</div>
 <div style="display:flex;gap:6px;justify-content:center">${[...'asdfghjkl'].map(l=>kk(l)).join('')}</div>
 <div style="display:flex;gap:6px;justify-content:center">${kk(S('<path d="M12 4l7 8h-4v7H9v-7H5z"/>','style="width:20px;height:20px"'),44,1)}<span style="width:6px"></span>${[...'zxcvbnm'].map(l=>kk(l)).join('')}<span style="width:6px"></span>${kk(S('<path d="M9 6h11v12H9l-6-6z"/><path d="M12.5 9.5l5 5M17.5 9.5l-5 5"/>','style="width:20px;height:20px"'),44,1)}</div>
 <div style="display:flex;gap:6px;justify-content:center">${kk('123',44,1)}${kk(S('<circle cx="12" cy="12" r="8.5"/><circle cx="9" cy="10" r=".6"/><circle cx="15" cy="10" r=".6"/><path d="M8.5 14q3.5 3.5 7 0"/>','style="width:21px;height:21px"'),44,1)}${kk('space',164)}${kk('return',88,1)}</div>
 <div style="display:flex;justify-content:space-between;padding:12px 18px 0;color:#3C3C43">${S('<circle cx="12" cy="12" r="8.5"/><path d="M3.5 12h17M12 3.5c3 3 3 14 0 17M12 3.5c-3 3-3 14 0 17"/>','style="width:24px;height:24px"')}${S('<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5.5 11a6.5 6.5 0 0013 0M12 17.5V21"/>','style="width:24px;height:24px"')}</div></div>`;
const audienceAsk=phone(`${under()}<div class="dim"></div>
 <div class="sheet" style="top:500px"><div class="grab"></div>
  <p class="h2" style="margin:10px 0 22px;font-size:24px">Who sees your notes?</p>
  <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">
   ${[['Friends',IC.people,1],['Only me',IC.lock,0]].map(a=>`<div style="border-radius:24px;padding:18px 16px;display:grid;gap:22px;background:${a[2]?'#fff':'var(--ground)'};box-shadow:${a[2]?'0 0 0 2px var(--ink)':'0 0 0 .5px rgba(0,0,0,.05)'}"><span style="width:28px;height:28px">${a[1].replace('<svg','<svg style="width:28px;height:28px"')}</span><span style="font-size:17px;font-weight:600;letter-spacing:-.02em">${a[0]}</span></div>`).join('')}
  </div>
  <div style="flex:1"></div><span class="btn tg" style="${tint('stranger')}">Continue</span>
 </div>${HI()}`);
const notes=sec('Note sheet','Optional. It opens after the hold with a kind-specific line instead of "Nice." Skip is always one tap. The card is what friends see; you type straight onto it. Who sees it is asked once, then lives in Settings, with a small glyph to change it for one note.',
row(ref('r_journal.webp','Journal','A prompt card you write into, with two small round controls. Nothing else on screen.',MOB('68c644e3-2358-4082-9904-a7591de974a9')),
 item(noteSheet({}),'Opens after the hold','"Brave move." on Stranger days. Reach out: "They\'ll be glad you did." Say it: "That will stay with them." Share: "Generous." Wander: "Good detour."')+item(noteSheet({line:'Told a man his greyhound looked like a movie star. He said she knows.',feel:'glad',top:62,kb:1,caret:1}),'Typing, feeling picked','Glad repaints the card yellow and the spark smiles. The sheet grows to full height while the keyboard is up.')+item(noteSheet({photo:1,line:'A puppy named Bean outside the laundromat.',aud:'me',toast:1}),'With a photo, only me','The photo takes the top of the card. Tapping the people glyph switches this one note to a lock, with a short toast.')+item(audienceAsk,'First note only','Asked once, before the first save. Two big options, the answer goes to Settings.')));

/* ================= card ================= */
const shareCard=(w,o)=>{o=o||{};return `<div class="card" style="width:${w}px;aspect-ratio:4/5;padding:10px;display:flex;flex-direction:column">
 <div style="flex:1;border-radius:20px;overflow:hidden;min-height:0"><img src="p237.jpg" alt="A black puppy" style="width:100%;height:100%;object-fit:cover;display:block"></div>
 <div style="padding:14px 10px 6px;display:grid;gap:6px">
  <p class="whim" style="font-size:${w>300?21:17}px;line-height:1.2">${WHIM}</p>
  ${o.line?`<p style="margin:0;font-size:${w>300?15:13}px;line-height:1.35;color:var(--ink)">A puppy named Bean outside the laundromat.</p>`:''}
  <div style="display:flex;justify-content:space-between;align-items:center;font-size:12px;color:var(--ink2);margin-top:2px"><span>December 20</span><span style="font-family:var(--mona);font-weight:650;font-size:14px;color:var(--ink);letter-spacing:-.02em">whims</span></div>
 </div></div>`};
const cardSheet=(line)=>phone(`${under({note:1})}<div class="dim"></div>
 <div class="sheet full">
  <div style="display:flex;align-items:center;justify-content:space-between;height:44px;position:relative"><span class="gc lg">${IC.x}</span><span class="tt">Share your whim</span><span class="gc lg">${IC.more}</span></div>
  <div style="display:flex;justify-content:center;margin-top:18px">${shareCard(320,{line})}</div>
  <div style="flex:1"></div>
  <div class="grp" style="background:var(--ground);margin-bottom:14px"><div class="li" style="min-height:50px">Include my line<span class="sw${line?'':' off'}"></span></div></div>
  <div style="display:flex;gap:10px;margin-bottom:22px"><span class="btn tg" style="${tint('stranger')};flex:1.3">${IC.msg}Send in Messages</span><span class="btn lg" style="flex:1">${IC.share}Share</span></div>
 </div>${HI()}`);
const mini=(w)=>`<div style="width:${w}px;height:${w*1.25}px;position:relative"><div style="position:absolute;left:0;top:0;transform:scale(${w/320});transform-origin:0 0">${shareCard(320)}</div></div>`;
const story=`<div style="width:216px;aspect-ratio:9/16;border-radius:24px;overflow:hidden;position:relative;background:linear-gradient(170deg,#F4F5F7,#E4E7EC);display:grid;place-items:center;box-shadow:0 0 0 .5px rgba(0,0,0,.06)">${mini(168)}</div>`;
const cards=sec('Card','The whim and your photo. Your line stays off unless you turn it on, because it can be personal. Messages to the person it was for includes the line by default, since they were there. Only a small wordmark, no link.',
row('',item(cardSheet(0),'Share your whim','"Include my line" is off. Send in Messages is the main action, Share opens the system sheet with story and square sizes ready.')+item(cardSheet(1),'Line on','The line slides in under the whim. Nothing else changes.')+`<div class="item"><div style="display:flex;gap:14px;align-items:flex-end">${story}${mini(200)}</div><p class="cap"><b>Story (9:16) and message sizes</b>The same card, centered on a quiet ground in the story frame so nothing sits under Instagram's buttons.</p></div>`));

/* ================= your code ================= */
const codeScr=phone(`${STAT()}<div class="nav"><span class="gc lg">${IC.x}</span><span style="width:44px"></span></div>
 <div class="abs" style="left:28px;right:28px;top:176px;text-align:center"><p class="whim" style="font-size:24px;max-width:300px;margin:0 auto">${WHIM}</p></div>
 <div class="abs" style="left:50%;top:278px;margin-left:-146px;width:292px;padding:22px 22px 18px;border-radius:38px;background:#fff;display:grid;gap:14px;justify-items:center;box-shadow:0 0 0 .5px rgba(0,0,0,.06),0 24px 48px -34px rgba(20,30,50,.4)">
  <div style="position:relative">${qrSVG('https://whims.app/c/alex-7Fq2',248)}<div style="position:absolute;left:50%;top:50%;width:58px;height:58px;margin:-29px 0 0 -29px;border-radius:17px;background:#fff">${ch('stranger',0,36,58,58,'left:0;top:0')}</div></div>
  <span style="font-size:20px;font-weight:650;letter-spacing:-.02em">Alex</span>
 </div>
 ${HI()}`,'#fff');
const scanned=phone(`${STAT()}${NAV('You','')}
 <div class="abs" style="left:16px;right:16px;top:116px;display:grid;gap:8px">
  <div class="grp" style="padding:16px 18px;display:flex;align-items:center;gap:12px"><i style="width:44px;height:44px;border-radius:22px;background:#A574FF;display:grid;place-items:center;font-style:normal;font-weight:700;color:#fff">S</i><div style="flex:1;display:grid"><b style="font-weight:600;font-size:17px;letter-spacing:-.02em">Sam wants to be friends</b><span style="font-size:14px;color:var(--ink)">Scanned your code today</span></div></div>
  <div style="display:flex;gap:8px;padding:0 2px"><span class="btn tg" style="${tint('stranger')};flex:1;height:46px;font-size:16px">Accept</span><span class="btn lg" style="flex:1;height:46px;font-size:16px">Ignore</span></div>
 </div>${TABS('You')}${HI()}`);
/* the scanning side: iPhone Camera finds the code, then the app (or a first-run screen) opens */
const scanCam=phone(`<img src="p837.jpg" alt="" style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;filter:blur(14px) brightness(.55);transform:scale(1.1)">
 <div class="abs" style="left:50%;top:250px;width:196px;margin-left:-98px;padding:14px;border-radius:26px;background:#fff;transform:rotate(-4deg);box-shadow:0 20px 40px -20px rgba(0,0,0,.6)">${qrSVG('https://whims.app/c/alex-7Fq2',168)}</div>
 ${[[100,232],[296,232],[100,456],[296,456]].map((c,i)=>`<i class="abs" style="left:${c[0]-12}px;top:${c[1]-12}px;width:24px;height:24px;border:3px solid #FFD60A;border-${i<2?'bottom':'top'}:0;border-${i%2?'left':'right'}:0;border-radius:${['8px 0 0 0','0 8px 0 0','0 0 0 8px','0 0 8px 0'][i]}"></i>`).join('')}
 <div class="abs" style="left:50%;top:498px;transform:translateX(-50%);height:34px;padding:0 14px 0 10px;border-radius:17px;background:#FFD60A;color:#111;display:flex;align-items:center;gap:6px;font-size:14px;font-weight:600;white-space:nowrap"><i style="width:20px;height:20px;border-radius:5px;background:linear-gradient(160deg,#FF8A3D,#E8452A)"></i>Open in Whims</div>
 <div class="abs" style="left:0;right:0;bottom:0;height:170px;background:#000"></div>
 <div class="abs" style="left:50%;bottom:52px;width:74px;height:74px;margin-left:-37px;border-radius:37px;border:4px solid #fff;display:grid;place-items:center"><i style="width:58px;height:58px;border-radius:29px;background:#fff"></i></div>
 ${STAT('#fff')}${HI(1)}`,'#000');
const scanOpen=phone(`${STAT()}
 <div class="abs" style="left:24px;right:24px;top:240px;display:grid;gap:26px;justify-items:center;text-align:center">
  <div class="card" style="width:100%;padding:20px 20px 22px;display:grid;gap:10px;text-align:left;position:relative">
   <span style="font-size:13px;color:var(--ink2)">${DATE}</span>
   <p class="whim" style="font-size:21px;padding-right:60px">${WHIM}</p>
   <div style="position:absolute;right:12px;top:8px;width:58px;height:54px">${ch('stranger',0,36,58,54,'left:0;top:0')}</div>
  </div>
  <p class="h1" style="font-size:26px;line-height:1.2;max-width:300px">Alex sent you today's whim.</p>
 </div>
 <div class="abs" style="left:20px;right:20px;bottom:44px;display:grid;gap:6px"><span class="btn tg" style="${tint('stranger')}">Get started</span></div>${HI()}`);
const youBody=`${NAV('You','',`<span style="width:44px"></span>`)}
 <div class="abs" style="left:16px;right:16px;top:116px;display:grid;gap:22px">
  <div style="display:grid;gap:10px"><div style="display:flex;justify-content:space-between;align-items:baseline;padding:0 4px"><span style="font-size:20px;font-weight:700;letter-spacing:-.02em">December</span></div>
   <div class="grp" style="padding:14px;display:grid;grid-template-columns:repeat(7,1fr);gap:8px">${Array.from({length:21},(_,i)=>{const d=i+1,on=[1,2,4,5,6,8,9,11,12,13,15,16,18,20].includes(d),k=KINDS[d%5];return `<i style="aspect-ratio:1;border-radius:50%;display:grid;place-items:center;font-style:normal;font-size:13px;font-weight:600;${on?`color:var(--ink);background:color-mix(in oklab,${KCOL[k][0]} 26%,#fff)`:'color:var(--ink2);background:rgba(118,118,128,.06)'}">${d}</i>`}).join('')}</div></div>
  <div style="display:grid;gap:10px"><div style="display:flex;justify-content:space-between;align-items:center;padding:0 4px"><span style="font-size:20px;font-weight:700;letter-spacing:-.02em">Friends</span><span class="btn lg" style="height:36px;padding:0 14px;font-size:15px;color:var(--ink)">${IC.people.replace('<svg','<svg style="width:17px;height:17px"')}Invite friends</span></div>
   <div class="grp">${[['Maya','M','#4F86FF'],['Jordan','J','#FF5C7A'],['Sam','S','#A574FF'],['Priya','P','#20B58B']].map(f=>`<div class="li" style="min-height:56px;gap:12px"><i style="width:34px;height:34px;border-radius:17px;background:${f[2]};display:grid;place-items:center;font-style:normal;font-size:13px;font-weight:700;color:#fff">${f[1]}</i><span style="font-size:17px">${f[0]}</span><span style="margin-left:auto">${IC.chev}</span></div>`).join('')}</div></div>
 </div>`;
const youScr=phone(`${STAT()}${youBody}${TABS('You')}${HI()}`);
const signInFriends=phone(`${STAT()}${youBody}${TABS('You')}<div class="dim"></div>
 <div class="sheet" style="top:566px"><div class="grab"></div>
  <p class="h2" style="margin:8px 0 22px;font-size:24px">Sign in to add friends.</p>
  <div style="display:grid;gap:10px">
   <span class="btn" style="background:#000;color:#fff">${IC.apple}Sign in with Apple</span>
   <span class="btn" style="background:#fff;color:#1f1f1f;box-shadow:inset 0 0 0 1px rgba(0,0,0,.14)">${IC.google}Continue with Google</span>
   <span class="btn plain" style="height:44px">Not now</span>
  </div>
 </div>${HI()}`);
const code=sec('Your code','For the person in front of you. Today\'s whim on top, so the code explains itself, then one card with the QR, today\'s character in the middle and your name. Scanning sends a friend request; invite links sent in Messages make you friends right away.',
row(ref('r_lapse.webp','Lapse','QR as the hero, your name inside the same card, almost nothing else.',MOB('2d8996ab-d88d-4c88-901d-26ee1592cc7c'))+ref('r_venmo.webp','Venmo','Calm white ground, the code on a soft card, name above.',MOB('e3dbe365-f543-430b-a7be-cbc4cef0ea32')),
 item(codeScr,'Your code','Opens from the Live Activity, the Lock Screen circle, or the small QR button on bigger widgets. Brightness goes up while it\'s open.')+item(scanCam,'Someone scans it','The other person\'s Camera app finds the code and offers to open Whims, or the App Store if they don\'t have it.')+item(scanOpen,'What they see first','Today\'s whim, from you, before any setup. When they sign in, you get a friend request.')+item(scanned,'After someone scans it','The request shows at the top of You. Accept or Ignore.')+item(youScr,'You','Your month, then your friends and an Invite friends button that opens Messages with a link. Invite links make you friends right away.')));

/* ================= sign in + notifications ================= */
const signIn=phone(`${under({note:1})}<div class="dim"></div>
 <div class="sheet" style="top:536px"><div class="grab"></div>
  <p class="h2" style="margin:8px 0 22px;font-size:24px">Sign in to add friends and keep your past whims.</p>
  <div style="display:grid;gap:10px">
   <span class="btn" style="background:#000;color:#fff">${IC.apple}Sign in with Apple</span>
   <span class="btn" style="background:#fff;color:#1f1f1f;box-shadow:inset 0 0 0 1px rgba(0,0,0,.14)">${IC.google}Continue with Google</span>
   <span class="btn plain" style="height:44px">Not now</span>
  </div>
 </div>${HI()}`);
const notifAsk=phone(`${under({note:1})}<div class="dim"></div>
 <div class="sheet" style="top:316px"><div class="grab"></div>
  <div style="border-radius:26px;padding:16px;display:grid;grid-template-columns:44px 1fr auto;gap:12px;align-items:start;background:var(--ground);margin-top:4px">
   <div style="width:44px;height:44px;border-radius:11px;background:#fff;position:relative;box-shadow:0 0 0 .5px rgba(0,0,0,.08)">${ch('reach',0,28,44,44,'left:0;top:0')}</div>
   <div style="display:grid;gap:2px"><b style="font-size:16px;font-weight:600">Whims</b><span style="font-family:var(--mona);font-weight:600;font-size:21px;line-height:1.2;letter-spacing:-.015em;margin-top:4px">Text someone you haven't talked to in a while.</span></div>
   <span style="font-size:13px;color:var(--ink2)">8:00 AM</span>
  </div>
  <p class="h2" style="margin:24px 0 16px;font-size:24px">Get the whim each morning?</p>
  <div class="grp" style="background:var(--ground)"><div class="li">Time<span class="v" style="background:rgba(118,118,128,.12);color:var(--ink);padding:6px 11px;border-radius:9px;font-size:17px">8:00 AM</span></div></div>
  <div style="flex:1"></div>
  <span class="btn tg" style="${tint('stranger')}">Turn on</span><span class="btn plain" style="height:44px;margin-top:4px">Not now</span>
 </div>${HI()}`);
const asks=sec('Sign in and notifications','Both come after the first done, never at launch. Sign in also shows the first time you try to add friends. Widgets work without an account.',
row(ref('r_calai.webp','Cal AI','A short sheet: title, Apple in black, Google in white with a border.',MOB('8c9a9d91-341f-4c2d-875d-ee50364437d2'))+ref('r_matter.webp','Matter','Apple first, Google second, nothing else competing.',MOB('7b12e788-02b7-4583-b21f-ab073c362beb')),
 item(signIn,'Sign in, once, after the first done','One sentence says what you get. Apple first, Google second, Not now. Widgets added earlier keep working either way.')+item(signInFriends,'Or when you first tap Invite friends','The same sheet, a shorter sentence. Whichever comes first, it\'s only asked once.')+item(notifAsk,'Morning notification','A large preview with only the whim in it, no personal line. Time picker, Turn on, Not now.')));

/* ================= lock screen ================= */
const appIcon=(name,sz)=>{sz=sz||62;const r=sz*.225;const P={
 messages:`<div style="position:absolute;inset:0;background:linear-gradient(#6CF27F,#21C23D)"></div><svg viewBox="0 0 60 60" style="position:relative;width:70%"><path d="M30 12c12 0 21.5 7.7 21.5 17.2S42 46.4 30 46.4c-2.4 0-4.7-.3-6.8-.9L13 50l2.9-8c-4.6-3.2-7.4-7.6-7.4-12.8C8.5 19.7 18 12 30 12z" fill="#fff"/></svg>`,
 calendar:`<div style="position:absolute;inset:0;background:#fff"></div><div style="position:relative;display:grid;justify-items:center;line-height:1"><span style="font-size:${sz*.17}px;font-weight:600;color:#FF3B30">SUN</span><span style="font-size:${sz*.48}px;font-weight:300;color:#111;letter-spacing:-.04em;margin-top:2px">20</span></div>`,
 photos:`<div style="position:absolute;inset:0;background:#fff"></div><svg viewBox="0 0 60 60" style="position:relative;width:78%">${['#F9B21B','#F37121','#E5334B','#C14D9E','#7A60AB','#3F87C8','#40B7AD','#8CC43F'].map((c,i)=>`<ellipse cx="30" cy="17" rx="7.5" ry="12.5" fill="${c}" opacity=".85" transform="rotate(${i*45} 30 30)" style="mix-blend-mode:multiply"/>`).join('')}</svg>`,
 camera:`<div style="position:absolute;inset:0;background:linear-gradient(#E6E7EA,#A9ADB4)"></div><div style="position:relative;width:62%;height:44%;border-radius:8px;background:#2B2D31;display:grid;place-items:center"><i style="width:${sz*.24}px;height:${sz*.24}px;border-radius:50%;background:radial-gradient(#4C6A8C,#11151B 65%);box-shadow:0 0 0 2px #6D7177"></i></div>`,
 weather:`<div style="position:absolute;inset:0;background:linear-gradient(#3E8AF0,#7BB8F7)"></div><svg viewBox="0 0 60 60" style="position:relative;width:76%"><circle cx="24" cy="24" r="10" fill="#FFD23F"/><path d="M22 44h22a8 8 0 0 0 0-16 11 11 0 0 0-21 3 6.5 6.5 0 0 0-1 13z" fill="#fff"/></svg>`,
 clock:`<div style="position:absolute;inset:0;background:#111"></div><div style="position:relative;width:84%;height:84%;border-radius:50%;background:#fff"><i style="position:absolute;left:50%;top:18%;width:2px;height:32%;background:#111;margin-left:-1px;transform-origin:bottom;transform:rotate(40deg)"></i><i style="position:absolute;left:50%;top:28%;width:2.6px;height:22%;background:#111;margin-left:-1.3px;transform-origin:bottom;transform:rotate(-60deg)"></i><i style="position:absolute;left:50%;top:50%;width:5px;height:5px;margin:-2.5px;border-radius:50%;background:#FF9500"></i></div>`,
 maps:`<div style="position:absolute;inset:0;background:linear-gradient(135deg,#BEE6A8,#F4F1E6 55%,#9FD0F2)"></div><svg viewBox="0 0 60 60" style="position:absolute;inset:0"><path d="M-5 44 L 30 30 L 65 36" stroke="#fff" stroke-width="7" fill="none"/><path d="M38 -5 L 30 30 L 22 65" stroke="#FFD43B" stroke-width="5" fill="none"/><circle cx="30" cy="30" r="7" fill="#2F7BF6" stroke="#fff" stroke-width="2.4"/></svg>`,
 notes:`<div style="position:absolute;inset:0;background:#fff"></div><div style="position:absolute;left:0;right:0;top:0;height:28%;background:linear-gradient(#FFD95A,#F7C631)"></div>${[46,62,78].map(t=>`<i style="position:absolute;left:12%;right:12%;top:${t}%;height:1px;background:#D7D7DB"></i>`).join('')}`,
 settings:`<div style="position:absolute;inset:0;background:linear-gradient(#C9CCD1,#8E9299)"></div><svg viewBox="0 0 60 60" style="position:relative;width:74%"><g fill="none" stroke="#3A3C40" stroke-width="5"><circle cx="30" cy="30" r="13"/></g><g stroke="#3A3C40" stroke-width="5" stroke-linecap="round">${[0,45,90,135,180,225,270,315].map(a=>`<path d="M30 9v5" transform="rotate(${a} 30 30)"/>`).join('')}</g><circle cx="30" cy="30" r="5" fill="#3A3C40"/></svg>`,
 music:`<div style="position:absolute;inset:0;background:linear-gradient(#FF6B7F,#F5304E)"></div><svg viewBox="0 0 60 60" style="position:relative;width:62%"><path d="M24 40V16l20-4v24" stroke="#fff" stroke-width="4.5" fill="none" stroke-linejoin="round"/><circle cx="19" cy="41" r="6" fill="#fff"/><circle cx="39" cy="37" r="6" fill="#fff"/></svg>`,
 phone:`<div style="position:absolute;inset:0;background:linear-gradient(#6CF27F,#21C23D)"></div><svg viewBox="0 0 24 24" style="position:relative;width:56%"><path d="M6.6 3.5h2.6l1.4 4-1.9 1.3a11 11 0 0 0 6.5 6.5l1.3-1.9 4 1.4v2.6A2 2 0 0 1 18.4 19.5 15.6 15.6 0 0 1 4.5 5.6a2 2 0 0 1 2.1-2.1z" fill="#fff"/></svg>`,
 safari:`<div style="position:absolute;inset:0;background:#fff"></div><div style="position:relative;width:84%;height:84%;border-radius:50%;background:radial-gradient(#5AC8FA,#1478F0);display:grid;place-items:center"><svg viewBox="0 0 24 24" style="width:70%"><path d="M12 4l2.4 8H9.6z" fill="#FF3B30"/><path d="M12 20l-2.4-8h4.8z" fill="#fff"/></svg></div>`,
 mail:`<div style="position:absolute;inset:0;background:linear-gradient(#3DB0FF,#1677F2)"></div><svg viewBox="0 0 60 60" style="position:relative;width:66%"><rect x="8" y="16" width="44" height="30" rx="4" fill="#fff"/><path d="M9 18l21 16 21-16" stroke="#1677F2" stroke-width="3" fill="none"/></svg>`,
 whims:`<div style="position:absolute;inset:0;background:#F6F7F9"></div>${ch('reach',0,sz*.62,sz,sz,'left:0;top:0')}`
 };return `<div class="appi" style="width:${sz}px;height:${sz}px;border-radius:${r}px">${P[name]}<div style="position:absolute;inset:0;border-radius:inherit;box-shadow:inset 0 0 0 .6px rgba(255,255,255,.35),inset 1px 1.4px 0 -.4px rgba(255,255,255,.6);pointer-events:none"></div></div>`};
const lsTime=(t)=>`<div class="abs" style="left:0;right:0;top:70px;text-align:center;color:#fff;z-index:5"><div style="font-size:20px;font-weight:600;letter-spacing:-.01em;opacity:.92">${DATE}</div><div style="font-size:104px;font-weight:600;letter-spacing:-.045em;line-height:1;margin-top:2px;font-family:-apple-system,'SF Pro Rounded',sans-serif;opacity:.94">${t}</div></div>`;
const lsAcc=(done)=>`<div class="abs" style="left:34px;right:34px;top:220px;display:flex;gap:12px;justify-content:center;z-index:5;color:#fff">
 <div style="width:72px;height:72px;border-radius:36px;background:rgba(255,255,255,.18);-webkit-backdrop-filter:blur(16px);backdrop-filter:blur(16px);position:relative;box-shadow:inset 0 .6px 0 rgba(255,255,255,.4)">${ch('stranger',done?2:0,40,72,72,'left:0;top:0','data-fill="none" data-col="#fff"')}${done?`<span style="position:absolute;right:6px;bottom:6px;width:18px;height:18px;border-radius:9px;background:#fff;color:#111;display:grid;place-items:center">${IC.check.replace('<svg','<svg style="width:12px;height:12px;stroke-width:3"')}</span>`:''}</div>
 <div style="width:160px;height:72px;border-radius:18px;padding:10px 12px;background:rgba(255,255,255,.18);-webkit-backdrop-filter:blur(16px);backdrop-filter:blur(16px);box-shadow:inset 0 .6px 0 rgba(255,255,255,.4);display:grid;align-content:center;gap:1px;font-size:14px;line-height:1.22"><b style="font-weight:700">Lab section</b><span style="opacity:.82">6:00 – 7:30 PM</span></div>
</div>`;
const lsNote=(ic,app,body,tm,extra)=>`<div class="notif lsn" ${extra||''}><div class="ic">${ic}</div><div><b>${app}</b>${body}</div><span class="tm">${tm}</span></div>`;
const liveAct=`<div class="lsn" style="border-radius:26px;padding:14px 16px;display:flex;align-items:center;gap:12px;background:rgba(20,22,28,.5);color:#fff;-webkit-backdrop-filter:blur(26px);backdrop-filter:blur(26px);box-shadow:inset 0 .6px 0 rgba(255,255,255,.25)">
 <div style="width:46px;height:46px;position:relative;flex:none">${ch('stranger',0,34,46,46,'left:0;top:0','data-fill="none" data-col="#fff"')}</div>
 <div style="flex:1;display:grid;gap:1px"><span style="font-size:13px;opacity:.7">Today's whim</span><span style="font-size:17px;font-weight:600;letter-spacing:-.02em;line-height:1.2">${WHIM}</span></div>
 <span style="width:40px;height:40px;border-radius:20px;background:rgba(255,255,255,.18);display:grid;place-items:center;flex:none">${IC.qr.replace('<svg','<svg style="width:20px;height:20px"')}</span></div>`;
const lockScr=(done)=>phone(`<canvas class="wallc" data-wall="wallnight" data-seed="4" data-t="2"></canvas>${STAT('#fff').replace('<span>9:41</span>','<span></span>')}${lsTime(done?'8:46':'5:12')}${lsAcc(done)}
 <div class="abs" style="left:10px;right:10px;bottom:118px;display:grid;gap:8px;z-index:5">
  ${done?'':liveAct}
  ${lsNote(appIcon('messages',38),'Mom','Did you eat yet?','2m')}
  ${lsNote(appIcon('whims',38),'Whims',done?'Maya liked your note.':'Maya and 2 friends did today\'s whim.',done?'now':'14m')}
  <div style="position:relative">${lsNote(appIcon('calendar',38),'Calendar','Lab section starts in 1 hour.','48m','style="position:relative;z-index:2"')}<div style="position:absolute;left:10px;right:10px;bottom:-8px;height:30px;border-radius:0 0 22px 22px;background:rgba(240,240,244,.32);-webkit-backdrop-filter:blur(20px);backdrop-filter:blur(20px);z-index:1"></div><div style="position:absolute;left:20px;right:20px;bottom:-15px;height:30px;border-radius:0 0 20px 20px;background:rgba(240,240,244,.2);z-index:0"></div></div>
 </div>
 <div class="abs" style="left:46px;bottom:44px;width:50px;height:50px;border-radius:25px;background:rgba(255,255,255,.16);-webkit-backdrop-filter:blur(16px);backdrop-filter:blur(16px);display:grid;place-items:center;color:#fff;z-index:5">${IC.flash.replace('<svg','<svg style="width:22px;height:22px"')}</div>
 <div class="abs" style="right:46px;bottom:44px;width:50px;height:50px;border-radius:25px;background:rgba(255,255,255,.16);-webkit-backdrop-filter:blur(16px);backdrop-filter:blur(16px);display:grid;place-items:center;color:#fff;z-index:5">${IC.camera.replace('<svg','<svg style="width:22px;height:22px"')}</div>
 ${HI(1)}`);
const island=`<div class="item"><div style="background:#0B0C10;border-radius:34px;padding:22px 18px;display:grid;gap:18px;justify-items:center">
 <div style="width:250px;height:37px;border-radius:19px;background:#000;display:flex;align-items:center;justify-content:space-between;padding:0 12px;color:#fff;box-shadow:0 0 0 1px rgba(255,255,255,.06)"><span style="position:relative;width:28px;height:28px">${ch('stranger',0,20,28,28,'left:0;top:0','data-fill="none" data-col="#fff"')}</span><span>${IC.qr.replace('<svg','<svg style="width:18px;height:18px;opacity:.85"')}</span></div>
 <div style="width:350px;max-width:100%;border-radius:40px;background:#000;padding:18px 20px;display:grid;grid-template-columns:52px 1fr;gap:12px;color:#fff;align-items:center;box-shadow:0 0 0 1px rgba(255,255,255,.06)"><span style="position:relative;width:52px;height:52px">${ch('stranger',0,38,52,52,'left:0;top:0','data-fill="none" data-col="#fff"')}</span><div style="display:grid;gap:8px"><span style="font-size:16px;font-weight:600;line-height:1.25">${WHIM}</span><span class="btn" style="height:36px;font-size:15px;background:rgba(255,255,255,.16);color:#fff;justify-self:start;padding:0 14px">${IC.qr.replace('<svg','<svg style="width:16px;height:16px"')}Show my code</span></div></div>
 </div><p class="cap"><b>Dynamic Island</b>Compact: the spark on the left, a QR glyph on the right. Expanded: the whim and Show my code.</p></div>`;
const lock=sec('Lock Screen','A real Lock Screen: Whims is one quiet item among Messages and Calendar. The Live Activity only exists if you pinned it, has no Stop button (people swipe it away), and tapping it opens your code.',
row(ref('locket.webp','Locket','Widgets that sit among real system icons and look native.'),
 item(lockScr(0),'5:12 PM, not done, pinned','Live Activity on top of the stack with a QR glyph. The circular widget shows the spark as a line drawing; tapping it also opens your code.')+item(lockScr(1),'Evening, done','The Live Activity has ended. The circle shows the done pose with a check.')+island));

/* ================= home screen + widgets ================= */
const wSmall=(o)=>{o=o||{};const m=o.mode||'';
 if(o.after&&!m)return `<div class="wg" style="width:170px;height:170px"><img src="p1025.jpg" alt="Maya's photo" style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover"><div style="position:absolute;inset:auto 0 0 0;height:60%;background:linear-gradient(transparent,rgba(0,0,0,.45))"></div><span style="position:absolute;left:10px;top:10px;height:24px;padding:0 9px 0 7px;border-radius:12px;display:flex;align-items:center;gap:4px;font-size:12px;font-weight:700;color:#fff;background:rgba(255,255,255,.26);-webkit-backdrop-filter:blur(12px);backdrop-filter:blur(12px)">${IC.check.replace('<svg','<svg style="width:12px;height:12px;stroke-width:3.2"')}Done</span><div style="position:absolute;left:8px;right:8px;bottom:8px;border-radius:14px;padding:7px 10px;background:rgba(255,255,255,.3);-webkit-backdrop-filter:blur(14px) saturate(1.6);backdrop-filter:blur(14px) saturate(1.6);color:#fff;font-size:12.5px;line-height:1.25;box-shadow:inset 0 .6px 0 rgba(255,255,255,.55)"><b style="font-weight:700">Maya</b> · said hi to Waffles</div></div>`;
 const col=m==='tint'?'#F3E6CF':m==='clear'?'#fff':INK;
 return `<div class="wg ${m}" style="width:170px;height:170px;padding:14px 15px 15px;display:flex;flex-direction:column">
  <div style="display:flex;justify-content:space-between;align-items:flex-start"><div style="position:relative;width:46px;height:42px;margin:-4px 0 0 -6px">${ch('stranger',o.after?2:0,30,46,42,'left:0;top:0',m?`data-fill="none" data-col="${col}"`:'')}</div><span style="font-size:12px;font-weight:600;opacity:${m?.8:.5}">${o.after?'Done':'Today'}</span></div>
  <div style="flex:1"></div><p style="margin:0;font-family:var(--mona);font-weight:600;font-size:17px;line-height:1.2;letter-spacing:-.015em">${WHIM}</p></div>`};
const qrMini=(m)=>`<span style="position:absolute;right:12px;top:12px;width:30px;height:30px;border-radius:15px;display:grid;place-items:center;background:${m?'rgba(255,255,255,.18)':'rgba(118,118,128,.12)'}">${IC.qr.replace('<svg','<svg style="width:16px;height:16px"')}</span>`;
const wMed=(o)=>{o=o||{};const m=o.mode||'';
 if(o.after)return `<div class="wg ${m}" style="width:364px;height:170px;padding:8px;display:grid;grid-template-columns:1fr 1fr;gap:8px">${[['p1025','Maya','said hi to Waffles'],['p837','Jordan','the bus stop bulldog']].map(a=>`<div style="position:relative;border-radius:16px;overflow:hidden"><img src="${a[0]}.jpg" alt="" style="width:100%;height:100%;object-fit:cover;${m?'filter:grayscale(1) contrast(.9) brightness(1.1);opacity:.75':''}"><div style="position:absolute;inset:auto 0 0 0;height:55%;background:linear-gradient(transparent,rgba(0,0,0,.4))"></div><div style="position:absolute;left:6px;right:6px;bottom:6px;border-radius:11px;padding:5px 8px;background:rgba(255,255,255,.28);-webkit-backdrop-filter:blur(12px);backdrop-filter:blur(12px);color:#fff;font-size:11.5px;line-height:1.25"><b>${a[1]}</b> · ${a[2]}</div></div>`).join('')}${qrMini(1).replace('right:12px;top:12px','right:14px;top:14px')}</div>`;
 const col=m==='tint'?'#F3E6CF':m==='clear'?'#fff':INK;
 return `<div class="wg ${m}" style="width:364px;height:170px;padding:16px 18px;display:grid;grid-template-columns:96px 1fr;gap:12px;align-items:center">
  <div style="position:relative;width:96px;height:110px">${ch('stranger',0,60,96,110,'left:0;top:0',m?`data-fill="none" data-col="${col}"`:'')}</div>
  <div style="padding-right:30px"><p style="margin:0;font-family:var(--mona);font-weight:600;font-size:21px;line-height:1.2;letter-spacing:-.015em">${WHIM}</p></div>${qrMini(m)}</div>`};
const wLarge=(o)=>{o=o||{};
 if(o.after)return `<div class="wg" style="width:364px;height:382px;padding:8px;display:grid;grid-template-columns:1fr 1fr;grid-template-rows:1fr 1fr;gap:8px">${[['p1025','Maya'],['p837','Jordan'],['p1062','Sam'],['p1011','Priya']].map(a=>`<div style="position:relative;border-radius:16px;overflow:hidden"><img src="${a[0]}.jpg" alt="" style="width:100%;height:100%;object-fit:cover"><div style="position:absolute;inset:auto 0 0 0;height:45%;background:linear-gradient(transparent,rgba(0,0,0,.42))"></div><span style="position:absolute;left:10px;bottom:9px;font-size:12.5px;font-weight:700;color:#fff">${a[1]}</span></div>`).join('')}${qrMini(1)}</div>`;
 return `<div class="wg" style="width:364px;height:382px;padding:18px 20px 20px;display:flex;flex-direction:column">
  <div style="position:relative;width:96px;height:86px;margin:-4px 0 0 -8px">${ch('stranger',0,58,96,86,'left:0;top:0')}</div>
  <p style="margin:8px 0 0;font-family:var(--mona);font-weight:600;font-size:24px;line-height:1.18;letter-spacing:-.018em;padding-right:20px;text-wrap:balance">${WHIM}</p>
  <div style="flex:1"></div>
  <div style="display:grid;gap:10px"><div class="prev" style="gap:8px;justify-content:flex-start">${['p1025','p837','p1062'].map(p=>`<div class="t" style="width:98px;height:120px;border-radius:16px"><img src="${p}.jpg" alt=""></div>`).join('')}</div><span style="font-size:14px;font-weight:500">Maya, Jordan and Sam did today's whim</span></div>${qrMini()}</div>`};
const home=(o)=>{o=o||{};const m=o.mode||'';const ic=(n,l)=>`<div style="display:grid;justify-items:center">${m==='tint'?`<div style="filter:grayscale(1) sepia(.55) saturate(1.4) brightness(.78) contrast(1.05);border-radius:15px">${appIcon(n)}</div>`:appIcon(n)}<div class="wlab">${l}</div></div>`;
 return phone(`${m==='tint'?'<canvas class="wallc" data-wall="wallnight" data-seed="7" data-t="4"></canvas><div class="abs" style="inset:0;background:rgba(10,10,20,.28)"></div>':'<img class="wall" src="p1035.jpg" alt="" style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;object-position:50% 20%;transform:scale(1.35);transform-origin:50% 15%"><div class="abs" style="inset:0;background:linear-gradient(rgba(10,14,22,.38),rgba(10,14,22,.22) 40%,rgba(10,14,22,.34))"></div>'}${STAT('#fff')}
 <div class="abs" style="left:14px;right:14px;top:66px;display:grid;gap:22px;z-index:3">
  <div>${wMed({after:o.after,mode:m})}<div class="wlab">Whims</div></div>
  <div style="display:grid;grid-template-columns:170px 1fr;gap:24px;align-items:start"><div>${wSmall({after:o.after,mode:m})}<div class="wlab">Whims</div></div><div style="display:grid;grid-template-columns:1fr 1fr;gap:18px 10px">${ic('calendar','Calendar')}${ic('photos','Photos')}${ic('weather','Weather')}${ic('clock','Clock')}</div></div>
  <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:18px 10px">${ic('maps','Maps')}${ic('notes','Notes')}${ic('settings','Settings')}${ic('whims','Whims')}</div>
 </div>
 <div class="abs lgd" style="left:50%;bottom:118px;width:96px;margin-left:-48px;height:30px;border-radius:15px;display:flex;align-items:center;justify-content:center;gap:5px;font-size:13px;font-weight:600;color:#fff;-webkit-backdrop-filter:blur(14px);backdrop-filter:blur(14px);z-index:3">${S('<circle cx="11" cy="11" r="6"/><path d="M20 20l-4.5-4.5"/>','style="width:13px;height:13px"')}Search</div>
 <div class="abs lgd" style="left:12px;right:12px;bottom:12px;height:94px;border-radius:38px;display:flex;justify-content:space-around;align-items:center;padding:0 12px;-webkit-backdrop-filter:blur(18px);backdrop-filter:blur(18px);z-index:3">${['phone','safari','messages','music'].map(n=>m==='tint'?`<div style="filter:grayscale(1) sepia(.55) saturate(1.4) brightness(.78)">${appIcon(n)}</div>`:appIcon(n)).join('')}</div>${HI(1)}`)};
const accRect=(done,col)=>`<div style="width:172px;height:76px;border-radius:18px;padding:10px 12px;color:${col||'#fff'};background:rgba(255,255,255,.16);-webkit-backdrop-filter:blur(16px);backdrop-filter:blur(16px);display:grid;align-content:center;gap:1px;font-size:14px;line-height:1.22;box-shadow:inset 0 .6px 0 rgba(255,255,255,.35)">${done?`<b style="font-weight:700;display:flex;align-items:center;gap:4px">${IC.check.replace('<svg','<svg style="width:14px;height:14px;stroke-width:3"')}Done</b><span style="opacity:.85">Maya and 2 friends did today's whim</span>`:`<b style="font-weight:700">Today's whim</b><span style="opacity:.85">${WHIM}</span>`}</div>`;
const accCirc=(done)=>`<div style="width:76px;height:76px;border-radius:38px;background:rgba(255,255,255,.16);-webkit-backdrop-filter:blur(16px);backdrop-filter:blur(16px);position:relative;box-shadow:inset 0 .6px 0 rgba(255,255,255,.35)">${ch('stranger',done?2:0,42,76,76,'left:0;top:0','data-fill="none" data-col="#fff"')}${done?`<span style="position:absolute;right:6px;bottom:6px;width:18px;height:18px;border-radius:9px;background:#fff;color:#111;display:grid;place-items:center">${IC.check.replace('<svg','<svg style="width:12px;height:12px;stroke-width:3"')}</span>`:''}</div>`;
const accInline=(done)=>`<div style="color:#fff;font-size:15px;font-weight:600;display:flex;align-items:center;gap:6px;height:24px">${S('<path d="M12 3.5c.7 4.6 2.5 6.6 7.5 7.5-5 .9-6.8 2.9-7.5 7.5-.7-4.6-2.5-6.6-7.5-7.5 5-.9 6.8-2.9 7.5-7.5z"/>','style="width:15px;height:15px"')}${done?'Done today':'Compliment someone\'s pet'}</div>`;
const wl=(t)=>`<div class="wtitle">${t}</div>`;
const gallery=`<div class="wallbox" style="max-width:1260px"><img src="p1035.jpg" alt="" style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover"><div style="position:absolute;inset:0;background:rgba(10,14,22,.3)"></div>
 <div style="position:relative;display:grid;gap:26px">
  ${wl('Before you\'re done · small, medium, large')}<div style="display:flex;gap:20px;flex-wrap:wrap;align-items:flex-start">${wSmall()}${wMed()}${wLarge()}</div>
  ${wl('After you\'re done · rotates through friends\' notes every 30 minutes')}<div style="display:flex;gap:20px;flex-wrap:wrap;align-items:flex-start">${wSmall({after:1})}${wMed({after:1})}${wLarge({after:1})}</div>
 </div></div>
 <div class="wallbox" style="max-width:1260px;margin-top:20px"><canvas class="wallc" data-wall="wallnight" data-seed="7" data-t="3"></canvas>
 <div style="position:relative;display:grid;gap:26px">
  ${wl('Tinted · the character drops its paint and draws in the tint color')}<div style="display:flex;gap:20px;flex-wrap:wrap">${wSmall({mode:'tint'})}${wMed({mode:'tint'})}${wSmall({mode:'tint',after:1})}</div>
  ${wl('Clear · pure glass, white line')}<div style="display:flex;gap:20px;flex-wrap:wrap">${wSmall({mode:'clear'})}${wMed({mode:'clear'})}${wMed({mode:'clear',after:1})}</div>
  ${wl('Lock Screen · circular, rectangular, inline · before and after')}<div style="display:flex;gap:20px;flex-wrap:wrap;align-items:center">${accCirc(0)}${accCirc(1)}${accRect(0)}${accRect(1)}<div style="display:grid;gap:10px">${accInline(0)}${accInline(1)}</div></div>
 </div></div>`;
const standby=`<div class="item" style="width:640px"><div style="width:640px;max-width:100%;aspect-ratio:852/393;border-radius:44px;background:#000;position:relative;overflow:hidden;box-shadow:0 0 0 1px rgba(17,18,22,.08)"><div style="position:absolute;inset:20px 26px;display:grid;grid-template-columns:1fr 1fr;gap:22px">
 <div style="border-radius:30px;background:#111;display:grid;place-items:center;color:#fff"><div style="text-align:center"><div style="font-size:84px;font-weight:600;letter-spacing:-.04em;line-height:1">10:42</div><div style="font-size:16px;opacity:.6;margin-top:6px">Sunday</div></div></div>
 <div style="border-radius:30px;background:#111;color:#fff;padding:22px 24px;display:flex;flex-direction:column;position:relative"><div style="position:relative;width:70px;height:62px;margin:-6px 0 0 -8px">${ch('stranger',0,44,70,62,'left:0;top:0','data-fill="none" data-col="#fff"')}</div><div style="flex:1"></div><p style="margin:0;font-family:var(--mona);font-weight:600;font-size:28px;line-height:1.15;letter-spacing:-.02em">${WHIM}</p></div>
 </div></div><p class="cap"><b>StandBy</b>Uses the small widget at StandBy scale: the whim big, the spark as a white line, nothing else. At night it goes red with the system.</p></div>`;
const homes=sec('Home Screen and widgets','Drawn at real iOS sizes (small 170, medium 364 × 170, large 364 × 382 pt) on a real photo wallpaper. Every family before and after you\'re done, plus tinted and clear modes. Home Screen widgets open Today; the small QR button on medium and large opens your code.',
row(ref('locket.webp','Locket','Photo widgets on a photo wallpaper, next to app icons, nothing decorative around them.'),
 item(home(),'Home Screen, morning','Medium and small widgets show today\'s whim. The medium one has a QR button in its corner.')+item(home({after:1}),'Home Screen, after you\'re done','Friends\' notes take over: Maya and Jordan in the medium, Maya in the small with a Done mark so you know your day is finished.')+item(home({mode:'tint'}),'Tinted mode','Icons and widgets go monochrome. The spark becomes a line in the tint color.'))+gallery+row('',standby));

const decisions=sec('What was cut, and why','',`<div class="note" style="display:grid;gap:8px;max-width:880px">
 <div><b>The locked sheet (286).</b> Blurred previews already say "you'll see these after". A tap just shakes the preview.</div>
 <div><b>Swap and Switch back.</b> Replaced by swiping between two dots.</div>
 <div><b>Stop on the Lock Screen pin.</b> People remove Live Activities themselves.</div>
 <div><b>"Get your own whim" and whims.app/@alex.</b> The card carries a small wordmark only. Your code covers the in-person case.</div>
 <div><b>The Friends / Only me control on every post.</b> Asked once, then a small glyph per note.</div>
 <div><b>The slice.</b> Replaced by a gift box (two other options shown above).</div>
 <div><b>The grey "why" line under the whim, "Today's whim" labels and helper lines.</b> Removed from Today, Your code, the note sheet and Home Screen widgets. Kept only where a label is needed out of context: the Live Activity and the Lock Screen rectangle.</div>
 <div><b>Dark ink buttons.</b> Primary actions are now tinted glass in the day's color; onboarding uses clear glass.</div>
</div>`);

/* ================= mount ================= */
document.getElementById('wrap').innerHTML=intro+characters+motion+onboarding+today+notes+cards+code+asks+lock+homes+decisions;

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
regAll();document.fonts.ready.then(redrawAll);redrawAll();requestAnimationFrame(loop);addEventListener('resize',()=>{canv.forEach(c=>c._drawn=0);redrawAll()});
