import json, re, html, os
P = json.load(open('data/site_pages.json'))
SV = json.load(open('data/site_svgs.json'))
AL = json.load(open('data/alias.json'))
IMGS = {f.rsplit('.', 1)[0]: f for f in os.listdir('site/img')}

SLUG = {
 '199:1113': 'home', '81:82': 'who-we-are', '81:242': 'board-of-directors', '81:396': 'foundation-team',
 '81:581': 'change-makers', '244:247': 'change-makers-in-action', '248:471': 'our-priorities',
 '81:761': 'annual-reports', '82:1985': 'community-impact', '82:2100': 'story',
 '81:920': 'ways-to-give', '82:61': 'individual-giving', '82:221': 'events', '82:553': 'corporate-giving',
 '82:721': 'planned-giving', '367:888': 'shop-for-a-cause', '82:984': 'in-kind-gifts', '82:1132': 'more-ways-to-give',
 '82:1599': 'childrens-miracle-network', '82:1755': 'cmn-champion-nomination', '82:1870': 'fundraise', '248:246': 'volunteer',
 '246:246': 'radiothon', '246:549': 'heart-to-heart', '246:893': 'charity-golf-classic', '338:557': 'bay-gala',
 '81:1810': 'sacred-heart-pensacola', '81:1365': 'sacred-heart-bay', '81:1505': 'emerald-coast', '81:1652': 'sacred-heart-gulf',
 '206:246': 'studer-family-childrens-hospital', '81:1066': 'cancer-center',
 '82:1289': 'contact', '82:1423': 'share-your-story', '247:695': 'privacy-policy',
}
TITLE = {
 'home': 'Home', 'who-we-are': 'Who We Are', 'board-of-directors': 'Board of Directors', 'foundation-team': 'Foundation Team',
 'change-makers': 'Change Makers', 'change-makers-in-action': 'Change Makers in Action', 'our-priorities': 'Our Priorities',
 'annual-reports': 'Annual Reports', 'community-impact': 'Community Impact', 'story': 'Patient Story',
 'ways-to-give': 'Ways to Give', 'individual-giving': 'Individual Giving', 'events': 'Events', 'corporate-giving': 'Corporate Giving',
 'planned-giving': 'Planned Giving', 'shop-for-a-cause': 'Shop for a Cause', 'in-kind-gifts': 'In-Kind Gifts & Wish Lists', 'more-ways-to-give': 'More Ways to Give',
 'childrens-miracle-network': "Children's Miracle Network", 'cmn-champion-nomination': 'CMN Champion Nomination', 'fundraise': 'Fundraise', 'volunteer': 'Volunteer',
 'radiothon': 'Cat Country Cares for Kids Radiothon', 'heart-to-heart': 'HeART to HeART', 'charity-golf-classic': 'Charity Golf Classic', 'bay-gala': 'Bay Gala',
 'sacred-heart-pensacola': 'Sacred Heart Pensacola', 'sacred-heart-bay': 'Sacred Heart Bay', 'emerald-coast': 'Sacred Heart Emerald Coast', 'sacred-heart-gulf': 'Sacred Heart Gulf',
 'studer-family-childrens-hospital': "Studer Family Children's Hospital", 'cancer-center': 'Sacred Heart Cancer Center',
 'contact': 'Contact', 'share-your-story': 'Share Your Story', 'privacy-policy': 'Privacy Policy',
}
DONATE = 'https://support.givesacredheart.org/campaign/696694/donate'
FUNDRAISE = 'https://support.givesacredheart.org/campaign/fundraise-for-sacred-heart/c709880'
LINKS = {
 'home': '#home', 'about': '#who-we-are', 'impact': '#community-impact', 'giving': '#ways-to-give', 'hospitals': '#sacred-heart-pensacola',
 'share your story': '#share-your-story', 'contact': '#contact', 'contact us': '#contact', 'donate': DONATE, 'donate now': DONATE, 'make a gift': DONATE,
 'give now': DONATE, 'give today': DONATE, 'donate today': DONATE, 'make a donation': DONATE,
 'Individual Giving': '#individual-giving', 'corporate giving': '#corporate-giving', 'planned giving': '#planned-giving',
 'in-kind donations': '#in-kind-gifts', 'in-kind giving': '#in-kind-gifts', 'shop for a cause': '#shop-for-a-cause', 'who we are': '#who-we-are', 'our impact': '#community-impact',
 'annual reports': '#annual-reports', 'patient stories': '#community-impact', 'board of directors': '#board-of-directors', 'foundation team': '#foundation-team',
 'upcoming events': '#events', 'start a fundraiser': '#fundraise', 'volunteer': '#volunteer', 'read the story': '#story', 'see all stories': '#community-impact',
 'privacy policy': '#privacy-policy', 'learn more about planned giving': '#planned-giving', 'more ways to give': '#more-ways-to-give',
 'meet the change makers': '#change-makers', 'see the change makers in action': '#change-makers-in-action', 'fundraise': '#fundraise',
 'nominate a champion': '#cmn-champion-nomination', 'view events': '#events', 'see all events': '#events', 'register': '#events',
 'become a cmn partner': '#corporate-giving', 'meet the board': '#board-of-directors', 'meet the team': '#foundation-team', 'view reports': '#annual-reports', 'areas we serve': '#sacred-heart-pensacola', 'schedule a drop-off': '#in-kind-gifts', 'submit request': 'javascript:void(0)', 'learn about bequests': '#planned-giving', 'nominate a child': '#cmn-champion-nomination', 'shop for a cause »': '#shop-for-a-cause', 'see the impact': '#community-impact', 'our stories': '#community-impact', 'start fundraising': FUNDRAISE, 'create a fundraiser': FUNDRAISE,
}
MENU = {
 'About': [('Who We Are', 'who-we-are'), ('Our Priorities', 'our-priorities'), ('Board of Directors', 'board-of-directors'), ('Foundation Team', 'foundation-team'), ('Change Makers', 'change-makers'), ('Change Makers in Action', 'change-makers-in-action')],
 'Impact': [('Community Impact', 'community-impact'), ('Patient Story', 'story'), ('Annual Reports', 'annual-reports')],
 'Giving': [('Ways to Give', 'ways-to-give'), ('Individual Giving', 'individual-giving'), ('Corporate Giving', 'corporate-giving'), ('Planned Giving', 'planned-giving'), ('Events', 'events'), ('Fundraise', 'fundraise'), ("Children's Miracle Network", 'childrens-miracle-network'), ('In-Kind Gifts', 'in-kind-gifts'), ('Shop for a Cause', 'shop-for-a-cause'), ('More Ways to Give', 'more-ways-to-give'), ('Volunteer', 'volunteer')],
 'Hospitals': [('Sacred Heart Pensacola', 'sacred-heart-pensacola'), ('Sacred Heart Bay', 'sacred-heart-bay'), ('Sacred Heart Emerald Coast', 'emerald-coast'), ('Sacred Heart Gulf', 'sacred-heart-gulf'), ("Studer Family Children's Hospital", 'studer-family-childrens-hospital'), ('Sacred Heart Cancer Center', 'cancer-center')],
}
EVENTS = {'cat country cares for kids radiothon': '#radiothon', 'radiothon': '#radiothon', 'heart to heart': '#heart-to-heart', 'charity golf classic': '#charity-golf-classic', 'bay gala': '#bay-gala'}

