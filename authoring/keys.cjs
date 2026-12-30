'use strict'
// Browser-level movement test. Read the red map marker on the rendered canvas,
// not the JavaScript event table or an internal Godot position variable.
const {chromium}=require('playwright-core')
const {spawnSync}=require('node:child_process')
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict')
const version=fs.readFileSync(path.resolve(__dirname,'../kunlun/project.godot'),'utf8').match(/^config\/version="([0-9.]+)"/m)[1]
const here=path.resolve(__dirname,'../review/position')
fs.mkdirSync(here,{recursive:true})
const scan=`
from PIL import Image
import sys
im=Image.open(sys.argv[1]).convert('RGB')
# The dashed route shares the marker's red. Retain pixels whose
# six-pixel cross and diagonals are inside the solid 8px player disc.
def red(x,y):
    return sum(abs(a-b) for a,b in zip(im.getpixel((x,y)),(159,53,38))) < 35
taps=[(-6,0),(6,0),(0,-6),(0,6),(4,4),(-4,-4),(-4,4),(4,-4)]
pts=[(x,y) for y in range(401,497) for x in range(481,610) if red(x,y) and all(red(x+i,y+j) for i,j in taps)]
# If a drop arrived during the hold, the choice overlay intercepts M.
# Identify the two card tabs and the dark reroll button on this 1600x900 view.
if not pts and all(sum(abs(a-b) for a,b in zip(im.getpixel(q),(18,38,51)))<24 for q in [(650,282),(1038,282),(550,710)]):
    print('offer')
    sys.exit(0)
assert 2<=len(pts)<=29,('no unique player marker',len(pts))
print(*(round(sum(a)/len(a),3) for a in zip(*pts)))
`
async function readMarker(page,name,allowOffer=true){
 const file=path.join(here,(process.env.URL?'net-':'local-')+name+'.png')
 await page.screenshot({path:file,timeout:22000})
 const p=spawnSync('python',['-c',scan,file],{encoding:'utf8',windowsHide:true})
 assert.equal(p.status,0,name+': '+p.stderr)
 if(allowOffer&&p.stdout.trim()==='offer'){
   // Keep the same run and offer. This does not grant equipment or move the player.
   await page.mouse.click(335,723)
   await page.waitForTimeout(156)
   await page.keyboard.press('m')
   await page.waitForTimeout(695)
   return readMarker(page,name+'-after-offer',false)
 }
 const pair=p.stdout.trim().split(' ').map(Number)
 assert.ok(pair.length===2&&pair.every(Number.isFinite),name+' not a map')
 return pair
}
async function run(){
 const browser=await chromium.launch({channel:'chrome',headless:true,args:['--use-angle=d3d11','--enable-gpu','--autoplay-policy=no-user-gesture-required']})
 try{
  for (const suffix of ['w','a','s','d','ArrowUp','ArrowLeft','ArrowDown','ArrowRight']){
   const page=await browser.newPage({viewport:{width:1600,height:900}})
   const errors=[]
   page.on('pageerror',e=>errors.push(e.message))
   page.on('console',m=>{if (/SCRIPT ERROR|SHADER ERROR/.test(m.text())) errors.push(m.text().slice(0,160))})
   const url=process.env.URL||require('node:url').pathToFileURL(path.resolve(process.env.INKBOUND_BUILD_DIR || path.resolve(__dirname,'../release/v'+version),'一念斩万妖.html')).href
   await page.goto(url,{waitUntil:'load',timeout:66000})
   await page.locator('#status').waitFor({state:'hidden',timeout:64000})
   await page.waitForTimeout(1299)
   await page.mouse.click(266,549)
   // Compare two captures of the same run. The map now covers four
   // times the area, so measure its origin at the current display scale.
   await page.waitForTimeout(186)
   await page.keyboard.press('m')
   await page.waitForTimeout(694)
   const [x0,y0]=await readMarker(page,suffix+'-origin')
   await page.keyboard.press('m')
   await page.waitForTimeout(96)
   await page.keyboard.down(suffix)
   await page.waitForTimeout(801)
   await page.keyboard.press('m')
   await page.keyboard.up(suffix)
   await page.waitForTimeout(671)
   const [x,y]=await readMarker(page,suffix)
   const dx=x-x0,dy=y-y0
   console.log('KEY',suffix,'rendered movement',dx.toFixed(2),dy.toFixed(2))
   const [sx,sy]=[[0,-1],[-1,0],[0,1],[1,0]][['w','a','s','d','ArrowUp','ArrowLeft','ArrowDown','ArrowRight'].indexOf(suffix)%4]
   assert.ok(sx*dx+sy*dy>3.5&&Math.abs(sx*dy-sy*dx)<5)
   assert.deepEqual(errors,[])
   await page.close()
  }
  console.log('PASS rendered eight movement keys')
 }finally{await browser.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1})
