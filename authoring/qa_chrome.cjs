'use strict'
// QA runs only. Software mode is for local input and layout checks, never FPS.
const {chromium}=require('playwright-core')
const assert=require('node:assert/strict')
const software=process.env.INKBOUND_SOFTWARE_CHECK==='1'
async function launch(){
 if(software && process.env.URL){
   const target=new URL(process.env.URL)
   assert.ok(target.protocol==='http:'&&['127.0.0.1','localhost'].includes(target.hostname),'software QA uses the local preview only')
 }
 const args=software
   ? ['--disable-gpu','--use-angle=swiftshader','--enable-unsafe-swiftshader','--disable-background-networking','--mute-audio']
   : ['--use-angle=d3d11','--enable-gpu','--mute-audio','--disable-background-networking']
 const browser=await chromium.launch({channel:'chrome',headless:true,args:[...args,'--autoplay-policy=no-user-gesture-required']})
 if(software){
   try{
     const tab=await browser.newPage()
     const device=await tab.evaluate(()=>{
       const gl=document.createElement('canvas').getContext('webgl2')
       const ext=gl && gl.getExtension('WEBGL_debug_renderer_info')
       return ext?gl.getParameter(ext.UNMASKED_RENDERER_WEBGL):''
     })
     await tab.close()
     assert.match(device,/swiftshader/i)
     console.log('Software layout check',device)
   }catch(e){await browser.close();throw e}
 }
 return browser
}
function renderTimeout(limit){
 // CPU-only WebGL can spend several seconds compositing one QHD frame.
 // Apply extra time to loading and readback only. GPU limits stay unchanged.
 return software?Math.max(120000,3*limit):limit
}
async function syncPaint(page,count=2){
 if(software)await page.evaluate(async frames=>{
   for(let i=0;i<frames;i++)await new Promise(done=>requestAnimationFrame(done))
 },count)
}
module.exports={launch,syncPaint,software,renderTimeout}
