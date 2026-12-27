import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { join } from 'node:path';
import { chromium } from 'playwright';

const origin = 'http://127.0.0.1:49149/';
const folder = process.env.PRIEHRADA_MEDIA;

test('Eight bilingual cues match the seven cuts', async t => {
  const browser = await chromium.launch({channel: process.env.BROWSER_CHANNEL || 'msedge', headless: true});
  t.after(() => browser.close());
  const page = await browser.newPage();
  const script = '<video id="watch" muted preload="metadata">' +
    ['sk','en'].map(lang => '<track kind="captions" src="'+lang+'.vtt" srclang="'+lang+'" label="'+lang+'">').join('') +
    '</video>';
  const errors = [];
  page.on('pageerror', e => errors.push(e.message));
  await page.route('**/*', async route => {
    const path = route.request().url().slice(origin.length);
    if (!path) return route.fulfill({ contentType:'text/html', body:'<!doctype html>'+script });
    if (path === 'sk.vtt' || path === 'en.vtt') {
      const file = new URL('../docs/priehrada-night-'+path,import.meta.url);
      return route.fulfill({contentType:'text/vtt;charset=utf-8',body:await readFile(file)});
    }
    return route.abort();
  });
  await page.goto(origin);
  await page.evaluate(() => {
    for (const track of document.querySelectorAll('track')) track.track.mode = 'hidden';
  });
  await page.waitForFunction(()=>[...document.querySelectorAll('track')].every(track=>track.readyState===2));
  const rows = await page.evaluate(()=>[...document.querySelectorAll('track')].map(t=>[...t.track.cues].map(c=>[c.startTime,c.endTime,c.text])));
  assert.equal(rows.length,2);
  for (const cues of rows) {
    assert.equal(cues.length,8);
    let at = 0;
    for (const [from,to,text] of cues) {
      assert(from>=at && to>from && to<=29.9);
      assert(text.length>12 && !text.includes('\uFFFD'));
      at=to;
    }
  }
  assert.deepEqual(rows[0].map(c=>c.slice(0,2)),rows[1].map(c=>c.slice(0,2)));
  assert.deepEqual(errors,[]);
});

test('Optional MP4s decode and seek in the browser',{skip:!folder,timeout:60000},async t=>{
  const browser = await chromium.launch({channel:process.env.BROWSER_CHANNEL || 'msedge',headless:true});
  t.after(()=>browser.close());
  const page = await browser.newPage();
  for (const [name,width,height,duration] of [['priehrada-night.mp4',1600,900,29.9],['priehrada-night-loop.mp4',1024,576,7.5]]) {
    const source = await readFile(join(folder,name));
    assert(source.length>100000 && source.length<18000000);
    assert(!source.subarray(0,source.indexOf('mdat')).includes('mp4a'));
    const bytes = source.toString('base64');
    const info = await page.evaluate(async data=>{
      const v = document.createElement('video');
      v.muted = true;
      v.src = 'data:video/mp4;base64,'+data;
      await new Promise((ok,fail)=>{v.onloadedmetadata=ok; v.onerror=()=>fail(new Error('Cannot open video'))});
      await new Promise((ok,fail)=>{v.onseeked=ok; v.onerror=()=>fail(new Error('Cannot seek')); v.currentTime=v.duration*.71});
      return [v.videoWidth,v.videoHeight,v.duration];
    },bytes);
    assert.equal(info[0],width);
    assert.equal(info[1],height);
    assert(Math.abs(info[2]-duration)<.04);
  }
});
