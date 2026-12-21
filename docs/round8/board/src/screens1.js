
/* ================= helpers ================= */
const KINDS=['reach','say','stranger','share','wander'];
const KN={reach:'Reach out',say:'Say it',stranger:'Stranger',share:'Share',wander:'Wander'};
const S=(p,extra)=>`<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" ${extra||''}>${p}</svg>`;
const IC={
 x:S('<path d="M6.5 6.5l11 11M17.5 6.5l-11 11"/>'),
 pin:S('<path d="M9.2 3.5h5.6l-.9 5.6 3.3 3.4H6.8l3.3-3.4z"/><path d="M12 12.5v8"/>'),
 heart:S('<path d="M12 19.5s-7-4.3-7-9.6A3.9 3.9 0 0 1 12 7.6a3.9 3.9 0 0 1 7 2.3c0 5.3-7 9.6-7 9.6z"/>'),
 reply:S('<path d="M9.5 7.5L5 12l4.5 4.5"/><path d="M5.5 12H14a5 5 0 0 1 5 5v1"/>'),
 camera:S('<path d="M4 8.5A2.5 2.5 0 0 1 6.5 6h1.8l1.4-2h4.6l1.4 2h1.8A2.5 2.5 0 0 1 20 8.5v8A2.5 2.5 0 0 1 17.5 19h-11A2.5 2.5 0 0 1 4 16.5z"/><circle cx="12" cy="12.4" r="3.4"/>'),
 share:S('<path d="M12 3.5v11"/><path d="M8.2 7.2L12 3.5l3.8 3.7"/><path d="M7.5 10.5H6.5A1.5 1.5 0 0 0 5 12v6.5A1.5 1.5 0 0 0 6.5 20h11a1.5 1.5 0 0 0 1.5-1.5V12a1.5 1.5 0 0 0-1.5-1.5h-1"/>'),
 more:S('<circle cx="6" cy="12" r="1.3" fill="currentColor"/><circle cx="12" cy="12" r="1.3" fill="currentColor"/><circle cx="18" cy="12" r="1.3" fill="currentColor"/>'),
 qr:S('<rect x="4" y="4" width="6" height="6" rx="1.4"/><rect x="14" y="4" width="6" height="6" rx="1.4"/><rect x="4" y="14" width="6" height="6" rx="1.4"/><path d="M14 14h2.5v2.5H14zM17.5 17.5H20V20h-2.5zM14 19.5h1M19.5 14v1"/>'),
 back:S('<path d="M14.5 5.5L8 12l6.5 6.5"/>'),
 today:S('<path d="M12 3.5c.7 4.6 2.5 6.6 7.5 7.5-5 .9-6.8 2.9-7.5 7.5-.7-4.6-2.5-6.6-7.5-7.5 5-.9 6.8-2.9 7.5-7.5z"/>'),
 you:S('<circle cx="12" cy="12" r="8.8"/><circle cx="12" cy="10.2" r="3.1"/><path d="M6.6 18.2c1.3-2 3.1-2.9 5.4-2.9s4.1.9 5.4 2.9"/>'),
 people:S('<circle cx="9" cy="9" r="3"/><path d="M3.8 18.5c.8-2.6 2.7-3.9 5.2-3.9s4.4 1.3 5.2 3.9"/><circle cx="16.5" cy="9.5" r="2.4"/><path d="M15.8 14.7c2.2 0 3.7 1.1 4.4 3.4"/>'),
 lock:S('<rect x="5.5" y="10.5" width="13" height="9.5" rx="2.4"/><path d="M8.5 10.5V8a3.5 3.5 0 0 1 7 0v2.5"/>'),
 check:S('<path d="M5.5 12.5l4.2 4.2 8.8-9.4"/>'),
 chev:'<svg viewBox="0 0 8 13" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="width:8px;height:13px;color:rgba(60,60,67,.3)"><path d="M1.5 1.5l5 5-5 5"/></svg>',
 book:S('<path d="M5 5.5A2.5 2.5 0 0 1 7.5 3H19v15H7.5A2.5 2.5 0 0 0 5 20.5z"/><path d="M5 20.5A2.5 2.5 0 0 1 7.5 18H19v3H7.5"/>'),
 msg:S('<path d="M12 4.5c4.7 0 8.5 3 8.5 6.8s-3.8 6.8-8.5 6.8c-1 0-2-.1-2.9-.4L5 19.5l1.2-3.3c-1.7-1.3-2.7-3-2.7-4.9C3.5 7.5 7.3 4.5 12 4.5z"/>'),
 apple:'<svg viewBox="0 0 14 17" fill="currentColor" style="width:16px;height:19px"><path d="M11.6 9c0-2 1.6-2.9 1.7-3-1-1.4-2.4-1.6-2.9-1.6-1.2-.1-2.4.7-3 .7-.6 0-1.6-.7-2.6-.7C3.4 4.4 2 5.2 1.3 6.5c-1.5 2.6-.4 6.4 1 8.5.7 1 1.5 2.2 2.6 2.1 1-.1 1.4-.7 2.7-.7s1.6.7 2.7.6c1.1 0 1.8-1 2.5-2 .8-1.1 1.1-2.2 1.1-2.3 0 0-2.3-.9-2.3-3.7zM9.6 3c.6-.7 1-1.7.9-2.7-.9 0-1.9.6-2.5 1.3-.5.6-1 1.6-.9 2.6 1 .1 1.9-.5 2.5-1.2z"/></svg>',
 google:'<svg viewBox="0 0 48 48" style="width:19px;height:19px"><path fill="#FFC107" d="M43.6 20.1H42V20H24v8h11.3C33.7 32.7 29.2 36 24 36c-6.6 0-12-5.4-12-12s5.4-12 12-12c3.1 0 5.8 1.2 7.9 3.1l5.7-5.7C34 6.1 29.3 4 24 4 12.9 4 4 12.9 4 24s8.9 20 20 20 20-8.9 20-20c0-1.3-.1-2.6-.4-3.9z"/><path fill="#FF3D00" d="M6.3 14.7l6.6 4.8C14.7 15.1 19 12 24 12c3.1 0 5.8 1.2 7.9 3.1l5.7-5.7C34 6.1 29.3 4 24 4 16.3 4 9.7 8.3 6.3 14.7z"/><path fill="#4CAF50" d="M24 44c5.2 0 9.9-2 13.4-5.2l-6.2-5.2C29.2 35.1 26.7 36 24 36c-5.2 0-9.6-3.3-11.3-8l-6.5 5C9.5 39.6 16.2 44 24 44z"/><path fill="#1976D2" d="M43.6 20.1H42V20H24v8h11.3c-.8 2.2-2.2 4.2-4.1 5.6l6.2 5.2C37 39.2 44 34 44 24c0-1.3-.1-2.6-.4-3.9z"/></svg>',
 flash:S('<path d="M9 3h6l-1 5h3l-7 13 1.5-9H8z"/>'),
 photo:S('<rect x="3.5" y="5" width="17" height="14" rx="2.6"/><circle cx="9" cy="10" r="1.7"/><path d="M20.5 15.5l-4.5-4.5-8 8"/>')
};
const STAT=(c)=>`<div class="sb" style="color:${c||'#111'}"><span>9:41</span><svg viewBox="0 0 78 13" aria-hidden="true"><rect x="0" y="8" width="3.2" height="5" rx="1" fill="currentColor"/><rect x="5" y="5.5" width="3.2" height="7.5" rx="1" fill="currentColor"/><rect x="10" y="3" width="3.2" height="10" rx="1" fill="currentColor"/><rect x="15" y=".5" width="3.2" height="12.5" rx="1" fill="currentColor"/><path d="M31 4.2a8.6 8.6 0 0 1 11.6 0M33.3 6.8a5.3 5.3 0 0 1 7 0M35.6 9.4a2 2 0 0 1 2.4 0" stroke="currentColor" stroke-width="1.6" fill="none" stroke-linecap="round"/><rect x="50" y=".8" width="24" height="11.4" rx="3.6" fill="none" stroke="currentColor" opacity=".4"/><rect x="52" y="2.8" width="19" height="7.4" rx="2" fill="currentColor"/><path d="M75.8 4.6v3.8" stroke="currentColor" opacity=".4" stroke-width="1.4" stroke-linecap="round"/></svg></div><div class="island"></div>`;
const HI=(w)=>`<div class="hi${w?' w':''}"></div>`;
const TABS=(on)=>`<div class="tabs lg"><div class="tab${on==='Today'?' on':''}">${IC.today}<span>Today</span></div><div class="tab${on==='You'?' on':''}">${IC.you}<span>You</span></div></div>`;
const ch=(k,mood,s,w,h,style,extra)=>`<canvas class="cv" data-k="${k}" data-mood="${mood}" data-s="${s}" ${extra||''} style="width:${w}px;height:${h}px;${style||''}"></canvas>`;
let GSEED=1;const phone=(inner,bg,id)=>`<div class="ph"${id?` id="${id}"`:''}><div class="scr"${bg?` style="background:${bg}"`:''}>${bg?'':`<canvas class="wallc" data-wall="ground" data-seed="${(GSEED++%6)+1}" data-t="3" aria-hidden="true"></canvas>`}${inner}</div></div>`;
const item=(html,b,cap)=>`<div class="item">${html}<p class="cap"><b>${b}</b>${cap}</p></div>`;
const MOB=id=>`https://mobbin.com/screens/${id}`;
const ref=(f,app,note,url)=>`<div class="ref"><img src="${f}" alt="${app} screen" loading="lazy"><span><b>${url?`<a href="${url}" style="text-decoration:none">${app}.</a>`:app+'.'}</b> ${note}</span></div>`;
const sec=(title,lede,body)=>`<section class="m"><div class="sh"><h2>${title}</h2>${lede?`<p>${lede}</p>`:''}</div>${body}</section>`;
const row=(refs,items)=>`<div class="row">${refs?`<div class="refs">${refs}</div>`:''}${items}</div>`;
const WHIM="Compliment someone's pet.",WHY="The easiest opener there is.";
const WHIM2="Say good morning to someone you pass.",WHY2="A small hello changes the mood of a place.";
const KCOL={reach:['#5B8DFF','#1F4FE0'],say:['#FF6F8B','#D62E5C'],stranger:['#FF8A3D','#E8452A'],share:['#B184FF','#7A3FD6'],wander:['#FFB13D','#E8590C']};
const tint=(k)=>'--t1:#3A3D46;--t2:#17181D';
const INKT='--t1:#3A3D46;--t2:#17181D';
const NAV=(title,right,left)=>`<div class="nav">${left||'<span style="width:44px"></span>'}<span class="tt">${title}</span>${right||'<span style="width:44px"></span>'}</div>`;
const pinBtn=(on)=>`<span class="gc lg" aria-label="Keep on Lock Screen" style="${on?'color:#fff;background:rgba(21,22,26,.86)':''}">${IC.pin}</span>`;
const DATE='Sunday, December 20';

