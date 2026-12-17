import {chromium} from 'playwright';
import assert from 'node:assert/strict';
for(let n=0;n<60;n++){try{if((await fetch('http://127.0.0.1:4173')).ok)break}catch{}await new Promise(r=>setTimeout(r,250))}
const browser=await chromium.launch({headless:true,args:['--use-angle=swiftshader','--enable-unsafe-swiftshader']});
try {
 const page=await browser.newPage({viewport:{width:1280,height:800}});const errors=[];page.on('pageerror',e=>errors.push(e.message));
 await page.goto('http://127.0.0.1:4173');
 await page.locator('canvas').waitFor();await page.waitForFunction(()=>!document.querySelector('.error')&&/\d+ draw calls/.test(document.querySelector('.graphics small')?.textContent||''),{},{timeout:20000});
 const before=await page.locator('canvas').screenshot();await page.keyboard.down('w');await page.waitForTimeout(700);await page.keyboard.up('w');await page.waitForTimeout(300);const after=await page.locator('canvas').screenshot();assert.notDeepEqual(before,after,'movement should change the scene');
 await page.locator('#quality').selectOption('fast');await page.waitForTimeout(300);await page.locator('#quality').selectOption('high');await page.waitForTimeout(300);
 await page.keyboard.press('b');assert.equal(await page.locator('.shop').count(),1);await page.keyboard.press('b');assert.equal(await page.locator('.shop').count(),0);
 await page.mouse.move(600,400);await page.mouse.down({button:'right'});await page.mouse.move(740,400,{steps:8});await page.mouse.up({button:'right'});
 await page.waitForTimeout(500);await page.screenshot({path:'/tmp/clean-game.png'});assert.deepEqual(errors,[]);assert.equal(await page.locator('.error').count(),0);console.log('Game smoke test passed. '+await page.locator('.graphics small').textContent());
 // Check all themes and a later campaign cycle, offline cash and the next-level transition.
 await page.evaluate(()=>localStorage.setItem('clean-house-v1',JSON.stringify({version:2,cash:1000,cleaned:24,jobs:1,level:1,serial:0,levels:{business:2},remaining:Array(24).fill(0),updatedAt:Date.now()-3600000})));
 await page.reload();await page.locator('.next-level').waitFor();assert.match(await page.locator('.complete h1').textContent(),/LEVEL 1 COMPLETE/);
 assert.ok(await page.evaluate(()=>JSON.parse(localStorage.getItem('clean-house-v1')).cash>10000));await page.locator('.next-level').click();await page.waitForFunction(()=>document.querySelector('.job h2')?.textContent.includes('Bubble Café'));assert.equal(await page.locator('.error').count(),0);
 for(const level of [3,4,5,6,7,8,9,10,11,51]){await page.evaluate(level=>{const s=JSON.parse(localStorage.getItem('clean-house-v1'));Object.assign(s,{level,remaining:null,jobs:level-1,updatedAt:Date.now()});localStorage.setItem('clean-house-v1',JSON.stringify(s));},level);await page.reload();await page.waitForFunction(level=>document.querySelector('.job .eyebrow')?.textContent.includes('LEVEL '+level+' /'),level);await page.waitForTimeout(300);assert.equal(await page.locator('.error').count(),0,'level '+level);assert.ok(await page.locator('canvas').count())}
 assert.deepEqual(errors,[]);console.log('Campaign and offline income smoke tests passed.');
} finally {await browser.close()}
