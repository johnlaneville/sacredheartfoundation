/* Site-wide motion for the Figma pages (see motion-site.css). app.html calls SiteMotion.init(root)
   each time it shows a page. Does nothing for "reduce motion" visitors or ?shot captures. */
(function(){
  const off = matchMedia('(prefers-reduced-motion: reduce)').matches || document.documentElement.classList.contains('shot');
  const desk = matchMedia('(min-width:1280px)');
  const V = (e, k) => parseFloat(e.style.getPropertyValue('--' + k)) || 0;
  let io = null, cleanup = [];

  // ---------- which elements get which effect ----------
  // a card is one of a set: a clickable panel in a grid with at least one sibling panel of about the same
  // width, and no section-size headline. A lone text panel that happens to hold a button is not a card.
  const isCard = e => {
    if (e.matches('.story')) return false;   // story cards carry the home page's own hover
    if (!e.matches('.rg>.c') || !(e.matches('a') || e.querySelector('a'))) return false;
    const w = V(e, 'w');
    if (![...e.parentElement.children].some(s => s !== e && s.matches('.c') && Math.abs(V(s, 'w') - w) <= w * 0.15)) return false;
    return ![...e.querySelectorAll('.t')].some(t => V(t, 'fs') >= 48);
  };
  const isHeadline = t => V(t, 'fs') >= 40 && !t.closest('.frz,.ig,.btn,.pill') && !t.querySelector('[style*="text-decoration"]') && t.textContent.trim().length < 140;
  const NUM = /^(\D{0,14}?)(\d{1,3}(?:,\d{3})+|\d+(?:\.\d+)?)(\D{0,16})$/;
  const isStat = t => V(t, 'fs') >= 28 && NUM.test(t.textContent.trim()) && !/^(19|20)\d\d$/.test(t.textContent.trim().match(/\d[\d,.]*/)[0]);
  const photo = e => /\.(jpe?g|webp)['"]?\)/i.test(e.style.backgroundImage || '') && V(e, 'w') >= 300 && V(e, 'h') >= 200;
  // Vintage & Vine botanical drawings (PNG vines, leaves, honeysuckle behind a section)
  const isArt = e => e.matches('.dec') && /\/vv-(grapevine|leafbranch|leafbacking|vine-lines|honeysuckle)\.png/.test(e.style.backgroundImage || '');
  const isLeaf = e => e.matches('.dec') && !(V(e, 'h') < 40 && V(e, 'w') > V(e, 'h') * 4);
  const isDraw = e => (e.matches('.dec') && V(e, 'h') < 40 && V(e, 'w') > V(e, 'h') * 4) ||                  // underlines, squiggles
    (e.matches('.fx') && !e.matches('.bgl') && V(e, 'h') <= 8 && V(e, 'w') >= 20 && V(e, 'w') <= 400);       // eyebrow accent bars
  const isIcon = e => e.matches('.sv') && !e.matches('.dec') && V(e, 'w') <= 90 && V(e, 'h') <= 90 &&
    e.querySelector('svg [stroke]:not([stroke="none"])') && !e.closest('.frz');

// big line art (an outline drawn with a stroke, e.g. the trefoil flower behind a photo): traces itself in like the
// homepage flower instead of fading in
const isTrace = e => e.matches('.sv') && !e.matches('.dec') && !e.closest('.frz,.fh') && Math.max(V(e, 'w'), V(e, 'h')) >= 110 && Math.min(V(e, 'w'), V(e, 'h')) >= 50 && (() => {
  const ps = [...e.querySelectorAll('svg :is(path,circle,ellipse,line,polyline)')];
  return ps.length > 0 && ps.length <= 4 && ps.every(p => (p.closest('[stroke]') || {}).getAttribute && (p.closest('[stroke]').getAttribute('stroke') || 'none') !== 'none' &&
    ((p.getAttribute('fill') || (p.closest('[fill]') || { getAttribute: () => 'none' }).getAttribute('fill')) === 'none'));
})();
  // headline: wrap each word in a mask so it can rise; spaces and line breaks stay as they were
  // Trust bar icons (the icon above a stat number) keep moving after they draw in, with the home page trust bar's
  // loops: hearts beat, a heartbeat line carries a travelling pulse, a map pin hops (and its base squashes), the
  // calendar tears off its page. Icons are recognised by the start of each stroked path.
  // b0/b1 = beat that path, e1 = pulse along that path, pin/pinbase = the Who We Are pin's pieces, cal = calendar
  const IDLE = {
    'M18.4375 28.43|M1.4375 14.437': 'b0 e1', 'M22.995 38.708|M4.79065 24.14': 'b0 e1',
    'M6.70688 21.46|M22.995 33.342': 'b1',
    // Vintage & Vine trust bar: the house's heart beats, the dish cover tips open, a blanket is pulled over the hospital bed
    'M6.70679 21.46|M22.9951 33.34': 'b1',
    'M21 5.60156V3.|M7.875 19.6016|M4.375 19.6016|M17.765 24.488|M13.4248 30.99|M8 25.5703L14.': 'dome',
    'M3.5 7V35|M3.5 14H35C35.|M3.5 29.75H38.|M10.5 14V29.75': 'bed',
    'M13.4375 34.43': 'pin', 'M11.4375 5.937': 'pin', 'M13.4375 3.437': 'pinbase',
    'M1.4375 13.535': 'cal',
    // Change Makers trust bar (its stats are words, not counted numbers, so these two are matched on shape alone)
    'M12.6004 15.4C|M4.90039 26.6C|M22.4004 15.4C|M24.5 19.6C27.': 'wave', 'M3.5 12.6L16.8|M9.09961 15.4V|M30.0996 12.6V': 'tassel'
  };
  // the home page's calendar, whose top page tears off (two sheets so the page underneath can show)
  const CAL = '<path pathLength="1" d="M6 5.6h12a1.5 1.5 0 0 1 1.5 1.5v11.4A1.5 1.5 0 0 1 18 20H6a1.5 1.5 0 0 1-1.5-1.5V7.1A1.5 1.5 0 0 1 6 5.6z"/><path pathLength="1" d="M4.5 10h15"/><path pathLength="1" d="M8.4 3.6v4"/><path pathLength="1" d="M15.6 3.6v4"/><path class="ib-backtick" pathLength="1" d="M9.2 14.8l2 2 3.8-4"/><g class="ib-sheet"><path class="ib-sheetfill" pathLength="1" d="M4.5 10h15v8.5a1.5 1.5 0 0 1-1.5 1.5H6a1.5 1.5 0 0 1-1.5-1.5z"/><path pathLength="1" d="M9.2 14.8l2 2 3.8-4"/></g>';
  const statCard = e => { for (let p = e.parentElement, i = 0; p && i < 4; p = p.parentElement, i++) if (p.querySelector('[data-count]')) return p; return null; };
  function idleIcons(root){
    root.querySelectorAll('[data-ink]').forEach(e => {
      const sv = e.querySelector('svg'); if (!sv) return;
      const ps = [...sv.querySelectorAll('path,circle,ellipse,line,polyline')].filter(p => p.getAttribute('stroke') && p.getAttribute('stroke') !== 'none');
      const t = IDLE[ps.map(p => (p.getAttribute('d') || p.tagName).slice(0, 14)).join('|')]; if (!t) return;
      const card = statCard(e); if (!card && t !== 'wave' && t !== 'tassel') return;
      const NS = 'http://www.w3.org/2000/svg', wrap = (els, cls) => { const g = document.createElementNS(NS, 'g'); g.setAttribute('class', cls); els[0].before(g); els.forEach(x => g.appendChild(x)); return g; };
      e.dataset.idle = '';
      if (t === 'pin' || t === 'pinbase') { sv.classList.add(t === 'pin' ? 'ib-pin' : 'ib-pinbase'); return; }
      // people: the front figure bobs up, then the one behind it (a wave)
      if (t === 'wave') { wrap(ps.slice(0, 2), 'ib-wave1'); wrap(ps.slice(2), 'ib-wave2'); return; }
      // graduation cap: the tassel swings from where it hangs off the board
      if (t === 'tassel') { ps[2].classList.add('ib-tassel'); return; }
      // serving platter: the cover (knob + dome) lifts on its left edge, the tray and hand stay put
      if (t === 'dome') { wrap(ps.slice(0, 2), 'ib-dome'); return; }
      // hospital bed: the line beside the pillow is the blanket's edge; it slides to the foot, then back up over the bed
      if (t === 'bed') { wrap([ps[3]], 'ib-hem'); return; }
      if (t === 'cal') {
        const p = ps[0], vb = sv.viewBox.baseVal, k = 24 / Math.max(vb.width, vb.height);
        const g = document.createElementNS(NS, 'g');
        g.setAttribute('fill', 'none'); g.setAttribute('stroke', p.getAttribute('stroke')); g.setAttribute('stroke-width', ((+p.getAttribute('stroke-width') || 1.5) * k).toFixed(2));
        g.setAttribute('stroke-linecap', 'round'); g.setAttribute('stroke-linejoin', 'round'); g.innerHTML = CAL;
        let bg = ''; for (let q = e; q && !bg; q = q.parentElement) { const L = q.querySelector(':scope>.bgl'), c = getComputedStyle(L || q).backgroundColor; if (c && !/rgba\(0, 0, 0, 0\)|transparent/.test(c)) bg = c; else { const im = getComputedStyle(L || q).backgroundImage.match(/rgba?\([^)]*\)/); if (im) bg = im[0]; } }
        g.querySelector('.ib-sheetfill').setAttribute('fill', bg || '#fff');
        sv.setAttribute('viewBox', '0 0 24 24'); sv.setAttribute('preserveAspectRatio', 'xMidYMid meet'); sv.replaceChildren(g);
        return;
      }
      t.split(' ').forEach(k => {
        if (k[0] === 'b') wrap([ps[+k[1]]], 'ib-beat');
        else if (k[0] === 'e') ps[+k[1]].classList.add('ib-ecg');
      });
    });
  }
  // Vintage & Vine "1915" badge: the lettering (and its two dots) turns slowly and endlessly around the year; the year
  // and the two flowers stay still. No entrance. Pieces are told apart by their distance from the ring's centre.
  function badgeSpin(root){
    root.querySelectorAll('.sv svg').forEach(sv => {
      const first = sv.querySelector('path'); if (!first || !(first.getAttribute('d') || '').startsWith('M19.8556 102.011') || sv.querySelector('.badge-ring')) return;
      const ring = [...sv.querySelectorAll('path')].filter(p => { const b = p.getBBox(); return Math.hypot(b.x + b.width / 2 - 118.5, b.y + b.height / 2 - 124.25) > 90; });
      const g = document.createElementNS('http://www.w3.org/2000/svg', 'g'); g.setAttribute('class', 'badge-ring');
      first.before(g); ring.forEach(p => g.appendChild(p));
      sv.closest('.sv').classList.add('badge');
    });
  }
  function splitWords(t){
    let i = 0;
    const walk = n => {
      [...n.childNodes].forEach(c => {
        if (c.nodeType === 3){
          if (!c.textContent.trim()) return;
          const f = document.createDocumentFragment();
          c.textContent.split(/(\s+)/).forEach(p => {
            if (!p) return;
            if (/^\s+$/.test(p)) { f.appendChild(document.createTextNode(p)); return; }
            const w = document.createElement('span'); w.className = 'w';
            const s = document.createElement('i'); s.textContent = p; s.style.setProperty('--i', i++);
            w.appendChild(s); f.appendChild(w);
          });
          c.replaceWith(f);
        } else if (c.nodeType === 1) walk(c);
      });
    };
    walk(t);
  }
  // stat: count the number up from zero, keeping its prefix/suffix (Nearly 100, 40+ Years, $2.5M)
  function countUp(t){
    const tn = [...(function* w(n){ for (const c of n.childNodes){ if (c.nodeType === 3) yield c; else yield* w(c); } })(t)].find(n => /\d/.test(n.textContent));
    if (!tn) return;
    const m = tn.textContent.match(/(\d{1,3}(?:,\d{3})+|\d+(?:\.\d+)?)/); if (!m) return;
    const raw = m[1], end = parseFloat(raw.replace(/,/g, '')), dec = (raw.split('.')[1] || '').length, comma = raw.includes(',');
    const pre = tn.textContent.slice(0, m.index), post = tn.textContent.slice(m.index + raw.length);
    const fmt = v => { let s = v.toFixed(dec); if (comma) s = Number(s).toLocaleString('en-US', {minimumFractionDigits: dec}); return pre + s + post; };
    const t0 = performance.now(), dur = 1600;
    tn.textContent = fmt(0);
    const step = now => { const k = Math.min(1, (now - t0) / dur), e = 1 - Math.pow(1 - k, 3); tn.textContent = fmt(end * e); if (k < 1) requestAnimationFrame(step); else tn.textContent = pre + raw + post; };
    requestAnimationFrame(step);
  }
  // arrow links: the trailing » / › / → becomes its own span so it can slide on hover
  function arrows(root){
    root.querySelectorAll('a .t span, a.t span, a.btn span').forEach(sp => {
      const tn = [...sp.childNodes].reverse().find(n => n.nodeType === 3 && n.textContent.trim());
      if (!tn || !/[»›→]\s*$/.test(tn.textContent) || sp.querySelector('.la')) return;
      const m = tn.textContent.match(/^(.*?)([»›→])(\s*)$/s);
      const la = document.createElement('span'); la.className = 'la'; la.textContent = m[2];
      tn.textContent = m[1]; tn.after(la, document.createTextNode(m[3]));
    });
  }

  function timelines(root){
    root.querySelectorAll("[data-tl-dot]").forEach(d => delete d.dataset.tlDot);   // measure dots at full size
    const box = e => e.parentElement && e.parentElement.closest('.n,.pg');
    const cy = e => V(e, 'y') + V(e, 'h') / 2, cx = e => V(e, 'x') + V(e, 'w') / 2;
    const segs = [...root.querySelectorAll('.n.sv.fx')].filter(e => V(e, 'w') <= 30 && V(e, 'h') > V(e, 'w') * 6 && !e.closest('.fh,.frz'));
    const used = new Set();
    for (const s0 of segs) {
      if (used.has(s0)) continue;
      const P = box(s0);
      const line = segs.filter(s => box(s) === P && Math.abs(cx(s) - cx(s0)) <= 6).sort((a, b) => V(a, 'y') - V(b, 'y'));
      line.forEach(s => { used.add(s); io.unobserve(s); delete s.dataset.rv; s.classList.remove("in", "done"); });   // drop the fade-up offset before measuring
      const top = V(line[0], 'y'), bot = V(line[line.length - 1], 'y') + V(line[line.length - 1], 'h');
      // dots and cards are matched by where they sit on screen: they are not always siblings of the line
      const R = e => e.getBoundingClientRect(), lr = line.map(R), lx = lr[0].left + lr[0].width / 2;
      const ltop = Math.min(...lr.map(r => r.top)), lbot = Math.max(...lr.map(r => r.bottom));
      const mid = r => r.top + r.height / 2;
      const dots = [...root.querySelectorAll('.n.fx:not(.sv)')].filter(d => { const r = R(d);
        return r.width > 4 && r.width <= 60 && Math.abs(r.width - r.height) <= 3 && Math.abs(r.left + r.width / 2 - lx) <= 30 && mid(r) >= ltop - 30 && mid(r) <= lbot + 30; })
        .sort((a, b) => R(a).top - R(b).top);
      if (dots.length < 2) continue;
      const cards = dots.map(d => { const y = mid(R(d)), x = R(d).left; return [...root.querySelectorAll('.n.c')].filter(c => { const r = R(c); return r.left > x && r.top - 10 <= y && r.bottom + 10 >= y && r.width < innerWidth * .8; }).sort((a, b) => R(a).width * R(a).height - R(b).width * R(b).height)[0]; });
      const steps = dots.map((d, i) => {
        const units = cards[i] ? [...cards[i].querySelectorAll('[data-rv]'), ...(cards[i].matches('[data-rv]') ? [cards[i]] : [])] : [];
        units.forEach(u => io.unobserve(u));
        d.dataset.tlDot = '';
        return {d, units, on: false};
      });
      line.forEach(s => { io.unobserve(s); delete s.dataset.rv; s.dataset.tlLine = ''; s.style.setProperty('--tp', 0); s._p = 0; });
      void root.offsetHeight;
      // once the top of the line reaches a point 72% down the screen, the whole timeline plays through on its own
      // at a steady pace (it never stalls half-drawn when scrolling stops): the tip runs down the line and each
      // dot pops, and its card reveals, as the tip reaches it
      const pageY = e => { const r = e.getBoundingClientRect(); return {top: r.top + scrollY, h: r.height}; };
      let raf = 0, started = false, play = 0;
      const show = st => { if (st.on) return; st.on = true;
        st.d.classList.add('in'); st.units.forEach((u, i) => { u.style.setProperty('--d', Math.min(i, 8)); u.classList.add('in'); }); };
      const run = () => {
        const L = line.map(pageY), T0 = Math.min(...L.map(l => l.top)), T1 = Math.max(...L.map(l => l.top + l.h));
        const D = steps.map(st => { const r = st.d.getBoundingClientRect(); return r.top + scrollY + r.height / 2; });
        const dur = 625 * Math.max(1, steps.length - 1) /* 0.625s from one dot to the next (Who We Are: 1.25s in all) */, t0 = performance.now();
        const frame = now => {
          const k = Math.min(1, (now - t0) / dur), tip = T0 + (T1 - T0) * k;
          line.forEach((s, i) => { const p = Math.min(1, Math.max(0, (tip - L[i].top) / L[i].h)); s.style.setProperty('--tp', p.toFixed(4)); });
          steps.forEach((st, i) => { if (tip >= D[i] - 2) show(st); });
          if (k < 1) play = requestAnimationFrame(frame); else steps.forEach(show);
        };
        play = requestAnimationFrame(frame);
      };
      const tick = () => {
        raf = 0; if (started) return;
        if (line[0].getBoundingClientRect().top > innerHeight * .72) return;
        started = true; run();
      };
      const on = () => { if (!raf) raf = requestAnimationFrame(tick); };
      addEventListener('scroll', on, {passive: true}); addEventListener('resize', on); requestAnimationFrame(tick);
      cleanup.push(() => cancelAnimationFrame(play));
      cleanup.push(() => { removeEventListener('scroll', on); removeEventListener('resize', on); cancelAnimationFrame(raf); });
    }
  }

  function init(root){
    cleanup.forEach(f => f()); cleanup = []; if (io) io.disconnect();
    if (off || !root) return;
    document.documentElement.classList.add('sm');
    arrows(root);
    root.querySelectorAll('.sv').forEach(e => { if (isTrace(e)) { e.dataset.trace = ''; e.querySelectorAll('svg :is(path,circle,ellipse,line,polyline)').forEach(p => p.setAttribute('pathLength', '1')); } });

    // groups that reveal as one unit: cards in a grid, buttons, pills, images, texts, icon groups
    const cand = [...root.querySelectorAll('.rg>*, .t, .im, .img:not(.bgl), a.btn, .pill, .ig, .sv:not(.dec)')]
      .filter(e => !e.matches('.fh,.bgl,[data-trace]') && !e.closest('.frz,.fh,.shy'));   // Share Your Story runs its own scroll animation (below)
    badgeSpin(root);
    const set = new Set(cand);
    let units = cand.filter(e => { for (let p = e.parentElement; p && p !== root; p = p.parentElement) if (set.has(p)) return false; return true; });
    // text appears in place, with no entrance animation (headlines included)
    const firstH = null;
    units = units.filter(e => !e.matches('.t') || e === firstH);
    // no entrance animation on anything that carries text (text blocks, text columns, cards)
    units.forEach(e => { if (e.textContent.trim() && isCard(e)) { e.dataset.card = ''; e.classList.add('done'); } });   // clickable text cards keep their hover lift
    units = units.filter(e => !e.matches('.t') && !e.querySelector('.t') && !e.textContent.trim());
    // photos appear in place too (no fade-up): a frame holding no text whose picture is a photo. Logos keep theirs.
    const isPhoto = e => !e.matches('.t,a.btn,.pill') && !e.querySelector('.t') && !e.closest('.spons,.spon,.lw,.daf')
      && (photo(e) || e.matches('.ph,.cimg,.cfr') || [...e.querySelectorAll('.img,.im')].some(photo));
    units = units.filter(e => !isPhoto(e));
    // buttons and pills appear in place too
    units = units.filter(e => !e.matches('a.btn, .btn, .pill, .pill-link'));
    units = units.filter(e => !e.matches('.badge'));   // already turning (badgeSpin)
    // the logo in the Vintage & Vine page heroes is simply there
    if (/^vintage-and-vine/.test(document.getElementById('app')?.dataset.slug || ''))
      units = units.filter(e => ![e, ...e.querySelectorAll('.img')].some(k => /\/vv-logo\./.test(k.style.backgroundImage || '')));
    units = units.filter(e => !isArt(e) && ![...e.querySelectorAll('.img')].some(isArt));   // drawings only move on hover (below); rising in would show their cut edge
    units.forEach(e => {
      if (e.matches('.t') && isHeadline(e)) { splitWords(e); e.dataset.rise = ''; }
      e.dataset.rv = '';
      if (isCard(e)) e.dataset.card = '';   // only clickable cards lift
      e.addEventListener('transitionend', function te(ev){ if (ev.propertyName === 'translate' && e.classList.contains('in')){ e.classList.add('done'); e.removeEventListener('transitionend', te); } });
    });
    // headlines inside a revealing card or panel rise with it
    if (firstH && firstH.closest('[data-rv]') && !firstH.querySelector('.w')) splitWords(firstH);
    root.querySelectorAll('.t').forEach(t => { if (!t.closest('.frz,.fh') && isStat(t)) t.dataset.count = ''; });
    root.querySelectorAll('.dec, .fx').forEach(e => { if (!e.closest('.fh') && isDraw(e)) e.dataset.draw = ''; });
    root.querySelectorAll('.sv').forEach(e => {
      if (!isIcon(e)) return;
      e.dataset.ink = '';
      e.querySelectorAll('path,circle,line,polyline,rect,ellipse').forEach(p => p.setAttribute('pathLength', '1'));
    });
    idleIcons(root);
    // contact cards (logo + email / phone pill buttons) appear as they are: no entrances on the logo, pills or icons
    new Set([...root.querySelectorAll('a.pill-link[href^="mailto:"], a.pill-link[href^="tel:"]')].map(a => a.parentElement)).forEach(c => [c, ...c.querySelectorAll('*')].filter(e => !e.matches('.img, .img *') || /logo/i.test(e.outerHTML + getComputedStyle(e).backgroundImage)).forEach(e => { ['rv','rise','draw','ink','trace'].forEach(k => delete e.dataset[k]); e.classList.remove('in'); }));
    // footers never animate: drop every reveal / draw / count / icon effect inside them
    root.querySelectorAll('.ftr, .ftr *').forEach(e => { ['rv','rise','draw','ink','trace','count','card'].forEach(k => delete e.dataset[k]); e.classList.remove('in','done'); });

    // make the browser style everything in its hidden state now; otherwise, on a fresh page load, things
    // already on screen can be revealed before they were ever drawn hidden and would simply appear
    void root.offsetHeight;

    // reveal when 12% visible; things arriving together are staggered left-to-right, top-to-bottom
    // two thresholds: drawn lines start fully clipped, so they only ever report a 0 intersection
    io = new IntersectionObserver(es => {
      const now = es.filter(x => x.isIntersecting && (x.intersectionRatio >= .12 || x.target.dataset.draw != null)).map(x => x.target)
        .sort((a, b) => { const ra = a.getBoundingClientRect(), rb = b.getBoundingClientRect(); return (ra.top - rb.top) || (ra.left - rb.left); });
      now.forEach((e, i) => {
        e.style.setProperty('--d', Math.min(i, 8)); io.unobserve(e);
        // two frames later, so the hidden state has been drawn and the change animates (matters on first load)
        requestAnimationFrame(() => requestAnimationFrame(() => {
          e.classList.add('in');
          if (e.dataset.count != null) countUp(e);
          e.querySelectorAll('[data-count]').forEach(countUp);
        }));
      });
    }, {threshold: [0, .12], rootMargin: '0px 0px -6% 0px'});
    // underlined headline words draw in on their own (text itself no longer animates in)
    root.querySelectorAll('.t .u, .t .ul').forEach(e => { if (!e.closest('.fh')) e.dataset.uw = ''; });
    root.querySelectorAll('[data-rv],[data-draw],[data-ink],[data-trace],[data-uw]').forEach(e => io.observe(e));
    root.querySelectorAll('[data-count]').forEach(e => { if (!e.closest('[data-rv]') || e.matches('[data-rv]')) io.observe(e); });

    // timelines (desktop): a dotted vertical line joining dots beside a column of cards draws downward with
    // the scroll; when its tip reaches a dot, the dot pops in and that card's text reveals
    if (desk.matches) timelines(root);

    // scroll-linked: photos drift in their frames, leaves drift at their own pace
    const pics = [...root.querySelectorAll('.im, .img')].filter(e => !e.closest('.frz,.fh') && !e.classList.contains('layer') && !e.classList.contains('nopx') && photo(e));
    pics.forEach(e => {
      e.dataset.px = '';
      // learn the photo's shape so it can always cover its box, with 10% spare height to drift in
      const m = getComputedStyle(e).backgroundImage.match(/url\(["']?([^"')]+)/); if (!m) return;
      const im = new Image(); im.onload = () => { e._ar = im.naturalWidth / im.naturalHeight; onScroll(); }; im.src = m[1];
    });
    const leaves = [...root.querySelectorAll('.dec')].filter(e => !e.closest('.fh,.pt-at') && isLeaf(e) && !isArt(e) && !e.querySelector(':scope>.img.dec[style*="/vv-leaf"]'));
    const rnd = (a, b) => a + Math.random() * (b - a);
    leaves.forEach(e => {
      e.dataset.leaf = '';
      const s = e.querySelector('svg'); if (!s) return;
      s.style.setProperty('--fd', rnd(4.5, 8).toFixed(2) + 's'); s.style.setProperty('--fdl', (-rnd(0, 6)).toFixed(2) + 's');
      s.style.setProperty('--fx', rnd(-8, 8).toFixed(1) + 'px'); s.style.setProperty('--fy', rnd(6, 16).toFixed(1) + 'px'); s.style.setProperty('--fr', rnd(-9, 9).toFixed(1) + 'deg');
      e._depth = Math.min(1.4, Math.sqrt(V(e, 'w') * V(e, 'h')) / 120); e._speed = rnd(.04, .12) * (Math.random() < .5 ? -1 : 1);
    });
    // leaves cut off by the edge of the box that clips them (a section edge, usually) must never move away
    // from that edge, or their flat cut shows: they only drift and dodge toward it, and they don't bob
    const clipBox = e => { for (let p = e.parentElement; p && p !== document.body; p = p.parentElement) { const o = getComputedStyle(p); if (o.overflow !== 'visible' || o.overflowX !== 'visible' || o.overflowY !== 'visible') return p; } return null; };
    // a leaf drawn cut off in the artwork has a long straight run of its outline lying on one side of its box
    const cutSides = e => {
      const ed = {t: false, b: false, l: false, r: false};
      e.querySelectorAll('svg path, svg polygon').forEach(p => {
        let bb, L; try { bb = p.getBBox(); L = p.getTotalLength(); } catch (_) { return; }
        if (!L || bb.width < 1 || bb.height < 1) return;
        const n = Math.min(400, Math.max(80, Math.round(L))), tol = .2;
        const on = {t: 0, b: 0, l: 0, r: 0};
        for (let i = 0; i < n; i++) { const q = p.getPointAtLength(L * i / n);
          if (q.y - bb.y <= tol) on.t++; if (bb.y + bb.height - q.y <= tol) on.b++;
          if (q.x - bb.x <= tol) on.l++; if (bb.x + bb.width - q.x <= tol) on.r++; }
        const run = k => on[k] / n * L;
        if (run('t') > bb.width * .3) ed.t = true; if (run('b') > bb.width * .3) ed.b = true;
        if (run('l') > bb.height * .3) ed.l = true; if (run('r') > bb.height * .3) ed.r = true;
      });
      return ed;
    };
    leaves.forEach(e => { e._cut = cutSides(e); });
    const findEdges = () => leaves.forEach(e => {
      e.style.setProperty('--ls', '0px'); const c = clipBox(e), k = e._cut;
      let cs = {t: false, b: false, l: false, r: false};
      if (c) { const r = e.getBoundingClientRect(), b = c.getBoundingClientRect(), t = 3;
        cs = {t: r.top <= b.top + t, b: r.bottom >= b.bottom - t, l: r.left <= b.left + t, r: r.right >= b.right - t}; }
      const ed = {t: k.t || cs.t, b: k.b || cs.b, l: k.l || cs.l, r: k.r || cs.r};
      // a cut that no clipping edge hides can't move at all along that axis (moving toward it would push the flat side into view too)
      e._lock = {x: (k.l && !cs.l) || (k.r && !cs.r), y: (k.t && !cs.t) || (k.b && !cs.b)};
      e._edge = (ed.t || ed.b || ed.l || ed.r) ? ed : null;
      if (e._edge) e.dataset.edge = ''; else delete e.dataset.edge;
    });
    findEdges();
    const toEdge = (e, x, y) => { const g = e._edge; if (!g) return [x, y];
      if (e._lock.x) x = 0; if (e._lock.y) y = 0;
      if (g.l && g.r) x = 0; else if (g.l) x = Math.min(0, x); else if (g.r) x = Math.max(0, x);
      if (g.t && g.b) y = 0; else if (g.t) y = Math.min(0, y); else if (g.b) y = Math.max(0, y);
      return [x, y]; };
    let raf = 0;
    const tick = () => {
      raf = 0; const vh = innerHeight;
      pics.forEach(e => { const r = e.getBoundingClientRect(); if (r.bottom < -100 || r.top > vh + 100) return;
        const p = (r.top + r.height / 2 - vh / 2) / (vh / 2 + r.height / 2); e.style.setProperty('--py', (Math.max(-1, Math.min(1, p)) * 40).toFixed(2));
        if (e._ar) e.style.setProperty('background-size', Math.ceil(Math.max(r.width, r.height * 1.1 * e._ar)) + 'px auto', 'important'); });
      if (desk.matches) leaves.forEach(e => { const r = e.getBoundingClientRect(); if (r.bottom < -200 || r.top > vh + 200) return;
        e.style.setProperty('--ls', toEdge(e, 0, (r.top + r.height / 2 - vh / 2) * e._speed)[1].toFixed(1) + 'px'); });
    };
    const onScroll = () => { if (!raf) raf = requestAnimationFrame(tick); };
    const onResize = () => { findEdges(); onScroll(); };
    addEventListener('scroll', onScroll, {passive: true}); addEventListener('resize', onResize); tick();
    cleanup.push(() => { removeEventListener('scroll', onScroll); removeEventListener('resize', onResize); cancelAnimationFrame(raf); });

    // headline petals turn with the scroll and open from 70% size, exactly as the home page's Share Your Story petal
    const pts = [...root.querySelectorAll('.pt-at>.pt')].map(e => ({e, sec: e.closest('.sec') || e.closest('.t')}));
    // the petal blooms in with the word it sits on: same delay as that word's rise
    pts.forEach(({e}) => { const i = e.parentElement.querySelector('.w>i'); e.style.setProperty('--pi', i ? i.style.getPropertyValue('--i') || 0 : 0); });
    if (pts.length) {
      const ease = t => 1 - Math.pow(1 - t, 3);
      const ptTick = () => pts.forEach(({e, sec}) => {
        const r = sec.getBoundingClientRect(), h = innerHeight;
        if (r.bottom < -200 || r.top > h + 200) return;
        const p = Math.min(1, Math.max(0, (h - r.top) / (h + r.height))), open = ease(Math.min(1, p / 0.45));
        e.style.setProperty('--spin', (p * 120 - 40).toFixed(1) + 'deg');
        e.style.setProperty('--psc', (0.7 + 0.3 * open).toFixed(3));
      });
      let praf = 0; const ptOn = () => { if (!praf) praf = requestAnimationFrame(() => { praf = 0; ptTick(); }); };
      addEventListener('scroll', ptOn, {passive: true}); addEventListener('resize', ptOn); ptTick();
      cleanup.push(() => { removeEventListener('scroll', ptOn); removeEventListener('resize', ptOn); cancelAnimationFrame(praf); });
    }

    // Share Your Story, as on the home page: the leaf photo opens out of a small tilted petal, the copy slides in
    // from the right and the pink petal behind the headline turns with the scroll
    const shys = [...root.querySelectorAll('.shy')].map(sec => ({sec, leaf: sec.querySelector('.shy-photo'), copy: sec.querySelector('.shy-copy'), petal: sec.querySelector('.shy-petal img')}));
    if (shys.length) {
      const ease = t => 1 - Math.pow(1 - t, 3);
      const shyTick = () => shys.forEach(({sec, leaf, copy, petal}) => {
        const r = sec.getBoundingClientRect(), h = innerHeight;
        const p = Math.min(1, Math.max(0, (h - r.top) / (h + r.height)));
        const open = ease(Math.min(1, p / 0.45));
        leaf && leaf.style.setProperty('--leaf-scale', (0.55 + 0.45 * open).toFixed(3));
        leaf && leaf.style.setProperty('--leaf-rot', (-14 * (1 - open)).toFixed(2) + 'deg');
        copy && copy.style.setProperty('--copy-x', (90 * (1 - open)).toFixed(1) + 'px');
        copy && copy.style.setProperty('--copy-o', (0.15 + 0.85 * open).toFixed(3));
      });
      let sraf = 0; const shyOn = () => { if (!sraf) sraf = requestAnimationFrame(() => { sraf = 0; shyTick(); }); };
      addEventListener('scroll', shyOn, {passive: true}); addEventListener('resize', shyOn); shyTick();
      cleanup.push(() => { removeEventListener('scroll', shyOn); removeEventListener('resize', shyOn); cancelAnimationFrame(sraf); });
    }

    // Vintage & Vine drawings do the same as the leaves (bob while the cursor is over their section, ease away from it)
    // but never grow. A drawing and its backing move as one piece. "vine-lines" is cut flat along its top and one side,
    // so it only ever moves out past those edges, never in, and doesn't tilt.
    const arts = [...new Set([...root.querySelectorAll('.img.dec')].filter(isArt).map(e => e.parentElement.closest('.dec') || e))];
    arts.forEach(e => {
      const cut = /vine-lines/.test(e.style.backgroundImage), flip = /scaleX\(-1\)/.test(e.style.transform), sec = e.closest('.sec');
      e.classList.add('art'); if (cut) e.classList.add('art-cut');
      e.style.setProperty('--fd', rnd(9, 12).toFixed(2) + 's');
      e.style.setProperty('--ax', (cut ? rnd(2.5, 4.5) : rnd(2.5, 4.5) * (Math.random() < .5 ? -1 : 1)).toFixed(1) + 'px');
      e.style.setProperty('--ay', (cut ? -rnd(4, 6) : rnd(4, 6)).toFixed(1) + 'px');
      e.style.setProperty('--ar', (cut ? 0 : rnd(.4, .7) * (Math.random() < .5 ? -1 : 1)).toFixed(2) + 'deg');
      const put = (x, y) => { e.style.setProperty('--lx', x.toFixed(1) + 'px'); e.style.setProperty('--ly', y.toFixed(1) + 'px'); };
      const leave = () => { sec.classList.remove('art-on'); put(0, 0); };
      const move = ev => {
        if (!desk.matches) return; sec.classList.add('art-on');
        const r = e.getBoundingClientRect(), dx = r.left + r.width / 2 - ev.clientX, dy = r.top + r.height / 2 - ev.clientY, dist = Math.hypot(dx, dy) || 1;
        const push = Math.max(0, 1 - dist / Math.max(420, r.width)) * 15;
        let x = dx / dist * push, y = dy / dist * push;
        if (cut) { y = Math.min(0, y); x = flip ? Math.min(0, x) : Math.max(0, x); }
        put(x, y);
      };
      sec.addEventListener('mousemove', move); sec.addEventListener('mouseleave', leave);
      cleanup.push(() => { sec.removeEventListener('mousemove', move); sec.removeEventListener('mouseleave', leave); });
    });
    // leaves bob while the cursor is over their section and move away from it; nearby ones grow a little
    const secs = new Set(leaves.map(e => e.closest('.sec') || e.parentElement));
    secs.forEach(sec => {
      const mine = leaves.filter(l => sec.contains(l));
      const enter = () => desk.matches && sec.classList.add('floating');
      const leave = () => { sec.classList.remove('floating'); mine.forEach(l => { l.style.setProperty('--lx', '0px'); l.style.setProperty('--ly', '0px'); l.style.setProperty('--lz', '1'); }); };
      const move = ev => {
        if (!desk.matches) return;
        mine.forEach(l => {
          const r = l.getBoundingClientRect(), cx = r.left + r.width / 2, cy = r.top + r.height / 2;
          const dx = cx - ev.clientX, dy = cy - ev.clientY, dist = Math.hypot(dx, dy) || 1;
          const push = Math.max(0, 1 - dist / 420) * 22 * l._depth;
          const [px, py] = toEdge(l, dx / dist * push, dy / dist * push);
          l.style.setProperty('--lx', px.toFixed(1) + 'px'); l.style.setProperty('--ly', py.toFixed(1) + 'px');
          const near = Math.max(0, 1 - dist / (120 + Math.max(r.width, r.height) / 2));
          l.style.setProperty('--lz', (1 + .3 * near * near).toFixed(3));
        });
      };
      sec.addEventListener('mouseenter', enter); sec.addEventListener('mouseleave', leave); sec.addEventListener('mousemove', move);
      cleanup.push(() => { sec.removeEventListener('mouseenter', enter); sec.removeEventListener('mouseleave', leave); sec.removeEventListener('mousemove', move); });
    });
  }
  window.SiteMotion = {init};
})();