/* round 8 helpers */
const AV={Maya:'a_maya.jpg',Jordan:'a_jordan.jpg',Sam:'a_sam.jpg',Priya:'a_priya.jpg',Alex:'a_alex.jpg'};
const av=(n,z,ring)=>`<img src="${AV[n]}" alt="${n}" style="width:${z}px;height:${z}px;border-radius:50%;object-fit:cover;flex:none;${ring?`box-shadow:0 0 0 ${ring}px #fff`:''}">`;
/* smooth (continuous) corners: a superellipse mask */
const SQ=(()=>{let d='';const N=64;for(let i=0;i<=N;i++){const a=i/N*Math.PI*2,c=Math.cos(a),s=Math.sin(a);const x=50+50*Math.sign(c)*Math.pow(Math.abs(c),2/5),y=50+50*Math.sign(s)*Math.pow(Math.abs(s),2/5);d+=(i?'L':'M')+x.toFixed(2)+' '+y.toFixed(2)}
 return `url('data:image/svg+xml,${encodeURIComponent(`<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100' preserveAspectRatio='none'><path d='${d}Z'/></svg>`).replace(/'/g,'%27')}')`})();
const sq=(src,z,alt,extra)=>`<img src="${src}" alt="${alt||''}" style="width:${z}px;height:${z}px;object-fit:cover;flex:none;-webkit-mask:${SQ} center/100% 100% no-repeat;mask:${SQ} center/100% 100% no-repeat;${extra||''}">`;
const sqBox=(inner,z,extra)=>`<div style="width:${z}px;height:${z}px;position:relative;flex:none;-webkit-mask:${SQ} center/100% 100% no-repeat;mask:${SQ} center/100% 100% no-repeat;${extra||''}">${inner}</div>`;
const fcap=(n,line,z,peek,col)=>`<span style="position:absolute;left:8px;top:8px">${av(n,z||24,1.5)}</span>${peek?ch('stranger',2,22,38,34,'right:2px;top:2px;z-index:2',col?`data-fill="none" data-col="${col}"`:''):''}<div style="position:absolute;inset:auto 0 0 0;height:62%;background:linear-gradient(transparent,rgba(10,12,20,.62))"></div><p style="position:absolute;left:10px;right:10px;bottom:9px;margin:0;color:#fff;font-size:13.5px;font-weight:600;line-height:1.2;letter-spacing:-.01em">${line}</p>`;
/* the hold button. state: idle | charge (p 0..1) | done */
/* hold button: a round glass pebble with a hand-drawn fingerprint (Flo's hold logic). The kind's color floods out from the centre, a ring charges around it, the label sits below. */
const FP='<svg class="fp" viewBox="0 0 40 40" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round"><path d="M12.2 13.1c2.1-2.6 5-3.9 8.1-3.8 5.6.2 9.6 4.6 9.4 10.3"/><path d="M9.6 19.4c.1-1.6.5-3 1.1-4.2"/><path d="M14.2 30.3c-1.6-2.4-2.5-5-2.4-8 .1-4.4 3.8-7.6 8.2-7.4 4.3.2 7.3 3.9 7.2 8.1-.1 2-.4 3.9-1 5.6"/><path d="M18.4 31.6c-1.5-2.6-2.3-5.6-2.1-8.7.1-2.1 1.8-3.6 3.9-3.5 2 .1 3.5 1.8 3.4 3.8-.2 3.4-.9 6.5-2.3 9.2"/><path d="M20 23.3c.1 2.9-.4 5.6-1.5 8.1"/></svg>';
function holdBtn(k,state,p,live){p=p||0;const g=`hg${Math.random().toString(36).slice(2,7)}`;const e=state==='done'?1:state==='charge'?p:0;const C=2*Math.PI*49;
 return `<div class="hold ${state==='idle'?'idle':''} ${state==='done'?'done':''} ${live?'live':''}" data-kind="${k}" role="button" aria-label="I did it. Press and hold.">
 <div class="peb" style="${state==='charge'?`transform:scale(${(.94+.06*Math.max(0,(p-.7)/.3)).toFixed(3)})`:''}">
  <svg class="ring" viewBox="0 0 108 108"><defs><linearGradient id="${g}" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="${KCOL[k][0]}"/><stop offset="1" stop-color="${KCOL[k][1]}"/></linearGradient></defs>
   <circle class="track" cx="54" cy="54" r="49"/><circle class="prog" cx="54" cy="54" r="49" pathLength="1" stroke="url(#${g})" transform="rotate(-90 54 54)" style="stroke-dasharray:1;stroke-dashoffset:${1-e}"/></svg>
  <div class="flood"><i style="background:radial-gradient(circle at 35% 30%,${KCOL[k][0]},${KCOL[k][1]});transform:scale(${e});opacity:${Math.min(1,e*1.4).toFixed(2)}"></i></div>
  <div class="flash"></div>
  <span class="glyph" style="${e>.5?'color:#fff':''}">${state==='done'?IC.check.replace('<svg','<svg class="fp" style="stroke-width:2.6"'):FP}</span>
 </div>
 <span class="lab">${state==='done'?'Done':'I did it'}</span>
 ${live||state==='done'?'<canvas class="burst" data-scene="burst"'+(state==='done'&&!live?' data-frozen="1"':'')+' data-kind="'+k+'"></canvas>':''}
 </div>`}

