const {createCanvas}=require('@napi-rs/canvas'),fs=require('fs')
const out='Android/res/drawable-nodpi/'
fs.mkdirSync(out,{recursive:true})
for(let [i,p] of [['#4515ad','#ac49f9','#ff85ba','#ffc27c','#240955'],['#062845','#016e8d','#38dfc5','#f5ff97','#052944'],['#771342','#e84063','#ff8f53','#fff18a','#470b35'],['#ddd','#ccc','#8d94b1','#f1f5ff','#111322'],['#ffe','#ffa','#c67817','#ffefa6','#381521'],['#dcc','#eee','#e688ff','#ffe1ff','#281047']].entries()){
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
if(i>=3){
 a.fillStyle=p[4];a.fillRect(0,0,1080,660)
 let glow=a.createRadialGradient(800,280,5,800,280,600);glow.addColorStop(0,p[2]);glow.addColorStop(1,p[4]);a.fillStyle=glow;a.fillRect(0,0,1080,660)
 for(let j=0;j<105;j++){a.beginPath();a.ellipse(850,275,130+j*4,70+j*1.5,j*.025,0,Math.PI*2);a.strokeStyle=p[3]+'aa';a.lineWidth=1.4;a.stroke()}
}
let sheen=a.createLinearGradient(0,0,950,460)
;['#ffffff24','#ffffff00','#ffffff3a','#ffffff00','#00000038'].forEach((v,k)=>sheen.addColorStop(k/4,v))
a.fillStyle=sheen;a.fillRect(0,0,1080,660)
let metal=a.createLinearGradient(65,220,185,310)
;['#ae8046','#ffeab1','#b08458','#fff7de'].forEach((v,k)=>metal.addColorStop(k/3,v))
a.fillStyle=metal;a.beginPath();a.roundRect(65,220,125,94,18);a.fill()
a.strokeStyle='#583b22aa';a.lineWidth=3;a.beginPath();a.roundRect(104,242,47,50,9);a.moveTo(65,266);a.lineTo(104,266);a.moveTo(151,266);a.lineTo(190,266);a.stroke()
fs.writeFileSync(out+'coast'+i+'.png',c.toBuffer('image/png'))
}
let c=createCanvas(1024,1024),a=c.getContext('2d');a.fillStyle='#6b26e7';a.fillRect(0,0,1024,1024);a.transform(1,0,-.16,1,85,0);a.lineWidth=94;a.strokeStyle='#fff';a.beginPath();a.moveTo(334,760);a.lineTo(334,270);a.lineTo(560,270);a.bezierCurveTo(750,270,750,505,560,505);a.lineTo(334,505);a.lineTo(580,505);a.bezierCurveTo(785,505,785,730,580,730);a.lineTo(334,730);a.stroke();a.fillStyle='#ebff65';a.fillRect(450,142,82,130);a.fillRect(450,730,82,140);fs.writeFileSync(out+'mark.png',c.toBuffer('image/png'))
let icon='iPhone/Assets.xcassets/AppIcon.appiconset/'
fs.mkdirSync(icon,{recursive:true})
fs.writeFileSync(icon+'Buck.png',c.toBuffer('image/png'))
let info={version:1,author:'xcode'}
fs.writeFileSync(icon+'Contents.json',JSON.stringify({images:[{filename:'Buck.png',idiom:'universal',platform:'ios',size:'1024x1024'}],info}))
fs.writeFileSync('iPhone/Assets.xcassets/Contents.json',JSON.stringify({info}))
