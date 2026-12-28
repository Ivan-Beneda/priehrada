import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { chromium } from 'playwright';
import { serve } from '../server.mjs';

async function mailShot(page, name) {
  const folder=process.env.PRIEHRADA_MAIL_STILLS;
  if (!folder) return;
  await mkdir(folder,{recursive:true});
  await page.waitForTimeout(300);
  const bytes=await page.locator('#canvas').screenshot();
  const here=join(folder,name+'.png');
  await writeFile(here,bytes,{flag:'wx'});
  assert.deepEqual(await readFile(here),bytes);
}

async function boot(t, options = {}) {
  const server = await serve();
  const base = 'http://127.0.0.1:'+server.address().port;
  t.after(() => server.close());
  const browser = await chromium.launch({
    channel: process.env.BROWSER_CHANNEL || 'msedge',
    headless: true,
    args: ['--enable-unsafe-swiftshader']
  });
  t.after(() => browser.close());
  const touch = !!options.touch;
  const page = await browser.newPage({
    viewport: touch ? {width:390,height:810} : {width:1280,height:720},
    isMobile:touch, hasTouch:touch, reducedMotion:options.reduce ? 'reduce' : 'no-preference'
  });
  const errors = [];
  page.on('pageerror', e => errors.push(e.message));
  page.on('console', e => {
    if (e.type()==='error' || /SCRIPT ERROR|^ERROR:/i.test(e.text())) errors.push(e.text());
  });
  page.on('requestfailed', req => errors.push(req.url()));
  t.after(() => assert.deepEqual(errors,[]));
  const gameUrl = '/play/priehrada/?lang='+(options.en?'en':'sk');
  let frame = page;
  if (options.embedded) {
    await page.route(base+'/gallery',route=>route.fulfill({
      contentType:'text/html',
      body:'<!doctype html><meta name="viewport" content="width=device-width, initial-scale=1">'+
        '<style>body{margin:0}iframe{display:block;width:100%;border:0}</style>'+
        '<script>addEventListener("message",e=>{if(e.origin===location.origin && e.data.kind==="lab-height"){document.querySelector("iframe").height=e.data.value;document.body.dataset.height=e.data.value}})</script>'+
        '<iframe title="Spillway" allowfullscreen src="'+gameUrl+'"></iframe>'
    }));
    await page.goto(base+'/gallery');
    await page.waitForFunction(()=>Number(document.body.dataset.height)>400);
    frame = page.frames().find(f=>f.url().includes('/play/priehrada/'));
    assert(frame);
  } else {
    await page.goto(base+gameUrl);
  }
  const ready = (name, value) => frame.waitForFunction(([key,val])=>document.body.dataset[key]===val,
    [name,String(value)],{timeout:name==='ready'?90000:18000});
  const state = () => frame.locator('body').evaluate(body=>({...body.dataset}));
  await ready('ready',true);
  assert.equal((await state()).lang,options.en?'en':'sk');
  assert.equal(await frame.locator('#cover').isHidden(),true);
  assert.equal(await frame.locator('#canvas').evaluate(canvas=>canvas.width>310&&canvas.height>300),true);
  return {page,frame,ready,state};
}

test('English keyboard, accessible text view, remapping, aim, pause and checkpoint reload', {timeout:140000}, async t=>{
  const {page,frame,ready,state} = await boot(t,{en:true,reduce:true});
  await ready('motion',false);
  await page.keyboard.press('F2');
  await frame.locator('#panel').waitFor({state:'visible'});
  const choose = id=>frame.locator('button[data-action="'+id+'"][data-direction="1"]').click();
  await choose('options');
  await ready('screen','options');
  await choose('controls');
  await choose('walk_keys');
  await choose('tool_keys');
  await choose('key:fire');
  await page.keyboard.press('k');
  await page.keyboard.press('Escape');
  await ready('screen','walk_keys');
  await page.keyboard.press('Escape');
  await page.keyboard.press('Escape');
  await page.keyboard.press('Escape');
  await ready('screen','title');
  await page.keyboard.press('ArrowUp');
  await page.keyboard.press('ArrowDown');
  await page.keyboard.press('F2');
  await choose('start');
  await ready('screen','play');
  await ready('saved', true);
  await page.keyboard.down('z');
  await ready('focus',true);
  await page.keyboard.up('z');
  await page.keyboard.down('k');
  await ready('down',1);
  await page.keyboard.up('k');
  assert(Number((await state()).shots)>=3);
  await page.keyboard.down('q');
  await ready('guard',true);
  await page.keyboard.up('q');
  await page.keyboard.press('m');
  await ready('muted',true);
  await page.keyboard.press('p');
  await ready('screen','pause');
  // Give the browser time to flush the IndexedDB-backed user directory.
  await page.waitForTimeout(1250);
  await page.reload();
  await ready('ready',true);
  await ready('saved',true);
  await ready('muted',true);
  await page.keyboard.press('Enter');
  await ready('screen','play');
  await ready('shots',0);
  await page.keyboard.press('Tab');
  await ready('screen','pause');
});