/* QR as rounded dots with soft finder squares, a character glyph in the middle */
function qrSVG(text,size){if(typeof qrcode==='undefined')return `<div style="width:${size}px;height:${size}px;border-radius:24px;background:#eee"></div>`;
 const q=qrcode(0,'H');q.addData(text);q.make();const n=q.getModuleCount();const m=size/n;let s='';const inF=(r,c)=>(r<7&&c<7)||(r<7&&c>=n-7)||(r>=n-7&&c<7);const mid=n/2,hole=n*.13;
 for(let r=0;r<n;r++)for(let c=0;c<n;c++){if(inF(r,c))continue;if(Math.abs(r-mid+.5)<hole&&Math.abs(c-mid+.5)<hole)continue;if(q.isDark(r,c))s+=`<circle cx="${(c+.5)*m}" cy="${(r+.5)*m}" r="${m*.42}"/>`}
 const F=(x,y)=>`<rect x="${x*m+m*.5}" y="${y*m+m*.5}" width="${m*6}" height="${m*6}" rx="${m*2}" fill="none" stroke="#16171C" stroke-width="${m}"/><rect x="${x*m+m*2}" y="${y*m+m*2}" width="${m*3}" height="${m*3}" rx="${m*.9}"/>`;
 return `<svg viewBox="0 0 ${size} ${size}" width="${size}" height="${size}" fill="#16171C" aria-label="QR code">${s}${F(0,0)}${F(n-7,0)}${F(0,n-7)}</svg>`}

