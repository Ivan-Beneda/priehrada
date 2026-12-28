import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { chromium } from 'playwright';
import { serve } from '../server.mjs';

// Each stage boots the real release from the same origin. Wait for the
// engine shutdown callback so IndexedDB is flushed before the next page.
// Use Dummy like the Windows storage probe. Otherwise the tiny read probe
// can close a WebAudio context before its asynchronous worklet starts.
test('Priehrada · three checkpoints, records and a damaged slot across fresh browser loads',
  {timeout:300000}, async t=>{
    const server = await serve();
    t.after(()=>server.close());
    const base = 'http://127.0.0.1:'+server.address().port+'/play/priehrada/';
    const browser = await chromium.launch({
      channel:process.env.BROWSER_CHANNEL || 'msedge',
      headless:true,
      args:['--enable-unsafe-swiftshader']
    });
    t.after(()=>browser.close());
    const context = await browser.newContext({viewport:{width:520,height:390}});
    const loader = await readFile(new URL('../dist/www/player.js',import.meta.url),'utf8');
    assert.equal(loader.split('args:[],').length,2);
    const errors = [];
    for (const stage of ['seed','read','mail-seed','mail-read','mail-finished','read','damage','fallback']) {
      const page = await context.newPage();
      await page.route(base+'player.js', route=>route.fulfill({
        contentType:'text/javascript',
        body:loader.replace('args:[],',"args:['--audio-driver','Dummy','--','--verify-storage','"+stage+"'],")
      }));
      page.on('console',message=>{
        if (message.type()==='error'||/SCRIPT ERROR|^ERROR:/i.test(message.text())) errors.push(message.text());
      });
      page.on('pageerror',error=>errors.push(error.message));
      page.on('requestfailed',request=>errors.push(request.url()));
      const wait = text=>page.waitForEvent('console',{
        predicate:message=>message.text().includes(text),timeout:65000
      });
      const [report,exit] = await Promise.all([
        wait('PRIEHRADA storage '),wait('Engine exited with '),page.goto(base+'?lang=en')
      ]);
      assert(report.text().includes('storage '+stage+' true'),report.text());
      assert(exit.text().includes('exited with 0'),exit.text());
      assert.deepEqual(errors,[]);
      await page.close();
    }
  });
