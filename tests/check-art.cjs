const assert = require('node:assert/strict')
const fs = require('node:fs')
const path = 'Android/res/drawable-nodpi/'
const ids = ['cash','coin','flame','diamond','crown','bolt','rich','skull','heart','cry','car','palm','party','ice']
for (const id of ids) {
  const file = fs.readFileSync(path+'sticker_'+id+'.png')
  assert.ok(file.length > 1024, 'Missing or truncated sticker: '+id)
  assert.equal(file.subarray(0,8).toString('hex'),'89504e470d0a1a0a')
  assert.equal(file.readUInt32BE(16),192)
  assert.equal(file.readUInt32BE(20),192)
}
console.log('All '+ids.length+' original sticker assets passed dimensions/signature checks')
for (let i=0;i<4;i++) {
  const file=fs.readFileSync(path+"pip"+i+".png");
  assert.equal(file.subarray(0,8).toString('hex'),'89504e470d0a1a0a');
  assert.equal(file.readUInt32BE(16),480);
  assert.equal(file.readUInt32BE(20),300);
}
console.log("All four original Pip savings expressions passed dimensions/signature checks");