/* ================= intro ================= */
const intro=`<header class="intro">
 <h1>Whims, round 7</h1>
 <p>Doing the whim is now the center, and sharing is a choice. Everything here follows the round 7 grill and Justin's notes on round 6. Characters are small again, faces are their own, the type is sturdier and smaller, and every screen has fewer things on it.</p>
 <div class="changes">
  <div class="chg"><b>"I did it" is the main action</b>Hold it to finish. A photo and a line are optional extras you can skip, so private people have a whole path.</div>
  <div class="chg"><b>No more Swap</b>Swipe the whim sideways to see today's other one. Two dots show there are two.</div>
  <div class="chg"><b>Friends show as blurred previews</b>Their notes sit blurred on Today until you're done. The locked sheet is gone.</div>
  <div class="chg"><b>Your code is one tap away</b>Tap the Live Activity or the Lock Screen widget and your QR is on screen, with today's whim above it.</div>
  <div class="chg"><b>Onboarding explains the science</b>Five short screens built around the word "whim", each with one chart from a real study.</div>
  <div class="chg"><b>The card shares the whim, not you</b>Your line is off by default. No link, no "get your own whim", just a small wordmark.</div>
 </div>
</header>`;

/* ================= characters ================= */
const characters=sec('Characters','Round 5 line, brought back and pushed further: thicker, wobblier, width changing along the stroke, closing with an overshoot or a small gap, boiling four times a second. Each one has its own face. Below them: three options to replace the slice, and the four feelings a note can carry.',
`<div class="cast">${KINDS.map(k=>`<div class="ck"><div class="stage">${ch(k,0,104,200,170,'left:50%;top:0;margin-left:-100px')}</div><h3>${KN[k]}</h3><p>${{reach:'Speech bubble. Eager, mismatched eyes, talks first.',say:'Heart. Shy, eyes down, blushing.',stranger:'Spark. Bold: one brow up, a wink, a gap tooth.',share:'Gift. Generous, sparkly eyes. Replaces the slice.',wander:'Sun. Curious, looking off to the side, whistling.'}[k]}</p><div class="moods">${[0,1,2].map(m=>`<div>${ch(k,m,40,56,56,'left:0;top:0')}</div>`).join('')}</div><p style="font-size:12px;margin-top:2px">Waiting, holding, done</p></div>`).join('')}</div>
<div class="cast" style="grid-template-columns:repeat(auto-fill,minmax(250px,1fr))">${[['gift','Gift box','Reads as "giving" at every size, even 20 pt on the Lock Screen. The square shape is unlike any other character.',1],['cup','Cup with two straws','Sharing a drink. Friendly, but at small sizes the straws turn into antennae.'],['cookie','Cookie, cracked in half','Sharing food is the oldest kind of sharing. Too close to the sun\'s round shape at small sizes.']].map(o=>`<div class="ck${o[3]?' pick':''}"><div class="stage">${ch('share',2,104,240,170,'left:50%;top:0;margin-left:-120px','data-share="'+o[0]+'"')}</div><h3>${o[1]}${o[3]?' <span class="tag" style="margin-left:6px">Recommended</span>':''}</h3><p>${o[2]}</p></div>`).join('')}</div>
<div class="cast" style="grid-template-columns:repeat(auto-fill,minmax(170px,1fr))">${['nervous','fine','glad','proud'].map(f=>`<div class="ck"><div class="stage" style="height:130px">${ch('stranger',0,84,170,130,'left:50%;top:0;margin-left:-85px','data-feel="'+f+'"')}</div><h3 style="text-transform:capitalize">${f}</h3><p>Feeling on a note: repaints the card and changes the face.</p></div>`).join('')}</div>`);

