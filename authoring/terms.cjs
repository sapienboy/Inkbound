'use strict'
// Exercise the packaged canvas without a development scene or save file.
// Inspect pixels, rather than reading the game's private hover object.
const {launch,syncPaint,renderTimeout}=require('./qa_chrome.cjs')
const {spawnSync}=require('node:child_process')
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict')
const {pathToFileURL}=require('node:url')
const root=path.resolve(__dirname,'..')
const version=fs.readFileSync(path.join(root,'kunlun/project.godot'),'utf8').match(/^config\/version="([0-9.]+)"/m)[1]
const here=path.resolve(process.env.INKBOUND_CHECK_DIR||path.join(root,'review','terms'))
const dist=process.env.INKBOUND_BUILD_DIR||path.join(root,'release','v'+version)
const url=process.env.URL||pathToFileURL(path.join(dist,'一念斩万妖.html')).href
const kind=process.env.URL?'web':'offline'
fs.mkdirSync(here,{recursive:true})
const compare=`
from PIL import Image
import sys,json
def ink(im):
    w,h=im.size
    s=min(w/1600,h/900)
    rgb=im.convert("RGB")
    sample=rgb.load()
    def fetch(x,y):return sample[round(w*.5+s*(x-800)),round(h*.5+s*(y-450))]
    values=[fetch(x,y) for x in range(143,1451,4) for y in range(89,806,4)]
    return values
base,image=[ink(Image.open(p)) for p in sys.argv[1:]]
def dark(c):return c[0]<57 and c[1]<74 and c[2]<87 and c[2]>c[0]
print(json.dumps([sum(dark(b) and not dark(a) for a,b in zip(base,image)),sum(max(abs(q-u) for q,u in zip(a,b))>50 for a,b in zip(base,image))]))
`
function changes(a,b){
 const result=spawnSync('python',['-c',compare,a,b],{encoding:'utf8',windowsHide:true})
 assert.equal(result.status,0,result.stderr)
 return JSON.parse(result.stdout)
}
async function view(browser,width,height,touch){
 const page=await browser.newPage({viewport:{width,height},isMobile:touch,hasTouch:touch})
 page.setDefaultTimeout(renderTimeout(37000))
 const fail=[]
 page.on('pageerror',err=>fail.push(err.message))
 page.on('console',e=>{if(/SCRIPT ERROR|SHADER ERROR|ERROR:|Error calling method|WebGL: INVALID|TypeError:/.test(e.text()))fail.push(e.text().slice(0,440))})
 const s=Math.min(width/1600,height/900)
 const point=(x,y)=>[width/2+s*(x-800),height/2+s*(y-450)]
 async function wait(){
   await page.waitForTimeout(430)
   await syncPaint(page,3)
 }
 async function click(x,y){
   await (touch?page.touchscreen.tap(...point(x,y)):page.mouse.click(...point(x,y)))
   await wait()
 }
 async function picture(name){
   const file=path.join(here,kind+'-'+width+'-'+name+'.png')
   await page.screenshot({path:file,timeout:renderTimeout(29000)})
   assert.deepEqual(fail,[])
   return file
 }
 await page.goto(url,{waitUntil:'load',timeout:renderTimeout(66000)})
 await page.locator('#status').waitFor({state:'hidden',timeout:renderTimeout(66000)})
 await wait()
 await click(460,810)
 await click(977,211)
 if(!touch)await page.mouse.move(...point(1304,376))
 await wait()
 const menu=await picture('tempest')
 await click(1163,301)
 const thunder=await picture('lightning')
 assert.ok(changes(menu,thunder)[1]>2300,'manual did not open')
 await click(800,772)
 await picture('settings-return')
 await click(800,732)
 await picture('start-hard')
 await click(277,549)
 if(touch){
   await click(1530,55)
   await picture('pause')
   await click(799,730)
   const glossary=await picture('glossary')
   await click(495,341)
   const selection=await picture('glossary-next')
   assert.ok(changes(glossary,selection)[1]>700,'a tap did not change entry')
 }else{
   await page.keyboard.press('i')
   await page.mouse.move(...point(18,96))
   await wait()
   const plain=await picture('inventory')
   for(const [what,x,y] of [['joint',1098,520],['ultimate',1169,405],['leader',191,638],['seek',1027,732]]){
     await page.mouse.move(...point(x,y))
     await wait()
     const focus=await picture(what)
     let diff=changes(plain,focus)
     console.log(kind,width,what,diff)
     assert.ok(diff[0]>3000,'no full ink tooltip over '+what)
   }
   await page.mouse.move(...point(20,70))
   await wait()
   const cleared=await picture('away')
   assert.ok(changes(plain,cleared)[0]<250,'tip stuck after mouse left')
   await click(1342,85)
   const codex=await picture('glossary')
   assert.ok(changes(plain,codex)[1]>4400,'glossary did not replace inventory')
   await page.keyboard.press('ArrowRight')
   await wait()
   const next=await picture('glossary-next')
   assert.ok(changes(codex,next)[1]>700,'keyboard did not change entry')
   // A closed idle page does not get a frame-driven redraw. A second
   // turn with a stationary pointer must refresh the painted text too.
   await page.keyboard.press('PageDown')
   await wait()
   const scroll1=await picture('glossary-roll2')
   await page.keyboard.press('PageDown')
   await wait()
   const scroll2=await picture('glossary-roll3')
   assert.ok(changes(next,scroll1)[1]>700 && changes(scroll1,scroll2)[1]>700,'repeated page turns left stale text')
   await page.keyboard.press('Escape')
   await wait()
   const closed=await picture('glossary-return')
   assert.ok(changes(plain,closed)[1]<700,'return lost inventory page')
   // This profile has no items. The inventory action is a free search,
   // while the leader explainer is on the left side of the ledger.
   await page.keyboard.press('k')
   await wait()
   const first=await picture('reactions')
   assert.ok(changes(closed,first)[1]>4800,'no reaction list')
   await page.keyboard.press('ArrowRight')
   await wait()
   const second=await picture('reactions-next')
   assert.ok(changes(first,second)[1]>1500,'reaction pages identical')
   await click(1115,359)
   await page.mouse.move(...point(18,96))
   await wait()
   const tiger=await picture('inspect-tiger')
   assert.ok(changes(tiger,second)[1]>4800,'recipe did not open inventory')
   await page.keyboard.press('f')
   await wait()
   const marked=await picture('marked')
   assert.ok(changes(tiger,marked)[1]>670,'missing search mark')
   await page.keyboard.press('k')
   await wait()
   const reopened=await picture('marked-context')
   assert.ok(changes(second,reopened)[1]<700,'selected item opened the wrong reaction page')
   await page.keyboard.press('Escape')
   await wait()
   const back=await picture('marked-return')
   assert.ok(changes(marked,back)[1]<520,'return lost search or selected item')
 }
 assert.deepEqual(fail,[])
 await page.close()
 console.log('PASS',kind,width,'manual, difficulty and pointer checks' + (touch?'':', two reaction pages and a free search'))
}
async function run(){
 const browser=await launch()
 try{
   await view(browser,1600,900,false)
   await view(browser,844,390,true)
 }finally{await browser.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1})
