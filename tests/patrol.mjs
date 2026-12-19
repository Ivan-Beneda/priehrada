import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { chromium } from 'playwright';
import { serve } from '../server.mjs';

// The same Wasm and PCK as a regular visit. In this isolated browser
// session only, supply the desktop verification switch at engine startup.
for (const [language,width,height,touch] of [['sk',640,384,false],['en',390,810,true]]) {
  test('WebAssembly campaign · '+language+' · '+width+'×'+height,{timeout:350000},async t=>{
    const server = await serve();
    t.after(()=>server.close());
    const base = 'http://127.0.0.1:'+server.address().port+'/play/priehrada/';
    const browser = await chromium.launch({
      channel:process.env.BROWSER_CHANNEL || 'msedge',
      headless:true,
      args:['--enable-unsafe-swiftshader']
    });
    t.after(()=>browser.close());
    const page = await browser.newPage({viewport:{width,height},isMobile:touch,hasTouch:touch});
    const loader = await readFile(new URL('../dist/www/player.js',import.meta.url),'utf8');
    assert.equal(loader.split('args:[],').length,2);
    await page.route(base+'player.js',route=>route.fulfill({
      contentType:'text/javascript',
      body:loader.replace('args:[],',"args:['--','--verify-patrol'],")
    }));
    const errors = [];
    page.on('console',message=>{
      if (message.type()==='error'||/SCRIPT ERROR|^ERROR:/i.test(message.text())) errors.push(message.text());
    });
    page.on('pageerror',error=>errors.push(error.message));
    page.on('requestfailed',request=>errors.push(request.url()));
    const [report] = await Promise.all([
      page.waitForEvent('console',{
        predicate:message=>message.text().includes('PRIEHRADA release '),
        timeout:310000
      }),
      page.goto(base+'?lang='+language)
    ]);
    const result = report.text();
    assert(result.includes('release true lang '+language),result);
    assert(result.includes('machines 41 valves 8 buoys 8'),result);
    assert(result.includes('score 18555 returns 28 overflow 0'),result);
    assert.deepEqual(errors,[]);
  });
}
