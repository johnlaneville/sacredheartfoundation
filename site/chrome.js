/* Shared site chrome (see chrome.css). Builds the headers, menus and page switcher from site.json and
   exposes window.Chrome:
     Chrome.ready          promise resolving to site.json
     Chrome.link(slug)     URL of a page (home is index.html, every other page lives in app.html#slug)
     Chrome.setCurrent(s)  marks the current page in the nav, menu and switcher */
(function(){
  const inApp = !!document.getElementById('app');
  const DONATE = 'https://support.givesacredheart.org/campaign/696694/donate';
  const link = s => s === 'home' ? 'index.html' : (inApp ? '#' : 'app.html?v=3#') + s;
  // top-level nav as drawn in Figma: label, page, dropdown group, x position on the 2240 artboard
  // Hospitals now lives in the About dropdown; the remaining items keep their Figma spacing, anchored to the right
  // (everything shifts 158 units left so the icons end on the original right margin (where Donate used to end) to make room for the social icons after Donate)
  const NAV = [['Home','home',null,1067.7],['About','who-we-are','About',1150.9],['Impact','community-impact','Impact',1236.2],
    ['Giving','ways-to-give','Giving',1328.6],
    ['Share Your Story','share-your-story',null,1414.8],['Contact','contact',null,1583.1]];
  const SOCIAL = [['Facebook','https://www.facebook.com/AscensionSacredHeartFoundation/','<path fill="currentColor" d="M13.5 21v-7.6h2.6l.4-3h-3V8.5c0-.9.3-1.5 1.5-1.5h1.6V4.3c-.3 0-1.2-.1-2.3-.1-2.3 0-3.9 1.4-3.9 4v2.2H7.8v3h2.6V21h3.1z"/>'],
    ['Instagram','https://www.instagram.com/GiveSacredHeart/','<rect x="3.5" y="3.5" width="17" height="17" rx="5" fill="none" stroke="currentColor" stroke-width="1.8"/><circle cx="12" cy="12" r="4" fill="none" stroke="currentColor" stroke-width="1.8"/><circle cx="17.2" cy="6.8" r="1.2" fill="currentColor"/>'],
    ['YouTube','https://www.youtube.com/@givesacredheart','<path fill="currentColor" d="M21.6 7.2a2.5 2.5 0 0 0-1.8-1.8C18.3 5 12 5 12 5s-6.3 0-7.8.4A2.5 2.5 0 0 0 2.4 7.2C2 8.8 2 12 2 12s0 3.2.4 4.8a2.5 2.5 0 0 0 1.8 1.8C5.7 19 12 19 12 19s6.3 0 7.8-.4a2.5 2.5 0 0 0 1.8-1.8c.4-1.6.4-4.8.4-4.8s0-3.2-.4-4.8zM10 15.1V8.9l5.2 3.1L10 15.1z"/>']];
  const social = cls => '<span class="soc ' + cls + '">' + SOCIAL.map(([n, u, p]) => '<a href="' + u + '" target="_blank" rel="noopener" aria-label="Sacred Heart Foundation on ' + n + '"><svg viewBox="0 0 24 24" aria-hidden="true">' + p + '</svg></a>').join('') + '</span>';
  const GROUPS = [['Main',['home','share-your-story','contact','privacy-policy']],
    ['About','who-we-are our-priorities board-of-directors foundation-team change-makers change-makers-in-action'.split(' ')],
    ['Impact',['community-impact','story','annual-reports']],
    ['Giving','ways-to-give individual-giving corporate-giving planned-giving events fundraise childrens-miracle-network cmn-champion-nomination in-kind-gifts shop-for-a-cause more-ways-to-give volunteer'.split(' ')],
    ['Events',['bay-gala','charity-golf-classic','heart-to-heart','radiothon','vintage-and-vine','vintage-and-vine-sip','vintage-and-vine-savor','vintage-and-vine-support','vintage-and-vine-stay']],
    ['Hospitals','sacred-heart-pensacola sacred-heart-bay emerald-coast sacred-heart-gulf studer-family-childrens-hospital cancer-center'.split(' ')]];
  const section = s => { const g = GROUPS.find(([, l]) => l.includes(s)); if (!g) return s; return g[0] === 'Events' ? 'Giving' : g[0] === 'Hospitals' ? 'About' : g[0] === 'Main' ? s : g[0]; };
  const logo = 'img/logo.svg';
  // the small two-leaf heart from the design, in white, before the Donate label
  const heart = '<svg class="dh-heart" viewBox="0 0 29 24" aria-hidden="true"><path fill="currentColor" d="M0.824788 0C-0.900305 5.37782 0.0986352 11.8287 3.66024 16.6355L3.65256 16.6392C6.31896 20.2726 10.2661 22.9533 14.4987 24.0013C15.8102 19.9199 15.5515 15.221 13.7944 11.0907L13.7867 11.0945C11.4814 5.60121 6.4022 1.38179 0.824788 0Z"/><path fill="currentColor" d="M28.1756 0C29.9007 5.37782 28.9017 11.8287 25.3401 16.6355L25.3478 16.6392C22.6814 20.2726 18.7343 22.9533 14.5016 24.0013C13.1902 19.9199 13.4489 15.221 15.206 11.0907L15.2137 11.0945C17.5176 5.60121 22.5982 1.38179 28.1756 0Z"/></svg>';
  const burger = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M4 7h16M4 12h16M4 17h16"/></svg>';

  document.body.insertAdjacentHTML('afterbegin',
    '<header id="dh"><div class="in"><a class="logo" href="' + link('home') + '" aria-label="Sacred Heart Foundation home"><img src="' + logo + '" alt="Sacred Heart Foundation"></a>' +
    NAV.map(([t, s, g, x]) => '<a class="nl" style="--x:' + x + '" href="' + link(s) + '" data-s="' + s + '"' + (g ? ' data-menu="' + g + '" aria-haspopup="true"' : '') + '>' + t + '</a>').join('') +
    '<a class="don" href="' + DONATE + '" target="_blank" rel="noopener">' + heart + 'Donate</a>' + social('soc-d') + '</div></header>' +
    '<header id="mh"><a class="logo" href="' + link('home') + '"><img src="' + logo + '" alt="Sacred Heart Foundation"></a>' +
    '<a class="don" href="' + DONATE + '" target="_blank" rel="noopener">' + heart + 'Donate</a>' + social('soc-m') +
    '<button id="mt" aria-expanded="false" aria-controls="mm" aria-label="Open menu">' + burger + '</button></header>' +
    '<nav id="mm" aria-label="Main"></nav>');
  document.body.insertAdjacentHTML('beforeend', '<div id="dd" role="menu"></div><div id="mega" role="region" aria-label="Section menu"></div>' +
    '<div id="bar"><div id="list" role="navigation" aria-label="All pages"></div><button id="tog" aria-expanded="false" aria-controls="list">All pages ▴</button></div>');
  const $ = id => document.getElementById(id);
  const dh = $('dh'), mm = $('mm'), mt = $('mt'), dd = $('dd'), mega = $('mega'), list = $('list'), tog = $('tog');
  let SITE = null, cur = '', hideT = null, openG = '';

  // header turns solid once the page has scrolled
  const onScroll = () => { dh.classList.toggle('solid', scrollY > 40); dd.style.display = 'none'; hideMega(); };
  addEventListener('scroll', onScroll, {passive: true}); onScroll();

  // small-screen menu
  function setMenu(o){ mm.classList.toggle('open', o); mt.setAttribute('aria-expanded', o); mt.setAttribute('aria-label', o ? 'Close menu' : 'Open menu'); document.body.style.overflow = o ? 'hidden' : ''; }
  mt.addEventListener('click', () => setMenu(!mm.classList.contains('open')));
  mm.addEventListener('click', e => { if (e.target.closest('a')) setMenu(false); });

  // desktop megamenu: a full-width panel under the header.
  //   Impact + Hospitals: intro on the left, photo cards with a white label (flypensacola.com style)
  //   About + Giving: intro, link columns and one featured card
  const AR = '<svg class="mg-ar" viewBox="0 0 24 24" aria-hidden="true"><path d="M7 17L17 7M9 7h8v8" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>';
  const MEGA = {
    About: {eb: 'About', h: 'Rooted in Faith, Driven by Care', p: 'Who we are, what we’re building and the people who lead the work.', all: ['About Us', 'who-we-are'],
      cols: [['Who We Are', ['who-we-are', 'our-priorities', 'change-makers', 'change-makers-in-action']], ['Leadership', ['board-of-directors', 'foundation-team']],
        ['Our Hospitals', ['sacred-heart-pensacola', 'sacred-heart-bay', 'emerald-coast', 'sacred-heart-gulf', 'studer-family-childrens-hospital', 'cancer-center']]],
      feat: {eb: 'Share Your Story', h: 'Your Story Matters', p: 'Tell us how Sacred Heart has touched your life.', img: 'img/387-1972.jpg', btn: 'Share Your Story', s: 'share-your-story'}},
    Giving: {eb: 'Giving', h: 'Give Where Your Heart Leads', p: 'Every gift, every hour and every event helps patients and families across our region.', all: ['All Ways to Give', 'ways-to-give'],
      cols: [['Ways to Give', ['individual-giving', 'corporate-giving', 'planned-giving', 'in-kind-gifts', 'more-ways-to-give']], ['Get Involved', ['fundraise', 'volunteer', 'shop-for-a-cause', 'childrens-miracle-network', 'events']]],
      feat: {eb: 'Upcoming Events', h: 'Join Us', p: 'Galas, golf, radiothons and more — every event supports local care.', img: 'img/289-438.jpg', btn: 'See Events', s: 'events'}},
    Impact: {eb: 'Impact', h: 'Generosity You Can See', p: 'Stories, priorities and reports from the people and places your gifts reach.', all: ['Explore Impact', 'community-impact'],
      cards: [['community-impact', 'img/289-2512.jpg'], ['story', 'img/289-2699.jpg'], ['annual-reports', 'img/276-267.png', 'contain']]},
    Hospitals: {eb: 'Our Hospitals', h: 'Care Close to Home', p: 'Six hospitals and centers across Northwest Florida, each supported by your generosity.',
      cards: [['sacred-heart-pensacola', 'img/264-618.jpg'], ['sacred-heart-bay', 'img/81-1367.jpg'], ['emerald-coast', 'img/81-1507.jpg'],
        ['sacred-heart-gulf', 'img/81-1654.jpg'], ['studer-family-childrens-hospital', 'img/81-1216.jpg'], ['cancer-center', 'img/81-1068.jpg']]}
  };
  const title = (g, s) => { const m = SITE && SITE.menu[g] && SITE.menu[g].find(x => x[1] === s); return m ? m[0] : (SITE && SITE.titles[s]) || s; };
  const mlink = (g, s) => '<a href="' + link(s) + '"' + (s === cur ? ' class="on" aria-current="page"' : '') + '>' + nw(title(g, s)) + '</a>';
  const nw = t => String(t).replace(/ (\S+)$/, "\u00a0$1");  // no widows: keep the last two words together
  function megaHTML(g){
    const m = MEGA[g];
    const intro = '<div class="mg-intro"><div class="mg-eb">' + m.eb + '</div><div class="mg-h">' + nw(m.h) + '</div><p class="mg-p">' + nw(m.p) + '</p>' +
      (m.all ? '<a class="mg-all" href="' + link(m.all[1]) + '">' + m.all[0] + AR + '</a>' : '') + '</div>';
    if (m.cards) return '<div class="mg-in mg-a mg-n' + m.cards.length + '">' + intro + '<div class="mg-cards">' + m.cards.map(([s, img, fit]) =>
      '<a class="mg-card' + (fit ? ' fit' : '') + (s === cur ? ' on' : '') + '" href="' + link(s) + '" style="background-image:url(\'' + img + '\')"><span class="mg-pill">' + nw(title(g, s)) + AR + '</span></a>').join('') + '</div></div>';
    const f = m.feat;
    return '<div class="mg-in mg-c mg-c' + m.cols.length + '">' + intro + m.cols.map(([h, ss]) => '<div class="mg-col"><div class="mg-ch">' + h + '</div>' + ss.map(s => mlink(g, s)).join('') + '</div>').join('') +
      '<a class="mg-feat" href="' + link(f.s) + '"><span class="mg-fimg" style="background-image:url(\'' + f.img + '\')"></span><span class="mg-fb"><span class="mg-eb">' + f.eb + '</span><span class="mg-fh">' + nw(f.h) + '</span><span class="mg-fp">' + nw(f.p) + '</span><span class="mg-btn">' + f.btn + '</span></span></a></div>';
  }
  function openMenu(el){
    const g = el.dataset.menu; if (!SITE || !MEGA[g]) return; clearTimeout(hideT);
    if (openG !== g){ mega.innerHTML = megaHTML(g); openG = g; }
    dh.querySelectorAll('[data-menu]').forEach(a => a.classList.toggle('mg-open', a === el));
    el.setAttribute('aria-expanded', 'true');
    const k = mega.getBoundingClientRect().width / (mega.offsetWidth || 1) || 1;
    mega.style.top = (dh.getBoundingClientRect().bottom / k) + 'px';
    dh.classList.add('mg'); mega.classList.add('open');
  }
  function hideMega(){ clearTimeout(hideT); mega.classList.remove('open'); dh.classList.remove('mg'); openG = '';
    dh.querySelectorAll('[data-menu]').forEach(a => { a.classList.remove('mg-open'); a.setAttribute('aria-expanded', 'false'); }); }
  const closeMenu = () => { clearTimeout(hideT); hideT = setTimeout(hideMega, 180); };
  dh.addEventListener('mouseover', e => { const m = e.target.closest('[data-menu]'); if (m) openMenu(m); else if (e.target.closest('a')) closeMenu(); });
  dh.addEventListener('mouseout', e => { if (e.target.closest('[data-menu]')) closeMenu(); });
  dh.addEventListener('focusin', e => { const m = e.target.closest('[data-menu]'); if (m) openMenu(m); else closeMenu(); });
  mega.addEventListener('mouseover', () => clearTimeout(hideT)); mega.addEventListener('mouseleave', closeMenu);
  mega.addEventListener('focusout', e => { if (!mega.contains(e.relatedTarget) && !(e.relatedTarget && e.relatedTarget.closest && e.relatedTarget.closest('[data-menu]'))) closeMenu(); });
  mega.addEventListener('click', e => { if (e.target.closest('a')) hideMega(); });

  // prototype page switcher
  tog.addEventListener('click', () => { const o = list.classList.toggle('open'); tog.setAttribute('aria-expanded', o); tog.textContent = o ? 'Close ▾' : 'All pages ▴'; });
  list.addEventListener('click', () => { list.classList.remove('open'); tog.textContent = 'All pages ▴'; tog.setAttribute('aria-expanded', 'false'); });
  addEventListener('keydown', e => { if (e.key === 'Escape'){ dd.style.display = 'none'; hideMega(); list.classList.remove('open'); setMenu(false); } });

  function setCurrent(s){
    cur = s; const sec = section(s);
    dh.querySelectorAll('.nl').forEach(a => { const on = a.dataset.s === sec || a.dataset.menu === sec; a.classList.toggle('on', on); on ? a.setAttribute('aria-current', 'page') : a.removeAttribute('aria-current'); });
    [mm, list].forEach(c => c.querySelectorAll('a').forEach(a => a.classList.toggle('on', a.dataset.s === s)));
    setMenu(false); dd.style.display = 'none'; hideMega();
  }
  const ready = fetch('site.json', {cache: 'no-cache'}).then(r => r.json()).then(j => {
    SITE = j;
    list.innerHTML = GROUPS.map(([g, s]) => '<h4>' + g + '</h4>' + s.map(x => '<a href="' + link(x) + '" data-s="' + x + '">' + (SITE.titles[x] || x) + '</a>').join('')).join('');
    const grp = k => '<details><summary>' + k + '</summary>' + SITE.menu[k].map(([t, s]) => '<a href="' + link(s) + '" data-s="' + s + '">' + t + '</a>').join('') + '</details>';
    mm.innerHTML = '<a href="' + link('home') + '" data-s="home">Home</a>' + ['About','Impact','Giving'].map(grp).join('') +
      '<a href="' + link('share-your-story') + '" data-s="share-your-story">Share Your Story</a><a href="' + link('contact') + '" data-s="contact">Contact</a>' + social('soc-mm');
    if (cur) setCurrent(cur);
    return j;
  });
  // pages whose Figma header sits on a navy bar get a solid header from the top (only home floats over its hero)
  const setBand = b => dh.classList.toggle('band', !!b);
  window.Chrome = {ready, link, setCurrent, setBand};
})();