/* ================= motion ================= */
const motion=sec('Motion','One small library. Nothing moves linearly, and only one thing moves at rest on any screen. Try the hold below: press and keep holding.',
`<div class="row" style="gap:20px">
 <div class="demo"><h3>Hold to finish</h3><div style="position:relative;width:200px;height:130px">${ch('stranger',0,86,200,130,'left:0;top:0','id="demoChar"')}</div>${holdBtn('stranger','idle',0,true)}<p>A round pebble with a fingerprint, so the shape itself says press and hold. The ring sweeps around it over one second on an ease-in-out curve while the color floods out from the centre. Let go early and it drains back. At full: a 60 ms freeze, the disc springs past full size, a flash, hand-drawn strokes burst out and the character pops.</p></div>
 <div class="demo"><h3>Word swap</h3><p class="h1" style="text-align:center;justify-self:center;margin:26px 0 22px;font-size:28px;max-width:320px">A whim is a small <span class="swapw" data-words="dare|hello|favor|challenge|adventure"></span> that makes someone's day, including yours.</p><p>Each letter leaves upward with a blur and the next word rises in behind it, 22 ms apart, on a soft spring. The line reflows smoothly as the word width changes.</p></div>
 <div class="demo"><h3>The other whim</h3><div style="position:relative;width:100%;height:150px;overflow:hidden;border-radius:18px;background:var(--ground)" id="swipeDemo"><div class="sw1" style="position:absolute;inset:0;display:grid;place-items:center;text-align:center;padding:0 24px"><p class="whim" style="font-size:22px">${WHIM}</p></div><div class="sw2" style="position:absolute;inset:0;display:grid;place-items:center;text-align:center;padding:0 24px;opacity:0"><p class="whim" style="font-size:22px">${WHIM2}</p></div><div class="dots" style="position:absolute;left:0;right:0;bottom:14px"><i class="on"></i><i></i></div></div><p>Swipe sideways: the whim slides 24 pt and crossfades, the character stays because the kind is the same. Two dots show there are two whims and nothing more.</p></div>
</div>
<div class="tw"><table class="tok"><tr><th>Token</th><th>Curve</th><th>Used for</th></tr>
<tr><td>swap.word</td><td>Per letter: blur 6 → 0 px, rise 40% → 0, fade in, 22 ms stagger, <code>cubic-bezier(.2,1.25,.4,1)</code> 420 ms</td><td>Welcome word, any in-place text change</td></tr>
<tr><td>swap.whim</td><td>Slide 24 pt and crossfade, spring response .38, damping .86</td><td>The other whim</td></tr>
<tr><td>hold.charge</td><td><code>cubic-bezier(.65,0,.35,1)</code> 1000 ms, slow start, rushes, then eases into full; ring sweeps from 12 o'clock; haptic intensity .15 → .8</td><td>Hold ring and flood</td></tr>
<tr><td>hold.release</td><td>60 ms freeze, then the disc springs 1.12 → 1 (response .45, damping .55), white flash fades 200 ms, burst 480 ms on <code>cubic-bezier(.16,1,.3,1)</code>; haptic "da-dum"</td><td>Done</td></tr>
<tr><td>pop</td><td>Spring response .35, damping .55, one small hop</td><td>Character pose change</td></tr>
<tr><td>boil</td><td>Line redrawn every 250 ms from 3 seeds</td><td>All characters (off with Reduce Motion)</td></tr>
<tr><td>rise</td><td><code>cubic-bezier(.16,1,.3,1)</code> 700 ms, 120 ms stagger</td><td>Onboarding charts</td></tr>
</table></div>`);

/* ================= onboarding ================= */
const progBar=(n)=>`<div class="abs" style="left:24px;right:24px;top:62px;display:flex;gap:6px;z-index:5">${[1,2,3,4,5].map(i=>`<i style="flex:1;height:4px;border-radius:2px;background:${i<=n?'var(--ink)':'rgba(60,60,67,.16)'}"></i>`).join('')}</div>`;
const skip=`<span class="abs" style="right:20px;top:76px;font-size:17px;color:var(--ink);font-weight:500;z-index:5;height:44px;display:flex;align-items:center">Skip</span>`;
const next=(label)=>`<div class="abs" style="left:20px;right:20px;bottom:44px"><span class="btn lg" style="color:var(--ink)">${label||'Next'}</span></div>`;
const head=(t,cite)=>`<div class="abs" style="left:28px;right:28px;top:500px;text-align:center;display:grid;gap:12px;justify-items:center"><p class="h1">${t}</p>${cite?`<span class="cite">${S('<circle cx="12" cy="12" r="8.5"/><path d="M12 11v5M12 8h.01"/>')}${cite}</span>`:''}</div>`;
const ob1=phone(`${STAT()}${progBar(1)}
 ${[['reach',78,250,46],['say',140,196,44],['stranger',196,176,56],['share',254,198,44],['wander',316,250,48]].map(a=>ch(a[0],0,a[3],a[3]*1.8,a[3]*1.6,`left:${a[1]-a[3]*.9}px;top:${a[2]-a[3]*.8}px`)).join('')}
 <div class="abs" style="left:28px;right:28px;top:350px;text-align:center"><p class="h1" style="font-size:30px;line-height:1.18">A whim is a small <span class="swapw" data-words="dare|hello|favor|challenge|adventure" data-color="1"></span> that makes someone's day, including yours.</p></div>
 ${next()}${HI()}`);
