'use strict'
const {launch,syncPaint,renderTimeout}=require('./qa_chrome.cjs')
const {spawnSync}=require('node:child_process')
const fs=require("node:fs"),path=require('node:path'),assert=require('node:assert/strict')
const version=fs.readFileSync(path.resolve(__dirname,'../kunlun/project.godot'),'utf8').match(/^config\/version="([0-9.]+)"/m)[1]
const here=process.env.INKBOUND_CHECK_DIR||path.resolve(__dirname,'../review')
fs.mkdirSync(here,{recursive:true})
// Compare the printed names on the three cards after deferring the offer.
// Read the physical screen only. Test at 16:9 and a letterboxed phone ratio.
function inspect(file){
 const source=`
from PIL import Image
from hashlib import sha256
import sys,json
im=Image.open(sys.argv[1]).convert('RGB')
w,h=im.size
s=min(w/1600.,h/900.)
def rgb(x,y):
    return im.getpixel((round(w/2+s*(x-800)),round(h/2+s*(y-450))))
def pixels(x1,y1,x2,y2,step):
    return [rgb(x,y) for y in range(y1,y2,step) for x in range(x1,x2,step)]
red=sum(r>115 and r>g*1.72 and b<95 for r,g,b in pixels(36,107,151,146,3))
paper=sum(r>210 and g>194 and b>166 for r,g,b in pixels(260,291,1340,634,12))
names=[]
if paper>1550:
    for x in (412,800,1188):
        ink=bytes(int(r<90 and g<121 and b<135) for r,g,b in pixels(x-130,429,x+130,493,2))
        names.append(sha256(ink).hexdigest()[:12] if sum(ink)>12 else '')
# The notebook extends beyond both sides of the narrower offer board.
# Require both paper margins and eight populated, separately inked seals.
sides=[sum(r>207 and g>187 and b>155 for r,g,b in pixels(x,230,x+32,630,5)) for x in (100,1466)]
seals=[]
for y in (256,387,518,649):
    for x in (162,861):
        seals.append(sum(1 for r,g,b in pixels(x-32,y-34,x+42,y+31,3) if min(r,g,b)<144))
book=min(sides)>340 and min(seals)>13
print(json.dumps(dict(waiting=red>198,cards=names,paper=paper>1550,book=book)))
`
 const p=spawnSync('python',['-c',source,file],{encoding:'utf8',windowsHide:true})
 assert.equal(p.status,0,p.stderr)
 return JSON.parse(p.stdout)
}
async function play(br,mobile){
 const label=process.env.OFFLINE?'offline':mobile?'phone':'web'
 const page=await br.newPage({viewport:mobile?{width:390,height:844}:{width:1280,height:720},hasTouch:mobile,isMobile:mobile,acceptDownloads:false})
 const err=[],notes=[],all=[]
 page.on('console',m=>{
    let t=m.text()
    if(t.includes('favicon'))return
    if(t.includes('Failed to load resource: the server responded with a status of 404'))return
    if(m.type()==='error'||/ERROR|SCRIPT ERROR|SHADER ERROR|Parse Error/.test(t))err.push(t.slice(0,280))
    if(notes.length<64)notes.push(t.slice(0,240))
 })
 page.on('pageerror',e=>err.push(e.message))
 page.on('requestfailed',e=>err.push('Failed request '+e.url().slice(-58)))
 page.on('response',r=>all.push([r.status(),r.url().split('/').at(-1)]))
 const shot=async name=>{
    await syncPaint(page)
    const file=path.join(here,label+'-'+name+'.png')
    await page.screenshot({path:file,timeout:renderTimeout(30000)})
    return file
 }
 const delay=t=>page.waitForTimeout(t)
 function point(x,y){
    const {width:w,height:h}=page.viewportSize(),rot=h>w
    let z=rot?Math.min(w/900,h/1600):Math.min(w/1600,h/900)
    return rot?[w*.5-z*(y-450.),h*.5+z*(x-800.)]:[w*.5+z*(x-800.),h*.5+z*(y-450.)]
 }
 const click=async(x,y)=>mobile?page.touchscreen.tap(...point(x,y)):page.mouse.click(...point(x,y))
 try{
    const url=process.env.OFFLINE?require('url').pathToFileURL(path.resolve(process.env.INKBOUND_BUILD_DIR || path.resolve(__dirname,'../release/v'+version),'一念斩万妖.html')).href:process.env.URL
    await page.goto(url,{waitUntil:'load',timeout:renderTimeout(74500)})
    await page.locator('#status').waitFor({state:'hidden',timeout:renderTimeout(62000)})
    await delay(2230)
    await shot('title')
    await click(159,806)
    await delay(225)
    await shot('guide')
    await click(800,737)
    await delay(210)
    await click(253,549)
    await delay(265)
    if(!mobile){
        await page.keyboard.down('w');await delay(391);await page.keyboard.press('Space')
        await delay(155);await page.keyboard.up('w')
        await page.keyboard.press('m')
    }else{
        await click(1442,49)
    }
    await delay(298)
    await shot('map')
    if(mobile){await page.setViewportSize({width:851,height:393});await delay(369);await shot('rotated')}
    await click(800,750);await delay(248)
    await shot('fight')
    if(mobile)await click(1455,752)
    else await page.mouse.click(...point(899,505),{button:'right'})
    await delay(273)
    await shot('dash')
    await delay(1640)
    await shot('auto')
    // Chests never interrupt play. Wait for its red HUD seal, then compare
    // the actual choice, defer it, return to play and reopen the same chest.
    let hud
    for(let i=0;i<32;i++){
        await delay(434)
        hud=inspect(await shot('stored'))
        assert.ok(!hud.paper,label+' unexpected automatic popup')
        if(hud.waiting)break
    }
    assert.ok(hud.waiting,label+' missing stored chest')
    const open=async()=>{if(mobile)await click(96,124);else await page.keyboard.press('b');await delay(425)}
    await open()
    const first=inspect(await shot('choice'))
    assert.ok(first.paper&&first.cards.every(Boolean)&&new Set(first.cards).size===3,label+' first offer '+JSON.stringify(first))
    // Inspect a real, unclaimed box. The touch route uses the paper
    // buttons and the desktop route uses K, Escape and the return key.
    if(mobile)await click(1228,160)
    else await page.keyboard.press('k')
    await delay(350)
    const book=inspect(await shot('book'))
    assert.ok(book.paper&&book.book&&!first.book,label+' reaction book did not open')
    if(mobile)await click(800,810)
    else await page.keyboard.press('Escape')
    await delay(336)
    const back=inspect(await shot('from-book'))
    assert.ok(!back.book&&back.paper,label+' return to chest failed')
    assert.deepEqual(back.cards,first.cards,label+' reading spent or changed the offer')
    if(mobile)await click(331,726)
    else await page.keyboard.press('Escape')
    await delay(340)
    const deferred=inspect(await shot('deferred'))
    assert.ok(deferred.waiting&&!deferred.paper,label+' deferral failed')
    if(!mobile){
        await page.keyboard.press('k');await delay(350)
        assert.ok(inspect(await shot('book-direct')).book,label+' combat K')
        await page.keyboard.press('Enter');await delay(320)
        const notSpent=inspect(await shot('book-play'))
        assert.ok(notSpent.waiting&&!notSpent.paper,label+' K and Enter must resume without claiming')
    }
    // The second visit is via the pause seal. Accepting must return to
    // pause, even if it was the last reward. The HUD must not steal taps.
    if(mobile)await click(1543,51)
    else await page.keyboard.press('Escape')
    await delay(430)
    assert.ok(inspect(await shot('bank')).paper,label+' pause after deferral')
    await click(466,184)
    await delay(425)
    assert.deepEqual(inspect(await shot('reopened')).cards,first.cards,label+' changed candidates')
    if(mobile)await click(800,482)
    else{
        await page.keyboard.press('ArrowRight')
        await delay(137)
        await page.keyboard.press('Space')
    }
    await delay(490)
    const paid=inspect(await shot('paid'))
    assert.ok(paid.paper,label+' claimed reward unpaused the game')
    if(mobile)await click(355,541)
    else await page.keyboard.press('Escape')
    await delay(844)
    const result=inspect(await shot('late'))
    assert.ok(!result.waiting&&!result.paper,label+' confirm did not consume exactly one chest')
    console.log(label,'PASS active fight, reaction book, deferred offer, pause seal, same three names, paused claim and resume')
    console.log(label,'status',all,'errors',err.slice(0,14))
    assert.deepEqual(err,[])
 }finally{
    fs.writeFileSync(path.join(here,label+'-run.txt'),JSON.stringify({all,notes,err},null,2))
    await page.close()
 }
}
;(async()=>{
 const br=await launch()
 try{await play(br,false);if(!process.env.OFFLINE)await play(br,true)}
 finally{await br.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
