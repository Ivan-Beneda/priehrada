import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdir, readFile } from 'node:fs/promises';
import { join } from 'node:path';
import { chromium } from 'playwright';
import { serve } from '../server.mjs';

const capture = process.env.PRIEHRADA_COMPARE;
const folder = process.env.PRIEHRADA_MEDIA;

async function shot(page, name) {
  if (!capture) return;
  await mkdir(capture, { recursive:true });
  const path = join(capture,name+'.png');
  const bytes = await page.screenshot({path});
  assert.deepEqual(await readFile(path), bytes);
}

test('Field console on the real web export, launch and direct selection', {timeout:300000}, async t=>{
  const server = await serve();
  t.after(()=>server.close());
  const base = 'http://127.0.0.1:'+server.address().port+'/play/priehrada/';
  const browser = await chromium.launch({channel:process.env.BROWSER_CHANNEL || 'msedge',headless:true,args:['--enable-unsafe-swiftshader']});
  t.after(()=>browser.close());
  for (const [width,height,lang] of [[1280,720,'sk'],[390,810,'en']]) {
    const page = await browser.newPage({viewport:{width,height},isMobile:width<500,hasTouch:width<500});
    const errors = [];
    page.on('pageerror', e=>errors.push(e.message));
    page.on('console', e=>{ if(e.type()==='error' || /SCRIPT ERROR|^ERROR:/i.test(e.text())) errors.push(e.text()) });
    let unblock;
    const wait = new Promise(resolve=>{unblock=resolve});
    await page.route('**/engine.bin', async route=>{
      await wait;
      await route.continue();
    });
    try {
      await page.goto(base+'?lang='+lang, {waitUntil:'domcontentloaded'});
      await page.evaluate(()=>document.fonts.ready);
      await page.locator('#meter').waitFor();
      assert(await page.locator('#dispatch').evaluate(el=>el.clientWidth>=el.scrollWidth && el.clientHeight>=el.scrollHeight));
      await shot(page,'load-'+lang);
    } finally { unblock() }
    const screen = name=>page.waitForFunction(value=>document.body.dataset.screen===value,name,{timeout:35000});
    await page.waitForFunction(()=>document.body.dataset.ready==='true',null,{timeout:90000});
    await screen('title');
    await page.waitForTimeout(300);
    await shot(page,'title-'+lang);
    await page.keyboard.press('2');
    await page.keyboard.press('Enter');
    await screen('night');
    await page.keyboard.press('F2');
    await page.locator('#panel').waitFor({state:'visible'});
    assert(await page.locator('#panel').evaluate(el=>el.scrollWidth<=el.clientWidth));
    await shot(page,'reader-'+lang);
    await page.locator('button[data-action="night_start"][data-direction="1"]').click();
    await screen('play');
    await page.waitForTimeout(450);
    await shot(page,'dock-'+lang);
    await page.keyboard.press('p');
    await screen('pause');
    await page.waitForTimeout(300);
    await shot(page,'pause-'+lang);
    assert.deepEqual(errors,[]);
    await page.close();
  }
});

test('Original day edit and reduced cover clip start, seek and show timed captions', {skip:!folder,timeout:140000}, async t=>{
  const browser = await chromium.launch({channel:process.env.BROWSER_CHANNEL || 'msedge',headless:true});
  t.after(()=>browser.close());
  const page = await browser.newPage({viewport:{width:960,height:540}});
  const base = 'http://127.0.0.1:49149/';
  for (const [file,width,height,duration,captions] of [
    ['priehrada',1600,900,35.5,10],
    ['priehrada-night',1600,900,29.9,8],
    ['priehrada-loop-compact',896,504,4.1,0]
  ]) {
    const source = await readFile(join(folder,file+'.mp4'));
    assert(source.length>100000 && source.length<18000000);
    assert.equal(source.subarray(0,source.indexOf('mdat')).includes('mp4a'),file==='priehrada');
    await page.unrouteAll();
    await page.route('**/*',async route=>{
      const path=route.request().url().slice(base.length);
      if (!path) {
        const labels = captions ? ['sk','en'].map(lang=>'<track kind="captions" src="'+lang+'.vtt" srclang="'+lang+'" label="'+lang+'">').join(''):'';
        return route.fulfill({contentType:'text/html',body:'<!doctype html><style>*{margin:0}video{display:block;width:100vw;height:100vh}</style><video id="v" muted playsinline preload="auto">'+labels+'</video>'});
      }
      if (captions && ['sk.vtt','en.vtt'].includes(path)) {
        const lang=path.slice(0,2);
        return route.fulfill({contentType:'text/vtt;charset=utf-8',body:await readFile(new URL('../docs/'+file+'-'+lang+'.vtt',import.meta.url))});
      }
      return route.abort();
    });
    await page.goto(base);
    const dimensions = await page.evaluate(async data=>{
      const v=document.querySelector('video');
      for (const track of v.textTracks) track.mode='hidden';
      if (v.textTracks.length) v.textTracks[0].mode='showing';
      v.src='data:video/mp4;base64,'+data;
      await new Promise((ok,fail)=>{v.onloadeddata=ok; v.onerror=()=>fail(new Error('Cannot open video'))});
      return [v.videoWidth,v.videoHeight,v.duration];
    },source.toString('base64'));
    assert.deepEqual(dimensions.slice(0,2),[width,height]);
    assert(Math.abs(duration-dimensions[2])<0.05);
    if(captions) {
      await page.waitForFunction(()=>[...document.querySelectorAll('track')].every(e=>e.readyState===2));
      const rows=await page.evaluate(()=>[...document.querySelectorAll('track')].map(e=>[...e.track.cues].map(c=>[c.startTime,c.endTime,c.text])));
      assert.equal(rows.length,2);
      assert.deepEqual(rows[0].map(c=>c.slice(0,2)),rows[1].map(c=>c.slice(0,2)));
      for(const row of rows) {
        assert.equal(row.length,captions);
        let last=0;
        for(const [from,to,text] of row) {
          assert(from>=last && to>from && to<=duration && text.length>8);
          last=to;
        }
      }
    }
    const times=file==='priehrada' ? [2,12.5,24.5,34] : captions ? [4.1,12.7,20.2,28]:[2];
    for(const time of times) {
      const shown=await page.evaluate(async time=>{
        const v=document.querySelector('video');
        await new Promise((ok,fail)=>{v.onseeked=ok; v.onerror=fail; v.currentTime=time});
        return v.textTracks.length ? v.textTracks[0].activeCues.length : 0;
      },time);
      assert.equal(shown,captions?1:0);
      await page.waitForTimeout(120);
      await shot(page,file+'-'+time);
    }
  }
});
