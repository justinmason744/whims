<script src="https://cdnjs.cloudflare.com/ajax/libs/qrcode-generator/1.4.4/qrcode.min.js"></script>
<script>
(function(){
const reduce=matchMedia('(prefers-reduced-motion: reduce)').matches;
const PAL={
  reach:{ramp:['#1F4FE0','#4F86FF','#9DBBFF','#D8E4FF','#F6F9FF'],ang:.6,light:1},
  say:{ramp:['#D62E5C','#FF5C7A','#FF9EA6','#FFD3CF','#FFF5F2'],ang:1.5,light:.9},
  stranger:{ramp:['#E2235A','#FF5B2E','#FF9F1C','#FFD45C','#FFF6D6'],ang:-1.1,light:.9},
  share:{ramp:['#7A3FD6','#A574FF','#D2B8FF','#EDE3FF','#FBF8FF'],ang:.3,light:1},
  wander:{ramp:['#E8590C','#FF9433','#FFC94D','#FFE8A3','#FFFBEA'],ang:2.0,light:1},
  /* feelings, used only on a note's card */
  nervous:{ramp:['#5B5BD6','#8C8CF2','#BFC3FF','#E4E6FF','#F7F8FF'],ang:1.1,light:1},
  fine:{ramp:['#3E8E9E','#6FBACB','#AEDDE6','#DDF2F5','#F6FCFD'],ang:.2,light:1},
  glad:{ramp:['#F08C00','#FFB938','#FFD978','#FFF0C2','#FFFCF0'],ang:-.6,light:1},
  proud:{ramp:['#C2255C','#F0568C','#FF9BBF','#FFD6E5','#FFF4F8'],ang:2.4,light:1},
  /* app ground: cool grey, close to white */
  ground:{ramp:['#C9D0DB','#DCE1E9','#E9ECF1','#F2F4F7','#FAFBFC'],ang:.9,light:.35},
  /* wallpapers */
  wallday:{ramp:['#2B4C9B','#5E86D6','#A9C4F0','#F2D9C4','#F7B58A'],ang:1.35,light:.6},
  wallnight:{ramp:['#0B1230','#1C2E66','#3D4F9A','#7A6FB0','#D18AA0'],ang:1.5,light:.4}
};
