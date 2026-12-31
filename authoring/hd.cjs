'use strict'
// Verify the real WebGL drawing buffer, not just the CSS dimensions.
// The screenshots in review/hd/browser/ include the two render-target sizes.
const {launch,syncPaint,renderTimeout}=require('./qa_chrome.cjs')
const path=require('node:path'), fs=require('node:fs'), assert=require('node:assert/strict')
const {pathToFileURL}=require('node:url')
const root=path.resolve(__dirname,'..')
const version=fs.readFileSync(path.join(root,'kunlun/project.godot'),'utf8').match(/^config\/version="([0-9.]+)"/m)[1]
const build=process.env.INKBOUND_BUILD_DIR || path.join(root,'release','v'+version)
const out=process.env.INKBOUND_CHECK_DIR?path.resolve(process.env.INKBOUND_CHECK_DIR,'hd'):path.join(root,'review','hd','browser')
fs.mkdirSync(out,{recursive:true})

async function check(br,w,h,dpr,name,mobile=false){
 const page=await br.newPage({viewport:{width:w,height:h},deviceScaleFactor:dpr,isMobile:mobile,hasTouch:mobile})
 const errors=[]
 page.on('console',m=>{if(/SCRIPT ERROR|SHADER ERROR|ERROR:|Error calling method|WebGL: INVALID|Missing required|TypeError:/.test(m.text()))errors.push(m.text().slice(0,200))})
 page.on('pageerror',m=>errors.push(m.message.slice(0,200)))
 page.on('requestfailed',q=>errors.push(q.url().slice(-70)))
 const delay=ms=>page.waitForTimeout(ms)
 const shoot=async label=>{
   await syncPaint(page)
   return page.screenshot({path:path.join(out,name+'-'+label+'.png'),timeout:renderTimeout(26000)})
 }
 function at(x,y){
   const {width,height}=page.viewportSize()
   const rotate=height>width
   const q=rotate?Math.min(width/900,height/1600):Math.min(width/1600,height/900)
   return rotate?[width/2-(y-450)*q,height/2+(x-800)*q]:[width/2+(x-800)*q,height/2+(y-450)*q]
 }
 const tap=async(x,y)=>{if(mobile)await page.touchscreen.tap(...at(x,y));else await page.mouse.click(...at(x,y));await delay(530)}
 const screen=async()=>{
   const data=await page.locator('#canvas').evaluate(c=>{
     const gl=c.getContext('webgl2')
     const ext=gl.getExtension('WEBGL_debug_renderer_info')
     return [c.width,c.height,gl.drawingBufferWidth,gl.drawingBufferHeight,
             gl.getParameter(ext?ext.UNMASKED_RENDERER_WEBGL:gl.RENDERER)]
   },undefined,{timeout:renderTimeout(30000)})
   const size=page.viewportSize()
   assert.ok(data.slice(0,4).every((n,i)=>Math.abs(n-dpr*(i%2?size.height:size.width))<2),name+' actual canvas '+data)
   console.log(name,size,'DPR',dpr,'buffer',data.slice(2,4),'renderer',data[4])
 }
 try{
   await page.goto(process.env.URL||pathToFileURL(path.join(build,'一念斩万妖.html')).href,{timeout:renderTimeout(85000)})
   await page.locator('#status').waitFor({state:'hidden',timeout:renderTimeout(89000)})
   await delay(2900)
   await screen()
   await shoot('gate')
   await tap(458,808)
   await shoot('settings')
   await tap(800,738)
   if(mobile)await tap(263,552)
   else{await page.keyboard.press('Space');await delay(333)}
   if(!mobile){
     await page.keyboard.press('c')
     await delay(671)
     await shoot('attributes')
     await page.keyboard.press('c')
   }
   if(mobile){
     await page.setViewportSize({width:844,height:390})
     await delay(780)
     await screen()
     await tap(1460,764)
   }else{
     await page.keyboard.down('w')
     await delay(510)
     await page.keyboard.press('Space')
     await delay(193)
     await page.keyboard.up('w')
   }
   await shoot('battle')
   // Stored rewards should never interrupt the inventory or pause buttons.
   if(mobile){
     await tap(1540,52)
     await shoot('menu')
   }else{
     await page.keyboard.press('i')
     await delay(690)
     await shoot('inventory')
     await page.keyboard.press('i')
     await delay(193)
     await page.keyboard.press('Escape')
     await delay(592)
     await shoot('menu')
   }
   assert.deepEqual(errors,[])
 }finally{
   if(errors.length)console.log(name,'issues',errors.slice(0,6))
   await page.close()
 }
}

;(async()=>{
 const br=await launch()
 try{
   if(process.env.URL){
     await check(br,1920,1080,1,'1080')
     await check(br,2048,1152,1.25,'qhd125')
     await check(br,390,844,2,'phone',true)
   }else{
     await check(br,2560,1440,1,'local1440')
     await check(br,1280,720,1.5,'local150')
   }
 }finally{await br.close()}
 console.log('PASS HD Chrome')
})().catch(e=>{console.error(e);process.exitCode=1})
