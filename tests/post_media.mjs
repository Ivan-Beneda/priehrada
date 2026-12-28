import assert from 'node:assert/strict';
import test from 'node:test';
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { chromium } from 'playwright';

const folder = process.env.PRIEHRADA_MAIL_MEDIA;
const shots = process.env.PRIEHRADA_MAIL_STILLS;
const origin = 'http://127.0.0.1:49149/';
const caption = lang => readFile(new URL('../docs/priehrada-mail-'+lang+'.vtt', import.meta.url));

async function player(t, source, captions) {
  const browser = await chromium.launch({channel:process.env.BROWSER_CHANNEL || 'msedge', headless:true});
  t.after(() => browser.close());
  const page = await browser.newPage({viewport:{width:960,height:540}});
  const tracks = captions ? ['sk','en'].map(lang =>
    '<track kind="captions" src="'+lang+'.vtt" srclang="'+lang+'" label="'+lang+'">').join('') : '';
  const errors = [];
  page.on('pageerror', e => errors.push(e.message));
  t.after(() => assert.deepEqual(errors,[]));
  await page.route('**/*', async route => {
    const path = route.request().url().slice(origin.length);
    if (!path) {
      return route.fulfill({ contentType:'text/html', body:'<!doctype html><style>*{margin:0}video{display:block;width:100vw;height:100vh}</style><video playsinline muted>'+tracks+'</video>' });
    }
    if (path === 'sk.vtt' || path === 'en.vtt') {
      return route.fulfill({contentType:'text/vtt;charset=utf-8', body:await caption(path.slice(0,2))});
    }
    if (source && path === 'film.mp4') {
      return route.fulfill({contentType:'video/mp4', body:source});
    }
    return route.abort();
  });
  await page.goto(origin);
  await page.evaluate(() => {
    for (const track of document.querySelectorAll('track')) track.track.mode = 'hidden';
  });
  if (captions) {
    await page.waitForFunction(() => [...document.querySelectorAll('track')].every(track => track.readyState===2));
  }
  return page;
}

test('Both tracks describe all eight cuts and use the same 12 cue intervals', async t => {
  const page = await player(t, null, true);
  const rows = await page.evaluate(() => [...document.querySelector('video').textTracks].map(t =>
    [...t.cues].map(c => [c.startTime,c.endTime,c.text,c.line,c.snapToLines])));
  assert.equal(rows.length,2);
  assert.deepEqual(rows[0].map(c => c.slice(0,2)), rows[1].map(c => c.slice(0,2)));
  for (const cues of rows) {
    assert.equal(cues.length,12);
    let last = 0;
    for (const [from,to,text,line,snap] of cues) {
      assert(from>=last && to-from>=1.5 && to<=38);
      assert.equal(line,77);
      assert.equal(snap,false);
      assert(text.length>8 && text.split('\n').every(l => l.length<=42));
      last = to;
    }
    for (const frame of [0,217,334,467,563,697,833,1023]) {
      assert(cues.some(c => Math.abs(c[0]-frame/30)<0.06));
    }
  }
});

for (const [suffix,width,height,duration,max] of [
  ['',1920,1080,38,64_000_000],
  ['-small',960,540,38,4_600_000],
  ['-loop',768,432,5,500_000],
]) {
  const name = 'priehrada-mail'+suffix;
  test(name+' decodes, plays and seeks in Edge', {skip:!folder,timeout:140000}, async t => {
    const source = await readFile(join(folder,name+'.mp4'));
    const captions = duration===38;
    assert(source.length>100_000 && source.length<max);
    assert.equal(source.subarray(0,source.indexOf('mdat')).includes('mp4a'),captions);
    const page = await player(t, source, captions);
    const dimensions = await page.evaluate(async () => {
      const v = document.querySelector('video');
      v.src = URL.createObjectURL(await (await fetch('/film.mp4')).blob());
      await v.play();
      v.pause();
      return [v.videoWidth,v.videoHeight,v.duration];
    });
    assert.deepEqual(dimensions.slice(0,2),[width,height]);
    assert(Math.abs(duration-dimensions[2])<0.05);
    const intervals = await page.evaluate(() => {
      const tracks = document.querySelector('video').textTracks;
      return tracks.length ? [...tracks[0].cues].map(c => (c.startTime+c.endTime)/2) : [1,4.76];
    });
    assert.equal(intervals.length,captions?12:2);
    for (const [index,time] of intervals.entries()) {
      const shown = await page.evaluate(async ([time,lang]) => {
        const v = document.querySelector('video');
        for (const [i,track] of [...v.textTracks].entries()) track.mode = i===lang ? 'showing':'hidden';
        await new Promise((ok,fail) => {v.onseeked=ok; v.onerror=fail; v.currentTime=time});
        return [...v.textTracks].map(t => t.activeCues.length);
      }, [time,index%2]);
      assert.deepEqual(shown, captions ? [1,1] : []);
      if (shots && suffix==='-small') {
        await page.waitForTimeout(100);
        await mkdir(shots,{recursive:true});
        const path = join(shots,'mail-cue-'+index+'.png');
        const bytes = await page.screenshot();
        await writeFile(path,bytes,{flag:'wx'});
        assert.deepEqual(await readFile(path),bytes);
      }
    }
  });
}
