// Original Buck Me sticker artwork, rendered without fonts or third-party sprites.
const {createCanvas}=require('@napi-rs/canvas')
const fs=require('fs')
const dir='Android/res/drawable-nodpi/'
fs.mkdirSync(dir,{recursive:true})
const palette={cash:'#8dff92',coin:'#ffdf78',flame:'#ff7969',diamond:'#79e6ff',crown:'#ffe878',bolt:'#e3fb81',rich:'#ffe878',skull:'#e2d8f8',heart:'#ff75be',cry:'#8fdcfe',car:'#f7a073',palm:'#90f3a4',party:'#d1a3ff',ice:'#aae9ff'}
function path(a,pts,fill){
 a.beginPath();pts.forEach(([x,y],i)=>i?a.lineTo(x,y):a.moveTo(x,y));a.closePath();a.fillStyle=fill;a.fill();a.stroke()
}
for(const [id,color] of Object.entries(palette)){
 const c=createCanvas(192,192),a=c.getContext('2d')
 a.strokeStyle='#211339';a.lineWidth=7;a.lineJoin='round';a.lineCap='round'
 a.fillStyle='#1c1034';a.beginPath();a.arc(96,96,87,0,Math.PI*2);a.fill()
 a.strokeStyle=color;a.lineWidth=3;a.stroke()
 a.shadowColor=color;a.shadowBlur=15
 a.strokeStyle='#211339';a.lineWidth=6
 if(id==='cash'){
   a.save();a.translate(96,96);a.rotate(-.25);a.beginPath();a.roundRect(-61,-36,122,72,10);a.fillStyle=color;a.fill();a.stroke()
   a.beginPath();a.arc(0,0,22,0,Math.PI*2);a.fillStyle='#367e67';a.fill();a.stroke()
   a.strokeStyle='#efffd5';a.lineWidth=5;a.beginPath();a.moveTo(-9,-9);a.lineTo(9,-9);a.lineTo(9,0);a.lineTo(-9,0);a.lineTo(-9,9);a.lineTo(9,9);a.moveTo(0,-16);a.lineTo(0,16);a.stroke();a.restore()
 }else if(id==='coin'){
   a.beginPath();a.ellipse(96,96,48,58,0,0,Math.PI*2);a.fillStyle=color;a.fill();a.stroke()
   a.strokeStyle='#9d641a';a.beginPath();a.ellipse(96,96,31,41,0,0,Math.PI*2);a.stroke()
   path(a,[[100,67],[81,95],[95,95],[90,125],[114,86],[99,86]],'#fff5ab')
 }else if(id==='flame'){
   path(a,[[95,24],[117,65],[138,55],[150,102],[144,138],[116,162],[77,162],[49,138],[42,107],[65,66],[77,89]],color)
   path(a,[[97,95],[117,125],[106,150],[82,150],[74,128]],'#ffe878')
 }else if(id==='diamond'){
   path(a,[[42,69],[66,48],[126,48],[151,69],[96,151]],color)
   a.strokeStyle='#267a95';a.beginPath();a.moveTo(42,69);a.lineTo(151,69);a.moveTo(66,48);a.lineTo(79,69);a.lineTo(96,151);a.lineTo(114,69);a.lineTo(126,48);a.stroke()
 }else if(id==='crown'){
   path(a,[[42,66],[76,96],[96,45],[116,96],[150,66],[137,139],[55,139]],color)
   a.fillStyle='#f65cb6';a.beginPath();a.arc(96,119,8,0,Math.PI*2);a.fill()
 }else if(id==='bolt'){
   path(a,[[108,28],[56,103],[91,103],[79,162],[140,78],[104,78]],color)
 }else if(id==='rich'){
   a.beginPath();a.arc(96,96,59,0,Math.PI*2);a.fillStyle=color;a.fill();a.stroke()
   for(const x of [72,120]){
     a.fillStyle='#255d46';a.fillRect(x-15,67,30,27)
     a.strokeStyle='#f5ffb8';a.lineWidth=4;a.beginPath();a.moveTo(x+7,72);a.lineTo(x-7,72);a.lineTo(x-7,80);a.lineTo(x+7,80);a.lineTo(x+7,88);a.lineTo(x-7,88);a.moveTo(x,68);a.lineTo(x,92);a.stroke()
   }
   a.strokeStyle='#211339';a.lineWidth=6;a.beginPath();a.arc(96,104,30,.15,Math.PI-.15);a.stroke()
 }else if(id==='skull'){
   a.beginPath();a.arc(96,83,55,Math.PI,.0);a.lineTo(151,107);a.quadraticCurveTo(146,125,128,129);a.lineTo(128,153);a.lineTo(64,153);a.lineTo(64,129);a.quadraticCurveTo(46,125,41,107);a.closePath();a.fillStyle=color;a.fill();a.stroke()
   a.fillStyle='#211339';for(const x of [72,120]){a.beginPath();a.ellipse(x,88,16,20,0,0,Math.PI*2);a.fill()}
   path(a,[[96,104],[88,119],[104,119]],'#211339')
   for(const x of [81,96,111]){a.beginPath();a.moveTo(x,138);a.lineTo(x,151);a.stroke()}
 }else if(id==='heart'){
   a.beginPath();a.moveTo(96,151);a.bezierCurveTo(8,93,44,39,74,56);a.quadraticCurveTo(88,61,96,76);a.quadraticCurveTo(122,30,146,61);a.bezierCurveTo(180,100,120,137,96,151);a.fillStyle=color;a.fill();a.stroke()
   a.strokeStyle='#ffd5ed';a.lineWidth=5;a.beginPath();a.moveTo(53,76);a.quadraticCurveTo(63,63,76,73);a.stroke()
 }else if(id==='cry'){
   a.beginPath();a.arc(96,94,57,0,Math.PI*2);a.fillStyle='#ffdd83';a.fill();a.stroke()
   for(const x of [72,120]){a.strokeStyle='#211339';a.beginPath();a.moveTo(x-12,79);a.lineTo(x+12,75);a.stroke();a.beginPath();a.moveTo(x,83);a.quadraticCurveTo(x-24,119,x,128);a.quadraticCurveTo(x+24,119,x,83);a.fillStyle=color;a.fill();a.stroke()}
   a.beginPath();a.arc(96,127,13,Math.PI,0);a.stroke()
 }else if(id==='car'){
   path(a,[[35,112],[48,88],[70,79],[88,55],[122,55],[146,83],[160,94],[160,127],[32,127]],color)
   path(a,[[86,65],[119,65],[135,85],[72,85]],'#8fdcfe')
   for(const x of [60,133]){a.beginPath();a.arc(x,129,18,0,Math.PI*2);a.fillStyle='#211339';a.fill();a.stroke();a.beginPath();a.arc(x,129,8,0,Math.PI*2);a.fillStyle='#b8c2ed';a.fill()}
 }else if(id==='palm'){
   path(a,[[79,154],[94,72],[108,71],[103,154]],'#e9aa73')
   a.fillStyle=color
   for(const [x,y,u,v] of [[33,70,59,40],[49,36,89,17],[151,47,142,20],[161,101,155,67]]){a.beginPath();a.moveTo(99,76);a.quadraticCurveTo(u,v,x,y);a.quadraticCurveTo(108,48,99,76);a.fill();a.stroke()}
   a.strokeStyle='#f7d3a2';a.lineWidth=4;a.beginPath();a.moveTo(89,119);a.lineTo(104,121);a.moveTo(85,137);a.lineTo(104,139);a.stroke()
 }else if(id==='party'){
   path(a,[[39,153],[72,54],[139,113]],color)
   a.strokeStyle='#ffe878';a.lineWidth=7;a.beginPath();a.moveTo(56,108);a.lineTo(102,133);a.moveTo(65,81);a.lineTo(124,116);a.stroke()
   a.strokeStyle='#ff75be';a.beginPath();a.moveTo(105,70);a.quadraticCurveTo(136,62,134,32);a.moveTo(116,87);a.quadraticCurveTo(152,70,165,88);a.stroke()
 }else if(id==='ice'){
   path(a,[[96,36],[148,66],[148,126],[96,156],[44,126],[44,66]],color)
   a.strokeStyle='#589bc7';a.lineWidth=4;a.beginPath();a.moveTo(44,66);a.lineTo(96,96);a.lineTo(148,66);a.moveTo(96,96);a.lineTo(96,156);a.stroke()
   a.strokeStyle='#fff';a.lineWidth=5;a.beginPath();a.moveTo(63,71);a.lineTo(94,52);a.lineTo(122,69);a.stroke()
 }
 a.shadowBlur=0;a.strokeStyle='#fff2ff';a.lineWidth=3
 for(const [x,y] of [[37,37],[154,151]]){a.beginPath();a.moveTo(x-7,y);a.lineTo(x+7,y);a.moveTo(x,y-7);a.lineTo(x,y+7);a.stroke()}
 fs.writeFileSync(dir+'sticker_'+id+'.png',c.toBuffer('image/png'))
}