const bars=`<div class="abs" style="left:28px;right:28px;top:250px;display:grid;gap:34px">
 <div style="display:grid;gap:10px"><span style="font-size:15px;color:var(--ink2);letter-spacing:-.01em">How much you think they'll like it</span><div style="height:22px;border-radius:11px;background:rgba(118,118,128,.1);overflow:hidden"><i class="bar" style="--w:38%;--d:.2s;display:block;height:100%;border-radius:11px;background:#B8BDC7"></i></div></div>
 <div style="display:grid;gap:10px"><span style="font-size:15px;color:var(--ink);font-weight:600;letter-spacing:-.01em">How much they actually do</span><div style="height:22px;border-radius:11px;background:rgba(118,118,128,.1);position:relative"><i class="bar" style="--w:84%;--d:.75s;display:block;height:100%;border-radius:11px;background:linear-gradient(90deg,#9DBBFF,#4F86FF)"></i>${ch('reach',2,40,64,58,'left:calc(84% - 30px);top:-46px','data-rise="1"')}</div></div>
</div>`;
const ob2=(toast)=>phone(`${STAT()}${progBar(2)}${skip}${bars}${head("People like hearing from you more than you think.","Liu et al., 2022 · 5,900+ people")}${next()}${toast?`<div class="toast lg">${IC.book.replace('<svg','<svg style="width:17px;height:17px"')}Sources are in Settings → References</div>`:''}${HI()}`);
const commute=`<div class="abs" style="left:24px;right:24px;top:180px;height:300px"><svg viewBox="0 0 345 280" width="345" height="280" style="overflow:visible">
 <defs><linearGradient id="cg" x1="0" x2="1"><stop offset="0" stop-color="#FFB13D"/><stop offset="1" stop-color="#E8452A"/></linearGradient></defs>
 <path d="M8 250H337" stroke="rgba(60,60,67,.16)" stroke-width="1"/>
 <path class="draw" style="--d:.2s" d="M8 140 C 80 150, 150 178, 230 196 S 320 214, 337 218" fill="none" stroke="#B8BDC7" stroke-width="3" stroke-dasharray="2 8" stroke-linecap="round" pathLength="1"/>
 <path class="draw" style="--d:.8s" d="M8 140 C 80 128, 140 96, 210 74 S 310 44, 337 40" fill="none" stroke="url(#cg)" stroke-width="4" stroke-linecap="round" pathLength="1"/>
 <text x="337" y="270" text-anchor="end" font-size="13" fill="rgba(60,60,67,.6)" font-family="-apple-system,sans-serif">End of the ride</text>
 <text x="8" y="270" font-size="13" fill="rgba(60,60,67,.6)" font-family="-apple-system,sans-serif">Start</text>
 <text x="337" y="240" text-anchor="end" font-size="14" fill="rgba(60,60,67,.75)" font-family="-apple-system,sans-serif">What people expected</text>
 <text x="8" y="104" font-size="14" font-weight="600" fill="#16171C" font-family="-apple-system,sans-serif">What they felt</text>
</svg>${ch('stranger',2,40,64,60,'left:277px;top:-14px','data-rise="1"')}</div>`;
const ob3=phone(`${STAT()}${progBar(3)}${skip}${commute}${head("Talking to strangers feels better than we think.","Epley & Schroeder, 2014 · introverts too")}${next()}${HI()}`);
const tiles=`<div class="abs" style="left:24px;right:24px;top:180px;display:grid;gap:22px">
 <div style="display:flex;justify-content:space-between">${KINDS.map((k,i)=>`<div class="tile" style="--d:${.2+i*.45}s;width:58px;height:58px;border-radius:18px;background:#fff;position:relative;box-shadow:0 0 0 .5px rgba(0,0,0,.05)">${ch(k,0,38,58,58,'left:0;top:0','data-fill="none" data-col="#B8BDC7"')}<div class="lit" style="position:absolute;inset:0">${ch(k,2,38,58,58,'left:0;top:0')}</div></div>`).join('')}</div>
 <svg viewBox="0 0 345 210" width="345" height="210" style="overflow:visible"><defs><linearGradient id="vg" x1="0" x2="1"><stop offset="0" stop-color="#FFB13D"/><stop offset="1" stop-color="#E8452A"/></linearGradient><linearGradient id="va" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FF8A3D" stop-opacity=".22"/><stop offset="1" stop-color="#FF8A3D" stop-opacity="0"/></linearGradient></defs>
  <path d="M0 176H345" stroke="rgba(60,60,67,.16)"/>
  <path class="draw" style="--d:.3s" d="M4 150 C 60 128, 120 118, 180 122 S 290 140, 341 146" fill="none" stroke="#B8BDC7" stroke-width="3" stroke-dasharray="2 8" stroke-linecap="round" pathLength="1"/>
  <path d="M4 150 C 70 128, 140 92, 210 66 S 310 34, 341 28 L341 176 L4 176Z" fill="url(#va)" class="area"/>
  <path class="draw" style="--d:.8s" d="M4 150 C 70 128, 140 92, 210 66 S 310 34, 341 28" fill="none" stroke="url(#vg)" stroke-width="4" stroke-linecap="round" pathLength="1"/>
  <circle cx="341" cy="28" r="5" fill="#E8452A" class="area"/>
  <text x="200" y="52" text-anchor="end" font-size="14" font-weight="600" fill="#16171C" font-family="-apple-system,sans-serif">A different kind act each time</text>
  <text x="341" y="166" text-anchor="end" font-size="14" fill="rgba(60,60,67,.75)" font-family="-apple-system,sans-serif">The same act every time</text>
  <text x="0" y="198" font-size="13" fill="rgba(60,60,67,.6)" font-family="-apple-system,sans-serif">Week 1</text><text x="345" y="198" text-anchor="end" font-size="13" fill="rgba(60,60,67,.6)" font-family="-apple-system,sans-serif">Week 10</text></svg>
</div>`;
const ob4=phone(`${STAT()}${progBar(4)}${skip}${tiles}${head("A different kind act each time keeps lifting your mood.","Lyubomirsky et al. · varied vs. repeated acts")}${next()}${HI()}`);
const ob5=phone(`${STAT()}${progBar(5)}
 <div class="abs" style="left:52px;right:52px;top:150px;height:300px">
  ${['p1025','p837','p1062'].map((p,i)=>`<div style="position:absolute;width:110px;height:140px;border-radius:20px;overflow:hidden;left:${[-6,90,184][i]}px;top:${[150,176,150][i]}px;transform:rotate(${[-8,2,9][i]}deg);box-shadow:0 0 0 .5px rgba(0,0,0,.06),0 10px 24px -16px rgba(20,30,50,.4)"><img src="${p}.jpg" alt="" style="width:100%;height:100%;object-fit:cover;filter:blur(6px);transform:scale(1.2)"></div>`).join('')}
  <div class="card" style="position:absolute;left:24px;right:24px;top:0;padding:20px 20px 22px;display:grid;gap:10px;text-align:left">
   <span style="font-size:13px;color:var(--ink2)">${DATE}</span>
   <p class="whim" style="font-size:21px">${WHIM}</p>
   <div style="position:absolute;right:10px;top:4px;width:56px;height:52px">${ch('stranger',0,34,56,52,'left:0;top:0')}</div>
  </div>
 </div>
 ${head("Everyone gets the same whim each day.")}${next("See today's whim")}${HI()}`);
