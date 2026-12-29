import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { runInNewContext } from 'node:vm';

// Exercise the exact launcher helper, with no browser, controller or game assets.
const source = await readFile(new URL('../web/player.js', import.meta.url), 'utf8');
const start = source.indexOf('  function guardPads(target)');
const end = source.indexOf('  guardPads(canvas);', start);
assert.ok(start >= 0 && end > start);

function mount(navigator) {
  const page = new EventTarget();
  const canvas = new EventTarget();
  const document = new EventTarget();
  document.activeElement = canvas;
  document.hasFocus = () => document.focused;
  runInNewContext(source.slice(start, end) + 'guardPads(canvas)', {
    navigator, document, canvas, addEventListener: page.addEventListener.bind(page),
  });
  return { page, canvas, document, read: () => navigator.getGamepads() };
}

test('A held input cannot start Spillway from the guide or on re-entry', () => {
  const pad = {
    id: 'test', index: 0, connected: true, mapping: 'standard', axes: [0, 0],
    buttons: Array.from({ length: 17 }, () => ({ pressed: false, value: 0 })),
  };
  const { page, canvas, document, read } = mount({ getGamepads: () => [pad, null] });
  const a = pad.buttons[0];
  const neutral = () => {
    const [sample, other] = read();
    assert.equal(other, null);
    assert.equal(sample.connected, true);
    assert.equal(sample.index, 0);
    assert.ok(sample.buttons.every(b => b.value === 0 && !b.pressed));
    assert.ok(sample.axes.every(x => x === 0));
  };
  a.pressed = true;
  a.value = 1;
  neutral();
  document.focused = true;
  neutral();
  a.pressed = false;
  a.value = 0;
  pad.axes[0] = 0.9;
  neutral();
  pad.axes[0] = 0;
  neutral();
  for (const [target, event] of [[page, 'blur'], [canvas, 'blur'], [document, 'visibilitychange']]) {
    a.pressed = true;
    a.value = 1;
    assert.equal(read()[0].buttons[0].value, 1);
    target.dispatchEvent(new Event(event));
    neutral();
    a.pressed = false;
    a.value = 0;
    neutral();
  }
  pad.buttons[9].value = 1;
  document.activeElement = null;
  neutral();
  document.activeElement = canvas;
  neutral();
  assert.equal(pad.buttons[9].value, 1);
});

test('Controller restrictions leave launcher setup intact', () => {
  assert.doesNotThrow(() => mount({}));
  assert.doesNotThrow(() => mount(Object.freeze({ getGamepads: () => [] })));
  const denied = mount({ getGamepads() { throw new DOMException('Denied', 'SecurityError'); } });
  // Godot handles this native error in its own controller reader.
  assert.throws(denied.read, { name: 'SecurityError' });
});
