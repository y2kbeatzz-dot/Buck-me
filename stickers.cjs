// Original Buck Me sticker artwork, rendered without fonts or third-party sprites.
const {createCanvas}=require('@napi-rs/canvas')
const fs=require('fs')
const dir='Android/res/drawable-nodpi/'
fs.mkdirSync(dir,{recursive:true})
const palette={cash:'#8dff92',coin:'#ffdf78',flame:'#ff7969',diamond:'#79e6ff',crown:'#ffe878',bolt:'#e3fb81'}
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
 }
 a.shadowBlur=0;a.strokeStyle='#fff2ff';a.lineWidth=3
 for(const [x,y] of [[37,37],[154,151]]){a.beginPath();a.moveTo(x-7,y);a.lineTo(x+7,y);a.moveTo(x,y-7);a.lineTo(x,y+7);a.stroke()}
 fs.writeFileSync(dir+'sticker_'+id+'.png',c.toBuffer('image/png'))
}
