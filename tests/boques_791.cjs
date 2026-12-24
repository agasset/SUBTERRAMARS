// From project root, after both -- vistafinal runs: node tests/boques_791.cjs
const fs = require('node:fs')
const assert = require('node:assert/strict')
const path = require('node:path')
const root = path.join(__dirname, '..', 'docs', 'boques_791')
const profiles = {1:'Oxidades',4:'Cristal·lines',7:'Glacials',10:'Jardins',13:'Geotèrmiques',16:'Biològiques',19:'Llindar',20:'Nucli'}
const pad = n => String(n).padStart(2, '0')
const data = {}
for (const seed of ['134029','134030']) {
  const dir = path.join(root, seed)
  const lines = fs.readFileSync(path.join(dir, 'vistafinal.tsv'), 'utf8').trim().split(/\r?\n/).slice(1)
  const levels = data[seed] = []
  const routes = new Set()
  let prevDepth = 0, prevRoom = 0
  for (const line of lines) {
    const [depth, profile, gallery, room, dest, steps, a, b, gap, hideA, hideB, visible] = line.split('\t').map(Number)
    const key = [depth,gallery,room,dest].join('/')
    assert(profiles[profile] && steps>0 && a<3 && b<3 && gap<=0.2 && hideA===1 && hideB===1 && visible===1, line)
    assert(!routes.has(key), key)
    routes.add(key)
    if (depth===prevDepth) assert.equal(room, prevRoom, key)
    else {
      assert.equal(depth, prevDepth+1)
      levels.push([profiles[profile],room,gallery,[]])
    }
    prevDepth=depth
    prevRoom=dest
    levels[depth-1][3].push([gallery,room])
    for (const side of ['a','b']) {
      const file = 'pas_'+[depth,gallery,room].map(pad).join('_')+'_'+side+'.jpg'
      assert(fs.statSync(path.join(dir,file)).size>600, file)
    }
  }
  for(const key of routes){
    const [depth,gallery,room,dest]=key.split('/')
    assert(routes.has([depth,gallery,dest,room].join('/')), key)
  }
  assert.equal(levels.length,20)
  assert.equal(new Set(levels.map(row=>row[0])).size,8)
  levels.forEach((row,i)=>{
    const doors=row[3]
    assert.equal(doors.length,i<18?50:90)
    doors.sort((x,y)=>x[1]-y[1]||x[0]-y[0])
    for(const dirName of ['anada','tornada']) for(const stage of [0,1,2]) for(const ext of ['.jpg','_mini.jpg']){
      const file=pad(i+1)+'_'+dirName+stage+ext
      assert(fs.statSync(path.join(dir,file)).size>600,file)
    }
  })
  console.log(seed, routes.size, 'travesses verificades')
}
fs.writeFileSync(path.join(root,'dades.js'),'const data='+JSON.stringify(data)+';\n')