const settingsRefs=phone(`${STAT()}${NAV('References','',`<span class="gc lg">${IC.back}</span>`)}
 <div class="abs" style="left:16px;right:16px;top:118px;display:grid;gap:8px">
  <div class="grp">${[['People like hearing from you more than they expect.','Liu et al., 2022'],['A thank-you lands better than the writer predicts.','Kumar & Epley, 2018'],['Talking to strangers makes a commute happier.','Epley & Schroeder, 2014'],['Kind acts lift the giver\'s mood, a small, steady effect.','Curry et al., 2018'],['Varied kind acts keep lifting happiness; repeating one stops working.','Lyubomirsky, Sheldon & Schkade, 2005'],['Varied days and new places link to a better mood.','Heller et al., 2020'],['Short walks somewhere new raise warm feelings.','Sturm et al., 2020']].map(r=>`<div class="li" style="min-height:66px;align-items:center"><div style="display:grid;gap:1px;padding:10px 0"><span style="font-size:16px;line-height:1.3">${r[0]}</span><span style="font-size:13px;color:var(--ink2)">${r[1]}</span></div><span style="margin-left:auto">${IC.chev}</span></div>`).join('')}</div>
  <p style="font-size:13px;color:var(--ink2);margin:6px 18px 0;line-height:1.4">Whims is a set of small, proven nudges. It isn't treatment.</p>
 </div>${HI()}`);
const onboarding=sec('Onboarding','Five short screens, anchored on the word "whim". One moment or chart per screen, one plain sentence, a tiny citation. Tap a citation and a toast points to References in Settings. No account and no permission asks here.',
row(ref('r_breathwrk.webp','Breathwrk','One chart with a clear winning line, the headline above it, a tiny study note.',MOB('15d3796d-cae1-4514-b233-a0c4b1184c7b'))+ref('r_meplus.webp','Me+','Chart over a light ground, the good line in color, the other in grey.',MOB('32dd9a7a-5e75-4368-b445-845304e7eaab')),
 item(ob1,'1. What a whim is','The word "dare" changes in place: hello, favor, challenge, adventure. The rest of the sentence holds still.')+item(ob2(),'2. Reaching out','Expected versus real appreciation. The real bar grows past the guess.')+item(ob3,'3. Strangers','Expected mood dips, the real one rises. Held for introverts too.')+item(ob4,'4. Variety','Each kind lights up in turn. Happiness keeps rising for people who vary their acts and flattens for people who repeat one.')+item(ob5,'5. Everyone gets the same whim','Friends\' notes fan in blurred behind today\'s whim. The button goes straight to Today.')+item(ob2(1),'Tapping a citation','A small toast, no sheet. The sources live in Settings.')+item(settingsRefs,'Settings → References','Each study in one plain line. Tapping opens the source.')));

/* ================= today ================= */
const prevs=(names)=>`<div style="display:grid;gap:10px;justify-items:center"><span class="seglbl">${names}</span><div class="prev">${['p1025','p837','p1062'].map(p=>`<div class="t"><img src="${p}.jpg" alt=""></div>`).join('')}</div></div>`;
const todayScr=(o)=>{o=o||{};const k='stranger';return phone(`${STAT()}${NAV(DATE,pinBtn(o.pinned))}
 <div class="abs" style="left:24px;right:24px;top:200px;display:flex;flex-direction:column;align-items:center;text-align:center">
  <div class="hopw" style="position:relative;width:170px;height:128px">${ch(k,o.mood||0,68,170,128,'left:0;top:0')}</div>
  <div style="position:relative;width:100%;min-height:76px;margin-top:12px">
   <div style="${o.swiping?'transform:translateX(-26px);opacity:.25':''}"><p class="whim" style="max-width:300px;margin:0 auto">${o.other?WHIM2:WHIM}</p></div>
  </div>
  ${o.done?'':`<div class="dots" style="margin-top:14px"><i class="${o.other?'':'on'}"></i><i class="${o.other?'on':''}"></i></div>`}
 </div>
 <div class="abs" style="left:20px;right:20px;bottom:290px">${prevs('Maya, Jordan and Sam did today\'s whim')}</div>
 <div class="abs" style="left:0;right:0;bottom:124px;display:flex;justify-content:center">${holdBtn(k,o.state||'idle',o.p,o.live)}</div>
 ${TABS('Today')}${HI()}`,null,o.id)};
const myRow=(withNote)=>`<div class="grp" style="display:flex;align-items:center;gap:12px;padding:10px 12px 10px 10px">
 ${withNote?`<img src="p237.jpg" alt="Your photo of a black puppy" style="width:56px;height:56px;object-fit:cover;border-radius:17px;flex:none">`:`<div style="width:52px;height:64px;border-radius:13px;background:var(--ground);position:relative;flex:none">${ch('stranger',2,34,52,64,'left:0;top:0')}</div>`}
 <div style="min-width:0;flex:1;display:grid;gap:2px"><span style="font-size:15px;font-weight:600;letter-spacing:-.01em">Done</span><span style="font-size:14px;color:var(--ink2);line-height:1.3;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden">${withNote?'A puppy named Bean outside the laundromat.':''}</span></div>
 <span class="btn fill" style="height:34px;padding:0 14px;font-size:15px;flex:none">${withNote?'Share':'Add a note'}</span></div>`;
