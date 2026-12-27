const {createCanvas}=require('@napi-rs/canvas'),fs=require('fs')
const out='Android/res/drawable-nodpi/'
fs.mkdirSync(out,{recursive:true})
for(let [i,p] of [["#4515ad", "#ac49f9", "#ff85ba", "#ffc27c", "#240955"], ["#062845", "#016e8d", "#38dfc5", "#f5ff97", "#052944"], ["#771342", "#e84063", "#ff8f53", "#fff18a", "#470b35"], ["#dddddd", "#cccccc", "#8d94b1", "#f1f5ff", "#111322"], ["#ffffee", "#ffaaaa", "#c67817", "#ffefa6", "#381521"], ["#ddcccc", "#eeeeee", "#e688ff", "#ffe1ff", "#281047"], ["#902c91", "#f65caa", "#ff9843", "#fff6b2", "#381248"], ["#121215", "#090909", "#303033", "#777777", "#060608"], ["#481322", "#e02025", "#ac001c", "#ff4c50", "#130612"], ["#6b6bd9", "#ff85c0", "#81d5ff", "#ffe8fa", "#492660"], ["#2b7853", "#1cb698", "#d8ed36", "#fff07c", "#08434d"], ["#2a3661", "#57588c", "#58d1fa", "#e0ffff", "#0b1840"], ["#2a3440", "#596275", "#617381", "#c4e8e8", "#1c1d28"], ["#102441", "#0ebed2", "#0d786d", "#5fffb2", "#071320"], ["#24061b", "#580327", "#72093b", "#f4dfef", "#100d18"], ["#301378", "#451069", "#6b28cb", "#d6afff", "#0a0616"], ["#445fa1", "#bddfff", "#80a6ea", "#fff5e2", "#4a437b"], ["#513484", "#54bef7", "#f895eb", "#a9fff7", "#4e2680"], ["#391767", "#6723a7", "#f44595", "#ffd12b", "#140c42"], ["#401573", "#844095", "#d95ccc", "#ffc4f1", "#26104a"]].entries()){
let c=createCanvas(1080,660),a=c.getContext('2d'),g=a.createLinearGradient(130,0,960,620)
let seed=50,R=()=>((seed=seed*16807%2147483647)/2147483647)
p.slice(0,4).forEach((v,j)=>g.addColorStop(j/3,v));a.fillStyle=g;a.fillRect(0,0,1080,660)
a.fillStyle=p[3];a.beginPath();a.arc(777,300,177,0,7);a.fill()
for(let y=280;y<480;y+=17){a.fillStyle=p[2];a.fillRect(590,y,380,(y-250)/17)}
for(let i=0;i<180;i++){a.fillStyle='#ffffff7a';a.fillRect(R()*1060,R()*260,3,3)}
for(let l=0;l<2;l++)for(let x=0;x<1080;){let w=20+R()*60,h=R()*160+35+l*25,y=475-h;a.fillStyle=l?p[4]:p[0]+'88';a.fillRect(x,y,w,h);a.fillRect(x+6,y-13,w*.5,15);for(let u=6;u<w-6;u+=9)for(let v=8;v<h;v+=14)if(R()<.23){a.fillStyle=p[3]+'99';a.fillRect(x+u,y+v,4,5)}x+=w+2}
a.fillStyle=p[4];a.fillRect(0,465,1080,195)
for(let j=0;j<300;j++){a.fillStyle=p[2]+'52';a.fillRect(R()*1080,475+R()*180,R()*105,2)}
function palm(x,y,s){a.save();a.translate(x,y);a.scale(s,s);a.fillStyle='#160d39';a.beginPath();a.moveTo(0,0);a.quadraticCurveTo(-60,175,35,520);a.lineTo(80,520);a.quadraticCurveTo(-28,180,9,0);a.fill()
for(let k=0;k<10;k++){a.save();a.rotate(k*.52-2.5);let d=110+R()*90;for(let u=0;u<d;u+=3){let b=u*u/d*.59;a.beginPath();a.moveTo(u,b);a.lineTo(u+12,b+u/d*14);a.lineTo(u+8,b+Math.sin(u/d*Math.PI)*(17+R()*27)+9);a.fill()}a.restore()}a.restore()}
palm(1030,233,.55);palm(915,135,.95)
g=a.createLinearGradient(0,0,815,190);g.addColorStop(0,p[4]+'c8');g.addColorStop(1,'#00000000');a.fillStyle=g;a.fillRect(0,0,1080,660)
if([3,4,7,8,11,12,13,14,15,16,17,19].includes(i)){
 a.fillStyle=p[4];a.fillRect(0,0,1080,660)
 let glow=a.createRadialGradient(800,280,5,800,280,600);glow.addColorStop(0,p[2]);glow.addColorStop(1,p[4]);a.fillStyle=glow;a.fillRect(0,0,1080,660)
 a.lineWidth=2;a.strokeStyle=p[3]+'99'
 if(i===13)for(let j=0;j<55;j++){let x=R()*1050,y=R()*640;a.beginPath();a.moveTo(x-220,y-90);a.lineTo(x-90,y-90);a.lineTo(x,y);a.arc(x,y,5,0,7);a.stroke()}
 else if(i===11)for(let j=0;j<70;j++){let x=R()*1050,y=R()*640;a.beginPath();a.moveTo(x-130,y-95);a.lineTo(x+90,y-65);a.lineTo(x,y+100);a.closePath();a.fillStyle='#ffffff17';a.fill();a.stroke()}
 else if(i===7)for(let y=0;y<680;y+=18)for(let x=-20;x<1100;x+=36){a.fillStyle='#ffffff0b';a.fillRect(x+y%36,y,17,17)}
 else if(i===16)for(let sign of [-1,1])for(let k=0;k<17;k++){a.beginPath();a.ellipse(715+sign*(100+k*7),370-k*8,160,15,sign*(.18-k*.068),0,7);a.fillStyle='#fffefa66';a.fill();a.stroke()}
 else if(i===14)for(let j=0;j<5;j++)for(let k=0;k<30;k++){a.beginPath();a.ellipse(740+200*Math.cos(j*1.57),320+210*Math.sin(j*1.57),30+k*4,10+k*2,k*.37,0,7);a.fillStyle='#15091999';a.fill();a.stroke()}
 else for(let j=0;j<105;j++){a.beginPath();a.ellipse(850,275,130+j*4,70+j*1.5,j*.025,0,Math.PI*2);a.strokeStyle=p[3]+'aa';a.lineWidth=1.4;a.stroke()}
 if(i===15||i===19){a.fillStyle='#ffffff';a.font='italic bold 135px sans-serif';a.fillText(i===15?'999':'Ксюша',520,370,490)}
 if(i===17){let r=a.createLinearGradient(0,0,1080,0);['#98ffff','#b0ff60','#ff85f6','#ffff99','#91fafa'].forEach((v,k)=>r.addColorStop(k/4,v+'70'));a.fillStyle=r;a.fillRect(0,0,1080,660)}
}
if(i===18){a.fillStyle=p[4];a.fillRect(0,450,1080,210);a.strokeStyle='#ff65d2';a.lineWidth=3;for(let j=-14;j<15;j++){a.beginPath();a.moveTo(650+20*j,450);a.lineTo(650+j*150,660);a.stroke()}for(let j=0;j<10;j++)a.fillRect(0,450+j*j*3,1080,2);a.fillStyle=p[2];for(let j=0;j<9;j++)a.fillRect(0,450+j*j*3,1080,2)}
let sheen=a.createLinearGradient(0,0,950,460)
;['#ffffff24','#ffffff00','#ffffff3a','#ffffff00','#00000038'].forEach((v,k)=>sheen.addColorStop(k/4,v))
a.fillStyle=sheen;a.fillRect(0,0,1080,660)
let metal=a.createLinearGradient(65,220,185,310)
;['#ae8046','#ffeab1','#b08458','#fff7de'].forEach((v,k)=>metal.addColorStop(k/3,v))
a.fillStyle=metal;a.beginPath();a.roundRect(65,220,125,94,18);a.fill()
a.strokeStyle='#583b22aa';a.lineWidth=3;a.beginPath();a.roundRect(104,242,47,50,9);a.moveTo(65,266);a.lineTo(104,266);a.moveTo(151,266);a.lineTo(190,266);a.stroke()
fs.writeFileSync(out+'coast'+i+'.png',c.toBuffer('image/png'))
}
let c=createCanvas(1024,1024),a=c.getContext('2d');let sky=a.createLinearGradient(80,0,900,1024)
;['#220655','#7021dc','#e442bc','#ff865e'].forEach((v,j)=>sky.addColorStop(j/3,v))
a.fillStyle=sky;a.fillRect(0,0,1024,1024)
a.save();a.beginPath();a.arc(645,451,310,0,7);a.clip()
let sun=a.createLinearGradient(0,150,0,740);sun.addColorStop(0,'#ffef89');sun.addColorStop(1,'#fa498b');a.fillStyle=sun
a.fillRect(300,90,700,310);for(let j=0;j<10;j++)a.fillRect(300,408+38*j,700,33-j*2);a.restore()
a.save();a.translate(180,475);a.rotate(-.25);a.fillStyle='#29084b';a.fillRect(-16,0,32,650)
for(let j=0;j<8;j++){a.rotate(.7854);a.beginPath();a.moveTo(0,0);a.quadraticCurveTo(110,-110,236,10);a.quadraticCurveTo(108,-27,0,25);a.fill()}a.restore()
a.save();a.translate(510,525);a.scale(.85,.85);a.translate(-510,-525)
a.shadowColor='#2b075e';a.shadowBlur=12;a.shadowOffsetY=28
a.transform(1,0,-.16,1,85,0);a.lineWidth=94;a.strokeStyle='#2a0958';a.beginPath();a.moveTo(334,760);a.lineTo(334,270);a.lineTo(560,270);a.bezierCurveTo(750,270,750,505,560,505);a.lineTo(334,505);a.lineTo(580,505);a.bezierCurveTo(785,505,785,730,580,730);a.lineTo(334,730);a.lineWidth=145;a.stroke();a.shadowBlur=0;a.shadowOffsetY=0;a.strokeStyle='#ffffff';a.lineWidth=90;a.stroke();a.fillStyle='#edff7c';a.fillRect(450,142,82,130);a.fillRect(450,730,82,140);a.restore();fs.writeFileSync(out+'mark.png',c.toBuffer('image/png'))
let icon='iPhone/Assets.xcassets/AppIcon.appiconset/'
fs.mkdirSync(icon,{recursive:true})
fs.writeFileSync(icon+'Buck.png',c.toBuffer('image/png'))
let info={version:1,author:'xcode'}
fs.writeFileSync(icon+'Contents.json',JSON.stringify({images:[{filename:'Buck.png',idiom:'universal',platform:'ios',size:'1024x1024'}],info}))
fs.writeFileSync('iPhone/Assets.xcassets/Contents.json',JSON.stringify({info}))
// A violet piggy bank with a floating gold coin, drawn at 3x.
{
 const canvas=createCanvas(900,330),ctx=canvas.getContext('2d')
 ctx.translate(450,0)
 const oval=(x,y,w,h,fill,angle=0)=>{ctx.fillStyle=fill;ctx.beginPath();ctx.ellipse(x,y,w,h,angle,0,2*Math.PI);ctx.fill()}
 const ink='#551898'
 oval(0,299,165,14,'#7937ca24')
 for(let x of [-68,53])oval(x,263,24,39,ink)
 ctx.strokeStyle=ink;ctx.lineWidth=10;ctx.beginPath();ctx.arc(-127,184,21,0,5.7);ctx.stroke()
 let gloss=ctx.createRadialGradient(-43,124,5,-15,174,139)
 gloss.addColorStop(0,'#f7deff');gloss.addColorStop(.62,'#cb98ff');gloss.addColorStop(1,'#7220ca')
 oval(0,191,127,98,gloss)
 oval(65,124,25,39,'#a760f1',.6);oval(66,123,12,24,'#fdbafb',.6)
 oval(-22,111,39,6,ink,-.08)
 oval(64,186,8,13,ink);oval(66,181,3,4,'white')
 oval(48,208,15,7,'#f590ce')
 oval(115,215,34,27,ink);oval(119,211,32,25,'#ffbbe6')
 for(let x of [111,130])oval(x,210,4,9,ink)
 oval(-32,53,36,41,'#df8320',.32);oval(-26,51,34,39,'#ffde68',.32);oval(-26,51,25,30,'#ffad24',.32)
 ctx.fillStyle='#fff4aa';ctx.font='bold 43px sans-serif';ctx.fillText('$',-39,66)
 for(let [x,y,r] of [[-168,99,18],[161,134,22],[197,225,9],[-100,47,9]]){
 ctx.beginPath();for(let i=0;i<8;i++){let d=i%2?r*.3:r;ctx.lineTo(x+d*Math.cos(i*Math.PI/4),y+d*Math.sin(i*Math.PI/4))}ctx.fillStyle='#ae69fa';ctx.fill()}
 fs.writeFileSync(out+'piggy.png',canvas.toBuffer('image/png'))
}

 // Package artwork explicitly for the iPhone asset compiler.
 for (const key of ['piggy', ...Array.from({length:20}, (_,n)=>'coast'+n)]) {
   const dir = 'iPhone/Assets.xcassets/bm_'+key+'.imageset/'
   fs.mkdirSync(dir,{recursive:true})
   fs.copyFileSync(out+key+'.png',dir+key+'.png')
   fs.writeFileSync(dir+'Contents.json',JSON.stringify({
     images:[{idiom:'universal',filename:key+'.png',scale:'1x'}],
     info:{version:1,author:'xcode'}
   }))
 }
