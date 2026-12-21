/* ---------- OKLab helpers ---------- */
function hex2lin(h){const n=parseInt(h.slice(1),16);return [(n>>16)&255,(n>>8)&255,n&255].map(v=>{v/=255;return v<=.04045?v/12.92:Math.pow((v+.055)/1.055,2.4)})}
function toLab(h){const [r,g,b]=hex2lin(h);let l=.4122214708*r+.5363325363*g+.0514459929*b,m=.2119034982*r+.6806995451*g+.1073969566*b,s=.0883024619*r+.2817188376*g+.6299787005*b;l=Math.cbrt(l);m=Math.cbrt(m);s=Math.cbrt(s);return [.2104542553*l+.7936177850*m-.0040720468*s,1.9779984951*l-2.4285922050*m+.4505937099*s,.0259040371*l+.7827717662*m-.8086757660*s]}
function rampAt(labs,t){t=Math.max(0,Math.min(.9999,t))*(labs.length-1);const i=Math.floor(t),f=t-i;return labs[i].map((v,k)=>v+(labs[i+1][k]-v)*f)}
const GRID={};
for(const k in PAL){const p=PAL[k],labs=p.ramp.map(toLab),g=[];const dx=Math.cos(p.ang),dy=Math.sin(p.ang);
  for(let y=0;y<4;y++)for(let x=0;x<4;x++){const u=x/3-.5,v=y/3-.5;let t=.5+(u*dx+v*dy)*1.05+.16*Math.sin(x*1.7+y*2.3+p.ang*3);
    // a light ribbon crossing the patch
    const rib=Math.exp(-Math.pow((u*dy-v*dx)-.08,2)/.05);t=t*(1-.55*rib)+.98*.55*rib;g.push(...rampAt(labs,t))}
  GRID[k]=new Float32Array(g)}
/* ---------- WebGL mesh renderer (bicubic Bezier patch, OKLab, warp, light, grain) ---------- */
const glc=document.createElement('canvas');glc.width=1400;glc.height=1400;
const gl=glc.getContext('webgl',{preserveDrawingBuffer:true,premultipliedAlpha:false,antialias:false});
let prog,uni={};
if(gl){
const vs=`attribute vec2 p;varying vec2 uv;void main(){uv=p*.5+.5;gl_Position=vec4(p,0.,1.);}`;
const fs=`precision highp float;varying vec2 uv;uniform vec3 C[16];uniform float t,seed,light,warp;uniform vec2 res;
float h(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
vec3 lin(vec3 c){float L=c.x,a=c.y,b=c.z;float l=L+.3963377774*a+.2158037573*b,m=L-.1055613458*a-.0638541728*b,s=L-.0894841775*a-1.2914855480*b;l=l*l*l;m=m*m*m;s=s*s*s;
 return vec3(4.0767416621*l-3.3077115913*m+.2309699292*s,-1.2684380046*l+2.6097574011*m-.3413193965*s,-.0041960863*l-.7034186147*m+1.7076147010*s);}
vec3 srgb(vec3 c){c=clamp(c,0.,1.);return mix(c*12.92,1.055*pow(c,vec3(1./2.4))-.055,step(.0031308,c));}
vec4 bern(float u){float v=1.-u;return vec4(v*v*v,3.*u*v*v,3.*u*u*v,u*u*u);}
void main(){vec2 q=vec2(uv.x,1.-uv.y);
 vec2 w=q+warp*.07*vec2(sin(q.y*2.4+t*.45+seed)+.5*sin(q.x*4.3-t*.62+seed*2.1),cos(q.x*2.2-t*.38+seed*1.3)+.5*cos(q.y*3.9+t*.55+seed));
 w=clamp(w,0.,1.);vec4 bu=bern(w.x),bv=bern(w.y);vec3 c=vec3(0.);
 for(int j=0;j<4;j++){for(int i=0;i<4;i++){float wt=bu[i]*bv[j];c+=C[j*4+i]*wt;}}
 float band=exp(-pow((dot(w-vec2(.5),normalize(vec2(.82,-.57)))-.32*sin(t*.28+seed))/.13,2.));c.x+=light*.07*band;
 vec3 col=srgb(lin(c));col+=(h(gl_FragCoord.xy+fract(t*7.)*91.)-.5)*.055;gl_FragColor=vec4(col,1.);}`;
function sh(type,src){const s=gl.createShader(type);gl.shaderSource(s,src);gl.compileShader(s);return s}
prog=gl.createProgram();gl.attachShader(prog,sh(gl.VERTEX_SHADER,vs));gl.attachShader(prog,sh(gl.FRAGMENT_SHADER,fs));gl.linkProgram(prog);gl.useProgram(prog);
const b=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,b);gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-1,-1,1,-1,-1,1,1,1]),gl.STATIC_DRAW);
const loc=gl.getAttribLocation(prog,'p');gl.enableVertexAttribArray(loc);gl.vertexAttribPointer(loc,2,gl.FLOAT,false,0,0);
['C','t','seed','light','warp','res'].forEach(n=>uni[n]=gl.getUniformLocation(prog,n));
}
function mesh(pal,w,h,t,opt){opt=opt||{};w=Math.min(1400,Math.round(w));h=Math.min(1400,Math.round(h));
  if(!gl)return null;gl.viewport(0,0,w,h);gl.uniform3fv(uni.C,GRID[pal]);gl.uniform1f(uni.t,t);gl.uniform1f(uni.seed,opt.seed||1);
  gl.uniform1f(uni.light,opt.light==null?PAL[pal].light:opt.light);gl.uniform1f(uni.warp,opt.warp==null?1:opt.warp);gl.uniform2f(uni.res,w,h);gl.drawArrays(gl.TRIANGLE_STRIP,0,4);
  return {src:glc,sx:0,sy:glc.height-h,w,h}}
function paintMesh(ctx,pal,x,y,w,h,t,opt){const d=devicePixelRatio>1?1.5:1;const m=mesh(pal,w*d,h*d,t,opt);if(!m){ctx.fillStyle=PAL[pal].ramp[2];ctx.fillRect(x,y,w,h);return}ctx.drawImage(m.src,m.sx,m.sy,m.w,m.h,x,y,w,h)}