test('Embedded Slovak mouse input, pointer fallback, secondary button and responsive sizing', {timeout:125000}, async t=>{
  const {page,frame,ready,state} = await boot(t,{embedded:true});
  const surface=frame.locator('#canvas');
  const box=await surface.boundingBox();
  assert.equal(box.width,1280);
  assert.equal(box.height,768);
  await page.mouse.click(box.width*.731,box.height*.35);
  await ready('screen','play');
  await page.mouse.down({button:'left'});
  await ready('down',1);
  await page.mouse.move(306,box.height*.49,{steps:5});
  await page.mouse.up({button:'left'});
  await page.mouse.down({button:'right'});
  await ready('guard',true);
  await page.mouse.up({button:'right'});
  await page.keyboard.press('p');
  await ready('screen','pause');
  assert.equal((await state()).touch,'false');
  await page.setViewportSize({width:540,height:900});
  await page.waitForFunction(()=>document.body.dataset.height==='758');
  await frame.waitForFunction(()=>document.querySelector('canvas').width===540);
  await page.setViewportSize({width:812,height:540});
  await frame.waitForFunction(()=>document.querySelector('canvas').width===812);
  assert.equal(await frame.locator('body').evaluate(body=>body.scrollWidth<=innerWidth),true);
});

test('Night Watch reloads its own checkpoint and keeps kit, tape log and protected restart', {timeout:140000}, async t=>{
  const {page,frame,ready,state} = await boot(t,{en:true,reduce:true});
  const choose = id=>frame.locator('button[data-action="'+id+'"][data-direction="1"]').click();
  await page.keyboard.press('ArrowDown');
  await page.keyboard.press('Enter');
  await ready('screen','night');
  await page.keyboard.press('F2');
  await choose('kit');
  assert.match(await frame.locator('#summary').innerText(),/cool your rifle/);
  await choose('fieldbook');
  await ready('screen','fieldbook');
  assert.match(await frame.locator('#summary').innerText(),/eight buoy tapes/);
  await choose('back');
  await choose('night_start');
  await ready('screen','play');
  await ready('part',8);
  await ready('night',true);
  await ready('kit',1);
  await ready('session',true);
  await ready('saved',false);
  await page.keyboard.down('f');
  await frame.waitForFunction(()=>Number(document.body.dataset.shots)>0);
  await page.keyboard.up('f');
  await page.keyboard.press('F2');
  await ready('screen','pause');
  await choose('archive');
  await ready('screen','archive');
  await choose('tape');
  assert.match(await frame.locator('#summary').innerText(),/05B/);
  await choose('back');
  await choose('home');
  await ready('screen','title');
  await choose('night');
  await choose('night_start');
  await ready('screen','night_confirm');
  await choose('back');
  await choose('night_resume');
  await ready('screen','play');
  await ready('part',8);
  assert.equal((await state()).shots,'0');
  await page.keyboard.press('p');
  await ready('screen','pause');
  await page.waitForTimeout(1800);
  await page.reload();
  await ready('ready',true);
  await ready('session',true);
  await ready('saved',false);
  await ready('nightBest',0);
  await page.keyboard.press('F2');
  await choose('night');
  await ready('screen','night');
  assert.match(await frame.locator('#summary').innerText(),/cool your rifle/);
  await choose('night_resume');
  await ready('screen','play');
  await ready('part',8);
  await ready('kit',1);
  assert.equal((await state()).shots,'0');
});

test('Touch starts, aims while moving, fires, pauses, and survives rotation', {timeout:125000}, async t=>{
  const {page,frame,ready,state} = await boot(t,{touch:true});
  await ready('touch',true);
  await page.touchscreen.tap(118,418);
  await ready('screen','play');
  const session=await page.context().newCDPSession(page);
  const point = (id,x,y)=>({id,x,y,radiusX:2,radiusY:2,force:.61});
  const send = (type,touchPoints)=>session.send('Input.dispatchTouchEvent',{type,touchPoints});
  await send('touchStart',[point(1,63,742)]);
  await send('touchStart',[point(1,63,742),point(2,344,765)]);
  await send('touchMove',[point(1,63,699),point(2,344,761)]);
  await ready('down',1);
  await send('touchEnd',[]);
  assert(Number((await state()).shots)>=3);
  await page.touchscreen.tap(350,39);
  await ready('screen','pause');
  await page.setViewportSize({width:820,height:390});
  await frame.waitForFunction(()=>document.querySelector('canvas').width===820);
  // In landscape, the console sits to the right of the playfield.
  await page.touchscreen.tap(529,158);
  await ready('screen','archive');
  await page.touchscreen.tap(487,317);
  await ready('screen','pause');
  await page.touchscreen.tap(496,117);
  await ready('screen','play');
  await page.touchscreen.tap(780,39);
  await ready('screen','pause');
});

