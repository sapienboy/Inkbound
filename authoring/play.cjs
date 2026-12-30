'use strict'
const {chromium}=require('playwright-core')
const fs=require("node:fs"),path=require('node:path'),assert=require('node:assert/strict')
const version=fs.readFileSync(path.resolve(__dirname,'../kunlun/project.godot'),'utf8').match(/^config\/version="([0-9.]+)"/m)[1]
const here=path.resolve(__dirname,'../review')
fs.mkdirSync(here,{recursive:true})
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
 const shot=async name=>page.screenshot({path:path.join(here,label+'-'+name+'.png'),timeout:15000})
 const delay=t=>page.waitForTimeout(t)
 function point(x,y){
    const {width:w,height:h}=page.viewportSize(),rot=h>w
    let z=rot?Math.min(w/900,h/1600):Math.min(w/1600,h/900)
    return rot?[w*.5-z*(y-450.),h*.5+z*(x-800.)]:[w*.5+z*(x-800.),h*.5+z*(y-450.)]
 }
 const click=async(x,y)=>mobile?page.touchscreen.tap(...point(x,y)):page.mouse.click(...point(x,y))
 try{
    const url=process.env.OFFLINE?require('url').pathToFileURL(path.resolve(process.env.INKBOUND_BUILD_DIR || path.resolve(__dirname,'../release/v'+version),'一念斩万妖.html')).href:process.env.URL
    await page.goto(url,{waitUntil:'load',timeout:74500})
    await page.locator('#status').waitFor({state:'hidden',timeout:62000})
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
    await delay(3980)
    await shot('choice')
    if(mobile)await click(800,482)
    else{
        await page.keyboard.press('ArrowRight')
        await delay(137)
        await page.keyboard.press('Space')
    }
    await delay(1258)
    await shot('late')
    console.log(label,'status',all,'errors',err.slice(0,14))
    assert.deepEqual(err,[])
 }finally{
    fs.writeFileSync(path.join(here,label+'-run.txt'),JSON.stringify({all,notes,err},null,2))
    await page.close()
 }
}
;(async()=>{
 const br=await chromium.launch({channel:'chrome',headless:true,args:['--use-angle=d3d11','--enable-gpu','--disable-dev-shm-usage','--autoplay-policy=no-user-gesture-required']})
 try{await play(br,false);if(!process.env.OFFLINE)await play(br,true)}
 finally{await br.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
