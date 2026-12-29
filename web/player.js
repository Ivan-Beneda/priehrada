'use strict';
(() => {
  const by = (id) => document.getElementById(id);
  const stage = by('stage');
  const canvas = by('canvas');
  const cover = by('cover');
  const status = by('status');
  const digits = by('digits');
  const progress = by('progress');
  const retry = by('retry');
  const reader = by('reader');
  const panel = by('panel');
  const actions = by('actions');
  const hint = by('hint');
  const heading = by('view');
  const description = by('summary');
  const cue = by('cue');
  const embedded = window.parent !== window;
  // Godot polls even in an unfocused frame. Keep connected slots visible to
  // this player, but send neutral samples until the canvas owns input and
  // any button or stick held on the other page has been released.
  function guardPads(target) {
    if (typeof navigator.getGamepads !== 'function') return;
    const read = navigator.getGamepads.bind(navigator);
    const armed = new Set();
    const reset = () => armed.clear();
    const idle = { value: 0, pressed: false, touched: false };
    function sample() {
      const owned = document.hasFocus() && !document.hidden && document.activeElement === target;
      if (!owned) reset();
      return Array.from(read(), (pad, slot) => {
        if (!pad) {
          armed.delete(slot);
          return null;
        }
        if (armed.has(slot)) return pad;
        if (owned && !pad.buttons.some((b) => b.pressed || b.value > 0.1) &&
            !pad.axes.some((axis) => Math.abs(axis) > 0.18)) armed.add(slot);
        const { id, index, mapping, connected } = pad;
        return { id, index, mapping, connected,
          buttons: pad.buttons.map(() => idle), axes: pad.axes.map(() => 0) };
      });
    }
    try {
      Object.defineProperty(navigator, 'getGamepads', { configurable: true, value: sample });
    } catch { return; } // A locked-down browser must still accept keyboard and touch.
    target.addEventListener('blur', reset);
    addEventListener('blur', reset);
    document.addEventListener('visibilitychange', reset);
  }
  guardPads(canvas);

  const requested = new URLSearchParams(location.search).get('lang');
  let en = requested === 'en';
  let active = false;
  let failed = false;
  let invoke;
  let previous;
  let locked = false;
  let mode = '';
  let actionKeys = '';
  let askPointer = false;
  const t = (sk, english) => en ? english : sk;
  const show = (element, text) => {
    if (element.textContent !== text) element.textContent = text;
  };

  function locale(english) {
    en = english;
    document.documentElement.lang = en ? 'en' : 'sk';
    document.title = t('Priehrada · Brezová', 'Spillway · Brezová');
    document.querySelector('meta[name=description]').content = t(
      'Priehrada. Tri výpravy pre jedného hráča. Obnov prievoz, nájdi stratenú posádku a pomôž Eme vyviezť poštový čln na hornú hladinu.',
      'Spillway. Three single-player campaigns. Restore the ferry, find the missing crew and help Ema lift the mailboat to the upper lake.'
    );
    show(by('name'), t('Priehrada','Spillway'));
    show(by('site'), t('Vodné dielo  /  Brezová','Brezová  /  Hydro station'));
    show(reader, t('Textové menu · F2', 'Text menu · F2'));
    show(by('close'),t('Späť do hry','Back to game'));
    show(by('terms'), t('Licencie','Licences'));
    show(hint, t('Výber zmeň šípkami alebo číslami 1 až 9. Enter ho potvrdí. P je pauza, F2 otvorí textové menu. Tab presunie zameranie mimo hry.',
      'Select with arrows or numbers 1 to 9. Enter confirms. P pauses and F2 opens the text menu. Tab leaves the game.'));
    canvas.setAttribute('aria-label', t('Priehrada. Enter spustí hru.', 'Spillway. Press Enter to play.'));
    if (!active && !failed) show(status, t('Pripájam rozvádzače…', 'Connecting switchgear…'));
  }

  function fitCanvas(bounds = stage.getBoundingClientRect()) {
    const width = Math.max(1, Math.round(bounds.width));
    const height = Math.max(1, Math.round(bounds.height));
    let offset = 0;
    if (!reader.hidden && (mode === 'title' || mode === 'pause')) {
      // The console in front.gd is centred low in portrait, right in landscape.
      // Reserve a strip only where a full-size text button would hide its labels.
      const box = reader.getBoundingClientRect();
      const bottom = box.bottom - bounds.top;
      const room = height - width * (mode === 'title' ? 1.43 : 1.50);
      const crowded = width < height * 1.147
        ? bottom + 10 > room
        : box.right - bounds.left + 12 > width * .44;
      if (crowded) offset = Math.min(Math.ceil(bottom + 8), Math.floor(height / 3));
    }
    const inset = offset+'px';
    if (canvas.style.getPropertyValue('--top-gap') !== inset) canvas.style.setProperty('--top-gap',inset);
    if (canvas.width !== width) canvas.width = width;
    if (canvas.height !== height-offset) canvas.height = height-offset;
  }

  function fit() {
    const bounds = stage.getBoundingClientRect();
    fitCanvas(bounds);
    if (embedded && !document.body.classList.contains('fill')) {
      window.parent.postMessage({kind: 'lab-height',value: Math.ceil(bounds.height)}, location.origin);
    }
  }

  function fullscreen() {
    let full = false;
    try {
      full = !!window.frameElement && window.parent.document.fullscreenElement === window.frameElement;
    } catch { /* Cross-origin embedding still uses the measured canvas. */ }
    document.body.classList.toggle('fill',full);
    fit();
  }

  document.body.classList.toggle('embed',embedded);
  if (embedded) {
    try { window.parent.document.addEventListener('fullscreenchange',fullscreen); } catch {}
  }
  new ResizeObserver(fit).observe(stage);
  new ResizeObserver(() => fitCanvas()).observe(reader);
  addEventListener('resize',fullscreen);
  addEventListener('pageshow',fullscreen);
  fullscreen();
  locale(en);

  function choose(action, direction = 1) {
    if (active && !failed && invoke) invoke(action, direction);
  }

  function lockError() {
    askPointer = false;
    choose('free');
  }

  // Pointer lock is optional. Restricted web views still support drag,
  // keyboard look and multi-touch. Escape releases the lock and pauses.
  function capture() {
    if (!active || failed || locked || askPointer) return;
    if (!canvas.requestPointerLock) return lockError();
    askPointer = true;
    try {
      const result = canvas.requestPointerLock();
      if (result && result.catch) result.catch(lockError);
    } catch { lockError(); }
  }

  function release() {
    askPointer = false;
    locked = false;
    if (document.pointerLockElement === canvas) document.exitPointerLock();
  }

  document.addEventListener('pointerlockchange', () => {
    const acquired = document.pointerLockElement === canvas;
    const wasPlaying = locked;
    locked = acquired;
    askPointer = false;
    if (acquired && mode !== 'play') return release();
    if (acquired) choose('locked');
    else if (wasPlaying && mode === 'play') choose('lost');
  });
  document.addEventListener('pointerlockerror', lockError);
  canvas.addEventListener('contextmenu', event => event.preventDefault());
  canvas.addEventListener('pointerdown', event => {
    canvas.focus({preventScroll:true});
    if (event.pointerType === 'mouse' && mode === 'play' && panel.hidden && !locked) {
      // Keep relative drag usable all the way to the edges of an iframe.
      try { canvas.setPointerCapture(event.pointerId); } catch {}
      capture();
    }
  });
  canvas.addEventListener('wheel', event => {
    if (document.activeElement !== canvas) event.stopImmediatePropagation();
  }, true);
  canvas.addEventListener('blur', () => {
    if (mode === 'play') choose('pause');
  });
  addEventListener('blur', () => choose('blur'));
  addEventListener('focus', () => choose('focus'));
  document.addEventListener('visibilitychange', () => choose(document.hidden ? 'blur':'focus'));

  function read(open) {
    if (!active || failed) return;
    if (open && mode === 'play') choose('pause');
    panel.hidden = !open;
    reader.setAttribute('aria-expanded',String(open));
    (open ? heading : canvas).focus({preventScroll:true});
  }
  reader.addEventListener('click',() => read(true));
  by('close').addEventListener('click',() => read(false));
  actions.addEventListener('click', event => {
    const hit = event.target.closest('button');
    if (!hit) return;
    const id = hit.dataset.action;
    if (id.startsWith('key:')) read(false);
    choose(id,Number(hit.dataset.direction));
    if (mode === 'play') read(false);
  });
  function keyboard(event) {
    if (!active || failed) return;
    const panelKey = panel.contains(event.target) || event.target === reader;
    if (event.code === 'F2' && !event.altKey && !event.ctrlKey && !event.metaKey) {
      event.stopImmediatePropagation();
      event.preventDefault();
      if (event.type === 'keydown' && !event.repeat) read(panel.hidden);
    } else if (event.code === 'Tab' || panelKey) {
      event.stopImmediatePropagation();
      if (event.code === 'Escape' && event.type === 'keydown' && !panel.hidden) {
        event.preventDefault();
        read(false);
      }
    }
  }
  addEventListener('keydown', keyboard, true);
  addEventListener('keyup', keyboard, true);
  canvas.addEventListener('focus', () => {
    if (!panel.hidden) read(false);
  });
  panel.addEventListener('focusout', event => {
    if (event.relatedTarget && !panel.contains(event.relatedTarget) && !panel.hidden) {
      panel.hidden = true;
      reader.setAttribute('aria-expanded','false');
    }
  });

  function makeButton(id, direction) {
    const button = document.createElement('button');
    button.type = 'button';
    button.dataset.action = id;
    button.dataset.direction = direction;
    return button;
  }
  function report(json) {
    if (failed || json === previous) return;
    previous = json;
    const state = JSON.parse(json);
    if ((state.lang === 'en') !== en) locale(state.lang === 'en');
    const changed = mode !== state.screen;
    mode = state.screen;
    for (const id of ['screen','lang','armour','part','bots','switches','buoys','shots','returns',
      'down','muted','touch','saved','focus','guard','motion','services','state','session','nightBest','night','kit','route','relay','postal','mailHeld','payload','hoist']) {
      const value = String(state[id]);
      if (document.body.dataset[id] !== value) document.body.dataset[id] = value;
    }
    if (changed) fitCanvas();
    show(heading, state.title);
    show(description,state.text);
    show(cue,state.cue);
    const labels = state.actions.map(row => row[0]).join(',');
    if (actionKeys !== labels || changed) {
      if (!panel.hidden && panel.contains(document.activeElement)) heading.focus({preventScroll:true});
      actions.replaceChildren(...state.actions.map(([id,,cycle]) => {
        const container = document.createElement('div');
        if (cycle) container.append(makeButton(id, -1));
        container.append(makeButton(id, 1));
        return container;
      }));
      actionKeys = labels;
      panel.scrollTop = 0;
    }
    state.actions.forEach(([,label,cycle],index) => {
      const row = actions.children[index];
      const next = row.lastElementChild;
      show(next,label);
      if (cycle) {
        const prev = row.firstElementChild;
        show(prev,'−');
        prev.setAttribute('aria-label', t('Predchádzajúca hodnota. ','Previous value. ') + label);
        next.setAttribute('aria-label', label + t('. Ďalšia hodnota.','. Next value.'));
      }
    });
  }

  const timer = setTimeout(()=> fail('timeout'),105000);
  function fail(reason) {
    if (failed) return;
    failed = true;
    clearTimeout(timer);
    release();
    cover.hidden = false;
    reader.hidden = panel.hidden = by('meter').hidden = progress.hidden = true;
    document.body.dataset.ready = 'error';
    show(status,t('Spustenie zlyhalo. Skontroluj pripojenie a podporu WebGL 2.',
      'Could not start. Check your connection and WebGL 2 support.'));
    retry.hidden = false;
    show(retry,t('Skúsiť znova','Try again'));
    retry.onclick = () => location.reload();
    if (document.activeElement === canvas) retry.focus({preventScroll:true});
    console.warn('Brezová',String(reason).slice(0,120));
  }
  canvas.addEventListener('webglcontextlost',event => {
    event.preventDefault();
    fail('WebGL context lost');
  });

  function ready() {
    if (failed || active) return;
    clearTimeout(timer);
    active = true;
    requestAnimationFrame(() => requestAnimationFrame(() => {
      if (failed) return;
      progress.value = 1;
      cover.hidden = true;
      reader.hidden = false;
      document.body.dataset.ready = 'true';
      if (!embedded) canvas.focus({preventScroll:true});
      fit();
    }));
  }

  window.brezova = {
    language: ['en','sk'].includes(requested) ? requested : '',
    still: matchMedia('(prefers-reduced-motion: reduce)').matches,
    touch: matchMedia('(pointer: coarse)').matches,
    capture, release, report, ready,
    bindGame: handler => { invoke = handler; },
    async resource(name) {
      const wasm = name === 'priehrada.wasm';
      if (!wasm && name !== 'priehrada.pck') throw new Error('Unknown resource');
      const result = await fetch(wasm ? 'engine.bin':'brezova.bin', { credentials: 'same-origin' });
      if (!result.ok || !result.body) throw new Error('Cannot read ' + name);
      return new Response(result.body.pipeThrough(new DecompressionStream('gzip')), {
        headers:{'Content-Type':wasm ? 'application/wasm':'application/octet-stream'}
      });
    }
  };

  async function boot() {
    if (!window.WebAssembly || !window.DecompressionStream ||
      !document.createElement('canvas').getContext('webgl2')) throw new Error('Browser unsupported');
    await new Promise((ok,no) => {
      const script = document.createElement('script');
      script.src = 'priehrada.js';
      script.onload = ok;
      script.onerror = () => no(new Error('Engine loader unavailable'));
      document.head.append(script);
    });
    const runner = new Engine({
      executable:'priehrada',
      args:[],
      canvas,
      canvasResizePolicy:0,
      focusCanvas:false,
      ensureCrossOriginIsolationHeaders:false,
      gdextensionLibs:[],
      persistentPaths:['/userfs'],
      fileSizes: __SIZES__,
      onProgress(loaded,total) {
        if (total <= 0 || !loaded || failed || active) return;
        progress.value = Math.max(progress.value,Math.min(.99,loaded/total));
        show(digits,Math.floor(progress.value*100) + ' %');
        by('meter').style.setProperty('--needle', String(progress.value*232-116)+'deg');
        if (progress.value > .97) show(status,t('Spúšťam hliadku…','Starting patrol…'));
      },
      onExit(code) { fail('Engine exited with ' + code); }
    });
    await runner.startGame();
  }
  boot().catch(fail);
})();