test('Mailboat · English winch instructions, lock, postcards and protected reload', {timeout:140000}, async t=>{
  const {page,frame,ready,state} = await boot(t,{en:true,reduce:true});
  const choose = id=>frame.locator('button[data-action="'+id+'"][data-direction="1"]').click();
  await page.keyboard.press('3');
  await page.keyboard.press('Enter');
  await ready('screen','mail');
  await page.keyboard.press('F2');
  await choose('postbook');
  await ready('screen','postbook');
  assert.match(await frame.locator('#summary').innerText(),/yellow anchor/);
  await choose('back');
  await choose('mail_start');
  await ready('screen','play');
  await ready('part',16);
  await ready('postal',true);
  await mailShot(page,'hall-en');
  await ready('mailHeld',true);
  await ready('session',false);
  await ready('saved',false);
  await page.keyboard.down('f');
  await ready('hoist',1);
  await page.keyboard.up('f');
  assert(Number((await state()).shots)>=3);
  await page.keyboard.press('F2');
  await ready('screen','pause');
  await choose('letters');
  await ready('screen','letters');
  assert.match(await frame.locator('#summary').innerText(),/Jozef/);
  await choose('letter');
  assert.match(await frame.locator('#summary').innerText(),/Žofia/);
  await choose('back');
  await choose('home');
  await ready('screen','title');
  await choose('mail');
  await choose('mail_start');
  await ready('screen','mail_confirm');
  await choose('back');
  await choose('mail_resume');
  await ready('screen','play');
  await ready('part',16);
  await ready('shots',0);
  await page.keyboard.press('p');
  await ready('screen','pause');
  await page.waitForTimeout(1800);
  await page.reload();
  await ready('ready',true);
  await ready('mailHeld',true);
  await ready('session',false);
  await ready('saved',false);
  await page.keyboard.press('3');
  await page.keyboard.press('Enter');
  await ready('screen','mail');
  await page.keyboard.press('Enter');
  await ready('screen','play');
  await ready('part',16);
});

test('Mailboat · Slovak touch fire, aim, grapple, rotate and continue on the high ledge', {timeout:140000}, async t=>{
  const {page,frame,ready,state} = await boot(t,{touch:true,reduce:true});
  await ready('touch',true);
  await page.touchscreen.tap(118,512);
  await ready('screen','mail');
  await page.touchscreen.tap(110,391);
  await ready('screen','play');
  await ready('part',16);
  await mailShot(page,'portrait-sk');
  const cdp=await page.context().newCDPSession(page);
  const point = (id,x,y)=>({id,x,y,radiusX:2,radiusY:2,force:.61});
  const send = (type,touchPoints)=>cdp.send('Input.dispatchTouchEvent',{type,touchPoints});
  await send('touchStart',[point(1,344,765)]);
  await ready('hoist',1);
  await send('touchEnd',[]);
  await send('touchStart',[point(2,260,385)]);
  await send('touchMove',[point(2,190,330)]);
  await send('touchEnd',[]);
  await frame.waitForFunction(()=>document.querySelector('#cue').textContent.includes('Pritiahnuť'));
  await mailShot(page,'anchor-sk');
  await page.touchscreen.tap(215,735);
  await ready('part',17);
  await page.touchscreen.tap(350,39);
  await ready('screen','pause');
  await page.setViewportSize({width:820,height:390});
  await frame.waitForFunction(()=>document.querySelector('canvas').width===820);
  assert.equal(await frame.locator('body').evaluate(body=>body.scrollWidth<=innerWidth),true);
  assert.equal((await state()).mailHeld,'true');
  await page.waitForTimeout(1800);
  await page.reload();
  await ready('ready',true);
  await ready('mailHeld',true);
  await ready('session',false);
  await ready('saved',false);
  await page.locator('#reader').tap();
  const tap = id=>frame.locator('button[data-action="'+id+'"][data-direction="1"]').tap();
  await tap('mail');
  await tap('mail_resume');
  await ready('screen','play');
  await ready('part',17);
  await ready('payload',0);
  assert(Number((await state()).shots)>=3);
  await page.setViewportSize({width:960,height:540});
  await frame.waitForFunction(()=>document.querySelector('canvas').width===960);
  await mailShot(page,'touch-sk');
  await page.touchscreen.tap(901,58);
  await ready('screen','pause');
});

