// DM Sans optical-size calibration.
// Figma lets each text layer use its own optical size, and the plugin API doesn't expose it, so this
// measures it: for every DM Sans text node, try several 'opsz' values at desktop width and keep the one
// that reproduces Figma's box (its width for auto-width text, its height = line count otherwise).
// Run in the browser on the prototype (desktop width, >=1280px) with:  await calibrateOpsz()
// and save the returned object as data/opsz.json, then re-run tools/render.rb.
async function calibrateOpsz(pages) {
  const app = document.getElementById('app');
  const list = pages || (await (await fetch('site.json')).json()).pages;
  const out = {};
  const CANDS = [40, 32, 28, 24, 18, 14];
  for (const slug of list) {
    const before = app.firstElementChild;
    location.hash = '#' + slug;
    for (let i = 0; i < 100 && app.firstElementChild === before; i++) await new Promise(r => setTimeout(r, 50));
    await new Promise(r => setTimeout(r, 200));
    await document.fonts.ready;
    const u = parseFloat(getComputedStyle(document.documentElement).getPropertyValue('--u'));
    for (const el of app.querySelectorAll('.t[data-id]')) {
      const spans = [...el.querySelectorAll('span')].filter(s => /DM Sans/.test(getComputedStyle(s).fontFamily));
      if (!spans.length) continue;
      const ar = el.dataset.ar, st = el.style;
      const fw = parseFloat(st.getPropertyValue('--w')), fh = parseFloat(st.getPropertyValue('--h'));
      const fs = parseFloat(st.getPropertyValue('--fs')), lh = parseFloat(st.lineHeight) || 1.3;
      const cur = parseFloat(spans[0].style.getPropertyValue('--op'));
      const keep = { w: st.width, h: st.height, ws: st.whiteSpace };
      const score = op => {
        spans.forEach(s => s.style.setProperty('--op', op));
        if (ar === 'WIDTH_AND_HEIGHT') {
          st.width = 'max-content';
          const w = el.getBoundingClientRect().width / u;
          st.width = keep.w;
          return Math.abs(w - fw) / fw * 20; // ~5% width error counts like one line
        }
        if (ar !== 'HEIGHT') return null;
        st.height = 'auto';
        const h = el.getBoundingClientRect().height / u;
        st.height = keep.h;
        return Math.abs(h - fh) / (fs * lh);
      };
      const s0 = score(cur);
      if (s0 === null || s0 < 0.5) { spans.forEach(s => s.style.setProperty('--op', cur)); continue; }
      let best = cur, bs = s0;
      for (const op of CANDS) { const sc = score(op); if (sc < bs - 0.2) { bs = sc; best = op; } }
      spans.forEach(s => s.style.setProperty('--op', cur));
      if (best !== cur) out[el.dataset.id] = best;
    }
  }
  return out;
}
