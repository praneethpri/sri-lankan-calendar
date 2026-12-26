const {readFileSync} = require('node:fs')
const vm = require('node:vm')
const assert = require('node:assert/strict')
const subscribe = () => {}
const storage = {getItem:k=>storage[k] ?? null,setItem:(k,v)=>storage[k]=v}
let load, result
const ports = {
  loadYear:{subscribe:fn=>load=fn},
  loaded:{send:data=>result=data},
  theme:{subscribe}, close:{subscribe}
}
const ctx = {
  Elm:{Main:{init:()=>({ports})}}, document:{querySelector:()=>null},
  localStorage:storage, setTimeout, clearTimeout, setInterval:()=>{}, AbortController,
  fetch:async()=>{throw Error('offline')}
}
vm.runInNewContext(readFileSync('dist/calendar.js','utf8'),ctx)
;(async()=>{
  await load(2026)
  assert.equal(result.holidays.length,26)
  const may = result.holidays.filter(h=>h.day===1 && h.month===5)
  assert.equal(may.length,2)
  assert.match(may[1].types,/Mercantile/)
  await load(2027)
  assert.equal(result.holidays.length,25)
  await load(2028)
  assert.match(result.status,/unavailable/)
  ctx.fetch=async()=>({ok:true,json:async()=>({holidays:[
    {date:'2028-01-01',name:'Test',gazette:['bank'],tentative:true}
  ]})})
  await load(2028)
  assert.equal(result.holidays[0].types,'Bank Holiday')
  ctx.fetch=async()=>({ok:false})
  await load(2028)
  assert.equal(result.holidays[0].name,'Test (tentative)')
  console.log('Offline, refresh and cache checks passed')
})()