// The game draws its menu into WebGL. Check the real CSS button against the
// text area calculated by Game/engrave.gd and Game/front.gd at render size.
async function textSwitch(page, screen, width, height, lang) {
  await page.setViewportSize({width,height});
  await page.waitForFunction(([w,h])=>{
    const game = document.querySelector('#canvas');
    const box = game.getBoundingClientRect();
    return game.width===w && Math.round(box.height)===game.height && Math.round(box.bottom)===h;
  }, [width,height]);
  await page.waitForTimeout(210);
  const expected = await page.evaluate(()=>{
    const button = document.querySelector('#reader');
    const b = button.getBoundingClientRect();
    const c = document.querySelector('#canvas').getBoundingClientRect();
    const front = document.elementFromPoint(b.left+b.width/2,b.top+b.height/2);
    return {valid:button===front && b.left>=0 && b.right<=innerWidth && b.height>=44 &&
      button.scrollWidth<=button.clientWidth && b.width>=100,
      bottom:b.bottom,right:b.right,title:button.innerText,top:c.top,w:c.width,h:c.height};
  });
  const {w,h,top,bottom,right} = expected;
  assert(expected.valid, JSON.stringify(expected));
  assert.equal(expected.title,lang==='sk'?'Textové menu · F2':'Text menu · F2');
  const portrait = w/h < 1.147;
  const u = portrait ? Math.min(w/421,h/644) : Math.min(w/756,h/(h<540?526:708));
  const contentX = portrait ? (w-Math.min(w-63*u,456*u))/2 :
    w-Math.min(447*u,w*.453)-Math.max(57*u,Math.min(w*.058,96*u));
  const contentY = top + (portrait ? h-Math.min(h-72*u,(screen==='title'?566:594)*u)-36*u : 0);
  assert(right+4<contentX || bottom+4<contentY, JSON.stringify(expected));
  if (width===390 && height===810 || width>=568 && width/height>1.3) assert.equal(top,0);
  if (process.env.PRIEHRADA_MAIL_STILLS) {
    const folder=process.env.PRIEHRADA_MAIL_STILLS;
    await mkdir(folder,{recursive:true});
    const file=join(folder,'reader-'+screen+'-'+lang+'-'+width+'x'+height+'.png');
    const data=await page.screenshot();
    await writeFile(file,data,{flag:'wx'});
    assert.deepEqual(await readFile(file),data);
  }
}

for (const lang of ['sk','en']) {
  test('Text menu · touch pause, postcards and resume without F2 · '+lang,{timeout:160000},async t=>{
    const {page,frame,ready} = await boot(t,{touch:true,reduce:true,en:lang==='en'});
    await ready('screen','title');
    const sizes = [[320,320],[320,568],[375,667],[390,560],[540,758],[568,320],[780,360],[960,540],[1280,720],[390,810]];
    for (const [w,h] of sizes) await textSwitch(page,'title',w,h,lang);
    const tap = id=>frame.locator('button[data-action="'+id+'"][data-direction="1"]').tap();
    const reader=frame.locator('#reader');
    await reader.tap();
    await tap('mail');
    await tap('mail_start');
    await ready('screen','play');
    assert(await reader.evaluate(el=>getComputedStyle(el).pointerEvents==='none'));
    await page.touchscreen.tap(350,39);
    await ready('screen','pause');
    for (const [w,h] of sizes) {
      await textSwitch(page,'pause',w,h,lang);
      await reader.tap();
      await frame.locator('#panel').waitFor({state:'visible'});
      assert(await frame.locator('#panel').evaluate(el=>el.scrollWidth<=el.clientWidth));
      await tap('letters');
      await ready('screen','letters');
      assert.match(await frame.locator('#summary').innerText(),/Jozef/);
      await tap('letter');
      assert.match(await frame.locator('#summary').innerText(),/Žofia/);
      await tap('back');
      await ready('screen','pause');
      await frame.locator('#close').tap();
      await frame.locator('#panel').waitFor({state:'hidden'});
    }
    await reader.tap();
    await tap('continue');
    await ready('screen','play');
    assert(await frame.locator('#canvas').evaluate(el=>el.height===810 && el.getBoundingClientRect().top===0));
  });
}
