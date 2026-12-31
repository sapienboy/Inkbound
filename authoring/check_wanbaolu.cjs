const {chromium}=require('playwright-core'),p=require('node:path'),fs=require('node:fs'),{pathToFileURL}=require('node:url'),assert=require('node:assert/strict')
;(async()=>{
 const errors=[],browser=await chromium.launch({channel:'chrome',headless:true,args:['--disable-gpu','--mute-audio','--disable-background-networking']})
 const root=p.resolve(__dirname,'..')
 const v=fs.readFileSync(p.join(root,'kunlun/project.godot'),'utf8').match(/^config\/version="([0-9.]+)"/m)[1]
 const url=pathToFileURL(p.resolve(process.argv[2]||p.join(root,'release','v'+v,'dist','Inkbound-v'+v+'-Wanbaolu.html'))).href
 const out=p.resolve(process.env.INKBOUND_CHECK_DIR||p.join(root,'review/wanbaolu'))
 fs.mkdirSync(out,{recursive:true})
 try{
   const page=await browser.newPage({viewport:{width:1440,height:900}})
   page.setDefaultTimeout(115000)
   page.on('pageerror',e=>errors.push(e.message))
   page.on('request',r=>{if(!/^(blob:|file:)/.test(r.url()))errors.push(r.url())})
   page.on('requestfailed',r=>errors.push(r.url()))
   const tap=s=>page.locator(s).first().click()
   const check=async(name)=>{
     await page.evaluate(async()=>{await Promise.all(Array.from(document.images).filter(a=>a.src).map(a=>a.decode()))})
     await page.evaluate(()=>window.scrollTo(0,0))
     await page.screenshot({path:p.join(out,'cabinet-'+name+'.png')})
     const data=await page.evaluate(()=>[innerWidth,document.body.scrollWidth,innerHeight,document.body.scrollHeight,document.querySelector('#tray').clientHeight,document.querySelector('#tray').scrollHeight,document.querySelector('#sheet').clientHeight,document.querySelector('#sheet').scrollHeight])
     console.log(name,data.join('/'))
     assert(data[0]>=data[1],name)
     const over=await page.evaluate(()=>['tray','sheet'].filter(id=>{
       const el=document.getElementById(id)
       return el.scrollWidth>el.clientWidth+1
     }))
     assert.deepEqual(over,[],name+' horizontal overflow')
   }
   await page.goto(url)
   await check('main')
   assert.equal(await page.locator('.item').count(),12)
   assert.equal(await page.locator('h2').textContent(),'山君符')
   await tap('#zoom')
   assert(await page.locator('#glass').isVisible())
   await page.keyboard.press('Escape')
   await page.keyboard.press('ArrowRight')
   assert.equal(await page.locator('h2').textContent(),'金蜂巢')
   await tap('[data-target=l12]')
   await check('poison')
   await tap('[data-target=r26]')
   assert.equal(await page.locator('h2').textContent(),'蚀骨鼎')
   await tap('[data-tab=t]')
   await tap('#fresh')
   await check('trio')
   await tap('[data-target=r43]')
   assert.equal(await page.locator('h2').textContent(),'引星针')
   await page.locator('#search').fill('玄武盾')
   assert.equal(await page.locator('.item').count(),1)
   await tap('#help')
   assert(await page.locator('#tips').isVisible())
   await page.keyboard.press('Escape')
   for(const [type,n] of [['l',16],['t',18],['r',54]]){
     await tap('[data-tab='+type+']')
     await tap('#all')
     assert.equal(await page.locator('.item').count(),n)
     const results=await page.evaluate(async()=>{
       const nodes=[...document.querySelectorAll('.item')],list=[]
       for(const button of nodes){
         button.click()
         const title=document.querySelector('h2').textContent
         if(button.querySelector('b').textContent!==title)throw Error(title)
         list.push(title)
       }
       for(const src of images){const im=new Image;im.src=src;await im.decode();if(im.naturalWidth!==384||im.naturalHeight!==384)throw Error('wrong resolution')}
       return list
     })
     assert.equal(new Set(results).size,n)
   }
   await tap('#fresh')
   for(const [w,h] of [[1920,1080],[1280,720],[844,390],[390,844]]){
     await page.setViewportSize({width:w,height:h})
     await check('w'+w)
   }
   await page.setViewportSize({width:1440,height:900})
   await tap('#try')
   await check('added')
   assert.equal(await page.locator('#total').textContent(),'1')
   await tap('#reset')
   await check('plans')
   await tap('[data-sample="1"]')
   await check('howl')
   const line=()=>page.locator('#plan-line').textContent()
   assert.equal(await line(),'已选 3 件　·　1 组合招　·　1 种相生')
   assert(await page.locator('#sheet [data-target="l11"]').isVisible())
   assert(await page.locator('#sheet [data-target="t15"]').isVisible())
   await tap('[data-switch="47"]')
   assert((await page.locator('#sheet [data-target="t15"]').textContent()).includes('61%'))
   await tap('[data-target="l11"]')
   assert.equal(await page.locator('h2').textContent(),'虎啸惊山')
   await tap('[data-tab="p"]')
   assert.equal(await line(),'已选 4 件　·　1 组合招　·　1 种相生')
   await page.locator('#search').fill('蚀骨')
   await tap('[data-pick="26"]')
   await page.locator('#search').fill('')
   assert.equal(await line(),'已选 5 件　·　1 组合招　·　2 种相生')
   await tap('[data-switch="21"]')
   assert.equal(await line(),'已选 4 件　·　1 组合招　·　1 种相生')
   await check('mix')
   const cases=await page.evaluate(()=>{
     // Compare every single and unordered pair with a brute-force search for
     // what adding each missing relic actually changes.
     let checks=0
     const status=ids=>{
       const held=group=>group.filter(i=>ids.has(i)).length
       return [...tables.t.map(t=>Math.max(0,held(t.members)-1)),
               ...tables.l.map(l=>Number(held(l.a)>0&&(!l.b.length||held(l.b)>0)))]
     }
     for(let i=0;i<54;i++)for(let j=i;j<54;j++){
       const chosen=new Set([i,j]),base=status(chosen),calculated=plan(chosen)
       const hints=new Map(calculated.missing.map(o=>[o.id,o.gains.length]))
       let count=0
       for(const it of tables.r){
         if(chosen.has(it.id))continue
         const next=status(new Set([...chosen,it.id]))
         const gained=next.reduce((a,b,index)=>a+Number(b>base[index]),0)
         // A terrain-only move is a bonus of the first ice item.
         // It is not a missing partner for a held item.
         const unprompted=next[18+4]-base[18+4]
         const target=gained-unprompted
         if(target>0)count++
         if(target!==(hints.get(it.id)||0))throw Error([i,j,it.id,target,hints.get(it.id)].join('/'))
         checks++
       }
       if(hints.size!==count)throw Error('duplicate or unexpected suggestion')
       if(calculated.complete.length!==base.slice(0,18).filter(Boolean).length||calculated.active.length!==base.slice(18).filter(Boolean).length)throw Error('wrong set size')
     }
     const bulk=plan(new Set(tables.r.map(x=>x.id)))
     if(bulk.complete.length!==18||bulk.active.length!==16||bulk.missing.length)throw Error('all relics')
     return checks
   })
   console.log('Verified one-more choices',cases)
   assert.equal(cases,77274)
   for(const [w,h] of [[1920,1080],[1280,720],[844,390],[390,844],[360,640],[320,568]]){
     await page.setViewportSize({width:w,height:h})
     await check('mix-'+w)
     await tap('#reset')
     await check('demo-'+w)
     await tap('[data-sample="2"]')
     assert.equal(await line(),'已选 3 件　·　1 组合招　·　1 种相生')
   }
   await page.locator('#search').fill('灌木')
   assert.equal(await page.locator('[data-pick]').count(),0)
   assert.equal(await line(),'已选 3 件　·　1 组合招　·　1 种相生')
   await page.locator('#search').fill('')
   await tap('#reset')
   await page.evaluate(()=>{
     for(const button of document.querySelectorAll('[data-pick]'))button.click()
   })
   assert.equal(await line(),'已选 54 件　·　18 组合招　·　16 种相生')
   await check('overflow')
   assert.deepEqual(errors,[])
   console.log('PASS offline cabinet 54 + 18 + 16, interactive set builder, all selectable, original 384 px, no external requests')
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