def U(v): return f'calc(var(--u)*{round(v,1)})'
def color(c):
    if '/' in c:
        h, a = c.split('/'); r, g, b = int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16); return f'rgba({r},{g},{b},{a})'
    return '#' + c
WEIGHT = {'Thin': 100, 'ExtraLight': 200, 'Light': 300, 'Regular': 400, 'Medium': 500, 'SemiBold': 600, 'Bold': 700, 'ExtraBold': 800, 'Black': 900}
def fontcss(fam, style):
    it = 'Italic' in style; w = WEIGHT.get(style.replace(' Italic', '').replace('Italic', '').strip() or 'Regular', 400)
    f = {'Cormorant Garamond': "'Cormorant Garamond',serif", 'DM Sans': "'DM Sans',sans-serif", 'Google Sans Flex': "'Google Sans Flex','DM Sans',sans-serif"}.get(fam, f"'{fam}',sans-serif")
    return f'font-family:{f};font-weight:{w};' + ('font-style:italic;' if it else '')
AUTO_LH = {'Cormorant Garamond': 1.211, 'DM Sans': 1.302, 'Google Sans Flex': 1.26}

def norm(t): return re.sub(r'[\s»›>]+$', '', re.sub(r'\s+', ' ', t.strip().lower())).strip()

def href_for(label):
    k = norm(label)
    if k in LINKS: return LINKS[k]
    for e, h in EVENTS.items():
        if e in k and len(k) < 60 and ('learn' in k or k == e or 'register' in k): return h
    return None

