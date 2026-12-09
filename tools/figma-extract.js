// Figma -> JSON extractor. Body of an async function(figma, rootId) returning JSON string.
const root = await figma.getNodeByIdAsync(rootId);
const R = v => Math.round(v * 10) / 10;
const col = (c, o) => { const a = (o === undefined ? 1 : o) * (c.a === undefined ? 1 : c.a); const h = [c.r, c.g, c.b].map(v => Math.round(v * 255).toString(16).padStart(2, '0')).join(''); return a < 0.999 ? h + '/' + R(a) : h; };
const imgs = [];
const paint = (p, n) => {
  if (p.visible === false) return null;
  if (p.type === 'SOLID') return { s: col(p.color, p.opacity) };
  if (p.type.startsWith('GRADIENT')) { const t = p.gradientTransform; const ang = Math.round(Math.atan2(t[1][0], t[0][0]) * 180 / Math.PI); return { g: p.type, a: ang, st: p.gradientStops.map(s => [col(s.color), R(s.position)]), o: p.opacity }; }
  if (p.type === 'IMAGE') { imgs.push(p.imageHash); return { i: p.imageHash, m: p.scaleMode }; }
  return null;
};
const fills = n => { if (!('fills' in n) || n.fills === figma.mixed) return undefined; const f = n.fills.map(p => paint(p, n)).filter(Boolean); return f.length ? f : undefined; };
const isIcon = n => {
  if (!('children' in n) || !n.children.length) return false;
  if (n.width > 260 || n.height > 260) return false;
  const all = n.findAll(() => true);
  return all.every(c => ['VECTOR', 'BOOLEAN_OPERATION', 'ELLIPSE', 'RECTANGLE', 'LINE', 'POLYGON', 'STAR', 'GROUP', 'FRAME'].includes(c.type) && !(c.fills && c.fills !== figma.mixed && c.fills.some(f => f.type === 'IMAGE')));
};
const svgs = {};
const ser = async (n, pb) => {
  if (n.visible === false) return null;
  const b = n.absoluteBoundingBox || n.absoluteRenderBounds; if (!b) return null;
  const o = { id: n.id, t: n.type, nm: n.name.slice(0, 60), x: R(b.x - pb.x), y: R(b.y - pb.y), w: R(b.width), h: R(b.height) };
  if (n.opacity !== undefined && n.opacity < 1) o.op = R(n.opacity);
  const vecT = ['VECTOR', 'BOOLEAN_OPERATION', 'STAR', 'POLYGON', 'LINE'];
  if (vecT.includes(n.type) || ((n.type === 'GROUP' || n.type === 'FRAME') && isIcon(n) && !(n.type === 'FRAME' && n.fills && n.fills.length && n.children.length > 3))) {
    try { const s = await n.exportAsync({ format: 'SVG_STRING' }); svgs[n.id] = s; o.t = 'SVG'; return o; } catch (e) { }
  }
  const f = fills(n); if (f) o.f = f;
  if ('strokes' in n && n.strokes.length && n.strokeWeight !== figma.mixed && n.strokeWeight > 0) { const s = n.strokes.find(p => p.visible !== false && p.type === 'SOLID'); if (s) o.st = [col(s.color, s.opacity), n.strokeWeight, n.strokeAlign]; }
  if ('cornerRadius' in n) { if (n.cornerRadius === figma.mixed) o.r = [n.topLeftRadius, n.topRightRadius, n.bottomRightRadius, n.bottomLeftRadius].map(R); else if (n.cornerRadius) o.r = R(n.cornerRadius); }
  if (n.type === 'ELLIPSE') o.r = 9999;
  if ('effects' in n && n.effects.length) { const e = n.effects.filter(e => e.visible !== false && (e.type === 'DROP_SHADOW')); if (e.length) o.sh = e.map(e => [R(e.offset.x), R(e.offset.y), R(e.radius), col(e.color), R(e.spread || 0)]); }
  if (n.clipsContent) o.clip = 1;
  if (n.type === 'TEXT') {
    o.al = n.textAlignHorizontal; o.va = n.textAlignVertical; o.ar = n.textAutoResize;
    o.seg = n.getStyledTextSegments(['fontName', 'fontSize', 'fills', 'lineHeight', 'letterSpacing', 'textDecoration', 'textCase', 'hyperlink']).map(s => {
      const lh = s.lineHeight.unit === 'AUTO' ? 0 : s.lineHeight.unit === 'PIXELS' ? R(s.lineHeight.value) : R(s.lineHeight.value) + '%';
      const ls = s.letterSpacing.value ? (s.letterSpacing.unit === 'PIXELS' ? R(s.letterSpacing.value) : R(s.letterSpacing.value) + '%') : 0;
      const fp = s.fills.find(p => p.visible !== false);
      return [s.characters, s.fontName.family, s.fontName.style, R(s.fontSize), fp && fp.type === 'SOLID' ? col(fp.color, fp.opacity) : (fp && fp.type.startsWith('GRADIENT') ? col(fp.gradientStops[0].color) : '000000'), lh, ls, s.textDecoration === 'NONE' ? 0 : s.textDecoration[0], s.textCase === 'ORIGINAL' ? 0 : s.textCase[0], s.hyperlink && s.hyperlink.type === 'URL' ? s.hyperlink.value : 0];
    });
    return o;
  }
  if ('children' in n && n.children.length) { const k = []; for (const c of n.children) { const r = await ser(c, b); if (r) k.push(r); } if (k.length) o.k = k; }
  return o;
};
const rb = root.absoluteBoundingBox;
const tree = { id: root.id, nm: root.name, w: R(rb.width), h: R(rb.height), f: fills(root), n: root.children.length, k: [] };
const kids = root.children.slice(a, b);
for (const c of kids) { const r = await ser(c, rb); if (r) tree.k.push(r); }
return JSON.stringify({ tree, imgs: [...new Set(imgs)], svgs });
