const fs = require('node:fs'), path = require('node:path'), {pathToFileURL}=require('node:url')
const {chromium}=require('playwright-core'), sharp=require('sharp')
const assert = require('node:assert/strict')
process.chdir(__dirname)
const names=['01-pour-and-sort','02-combos','03-ice','04-portals','05-color-mixing','06-stars','07-levels','08-liquid-sort']
const draft=process.argv.includes('draft')
const covers=process.argv.includes('covers')
const root=draft?'../../../../build/store/draft':'../Liquid-Sort-Puzzle-EN'
const sheets=draft?root:'..'
async function save(input,out,w,h) {
  await sharp(input).resize(w,h,{fit:'cover',kernel:'lanczos3'}).toColourspace('srgb').removeAlpha().png({compressionLevel:7}).toFile(out)
  const m=await sharp(out).metadata()
  assert.deepEqual([m.width,m.height,m.format,m.space,m.hasAlpha,m.depth],[w,h,'png','srgb',false,'uchar'],out)
  console.log(out,m.width,m.height,fs.statSync(out).size)
}
async function sheet(files,saveAs,tw,th,columns) {
 const g=12,tiles=[]
 for(const [i,file] of files.entries()){
  tiles.push({input:await sharp(file).resize(tw,th,{fit:'fill'}).png().toBuffer(),left:g+i%columns*(tw+g),top:g+Math.floor(i/columns)*(th+g)})
 }
 await sharp({create:{width:g+columns*(tw+g),height:g+Math.ceil(files.length/columns)*(th+g),channels:3,background:'#0c092a'}}).composite(tiles).jpeg({quality:94,chromaSubsampling:'4:4:4'}).toFile(sheets+'/'+saveAs+'.jpg')
}
async function run(){
 if(!draft&&!covers)for(const [src,name,w,h] of [['header','Header',3840,1646],['search','Search-Results',1920,1280],['universal','Universal',5244,2950]]){
  fs.mkdirSync(root+'/'+name,{recursive:true})
  await save(src+'.png',root+'/'+name+'/Liquid-Sort-'+name+'.png',w,h)
 }
 const browser=await chromium.launch({channel:'chrome',headless:true,args:['--force-color-profile=srgb']})
 try{
  const page=await browser.newPage({deviceScaleFactor:draft?1:1.5})
  page.on('pageerror',console.error)
  await page.goto(pathToFileURL(path.resolve('poster.html')).href)
  for(const [device,w,h,tw,th] of [['iPhone',1320,2868,302,656],['iPad',2064,2752,387,516]]){
   const folder=root+'/'+device,files=[]
   fs.mkdirSync(folder,{recursive:true})
   const width=draft?tw:w,height=draft?th:h
   await page.setViewportSize({width,height})
   for(const [i,name] of names.entries()){
    const file=folder+'/'+name+'.png'
    if(covers&&i!==0){files.push(file);continue}
    await page.evaluate(args=>render(...args),[device.toLowerCase(),i,width,height])
    await save(await page.screenshot({type:'png',scale:'device'}),file,width,height)
    files.push(file)
   }
   await sheet(files,device,tw,th,4)
   if(device==='iPhone')await sheet(files.slice(0,3),'Preview',360,782,3)
   if(covers)continue
   await page.evaluate(args=>{window.alt=true;return render(...args)},[device.toLowerCase(),0,width,height])
   await save(await page.screenshot({type:'png',scale:'device'}),sheets+'/Intro-'+device+'.png',width,height)
   await page.evaluate(()=>{window.alt=false})
  }
 }finally{await browser.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1})