def bg(fills, node):
    layers = []
    for f in reversed(fills):
        if 's' in f: layers.append(f'linear-gradient({color(f["s"])},{color(f["s"])})')
        elif 'g' in f:
            st = ','.join(f'{color(c)} {round(p*100,1)}%' for c, p in f['st'])
            if f['g'] == 'GRADIENT_LINEAR': layers.append(f'linear-gradient({90-f["a"]}deg,{st})')
            else: layers.append(f'radial-gradient({st})')
    return layers

def imgsrc(nid):
    nid = AL.get(nid, nid)
    k = nid.replace(':', '-').replace(';', '_')
    if k not in IMGS: return None
    if os.environ.get('INLINE_IMAGES'):
        import base64
        fn=IMGS[k];ext=fn.rsplit('.',1)[1];mt={'jpg':'jpeg'}.get(ext,ext)
        return f'data:image/{mt};base64,'+base64.b64encode(open('site/img/'+fn,'rb').read()).decode()
    return 'img/' + IMGS[k]

def box(n):
    s = [f'left:{U(n["x"])};top:{U(n["y"])};width:{U(n["w"])};height:{U(n["h"])}']
    if 'op' in n: s.append(f'opacity:{n["op"]}')
    r = n.get('r')
    if r:
        if isinstance(r, list): s.append('border-radius:' + ' '.join(U(min(v, 9999)) for v in r))
        else: s.append(f'border-radius:{U(min(r, 99999))}' if r < 9999 else 'border-radius:50%')
    if 'st' in n:
        c, w, a = n['st']
        if a == 'INSIDE': s.append(f'box-shadow:inset 0 0 0 {U(w)} {color(c)}')
        elif a == 'OUTSIDE': s.append(f'outline:{U(w)} solid {color(c)}')
        else: s.append(f'outline:{U(w)} solid {color(c)};outline-offset:{U(-w/2)}')
    if 'sh' in n:
        sh = ','.join(f'{U(x)} {U(y)} {U(b)} {U(sp)} {color(c)}' for x, y, b, c, sp in n['sh'])
        s.append(('box-shadow:' + sh) if 'st' not in n or n['st'][2] != 'INSIDE' else '')
    if n.get('clip'): s.append('overflow:hidden')
    return s

