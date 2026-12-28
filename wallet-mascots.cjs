// Original character art: Pip, a mint star-shaped savings companion.
// Regenerate with npm install --no-save @napi-rs/canvas@1.2.1 && node wallet-mascots.cjs
const { createCanvas } = require("@napi-rs/canvas");
const fs = require("fs");
const path = require("path");
const dest = path.join(__dirname, "web-wallet", "src", "assets");
fs.mkdirSync(dest,{recursive:true});
for (let stage=0; stage<4; stage++) {
  const c=createCanvas(480,300),x=c.getContext("2d");
  x.scale(1.5,1.5);
  const ellipse=(cx,cy,rx,ry,color)=>{x.fillStyle=color;x.beginPath();x.ellipse(cx,cy,rx,ry,0,0,Math.PI*2);x.fill()};
  const stroke=(color,width)=>{x.strokeStyle=color;x.lineWidth=width;x.lineCap="round";x.lineJoin="round";x.stroke()};
  const coin=(cx,cy,r)=>{ellipse(cx,cy+3,r,r*.92,"#c5893f");ellipse(cx,cy,r,r*.9,"#ffcb68");ellipse(cx,cy,r*.72,r*.66,"#ffe69c");x.beginPath();x.moveTo(cx-r*.24,cy);x.lineTo(cx+r*.24,cy);stroke("#c88435",2)};
  ellipse(160,175,105,11,"#48378323");
  // Decorative sparks are part of the original scene rather than copied assets.
  for(const [a,b,r] of [[49,49,9],[267,38,10],[270,114,5],[86,25,4]]){
    x.beginPath();x.moveTo(a,b-r);x.quadraticCurveTo(a+1,b-1,a+r,b);x.quadraticCurveTo(a+1,b+1,a,b+r);x.quadraticCurveTo(a-1,b+1,a-r,b);x.quadraticCurveTo(a-1,b-1,a,b-r);x.fillStyle=stage===0?"#a899e6":"#f8b94e";x.fill();
  }
  for(let i=0;i<stage+1;i++) {
    const side=i%2===0?1:-1, a=160+side*(80+Math.floor(i/2)*14);
    for(let j=0;j<(stage===0?1:stage+1);j++)coin(a,166-j*6,13);
  }
  if(stage===3){x.beginPath();x.moveTo(222,161);x.quadraticCurveTo(232,112,247,79);stroke("#579a61",5);ellipse(241,97,9,19,"#81c978");ellipse(257,88,18,8,"#5cba74")}
  x.save();x.translate(160,100);
  // Rounded five-pointed plush star with a distinct mint palette and navy face.
  const pts=Array.from({length:10},(_,i)=>{let a=-Math.PI/2+i*Math.PI/5,r=i%2?45:79;return [Math.cos(a)*r,Math.sin(a)*r]});
  function outline(){x.beginPath();let last=pts.at(-1),first=pts[0];x.moveTo((last[0]+first[0])/2,(last[1]+first[1])/2);for(let i=0;i<pts.length;i++){let p=pts[i],n=pts[(i+1)%pts.length];x.quadraticCurveTo(p[0],p[1],(p[0]+n[0])/2,(p[1]+n[1])/2)}x.closePath()}
  x.save();x.translate(0,7);outline();x.fillStyle="#367f91";x.fill();x.restore();
  let fill=x.createLinearGradient(-63,-63,67,70);fill.addColorStop(0,"#d9fbce");fill.addColorStop(.48,"#92e3d0");fill.addColorStop(1,"#59abc8");
  outline();x.fillStyle=fill;x.fill();stroke("#33768a",2.7);
  ellipse(-24,-19,8,14,"#284861");ellipse(24,-19,8,14,"#284861");
  ellipse(-26,-24,2.6,4,"#ffffff");ellipse(22,-24,2.6,4,"#ffffff");
  ellipse(-31,3,14,6,"#f4b2b9");ellipse(31,3,14,6,"#f4b2b9");
  x.beginPath();
  if(stage===0){x.moveTo(-9,15);x.quadraticCurveTo(0,5,9,15);stroke("#284861",3)}
  else if(stage===1){x.moveTo(-11,8);x.quadraticCurveTo(0,25,11,8);stroke("#284861",3)}
  else {x.moveTo(-13,6);x.quadraticCurveTo(0,32,13,6);x.closePath();x.fillStyle="#284861";x.fill();ellipse(0,16,6,3,"#f79cb6")}
  if(stage===0){x.beginPath();x.moveTo(-35,-38);x.lineTo(-17,-33);x.moveTo(35,-38);x.lineTo(17,-33);stroke("#367f91",3)}
  if(stage===2||stage===3){x.beginPath();x.moveTo(-24,-59);x.lineTo(-18,-79);x.lineTo(-4,-67);x.lineTo(8,-86);x.lineTo(20,-67);x.lineTo(31,-76);x.lineTo(27,-57);x.closePath();x.fillStyle="#ffd270";x.fill();stroke("#b98a43",2)}
  x.restore();
  fs.writeFileSync(path.join(dest,"pip"+stage+".png"),c.toBuffer("image/png"));
}
