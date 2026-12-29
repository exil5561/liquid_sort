// Liquid Sort Puzzle. Device surround and Fredoka title based on the studio's Hexa Bloom templates.
const designs = [
 ['level-193','Pour &','Sort!',0,'gold',0,'#154aff','#6ff4ff','#210e87'],
 ['level-81','Build','Combos!',-2.3,'gold',55,'#e52890','#ffc894','#5c075b'],
 ['level-192','Break','the Ice!',2.2,'gold',-36,'#00b3d9','#71feff','#003a84'],
 ['level-132','Use the','Portals!',-2,'pink',34,'#8d26ff','#f681ff','#2b0673'],
 ['level-52','Mix New','Colors!',2,'lime',-54,'#00bbac','#8bfffa','#044879'],
 ['level-3','Earn','Stars!',-1.9,'gold',80,'#fb3851','#ffc175','#790746'],
 ['map','Explore','200 Levels',1.7,'gold',-21,'#117dff','#88fff0','#052970'],
 ['home','Play','Offline!',0,'gold',8,'#4530ff','#9cbeff','#290971'],
]
const main=document.querySelector('main'), assets='../../../../assets/images/';
let W,H,ios,tablet,play;
const add=s=>main.insertAdjacentHTML('beforeend',s)
const img=(name,x,y,w,h,r=0,style='')=>add(`<img class="art" src="${name.startsWith('@')?name.slice(1):assets+name}" style="left:${x}px;top:${y}px;width:${w}px;height:${h}px;transform:rotate(${r}deg);${style}">`)
const glow=(x,y,w,h,color)=>add(`<div style="width:${w}px;height:${h}px;left:${x-w/2}px;top:${y-h/2}px;background:radial-gradient(ellipse closest-side,${color},transparent)"></div>`)
function star(x,y,w,t=0,c='#fff'){
 add(`<svg class="flash" viewBox="0 0 100 120" style="left:${x-w/2}px;top:${y-w*.6}px;width:${w}px;transform:rotate(${t}deg)"><path fill="${c}" d="M50 0 C57 46 62 52 100 60 C62 68 57 74 50 120 C43 74 38 68 0 60 C38 52 43 46 50 0Z"/></svg>`)
}

function title(a,b,y,width,size,ink,tone,center=W/2,angle=0){
 const measure=document.createElement('canvas').getContext('2d')
 const colors={gold:['#fffdb3','#ffdc25','#ff9d04','#e45414'],lime:['#faffcd','#baff33','#68ee1b','#0a9c56'],pink:['#fff9cf','#ffbfef','#ff76c7','#c3278a']}[tone]
 let font=(t,max,lim)=>{measure.font='700 200px Fredoka';return Math.min(max,lim/(measure.measureText(t).width/200+.009*t.length))}
 let s1=font(a,size*.82,width*.98),s2=font(b,size*1.12,width)
 let line=(t,k,baseline,id,col)=>{
  const f=col||['#ffffff','#ffffff','#ccecff','#5b9aff']
  let text=(dy,stroke,sw,fill)=>`<text x="0" y="${baseline+dy}" font-size="${k}" stroke="${stroke}" stroke-width="${sw}" fill="${fill}">${t}</text>`
  return `<linearGradient id="${id}" x1="0" x2="0" y1="0" y2="1"><stop stop-color="${f[0]}"/><stop offset="0.55" stop-color="${f[1]}"/><stop offset="1" stop-color="${f[2]}"/></linearGradient>`+text(k*.068,ink,k*.133,ink)+text(0,ink,k*.133,ink)+text(k*.042,f[3],k*.014,f[3])+text(0,f[0],k*.011,'url(#'+id+')')
 }
 let h=.7*s1+.91*s2
 add(`<svg class=title width="1" height="1" style="top:${y}px;left:${center}px;transform:rotate(${angle}deg)">${line(a,s1,.7*s1,'ice')}${line(b,s2,h,'candy',colors)}</svg>`)
 return y+h
}
function device(source,i,ang,y,w){
 const border=tablet?32:ios?23:19,pad=border-(tablet?5:8)
 const sw=w-2*border,sh=sw*(tablet?4/3:ios?956/440:16/9),h=sh+2*border
 const dark=true,icons=dark?'white':'#12142c'
 const tabBar=`<svg viewBox="0 0 1032 24" fill="${icons}"><text x="22" y="17" font-family="Arial" font-size="12" font-weight="bold">9:41</text><path transform="translate(968 6)" d="M0 4Q8 -3 16 4L8 12Z"/><rect x="991" y="7" width="22" height="10" rx="3" fill="none" stroke="${icons}"/><rect x="992.5" y="8.5" width="19" height="7" rx="1.5"/></svg>`
 add(`<div class="hardware ${tablet?'pad':''}" style="--icons:${icons};--pad:${pad}px;--r:${tablet?49:ios?w*.151:w*.088}px;width:${w}px;height:${h}px;left:${(W-w)/2}px;top:${y}px;transform:rotate(${ang}deg)">
 ${tablet?'':ios?'<i class=key style="top:17%;height:4%"></i><i class=key style="top:25%;height:7.4%"></i><i class=key style="top:34%;height:7.4%"></i><i class="key power" style="top:30%;height:10%"></i>':'<i class="key power" style="top:20%;height:10%"></i><i class="key power" style="top:33%;height:6%"></i>'}
 <div class=frame><div class=bezel><div class=screen>
 <img src="../../../../build/store/${tablet?'ipad':ios?'iphone':'play'}/${source}.png">
 <div class=status>${tablet?tabBar:bar(dark)}</div><div class=home></div>
 </div></div></div></div>`)
}

