import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile, readdir } from 'node:fs/promises';
import { gunzipSync } from 'node:zlib';
import { serve } from '../server.mjs';

const file = (name) => readFile(new URL('../' + name, import.meta.url));

test('The legacy-host adapter reconstructs exactly the Godot files',async () => {
  const script = await file('dist/www/player.js');
  const loader = await file('dist/www/priehrada.js');
  assert(!script.includes('__SIZES__'));
  assert(loader.includes('return window.brezova.resource(file).then'));
  for (const [part,source] of [['brezova.bin','priehrada.pck'],['engine.bin','priehrada.wasm']]) {
    const bytes = await file('dist/www/'+part);
    const game = await file('dist-web/'+source);
    assert.deepEqual(gunzipSync(bytes),game);
    assert(script.includes(String(game.length)));
    assert(bytes.length < 18_000_000);
  }
  const exportPreset = await file('Game/export_presets.cfg');
  assert(exportPreset.includes('variant/thread_support=false'));
  assert(exportPreset.includes('exclude_filter="tests/*"'));
});

test('All static files work at the portfolio mount without remote services',async t => {
  const server = await serve();
  t.after(() => server.close());
  const base = 'http://127.0.0.1:'+server.address().port+'/play/priehrada/';
  const listing = await readdir(new URL('../dist/www/', import.meta.url));
  assert.equal(listing.length,13);
  for (const name of listing) {
    const source = await file('dist/www/'+name);
    const response = await fetch(base+name);
    assert.equal(response.status,200,name);
    assert.equal(response.headers.get('x-content-type-options'),'nosniff');
    assert.equal(Number(response.headers.get('content-length')),source.length);
    assert.deepEqual(Buffer.from(await response.arrayBuffer()),source);
  }
  for(const lang of ['sk','en']) {
    const response=await fetch(base+'?lang='+lang);
    assert.match(await response.text(),/<canvas[^>]*id="canvas"/);
  }
  assert.equal((await fetch(base+'package.json')).status,404);
  assert.equal((await fetch(base,{method:'POST'})).status,405);
  const notices = (await file('dist/www/THIRD-PARTY.txt')).toString();
  for(const term of ['Godot Engine 4.7.2','SIL OPEN FONT LICENSE','saira-condensed','ibm-plex-mono'])
    assert(notices.includes(term));
});

test('Screenshots are WebP game frames without XMP or EXIF metadata',async () => {
  for(const name of ['title','preview','strojovna','lavky','rozvadzac','karusel','prievoz',
    'rele','lucerna','okruh','viadukt','majak','strazca','navrat',
    'mail-cover','mail-winch','mail-line','mail-trolley','mail-cargo','mail-lift',
    'mail-wash','mail-stamp','mail-return','mail-ema','mail-boat','mail-touch']) {
    const bytes = await file('docs/'+name+'.webp');
    assert.equal(bytes.subarray(8,12).toString(),'WEBP');
    assert(!bytes.includes('EXIF'));
    assert(!bytes.includes('XMP '));
    assert(!bytes.includes(':/Users/'));
    assert(!bytes.includes(':\\Users\\'));
  }
});