def text(n, inlink=False):
    s = box(n)
    s = [x for x in s if not x.startswith('height')]
    s.append(f'min-height:{U(n["h"])}')
    al = {'LEFT': 'left', 'CENTER': 'center', 'RIGHT': 'right', 'JUSTIFIED': 'justify'}[n['al']]
    s.append(f'text-align:{al}')
    va = n.get('va', 'TOP')
    if va != 'TOP': s.append('display:flex;flex-direction:column;justify-content:' + ('center' if va == 'CENTER' else 'flex-end'))
    if n.get('ar') == 'WIDTH_AND_HEIGHT': s.append('white-space:pre')
    else: s.append('white-space:pre-wrap')
    spans = []
    full = ''.join(seg[0] for seg in n['seg'])
    for ch, fam, sty, fs, col, lh, ls, dec, case, link in n['seg']:
        st = fontcss(fam, sty) + f'font-size:{U(fs)};color:{color(col)};'
        if lh == 0: st += f'line-height:{AUTO_LH.get(fam,1.25)};'
        elif isinstance(lh, str): st += f'line-height:{float(lh[:-1])/100};'
        else: st += f'line-height:{U(lh)};'
        if ls:
            st += f'letter-spacing:{U(ls)};' if not isinstance(ls, str) else f'letter-spacing:{float(ls[:-1])/100}em;'
        if dec == 'U': st += 'text-decoration:underline;text-decoration-thickness:0.06em;text-underline-offset:0.12em;'
        if dec == 'S': st += 'text-decoration:line-through;'
        if case: st += 'text-transform:' + {'U': 'uppercase', 'L': 'lowercase', 'T': 'capitalize', 'S': 'uppercase'}.get(case, 'none') + ';'
        t = html.escape(ch)
        if link and not inlink: t = f'<a href="{html.escape(link)}" target="_blank" rel="noopener">{t}</a>'
        spans.append(f'<span style="{st}">{t}</span>')
    inner = ''.join(spans)
    if va != 'TOP': inner = f'<div>{inner}</div>'
    h = href_for(full) if (len(full) < 60 and not inlink) else None
    attrs = ''
    if full.strip() in MENU and len(full.strip()) < 12: attrs = f' data-menu="{full.strip()}"'
    if h:
        ext = h.startswith('http')
        return f'<a class="n t lk" href="{h}"' + (' target="_blank" rel="noopener"' if ext else '') + f'{attrs} style="{";".join(s)}">{inner}</a>'
    return f'<div class="n t"{attrs} style="{";".join(s)}">{inner}</div>'

def node(n, inlink=False):
    t = n['t']
    if t == 'TEXT': return text(n, inlink)
    if t == 'SVG':
        sv = SV.get(n['id'], '')
        sv = re.sub(r'<svg([^>]*?) width="[^"]*" height="[^"]*"', r'<svg\1 width="100%" height="100%" preserveAspectRatio="none"', sv, count=1)
        return f'<div class="n" style="{";".join(box(n))}">{sv}</div>'
    s = box(n)
    fills = n.get('f', [])
    img = next((f for f in fills if 'i' in f), None)
    tag, extra = 'div', ''
    nm = n.get('nm', '')
    label = nm.split(':', 1)[1].strip() if nm.lower().startswith('button') and ':' in nm else None
    if label is None and n.get('k'):
        # frames that are buttons by shape: single text child
        tx = [c for c in n['k'] if c['t'] == 'TEXT']
        if nm.lower().startswith('button') and tx: label = ''.join(x[0] for x in tx[0]['seg'])
    if label and not inlink:
        h = href_for(label)
        if h: tag, extra = 'a', f' href="{h}"' + (' target="_blank" rel="noopener"' if h.startswith('http') else '')
        else: tag, extra = 'a', ' href="javascript:void(0)"'
    if img:
        src = imgsrc(img['i'])
        if src: s.append(f"background:url('{src}') center/100% 100% no-repeat")
    else:
        L = bg(fills, n)
        if L: s.append('background:' + ','.join(L))
    kids = ''.join(node(c, inlink or tag == 'a') for c in n.get('k', []))
    cls = 'n btn' if tag == 'a' else 'n'
    return f'<{tag} class="{cls}"{extra} style="{";".join(s)}">{kids}</{tag}>'

os.makedirs('site/pages', exist_ok=True)
index = []
for pid, p in P.items():
    slug = SLUG.get(pid)
    if not slug: continue
    body = ''.join(node(c) for c in p['k'])
    f = p.get('f') or [{'s': 'ffffff'}]
    pbg = ','.join(bg(f, p)) or '#fff'
    open(f'site/pages/{slug}.html', 'w').write(f'<div class="pg" style="height:{U(p["h"])};background:{pbg}">{body}</div>')
    index.append(slug)
json.dump({'pages': index, 'titles': TITLE, 'menu': {k: v for k, v in MENU.items()}}, open('site/site.json', 'w'))
print(len(index), sum(os.path.getsize('site/pages/' + f) for f in os.listdir('site/pages')) // 1000, 'KB')