function sky(i){
 const [,,,,,hue,glint,light]=designs[i]
 main.style.setProperty('--light',light)
 main.style.background=glint
 add(`<img class="back" src="sky.png" style="object-fit:fill;transform:scaleX(${i%2?-1:1});filter:hue-rotate(${hue}deg);opacity:.91">`)
 glow(W*.5,H*.2,W*1.64,H*.83,glint+'b8')
 glow(W*.5,H*.6,W*1.36,H*.9,light+'e8')
 let s=87+i*4,r=()=>((s=s*16807%2147483647)/2147483647)
 for(let j=0;j<38;j++){
  let w=r()**2*6+1
  add(`<b class=star style="opacity:${.25+r()*.64};left:${r()*W}px;top:${r()*H}px;width:${w}px;height:${w}px"></b>`)
 }
 for(let k=0;k<10;k++) star((k%2?W-54:54)+(r()-.5)*68,(.23+.074*k)*H,14+r()*31,r()*26-13,k%3?'#fff':'#fff3a1')
 star(92,tablet?80:168,45,-10,'#ffffcb')
 star(983,tablet?179:333,39,13,'#ffffff')
}
function cover(){
 const w=tablet?331:579,h=w*1672/941
 const top=tablet?34:54
 glow(W*.5,top+.57*w,W*1.39,w*1.94,'#060232')
 glow(W*.5,top+.65*w,W*1.15,w*1.72,'#08013d')
 add(`<img src="intro.png" style="width:${w}px;height:${h}px;left:${(W-w)/2}px;top:${top-.35*w}px;filter:brightness(.84) contrast(1.38);mix-blend-mode:screen;mask-image:radial-gradient(ellipse 38% 26% at 50% 37%,#000 75%,transparent),radial-gradient(ellipse 51% 14% at 50% 40%,#000 92%,transparent),radial-gradient(ellipse 48% 23% at 50% 53%,#000 84%,transparent),radial-gradient(ellipse 44% 16% at 50% 72%,#000 80%,transparent)">`)
 device('level-193',0,0,tablet?440:756,tablet?738:731)
 star(tablet?296:186,tablet?224:382,41,-6,'#ffe788')
 star(tablet?791:908,tablet?272:520,53,10)
}
function poster(i){
 let [source,a,b,rot,tone,,,,ink]=designs[i]
 sky(i)
 const y=tablet?268:478,w=tablet?837:(i?855:870)
 if(i===0&&!window.alt)return cover()
 title(a,b,tablet?36:65,tablet?820:915,tablet?120:201,ink,tone,W/2)
 device(source,i,tablet?rot*.52:rot,y,w)
 if(i===0&&window.alt){
   const screen=main.querySelector('.screen')
   screen.style.background='#01012e'
   const splash=screen.querySelector('img')
   splash.src='intro.png'
   splash.style.cssText='object-fit:contain;position:absolute;inset:0;mask-image:linear-gradient(transparent 8%,black 18%,black 82%,transparent 93%)'
   if(tablet)splash.style.cssText='object-fit:cover;object-position:50% 56%;'
   return
 }
 const d=tablet?210:229
 if(i===5) {
   img('drop.png',W-d-30,y-d-12,d,d,13,'scale:-1 1;filter:drop-shadow(0 10px 9px #11064d88)')
 }else if([2,4,6].includes(i)){
   const right=i===2||i===6
   img('drop.png',right?W-d+8:-8,H-d+4,d,d,right?9:-10,'filter:drop-shadow(0 9px 9px #11064daa);'+(right?'scale:-1 1':''))
 }
 if(i===1||i===3){
   const w=tablet?224:258
   img('hero.png',i===0?-23:W-w+19,H-w*.67-10,w,w*2/3,i===0?-7:7,'filter:drop-shadow(0 10px 10px #11064d66)')
 }
}
async function render(type,i,width,height){
 ios=type==='iphone';tablet=type==='ipad';play=false
 W=1080;H=W*height/width
 main.style.cssText=`width:${W}px;height:${H}px;transform:scale(${width/W})`;main.innerHTML=''
 await document.fonts.load('700 180px Fredoka','Colors!')
 poster(i)
 await Promise.all([...document.images].map(im=>im.decode()))
 await document.fonts.ready
 await new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r)))
}