const fnote=(n,init,col,time,img,line,ar)=>`<div style="display:grid;gap:10px"><div style="display:flex;align-items:center;gap:10px;font-size:15px"><i style="width:30px;height:30px;border-radius:15px;background:${col};display:grid;place-items:center;font-style:normal;font-size:12px;font-weight:700;color:#fff">${init}</i><b style="font-weight:600">${n}</b><span style="color:var(--ink2)">${time}</span></div><div style="aspect-ratio:${ar||'4/5'};border-radius:22px;overflow:hidden"><img src="${img}.jpg" alt="${n}'s photo" style="width:100%;height:100%;object-fit:cover;object-position:50% 18%;display:block"></div>${line?`<p style="margin:0;font-size:16px;line-height:1.35;letter-spacing:-.01em">${line}</p>`:''}<div style="display:flex;gap:8px"><span class="btn fill" aria-label="Nice" style="height:36px;width:48px;padding:0;font-size:15px;font-weight:500">${IC.heart.replace('<svg','<svg style="width:18px;height:18px"')}</span><span class="btn fill" style="height:36px;padding:0 14px;font-size:15px;font-weight:500">${IC.reply.replace('<svg','<svg style="width:17px;height:17px"')}Reply</span></div></div>`;
const doneHead=()=>`<div style="display:flex;align-items:center;gap:12px;padding:0 2px"><div style="position:relative;width:52px;height:48px;flex:none">${ch('stranger',2,34,52,48,'left:0;top:0')}</div><p class="whim" style="font-size:22px;text-align:left;flex:1">${WHIM}</p></div>`;
const todayDone=phone(`${STAT()}${NAV(DATE,pinBtn())}
 <div class="abs" style="left:20px;right:20px;top:118px;display:grid;gap:14px">
  ${doneHead()}
  ${myRow(1)}
  <div style="font-size:20px;font-weight:700;letter-spacing:-.02em;margin-top:10px">Friends today</div>
  <div style="display:flex;align-items:center;gap:10px;padding:2px 0"><div style="width:40px;height:40px;border-radius:12px;background:#fff;position:relative">${ch('reach',2,26,40,40,'left:0;top:0')}</div><span style="font-size:15px"><b style="font-weight:600">Sam</b> did today's whim, no note</span></div>
  ${fnote('Maya','M','#4F86FF','2h ago','p1025','Asked if I could say hi to her pug. His name is Waffles.','16/10')}
 </div>
 <div class="abs" style="left:0;right:0;bottom:0;height:150px;background:linear-gradient(rgba(242,243,245,0),var(--ground) 70%);z-index:9"></div>${TABS('Today')}${HI()}`);
const friendsEnd=phone(`${STAT()}
 <div class="abs" style="left:20px;right:20px;top:-150px;display:grid;gap:12px">${fnote('Jordan','J','#FF5C7A','1h ago','p837','The bulldog at the bus stop. His owner looked so proud.')}</div>
 <div class="abs" style="left:20px;right:20px;top:520px;display:flex;flex-direction:column;align-items:center;text-align:center">
  <div style="position:relative;width:120px;height:90px">${ch('stranger',1,54,120,90,'left:0;top:0')}</div>
  <p style="margin:8px 0 0;font-size:17px;font-weight:600;letter-spacing:-.02em;max-width:240px;line-height:1.3">That's everyone. Tomorrow's whim comes at 8.</p>
 </div>
 <div class="abs" style="left:0;right:0;top:0;height:150px;z-index:9;-webkit-backdrop-filter:blur(10px);backdrop-filter:blur(10px);-webkit-mask-image:linear-gradient(#000 70%,transparent);mask-image:linear-gradient(#000 70%,transparent);background:rgba(242,243,245,.9)"></div>
 ${NAV('Friends today','',`<span class="gc lg">${IC.back}</span>`)}${TABS('Today')}${HI()}`);
const today=sec('Today','The whole app on most days. The whim is the biggest thing, at a calm size. The character is a small accent above it. One thing to do: hold the round "I did it" button. The Lock Screen pin is a small button in the corner, and it has no Stop.',
row(ref('r_stoic.webp','stoic.','One prompt, generous space, one small action under it.',MOB('94847e3a-aa6a-423e-93cf-23e8efb94839'))+ref('r_bereal.webp','BeReal','Friends\' content blurred until you take part. We keep the blur, drop the banner.',MOB('a7d8ee3c-7ba9-499e-990f-12ba153b1709')),
 item(todayScr({live:1,id:'todayLive'}),'Today (try the hold)','Blurred previews of Maya, Jordan and Sam\'s notes. Tapping one gives a small shake. Hold the button to finish.')+item(todayScr({other:1}),'The other whim','Swiped to the second dot. Same kind, same character. Switch back and forth freely until you\'re done.')+item(todayScr({state:'charge',p:.62,mood:1}),'Holding','The ring sweeps around from the top, the color floods out from the middle of the disc, the character squishes and looks up.')+item(todayScr({state:'done',mood:2,done:1}),'Released','Freeze, flash, a burst of hand-drawn strokes, the character pops. The note sheet rises a moment later.')+item(todayDone,'Done','The whim stays on top with a check, then your note, then Friends today. Sam did it with no note, so Sam gets a slim row.')+item(friendsEnd,'The list ends','No endless feed. The character in a calm pose, and one line with tomorrow\'s time.')));
