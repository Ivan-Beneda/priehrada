import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { chromium } from 'playwright';
import { serve } from '../server.mjs';

// The same Wasm and PCK as a regular visit. In this isolated browser
// session only, supply the desktop verification switch at engine startup.
for (const [language,width,height,touch,night,mail] of [
  ['sk',640,384,false,false], ['en',390,810,true,false],
  ['en',720,414,false,true], ['sk',390,810,true,true],
  ['sk',832,468,false,false,-1], ['en',390,810,true,false,1]
]) {
  const marker = mail ? 'mail' : night ? 'night' : 'release';
  const flags = mail ? ['--verify-mail',...(mail===1?['--bell','--return']:[])] : [night?'--verify-night':'--verify-patrol'];
  test('WebAssembly '+marker+' campaign · '+language+' · '+width+'×'+height,{timeout:350000},async t=>{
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
      body:loader.replace('args:[],','args:'+JSON.stringify(['--',...flags])+',')
    }));
    const errors = [];
    page.on('console',message=>{
      if (message.type()==='error'||/SCRIPT ERROR|^ERROR:/i.test(message.text())) errors.push(message.text());
    });
    page.on('pageerror',error=>errors.push(error.message));
    page.on('requestfailed',request=>errors.push(request.url()));
    const [report] = await Promise.all([
      page.waitForEvent('console',{
        predicate:message=>message.text().includes('PRIEHRADA '+marker+' '),
        timeout:310000
      }),
      page.goto(base+'?lang='+language)
    ]);
    const result = report.text();
    assert.deepEqual(errors,[]);
    if (mail) {
      assert(result.includes('mail true branch '+mail+' lang '+language),result);
      assert.match(result,/machines 8 seals 3 score [1-9]\d{3} returns \d+ overflow 0/);
      if (mail===1) assert.match(result,/returns [1-9]\d*/);
      return;
    }
    assert(result.includes(marker+' true lang '+language),result);
    assert(result.includes('machines '+(night ? 52 : 41)+' valves 8 buoys 8'),result);
    if (night) assert.match(result,/score [1-9]\d{4} returns [1-9]\d* overflow 0/);
    else assert(result.includes('score 18555 returns 28 overflow 0'),result);
  });
}
