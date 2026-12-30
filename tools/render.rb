#!/usr/bin/env ruby
# Regenerates site/pages/*.html from the Figma export in data/.
#
# Every page is emitted ONCE, as a nested DOM inferred from the Figma geometry:
#   - layers drawn inside a shape that sits under them become that shape's children
#     (so a button rectangle and its label become one <a>, a card panel holds its text);
#   - children are grouped into column stacks, rows, inline rows and card grids.
# Desktop (>=1280px) CSS positions every node absolutely from the Figma coordinates,
# scaled by --u = width/2240, so it matches the artboard. Tablet and phone CSS ignore the
# coordinates and lay the same DOM out as flex/grid flow (see the CSS in site/index.html).
#
# Run from anywhere: ruby tools/render.rb <slug> [<slug>...]
# With no slug it rewrites EVERY page and loses the QA edits made by hand in site/pages since the first export.
require 'json'
require 'cgi'

Dir.chdir(File.expand_path('..', __dir__))
P  = JSON.parse(File.read('data/site_pages.json'))
SV = JSON.parse(File.read('data/site_svgs.json'))
AL = JSON.parse(File.read('data/alias.json'))
TX = JSON.parse(File.read('data/text_extra.json')).reject { |k, _| k.start_with?('_') }
# Figma layers left out of the site on purpose (id => why)
DROP = {
  '138:688' => 'Change Makers: lone leaf poking into the bottom of the Board Members section',
}
strip_drop = ->(k) { k.reject! { |m| DROP.key?(m['id'].to_s) }; k.each { |m| strip_drop.(m['k']) if m['k'] } }
P.each_value { |pg| strip_drop.(pg['k']) if pg['k'] }
IMGS = Dir.children('site/img').map { |f| [f.sub(/\.[^.]+\z/, ''), f] }.to_h

SLUG = {
 '199:1113' => 'home', '81:82' => 'who-we-are', '81:242' => 'board-of-directors', '81:396' => 'foundation-team',
 '81:581' => 'change-makers', '244:247' => 'change-makers-in-action', '248:471' => 'our-priorities',
 '81:761' => 'annual-reports', '82:1985' => 'community-impact', '82:2100' => 'story',
 '81:920' => 'ways-to-give', '82:61' => 'individual-giving', '82:221' => 'events', '82:553' => 'corporate-giving',
 '82:721' => 'planned-giving', '367:888' => 'shop-for-a-cause', '82:984' => 'in-kind-gifts', '82:1132' => 'more-ways-to-give',
 '82:1599' => 'childrens-miracle-network', '82:1755' => 'cmn-champion-nomination', '82:1870' => 'fundraise', '248:246' => 'volunteer',
 '246:246' => 'radiothon', '246:549' => 'heart-to-heart', '246:893' => 'charity-golf-classic', '338:557' => 'bay-gala', '459:246' => 'vintage-and-vine',
 '479:246' => 'vintage-and-vine-sip', '482:246' => 'vintage-and-vine-savor', '486:246' => 'vintage-and-vine-support', '490:246' => 'vintage-and-vine-stay',
 '81:1810' => 'sacred-heart-pensacola', '81:1365' => 'sacred-heart-bay', '81:1505' => 'emerald-coast', '81:1652' => 'sacred-heart-gulf',
 '206:246' => 'studer-family-childrens-hospital', '81:1066' => 'cancer-center',
 '82:1289' => 'contact', '82:1423' => 'share-your-story', '247:695' => 'privacy-policy',
}
TITLE = {
 'home' => 'Home', 'who-we-are' => 'Who We Are', 'board-of-directors' => 'Board of Directors', 'foundation-team' => 'Foundation Team',
 'change-makers' => 'Change Makers', 'change-makers-in-action' => 'Change Makers in Action', 'our-priorities' => 'Our Priorities',
 'annual-reports' => 'Annual Reports', 'community-impact' => 'Community Impact', 'story' => 'Patient Story',
 'ways-to-give' => 'Ways to Give', 'individual-giving' => 'Individual Giving', 'events' => 'Events', 'corporate-giving' => 'Corporate Giving',
 'planned-giving' => 'Planned Giving', 'shop-for-a-cause' => 'Shop for a Cause', 'in-kind-gifts' => 'In-Kind Gifts & Wish Lists', 'more-ways-to-give' => 'More Ways to Give',
 'childrens-miracle-network' => "Children's Miracle Network", 'cmn-champion-nomination' => 'CMN Champion Nomination', 'fundraise' => 'Fundraise', 'volunteer' => 'Volunteer',
 'radiothon' => 'Cat Country Cares for Kids Radiothon', 'heart-to-heart' => 'HeART to HeART', 'charity-golf-classic' => 'Charity Golf Classic', 'bay-gala' => 'Bay Gala', 'vintage-and-vine' => 'Vintage & Vine',
 'vintage-and-vine-sip' => 'Vintage & Vine: Sip', 'vintage-and-vine-savor' => 'Vintage & Vine: Savor', 'vintage-and-vine-support' => 'Vintage & Vine: Support', 'vintage-and-vine-stay' => 'Vintage & Vine: Stay',
 'sacred-heart-pensacola' => 'Sacred Heart Pensacola', 'sacred-heart-bay' => 'Sacred Heart Bay', 'emerald-coast' => 'Sacred Heart Emerald Coast', 'sacred-heart-gulf' => 'Sacred Heart Gulf',
 'studer-family-childrens-hospital' => "Studer Family Children's Hospital", 'cancer-center' => 'Sacred Heart Cancer Center',
 'contact' => 'Contact', 'share-your-story' => 'Share Your Story', 'privacy-policy' => 'Privacy Policy',
}
DONATE = 'https://support.givesacredheart.org/campaign/696694/donate'
FUNDRAISE = 'https://support.givesacredheart.org/campaign/fundraise-for-sacred-heart/c709880'
LINKS = {
 'home' => '#home', 'about' => '#who-we-are', 'impact' => '#community-impact', 'giving' => '#ways-to-give', 'hospitals' => '#sacred-heart-pensacola',
 'share your story' => '#share-your-story', 'contact' => '#contact', 'contact us' => '#contact', 'donate' => DONATE, 'donate now' => DONATE, 'make a gift' => DONATE,
 'give now' => DONATE, 'give today' => DONATE, 'donate today' => DONATE, 'make a donation' => DONATE,
 'Individual Giving' => '#individual-giving', 'corporate giving' => '#corporate-giving', 'planned giving' => '#planned-giving',
 'in-kind donations' => '#in-kind-gifts', 'in-kind giving' => '#in-kind-gifts', 'shop for a cause' => '#shop-for-a-cause', 'who we are' => '#who-we-are', 'our impact' => '#community-impact',
 'annual reports' => '#annual-reports', 'patient stories' => '#community-impact', 'board of directors' => '#board-of-directors', 'foundation team' => '#foundation-team',
 'upcoming events' => '#events', 'start a fundraiser' => '#fundraise', 'volunteer' => '#volunteer', 'read the story' => '#story', 'see all stories' => '#community-impact',
 'privacy policy' => '#privacy-policy', 'learn more about planned giving' => '#planned-giving', 'more ways to give' => '#more-ways-to-give',
 'meet the change makers' => '#change-makers', 'see the change makers in action' => '#change-makers-in-action', 'fundraise' => '#fundraise',
 'nominate a champion' => '#cmn-champion-nomination', 'view events' => '#events', 'see all events' => '#events', 'register' => '#events',
 'become a cmn partner' => '#corporate-giving', 'meet the board' => '#board-of-directors', 'meet the team' => '#foundation-team', 'view reports' => '#annual-reports',
 'areas we serve' => '#sacred-heart-pensacola', 'schedule a drop-off' => '#in-kind-gifts', 'submit request' => 'javascript:void(0)', 'learn about bequests' => '#planned-giving',
 'nominate a child' => '#cmn-champion-nomination', 'shop for a cause »' => '#shop-for-a-cause', 'see the impact' => '#community-impact', 'our stories' => '#community-impact',
 'view the schedule' => '#vintage-and-vine-sip', 'meet the vendors' => '#vintage-and-vine-savor', 'see our sponsors' => '#vintage-and-vine-support', 'plan your stay' => '#vintage-and-vine-stay',
 'visit pensacola' => 'https://www.visitpensacola.com/places-to-stay/hotels/',
 'start fundraising' => FUNDRAISE, 'create a fundraiser' => FUNDRAISE,
}
MENU = {
 'About' => [['Who We Are', 'who-we-are'], ['Our Priorities', 'our-priorities'], ['Board of Directors', 'board-of-directors'], ['Foundation Team', 'foundation-team'], ['Change Makers', 'change-makers'], ['Change Makers in Action', 'change-makers-in-action'], ['Sacred Heart Pensacola', 'sacred-heart-pensacola'], ['Sacred Heart Bay', 'sacred-heart-bay'], ['Sacred Heart Emerald Coast', 'emerald-coast'], ['Sacred Heart Gulf', 'sacred-heart-gulf'], ["Studer Family Children's Hospital", 'studer-family-childrens-hospital'], ['Sacred Heart Cancer Center', 'cancer-center']],
 'Impact' => [['Community Impact', 'community-impact'], ['Patient Story', 'story'], ['Annual Reports', 'annual-reports']],
 'Giving' => [['Ways to Give', 'ways-to-give'], ['Individual Giving', 'individual-giving'], ['Corporate Giving', 'corporate-giving'], ['Planned Giving', 'planned-giving'], ['Events', 'events'], ['Fundraise', 'fundraise'], ["Children's Miracle Network", 'childrens-miracle-network'], ['In-Kind Gifts', 'in-kind-gifts'], ['Shop for a Cause', 'shop-for-a-cause'], ['More Ways to Give', 'more-ways-to-give'], ['Volunteer', 'volunteer']],
}
EVENTS = { 'cat country cares for kids radiothon' => '#radiothon', 'radiothon' => '#radiothon', 'heart to heart' => '#heart-to-heart', 'charity golf classic' => '#charity-golf-classic', 'bay gala' => '#bay-gala' }

# Corrections to the Figma data, keyed by node id. Values replace the node's own (parent-relative) fields.
OVERRIDES = {
  '199:1152' => { 'y' => 82, 'x' => 174.9 }, # Home "20+" stat sits on top of its caption in Figma; align it with the other three stats
  # leaf photo frames whose photo is a rotated child image: use Figma's flattened render of the frame
  '203:1913' => { 'k' => [] }, '250:428' => { 'k' => [] }, '252:562' => { 'k' => [] },
  '197:808' => { 'r' => [20, 380, 20, 380] }, # frame is rotated -90deg in Figma; image file was rotated upright, so rotate the corner radii too
  # Bay Gala trust bar: "15 Points" is white on a light blue card in Figma; use the site navy so it reads (its caption already is)
  '338:590' => { 'seg' => [['15 Points', 'DM Sans', 'Bold', 40, '192751', '110%', 0, 0, 0, 0]], 'f' => [{ 's' => '192751' }] },
  # Corporate Giving contact card: Figma has the logo as two images (mark + wordmark) that separate on tablet/phone;
  # use the supplied single logo file (site/img/shf-logo.png, 1299x328), full width of the box, centred vertically
  '352:575' => { 'k' => [{ 'id' => '352:575-logo', 't' => 'RECTANGLE', 'nm' => 'Sacred Heart Foundation',
                           'x' => 0, 'y' => 23.7, 'w' => 452, 'h' => 114.1, 'f' => [{ 'i' => 'shf-logo', 'm' => 'FILL' }] }] },
}

# Anything entirely above this line (page coordinates) is the Figma header; tablet/phone use the site header instead.
NAV_BOTTOM = 140
DECOR = /leaf|petal|motif|pattern|decor|swirl|blob|squiggle|underline|wave(?!rly)|scribble|doodle|sparkle|confetti/i

def r(v) v.to_f.round(1).then { |x| x == x.to_i ? x.to_i : x } end
def h(s) CGI.escapeHTML(s.to_s) end

def color(c)
  if c.include?('/')
    hx, a = c.split('/')
    "rgba(#{hx[0, 2].hex},#{hx[2, 2].hex},#{hx[4, 2].hex},#{a})"
  else
    "##{c}"
  end
end

WEIGHT = { 'Thin' => 100, 'ExtraLight' => 200, 'Light' => 300, 'Regular' => 400, 'Medium' => 500, 'SemiBold' => 600, 'Bold' => 700, 'ExtraBold' => 800, 'Black' => 900 }
FAMILY = { 'Cormorant Garamond' => "'Cormorant Garamond',serif", 'DM Sans' => "'DM Sans',sans-serif", 'Google Sans Flex' => "'Google Sans Flex','DM Sans',sans-serif" }
AUTO_LH = { 'Cormorant Garamond' => 1.211, 'DM Sans' => 1.302, 'Google Sans Flex' => 1.26 }

def fontcss(fam, style)
  it = style.include?('Italic')
  w = WEIGHT.fetch(style.sub(' Italic', '').sub('Italic', '').strip.then { |s| s.empty? ? 'Regular' : s }, 400)
  "font-family:#{FAMILY.fetch(fam, "'#{fam}',sans-serif")};font-weight:#{w};" + (it ? 'font-style:italic;' : '')
end

def lh_ratio(fam, fs, lh)
  return AUTO_LH.fetch(fam, 1.25) if lh == 0 || lh.nil?
  return (lh.to_f / 100).round(3) if lh.is_a?(String)
  (lh.to_f / fs).round(3)
end

# Figma px (on the 2240 artboard) -> tablet px, phone px
def fsizes(fs)
  t = fs <= 24 ? [fs * 0.8, 13].max : 19.2 + (fs - 24) * 0.62
  m = fs <= 24 ? [fs * 0.74, 12.5].max : 17.8 + (fs - 24) * 0.42
  [r(t), r(m)]
end

def norm(t) t.strip.downcase.gsub(/\s+/, ' ').sub(/[\s»›>]+\z/, '').strip end

def href_for(label)
  k = norm(label)
  return LINKS[k] if LINKS.key?(k)
  EVENTS.each { |e, hr| return hr if k.include?(e) && k.size < 60 && (k.include?('learn') || k == e || k.include?('register')) }
  nil
end

GRAD = JSON.parse(File.read('data/gradients.json'))
# annual-report covers share 276:250's transform; portrait cards share 'card'
def grad_tf(n)
  return nil unless n
  id = n['id'].to_s
  return GRAD[id] if GRAD[id]
  return GRAD['card'] if id.end_with?(';115:4') && n['nm'] == 'Gradient'
  return GRAD['276:250'] if id =~ /\A276:\d+\z/
  nil
end

def fade(c, o)
  return color(c) if o.nil? || o >= 0.999
  hx, a = c.split('/')
  "rgba(#{hx[0, 2].hex},#{hx[2, 2].hex},#{hx[4, 2].hex},#{r((a ? a.to_f : 1) * o)})"
end

# Figma gradientTransform (normalized node space -> gradient t along x) to a CSS linear-gradient
def css_linear(f, n)
  tf = grad_tf(n)
  o = f['o']
  unless tf && n
    st = f['st'].map { |c, p| "#{fade(c, o)} #{r(p * 100)}%" }.join(',')
    return "linear-gradient(#{90 - f['a']}deg,#{st})"
  end
  w = n['w'].to_f; h = n['h'].to_f
  a, b, c0 = tf[0]
  gx = a / w; gy = b / h; g = Math.hypot(gx, gy)
  dx = gx / g; dy = gy / g
  th = Math.atan2(dx, -dy)
  len = (w * Math.sin(th)).abs + (h * Math.cos(th)).abs
  tc = a * 0.5 + b * 0.5 + c0
  st = f['st'].map { |c, t| "#{fade(c, o)} #{r(((t - tc) / g + len / 2) / len * 100)}%" }.join(',')
  "linear-gradient(#{r(th * 180 / Math::PI)}deg,#{st})"
end

def bg_layers(fills, n = nil)
  fills.reverse.map do |f|
    if f['s'] then "linear-gradient(#{color(f['s'])},#{color(f['s'])})"
    elsif f['g']
      f['g'] == 'GRADIENT_LINEAR' ? css_linear(f, n) : "radial-gradient(#{f['st'].map { |c, p| "#{fade(c, f['o'])} #{r(p * 100)}%" }.join(',')})"
    end
  end.compact
end

def imgsrc(nid)
  nid = AL.fetch(nid, nid)
  k = nid.tr(':', '-').tr(';', '_')
  IMGS[k] ? "img/#{IMGS[k]}" : nil
end

# ---------- geometry ----------
def area(n) n['w'] * n['h'] end
def right(n) n['ax'] + n['w'] end
def bottom(n) n['ay'] + n['h'] end
def contains?(a, b, tol = 4)
  b['ax'] >= a['ax'] - tol && b['ay'] >= a['ay'] - tol && right(b) <= right(a) + tol && bottom(b) <= bottom(a) + tol
end
def xov(a, b) [right(a), right(b)].min - [a['ax'], b['ax']].max end
def yov(a, b) [bottom(a), bottom(b)].min - [a['ay'], b['ay']].max end
# an image fill only counts if no opaque solid fill is painted over it (Figma paints later fills on top)
def img_fill(n)
  fl = n['f'] || []
  i = fl.index { |f| f['i'] }
  return nil unless i
  fl[(i + 1)..-1].any? { |f| f['s'] && !f['s'].include?('/') } ? nil : fl[i]
end
def image?(n) n['t'] != 'TEXT' && n['t'] != 'SVG' && img_fill(n) && imgsrc(img_fill(n)['i']) end
def text_of(n) n['seg'].map { |s| s[0] }.join end

$z = 0
# Figma render bounds (dx, dy, w, h) for rotated/flipped vectors: the exported SVG covers only the
# visible shape, while the node box is the larger rotated bounding box
RB_ = JSON.parse(File.read('data/render_bounds.json'))

# Every footer except Home's draws the logo as ~25 loose letter vectors; on tablet/phone those
# scatter. Swap the cluster for the flattened footer-logo image Home uses (same artwork and box).
def fix_footer_logo(n)
  (n['k'] || []).each { |c| fix_footer_logo(c) }
  return unless n['nm'].to_s =~ /footer/i && n['k']
  cand = n['k'].select { |k| k['t'] == 'SVG' && k['x'] >= 340 && k['x'] <= 710 && k['w'] < 90 && k['h'] < 80 }
  return if cand.size < 12
  y0 = cand.map { |k| k['y'] }.min
  logo = cand.select { |k| k['y'] < y0 + 100 }
  x0 = logo.map { |k| k['x'] }.min; x1 = logo.map { |k| k['x'] + k['w'] }.max; y1 = logo.map { |k| k['y'] + k['h'] }.max
  at = n['k'].index(logo.first)
  n['k'] -= logo
  n['k'].insert(at, { 'id' => "#{n['id']}-logo", 't' => 'RECTANGLE', 'nm' => 'Sacred Heart Foundation footer logo',
                      'x' => x0, 'y' => y0, 'w' => x1 - x0, 'h' => y1 - y0, 'f' => [{ 'i' => '199:1318', 'm' => 'FILL' }] })
end

def prep(n, ox, oy)
  (OVERRIDES[n['id']] || {}).each { |k, v| n[k] = v }
  rb = RB_[n['id']]
  if rb && n['t'] == 'SVG' && SV[n['id']] =~ /width="([\d.]+)" height="([\d.]+)"/ && ($1.to_f - rb[2]).abs < 3 && ($2.to_f - rb[3]).abs < 3
    n['x'] += rb[0]; n['y'] += rb[1]; n['w'] = rb[2]; n['h'] = rb[3]
  end
  # straight lines export with a 0px box; size them from the SVG (which includes the stroke)
  if n['t'] == 'SVG' && (n['h'] < 1 || n['w'] < 1) && SV[n['id']] =~ /width="([\d.]+)" height="([\d.]+)"/
    sw = $1.to_f; sh = $2.to_f
    (n['y'] -= sh / 2.0; n['h'] = sh) if n['h'] < 1
    (n['x'] -= sw / 2.0; n['w'] = sw) if n['w'] < 1
  end
  if n['seg']
    n['seg'].each { |sg| sg[0] = sg[0].tr(" ", "\n") }
    # trailing blank lines only pad the Figma box; drop them
    n['seg'].pop while n['seg'].size > 1 && n['seg'].last[0].strip.empty?
    n['seg'].last[0] = n['seg'].last[0].sub(/[\n ]+\z/, '')
  end
  n['ax'] = ox + n['x']
  n['ay'] = oy + n['y']
  n['z'] = ($z += 1)
  (n['k'] || []).each { |c| prep(c, n['ax'], n['ay']) }
  mark_accordion(n)
end

# accordion panel (a frame with a text layer named Toggle): tag the panel, its toggle, its title
# and its body so the page script can open and close it. --hc is the panel's closed height.
def mark_accordion(n)
  ks = n['k'] || []
  tg = ks.find { |c| c['t'] == 'TEXT' && c['nm'] =~ /\Atoggle\z/i }
  return unless tg && n['t'] == 'FRAME'
  texts = ks.select { |c| c['t'] == 'TEXT' && !c.equal?(tg) }
  hd = texts.find { |c| c['nm'] =~ /title|question|heading/i } || texts.min_by { |c| c['y'] }
  return unless hd
  n['_acc'] = 'acc'
  n['_hc'] = [tg['y'] * 2 + tg['h'], hd['h'] + 40].max
  tg['_acc'] = 'acc-tg'
  hd['_acc'] = 'acc-hd'
  ks.each { |c| c['_acc'] ||= 'acc-bd' }
end

def shade?(n)
  f = n['f'] || []
  n['nm'] =~ /shade|overlay|gradient|scrim|tint/i || (!f.empty? && kids_of(n).empty? && f.all? { |x| x['g'] || (x['s'] && x['s'].include?('/')) })
end

# background artwork (a pattern, or any layer turned/mirrored) never adopts what is drawn over it: its opacity and transform would apply to that too
def backdrop?(a) a['tf'] || (image?(a) && a['nm'] =~ /pattern/i) end
def can_contain?(a) a['t'] != 'TEXT' && a['t'] != 'SVG' && a['w'] > 20 && a['h'] > 20 && !shade?(a) && !backdrop?(a) end

def bg?(n, cb)
  return false if n['t'] == 'TEXT' || n['t'] == 'SVG' || !(n['k'] || []).empty?
  return false unless n['ax'] <= cb['ax'] + cb['w'] * 0.03 && n['w'] >= cb['w'] * 0.95
  return true if shade?(n) && n['h'] >= cb['h'] * 0.5 && n['ay'] <= cb['ay'] + cb['h'] * 0.06
  n['h'] >= cb['h'] * (image?(n) ? 0.9 : 0.8) && n['ay'] <= cb['ay'] + cb['h'] * 0.06
end

# Hidden on tablet/phone (still drawn on desktop)
# a frame/group made only of vector art (no text, no photos)
def graphic_only?(n)
  return false if n['t'] == 'TEXT' || image?(n)
  k = n['k'] || []
  k.empty? ? %w[SVG VECTOR ELLIPSE LINE STAR POLYGON BOOLEAN_OPERATION ICONS].include?(n['t']) : k.all? { |c| graphic_only?(c) }
end

def reflow_hidden?(n, siblings, cb, bgs = [])
  return true if bottom(n) <= NAV_BOTTOM
  # large patterned backdrops built from many vectors (hero knot patterns, leaf fields)
  return true if (n['k'] || []).size >= 3 && graphic_only?(n) && (n['w'] > 300 || n['h'] > 300)
  # an exact duplicate frame stacked on top of this one hides it on desktop: drop it in reflow
  return true if kids_of(n).any? && siblings.any? { |s| !s.equal?(n) && s[%q(z)].to_i > n[%q(z)].to_i && kids_of(s).any? && %w[ax ay w h].all? { |a| (s[a] - n[a]).abs <= 2 } }
  return true if n['nm'] =~ DECOR
  # text painted in the same colour as the box it sits on is invisible in the design (leftover layer)
  if n["t"] == "TEXT"
    tc = (n["f"] || []).map { |x| x.is_a?(Hash) && x["s"] }.compact.first
    # compare against what is really under the text: the topmost full-size background layer below it, else the box's own fill
    # a shape drawn right under the text (badge circle, card) counts first; then full-size background layers
    shape = siblings.select { |b| !b.equal?(n) && b["t"] != "TEXT" && b["z"].to_i < n["z"].to_i && (n["ax"] + n["w"] / 2.0).between?(b["ax"], right(b)) && (n["ay"] + n["h"] / 2.0).between?(b["ay"], bottom(b)) }.max_by { |b| b["z"].to_i }
    under = shape || bgs.select { |b| b["z"].to_i < n["z"].to_i }.max_by { |b| b["z"].to_i }
    return false if under && under["t"] == "SVG" # drawn shape of unknown colour: keep the text
    bc = if under.nil? then (cb["f"] || []).map { |x| x.is_a?(Hash) && x["s"] }.compact.last
         elsif image?(under) then nil
         else (under["f"] || []).map { |x| x.is_a?(Hash) && x["s"] }.compact.last end
    return true if tc && bc && tc.downcase == bc.downcase
  end
  return true if n['t'] == 'SVG' && (n['w'] > 160 || n['h'] > 160) && n['nm'] =~ /^(vector|union|group|ellipse|shape|line|subtract|frame|polygon|star)/i
  return true if n['t'] == 'SVG' && n['w'] < 40 && n['h'] > 120 # timeline connector lines
  # highlight block drawn behind part of a text (one emphasised line): cannot follow the re-wrapped text
  if n["t"] != "TEXT" && kids_of(n).empty? && !image?(n)
    return true if siblings.any? { |s| s["t"] == "TEXT" && s["z"].to_i > n["z"].to_i && xov(s, n) >= n["w"] * 0.9 && yov(s, n) >= n["h"] * 0.9 && s["h"] > n["h"] * 1.5 }
  end
  # thin divider bars between columns
  return true if n['t'] != 'TEXT' && kids_of(n).empty? && !image?(n) && n['w'] <= 8 && n['h'] >= 40
  # timeline dots / badges pinned to the edge of a card
  if n['t'] != 'TEXT' && kids_of(n).empty? && n['w'] <= 44 && n['h'] <= 44 && !image?(n)
    return true if siblings.any? { |s| !s.equal?(n) && kids_of(s).any? && s['w'] > 200 && xov(s, n) > 0 && yov(s, n) > 0 }
  end
  return true if cb['clip'] && (n['ay'] + n['h'] < cb['ay'] - 2 || n['ay'] > bottom(cb) + 2 || right(n) < cb['ax'] - 2 || n['ax'] > right(cb) + 2) # entirely outside a clipping container
  # small picture of icons with vector icons drawn on top of it: keep only the vectors
  if image?(n) && n['h'] < 60 && kids_of(n).empty?
    return true if siblings.any? { |s| s['t'] == 'SVG' && s['z'] > n['z'] && xov(s, n) > 0 && yov(s, n) > 0 }
  end
  if n['t'] != 'TEXT' && n['h'] <= 7 && n['w'] > 40
    return true if siblings.any? { |s| s['t'] == 'TEXT' && xov(s, n) > 0 && yov(s, n) > -8 && n['ay'] > s['ay'] }
  end
  false
end

# Split a container's children into background layers, hidden-in-reflow layers and flow items,
# and nest siblings drawn inside a shape below them into that shape.
# transparent layout frame whose children spill outside it (a Figma auto-layout leftover): in reflow
# its children take its place, so they are ordered by where they actually are
def unwrap_spill(kids)
  kids.flat_map do |k|
    inner = k["k"] || []
    base = %w[FRAME GROUP].include?(k["t"]) && !inner.empty? && !k["op"] && !k["st"] && !image?(k) && bg_layers(k["f"] || [], k).empty? && !k["_adopt"]
    plain = base && !k["clip"]
    ex = base ? unwrap_spill(inner) : []
    spill = ex.any? { |c| c["ay"] < k["ay"] - 4 || bottom(c) > bottom(k) + 4 || c["ax"] < k["ax"] - 4 || right(c) > right(k) + 4 }
    # or a sibling text sits inside this frame, between its children (it reads as part of the same column)
    intruder = kids.any? { |o| !o.equal?(k) && o["t"] == "TEXT" && xov(o, k) >= o["w"] * 0.8 && yov(o, k) >= o["h"] * 0.8 }
    if (plain && spill) || (base && intruder && !spill)
      ex
    else
      [k]
    end
  end
end

def one_line?(n)
  return true if n['ar'] == 'WIDTH_AND_HEIGHT'
  dom = (n['seg'] || []).max_by { |sg| sg[0].size } or return false
  n['ar'] == 'HEIGHT' && n['h'] / (lh_ratio(dom[1], dom[3], dom[5]) * dom[3]) < 1.6
end

def organize(cb, kids)
  kids = unwrap_spill(kids)
  kids = kids.sort_by { |k| k['z'] }
  # a left-aligned text box that runs on into the column beside it (Figma boxes are often wider than their
  # words) is trimmed to stop short of that neighbour, so the two columns are not mistaken for one
  # (single-line text only: it never wraps on desktop, so trimming its box changes nothing there)
  kids.each do |t|
    next unless t['t'] == 'TEXT' && t['al'].to_s == 'LEFT' && one_line?(t)
    nb = kids.select { |o| !o.equal?(t) && o['t'] == 'TEXT' && o['ax'] > t['ax'] + 40 && o['ax'] < right(t) && yov(o, t) > 0 }
    t['w'] = [nb.map { |o| o['ax'] - t['ax'] - 8 }.min, t['w']].min if nb.any?
  end
  bgs, rest = kids.partition { |k| bg?(k, cb) }
  cand = rest.select { |a| can_contain?(a) }
  rest.each do |b|
    best = nil
    cand.each do |a|
      # a text box often runs wider than its words: one that starts inside a card but overhangs its right edge a little still belongs to it
      inside = contains?(a, b) || (b['t'] == 'TEXT' && contains?(a, b.merge('w' => [right(a) - b['ax'], 0].max)) && right(b) - right(a) <= b['w'] * 0.25)
      next if a.equal?(b) || a['z'] >= b['z'] || !inside || (b['t'] != 'TEXT' && area(a) <= area(b) * 1.05)
      best = a if best.nil? || a['z'] > best['z'] # the shape drawn directly beneath it
    end
    b['_parent'] = best
  end
  rest.each { |b| (b['_parent']['_adopt'] ||= []) << b if b['_parent'] }
  top = rest.reject { |b| b['_parent'] }
  hidden, flow = top.partition { |n| reflow_hidden?(n, top, cb, bgs) }
  # a picture lying exactly under a later container becomes that container's background
  flow.select { |a| kids_of(a).any? }.each do |a|
    under = (flow + hidden).find do |b|
      b['z'] < a['z'] && kids_of(b).empty? && (image?(b) || b['t'] == 'SVG') &&
        (b['ax'] - a['ax']).abs < a['w'] * 0.03 && (right(b) - right(a)).abs < a['w'] * 0.03 &&
        (b['ay'] - a['ay']).abs < a['h'] * 0.05 && (bottom(b) - bottom(a)).abs < a['h'] * 0.05
    end
    next unless under
    (a['_bg'] ||= []) << under
    flow.delete(under)
    hidden.delete(under)
  end
  flow = icon_groups(flow)
  # big plain shapes that hold nothing are backdrops; drop them from the flow
  flow, junk = flow.partition do |n|
    kids_of(n).any? || n['t'] == 'TEXT' || n['t'] == 'SVG' || image?(n) || area(n) < 60_000 || n["nm"] =~ /photo|image|placeholder|portrait|tile|logo|card|input|field|textarea|select/i
  end
  [bgs, hidden + junk, flow]
end

def kids_of(n) (n['k'] || []) + (n['_adopt'] || []) end

# Overlapping small graphic pieces (an icon drawn as two vectors, a dot on a line) stay together
def icon_groups(flow)
  bits = flow.select { |n| n['t'] != 'TEXT' && kids_of(n).empty? && n['w'] < 160 && n['h'] < 160 && n['t'] != 'ICONS' }
  # a step number drawn on its circle joins it
  nums = flow.select { |n| n['t'] == 'TEXT' && text_of(n).strip =~ /\A\d{1,2}\z/ && bits.any? { |b| xov(b, n) >= n['w'] * 0.8 && yov(b, n) >= [n['h'], b['h']].min * 0.6 } }
  bits += nums
  return flow if bits.size < 2
  grp = {}
  bits.each { |b| grp[b.object_id] = [b] }
  bits.combination(2).each do |a, b|
    next unless xov(a, b) > 0 && yov(a, b) > 0
    ga = grp[a.object_id]; gb = grp[b.object_id]
    next if ga.equal?(gb)
    ga.concat(gb)
    gb.each { |m| grp[m.object_id] = ga }
  end
  groups = grp.values.uniq(&:object_id).select { |g| g.size > 1 }
  return flow if groups.empty?
  out = flow.dup
  groups.each do |g|
    x0 = g.map { |m| m['ax'] }.min; y0 = g.map { |m| m['ay'] }.min
    x1 = g.map { |m| right(m) }.max; y1 = g.map { |m| bottom(m) }.max
    node = { 'id' => g[0]['id'] + '-g', 't' => 'ICONS', 'nm' => 'icon', 'ax' => x0, 'ay' => y0, 'w' => x1 - x0, 'h' => y1 - y0,
             'z' => g.map { |m| m['z'] }.min, 'members' => g.sort_by { |m| m['z'] } }
    out = out.reject { |m| g.include?(m) } + [node]
  end
  out
end

def light_text?(nodes)
  nodes.any? do |n|
    if n['t'] == 'TEXT'
      n['seg'].any? { |sg| c = sg[4].split('/')[0]; c.size == 6 && c.scan(/../).map(&:hex).sum > 600 }
    else
      light_text?(kids_of(n).reject { |k| k['_parent'] && !k['_parent'].equal?(n) })
    end
  end
end

# ---------- flow grouping ----------
Unit = Struct.new(:kind, :items, :ax, :ay, :w, :h) do
  def [](k) { 'ax' => ax, 'ay' => ay, 'w' => w, 'h' => h }[k] end
end

def unit(kind, items)
  x0 = items.map { |i| i['ax'] }.min; y0 = items.map { |i| i['ay'] }.min
  x1 = items.map { |i| right(i) }.max; y1 = items.map { |i| bottom(i) }.max
  Unit.new(kind, items, x0, y0, x1 - x0, y1 - y0)
end

# visible width: a single-line left-aligned text box is often far wider than its words
def vw(n)
  return n['w'] if n.is_a?(Unit) || n['t'] != 'TEXT' || n['al'] != 'LEFT'
  d = n['seg'].max_by { |sg| sg[0].size }
  return n['w'] if n['h'] / (lh_ratio(d[1], d[3], d[5]) * d[3]) >= 1.6
  est = n['seg'].sum { |sg| sg[0].size * sg[3] * (sg[1] == 'Cormorant Garamond' ? 0.46 : 0.54) }
  [n['w'], est].min
end
def hgap(a, b) [a['ax'], b['ax']].max - [a['ax'] + vw(a), b['ax'] + vw(b)].min end
# o sits beside a (not in its column) and close to it
def beside?(o, a) g = hgap(o, a); g > 0 && g < 420 end

def small?(n, cb) n.is_a?(Unit) || n['t'] == 'TEXT' || (n['h'] < 160 && n['w'] < cb['w'] * 0.6) end

# can sit on one line with neighbours (links, pills, icons, short labels)
def inlineable?(n, cb)
  return false if n.is_a?(Unit) || n['h'] >= 70
  return true if cb['h'] < 130 # everything in a pill/button-sized box sits on one line
  return false if n['w'] >= cb['w'] * 0.45
  return true unless n['t'] == 'TEXT'
  d = n['seg'].max_by { |sg| sg[0].size }
  n['h'] / (lh_ratio(d[1], d[3], d[5]) * d[3]) < 1.6
end

def group_flow(cb, items)
  # form field: a label sitting right above its input box stays with it
  fields = []
  used_f = {}
  items.each do |lb|
    next unless !lb.is_a?(Unit) && lb["t"] == "TEXT" && lb["h"] < 60
    box = items.find { |o| !o.is_a?(Unit) && !used_f[o.object_id] && o["t"] != "TEXT" && o["nm"] =~ /input|field|select|textarea/i && (o["ax"] - lb["ax"]).abs <= 6 && (o["ay"] - bottom(lb)).between?(-2, 20) }
    next unless box
    used_f[box.object_id] = used_f[lb.object_id] = true
    fields << unit(:field, [lb, box])
  end
  items = items.reject { |m| used_f[m.object_id] } + fields unless fields.empty?
  # 0. tight columns (footer link lists, label/headline/body stacks): 3+ small items sharing a left edge
  sorted = items.sort_by { |n| [n['ay'], n['ax']] }
  seen = {}
  # small icons with a text beside them, 2+ sharing a left edge, are list bullets: keep them out of columns
  bul = items.select do |m|
    !m.is_a?(Unit) && m['t'] != 'TEXT' && m['w'] <= 40 && m['h'] <= 40 && graphic_only?(m) &&
      items.any? { |o| o['t'] == 'TEXT' && o['ax'] > m['ax'] && hgap(m, o).between?(0, 60) && ((o['ay'] + o['h'] / 2.0) - (m['ay'] + m['h'] / 2.0)).abs <= 14 }
  end
  bul.group_by { |m| (m['ax'] / 4).round }.each_value { |g| g.each { |m| seen[m.object_id] = true } if g.size >= 2 }
  cand = []
  sorted.each do |n|
    next if seen[n.object_id] || !small?(n, cb) || (n.is_a?(Unit) && n.kind == :field)
    col = [n]
    loop do
      last = col.last
      nxt = sorted.find do |m|
        next false if seen[m.object_id] || col.include?(m) || !small?(m, cb) || (m.is_a?(Unit) && m.kind == :field) || (m['ax'] - last['ax']).abs > 6
        g = m['ay'] - bottom(last)
        # text boxes are often taller than their words, so the next item may start inside the box above it
        (g >= -4 || (last['t'] == 'TEXT' && m['ay'] > last['ay'] + 20)) && g <= (last['t'] == 'TEXT' && m['t'] == 'TEXT' ? 60 : 48)
      end
      break unless nxt
      col << nxt
    end
    next unless col.size >= 3
    col.each { |m| seen[m.object_id] = true }
    cand << col
  end
  # repeated two-line columns side by side (award title over its source, stat over its label):
  # 2+ title/caption pairs whose tops line up each form a column
  pairs = []
  sorted.each do |n|
    next if seen[n.object_id] || !small?(n, cb) || n["t"] != "TEXT"
    m = sorted.find do |o|
      next false if o.equal?(n) || seen[o.object_id] || o.is_a?(Unit)
      next false unless (small?(o, cb) && o["t"] == "TEXT") || (o["t"] != "TEXT" && o["w"] < cb["w"] * 0.6 && (o["ax"] - n["ax"]).abs <= 6)
      g = o["ay"] - bottom(n)
      g >= -4 && g <= 40 && ((o["ax"] - n["ax"]).abs <= 6 || ((o["ax"] + o["w"] / 2.0) - (n["ax"] + n["w"] / 2.0)).abs <= 6)
    end
    pairs << [n, m] if m
  end
  pairs.group_by { |n, _| (n["ay"] / 8).round }.each_value do |grp|
    grp = grp.uniq { |n, m| [n.object_id, m.object_id] }
    next if grp.size < 2 || grp.flatten.map(&:object_id).uniq.size < grp.size * 2
    next if grp.combination(2).any? { |(a1, b1), (a2, b2)| xov(a1, a2) > 0 }
    grp.each do |n, m|
      next if seen[n.object_id] || seen[m.object_id]
      seen[n.object_id] = seen[m.object_id] = true
      cand << [n, m]
    end
  end
  # a "column" whose items each have a side partner outside any column is really table rows
  # (title | description): leave those to the row pass
  in_col = {}
  cand.each { |c| c.each { |m| in_col[m.object_id] = true } }
  # a column of bullet icons (check marks, numbers) with a line of text beside each: list rows, so
  # neither the icons nor their texts form columns
  bullet_text = {}
  bullet_pairs = []
  bullet_cols = cand.select do |c|
    g = c.reject { |m| m[%q(t)] == %q(TEXT) || m.is_a?(Unit) }
    next false if g.size < 2
    pairs = g.map do |m|
      o = items.find do |o|
        o['t'] == 'TEXT' && o['ax'] > m['ax'] && hgap(m, o).between?(0, 60) &&
          ((o['ay'] - m['ay']).abs <= 14 || (o['ay'] + o['h'] / 2.0 - m['ay'] - m['h'] / 2.0).abs <= 14)
      end
      o && [m, o]
    end.compact
    next false unless pairs.size * 2 >= g.size
    pairs.each { |_, o| bullet_text[o.object_id] = true }
    bullet_pairs.concat(pairs)
    true
  end
  cols = cand.reject do |c|
    next true if bullet_cols.include?(c) || c.count { |m| bullet_text[m.object_id] } * 2 >= c.size
    partners = []
    partnered = c.count do |m|
      o = items.find { |o| !in_col[o.object_id] && beside?(o, m) && (o['ay'] - m['ay']).abs <= 12 }
      partners << o if o
      o
    end
    # exception: a longer column where only half the items have partners, and those partners are
    # themselves stacked title/text pairs (two-column FAQ), is a real column beside another one
    stacked = partners.size >= 2 && partners.all? do |o|
      partners.any? { |p| !p.equal?(o) && (p['ax'] - o['ax']).abs <= 6 && ((p['ay'] - bottom(o)).between?(-4, 40) || (o['ay'] - bottom(p)).between?(-4, 40)) }
    end
    partnered * 2 > c.size || (partnered * 2 == c.size && !(c.size >= 4 && stacked))
  end
  # a long column whose middle run has partners beside it (two-up form fields next to a
  # second column): cut that run out so the two columns can sit side by side
  cols = cols.flat_map do |c|
    pi = c.each_index.select { |i| items.any? { |o| !c.include?(o) && beside?(o, c[i]) && (o["ay"] - c[i]["ay"]).abs <= 12 } }
    next [c] if c.size < 4 || pi.empty? || pi.size == c.size
    [c[0...pi.min], c[pi.min..pi.max], c[(pi.max + 1)..-1]].select { |seg| seg.size >= 2 }
  end
  taken = {}
  cols.each { |c| c.each { |m| taken[m.object_id] = true } }
  items = items.reject { |m| taken[m.object_id] } + cols.map { |c| unit(:stack, c) }
  # each bullet icon and its text travel together as one list row: also small icons outside any
  # detected column, when 2+ of them share a left edge and each has its text beside it
  mate_of = lambda do |m|
    items.find do |o|
      o[%q(t)] == %q(TEXT) && o[%q(ax)] > m[%q(ax)] && hgap(m, o).between?(0, 60) &&
        ((o[%q(ay)] - m[%q(ay)]).abs <= 14 || (o[%q(ay)] + o[%q(h)] / 2.0 - m[%q(ay)] - m[%q(h)] / 2.0).abs <= 14)
    end
  end
  icons = items.select { |m| !m.is_a?(Unit) && m[%q(t)] != %q(TEXT) && !taken[m.object_id] && m[%q(w)] <= 40 && m[%q(h)] <= 40 && graphic_only?(m) }
  icons.group_by { |m| (m[%q(ax)] / 4).round }.each_value do |grp|
    ps = grp.map { |m| (o = mate_of.(m)) && !taken[o.object_id] ? [m, o] : nil }.compact
    bullet_pairs.concat(ps) if ps.size >= 2
  end
  paired = {}
  bl = []
  bullet_pairs.each do |m, o|
    next if taken[m.object_id] || taken[o.object_id] || paired[m.object_id] || paired[o.object_id]
    paired[m.object_id] = paired[o.object_id] = true
    # a description right under the bullet text belongs to the same list item
    below = items.find { |q| q["t"] == "TEXT" && !q.equal?(o) && !paired[q.object_id] && !taken[q.object_id] && (q["ax"] - o["ax"]).abs <= 16 && (q["ay"] - bottom(o)).between?(-4, 14) && !bullet_pairs.any? { |_, oo| oo.equal?(q) } }
    if below
      paired[below.object_id] = true
      bl << unit(:bullet, [m, unit(:stack, [o, below])])
    else
      bl << unit(:bullet, [m, o])
    end
  end
  items = items.reject { |m| paired[m.object_id] } + bl

  # 1. inline runs: small items on the same line, side by side
  pool = items.sort_by { |n| [n['ay'], n['ax']] }
  units = []
  used = {}
  pool.each do |n|
    next if used[n.object_id]
    next units << n unless inlineable?(n, cb)
    line = pool.select do |m|
      !used[m.object_id] && inlineable?(m, cb) &&
        ((m['ay'] + m['h'] / 2.0) - (n['ay'] + n['h'] / 2.0)).abs <= 12
    end
    line = line.sort_by { |m| m['ax'] }
    line = [n] if line.each_cons(2).any? { |a, b| a["ax"] + vw(a) - b["ax"] > 2 }
    line.each { |m| used[m.object_id] = true }
    units << (line.size > 1 ? unit(:inline, line) : n)
  end

  # 2. column stacks: small units sharing a left edge (or a centre) with short gaps
  stacks = []
  units.sort_by { |u| [u['ay'], u['ax']] }.each do |u|
    unless small?(u, cb)
      stacks << [u]
      next
    end
    best = nil
    stacks.each do |s|
      last = s.last
      next unless small?(last, cb)
      gap = u['ay'] - (last['ay'] + last['h'])
      next unless gap >= -6 && gap <= 112
      same_left = (u['ax'] - last['ax']).abs <= 6
      same_mid = ((u['ax'] + u['w'] / 2.0) - (last['ax'] + last['w'] / 2.0)).abs <= 6
      next unless same_left || same_mid
      # both sit in table rows (a label beside each): keep them as separate rows
      side = ->(a) { units.select { |o| !o.equal?(a) && beside?(o, a) && yov(o, a) >= 0.4 * [o['h'], a['h']].min } }
      su = side.(u); sl = side.(last)
      # two-up form fields read row by row: a field with a partner beside it never joins a column
      fld = ->(x) { x.is_a?(Unit) && x.kind == :field }
      next if (fld.(u) && su.any? { |p| fld.(p) }) || (fld.(last) && sl.any? { |p| fld.(p) })
      next if su.any? { |p| sl.any? { |q| !p.equal?(q) && (p['ax'] - q['ax']).abs <= 6 } }
      # nothing else may sit between them in this column
      between = units.any? { |o| !s.include?(o) && !o.equal?(u) && o['ay'] >= bottom(last) - 2 && o['ay'] + o['h'] <= u['ay'] + 2 && xov(o, u) > 0 }
      next if between
      best = s if best.nil? || gap < (u['ay'] - bottom(best.last))
    end
    best ? best << u : stacks << [u]
  end
  units = stacks.map { |s| s.size > 1 ? unit(:stack, s) : s[0] }

  # 3. rows: units side by side
  rows = []
  units.sort_by { |u| [u['ay'], u['ax']] }.each do |u|
    row = rows.last
    if row
      band = unit(:band, row)
      ok = yov(u, band) >= 0.4 * [u['h'], band['h']].min && row.all? { |m| -hgap(m, u) < 0.3 * [vw(m), vw(u)].min }
      next row << u if ok
    end
    rows << [u]
  end
  rows.map { |rw| rw.sort_by { |u| u['ax'] } }
end

def row_kind(rw, cb)
  return :one if rw.size == 1
  return :inline if rw.all? { |u| u.is_a?(Unit) ? u.kind == :inline : inlineable?(u, cb) }
  # inside a button/pill-sized box (icon + label + arrow) everything stays on one line
  return :inline if cb['h'] < 130 && rw.all? { |u| u['h'] < 70 }
  # small icon + the text it marks (check-mark lists, numbered steps): keep them side by side
  return :bullet if rw.size == 2 && !rw[0].is_a?(Unit) && rw[0]['t'] != 'TEXT' && rw[0]['w'] <= 90 && rw[0]['h'] <= 90 && (rw[1].is_a?(Unit) || rw[1]['t'] == 'TEXT')
  ws = rw.map { |u| u['w'] }; hs = rw.map { |u| u['h'] }
  cards = rw.all? { |u| !u.is_a?(Unit) && u['t'] != 'TEXT' }
  # same-size buttons side by side are a button row, not a card grid
  return :inline if cards && hs.max < 90 && rw.size <= 4
  return :grid if cards && ws.max / ws.min <= 1.25 && hs.max / hs.min <= 1.45
  :split
end

# ---------- HTML ----------
def geom(n, pb)
  "--x:#{r(n['ax'] - pb['ax'])};--y:#{r(n['ay'] - pb['ay'])};--w:#{r(n['w'])};--h:#{r(n['h'])};z-index:#{n['z']}"
end

# Annual report covers are MULTIPLY-blended in Figma so their white backgrounds drop out
BLEND_MULTIPLY = %w[276:249 276:258 276:267 276:276 276:285 276:294 276:303 276:312 276:321 276:330 276:339 276:348].freeze

def deco_css(n)
  s = []
  s << "opacity:#{n['op']}" if n['op']
  s << "transform:#{n['tf']}" if n['tf'] # layer turned or mirrored in Figma
  s << 'mix-blend-mode:multiply' if BLEND_MULTIPLY.include?(n['id'])
  rd = n['r']
  if rd
    if rd.is_a?(Array) then s << 'border-radius:' + rd.map { |v| "calc(var(--s)*#{r([v, 9999].min)})" }.join(' ')
    else s << (rd < 9999 ? "border-radius:calc(var(--s)*#{r(rd)})" : 'border-radius:50%')
    end
  end
  if n['st']
    c, w, a = n['st']
    s << case a
         when 'INSIDE' then "box-shadow:inset 0 0 0 calc(var(--s)*#{r(w)}) #{color(c)}"
         when 'OUTSIDE' then "outline:calc(var(--s)*#{r(w)}) solid #{color(c)}"
         else "outline:calc(var(--s)*#{r(w)}) solid #{color(c)};outline-offset:calc(var(--s)*#{r(-w / 2.0)})"
         end
  end
  if n['sh'] && !(n['st'] && n['st'][2] == 'INSIDE')
    s << 'box-shadow:' + n['sh'].map { |x, y, b, c, sp| "calc(var(--s)*#{r(x)}) calc(var(--s)*#{r(y)}) calc(var(--s)*#{r(b)}) calc(var(--s)*#{r(sp)}) #{color(c)}" }.join(',')
  end
  s << 'overflow:hidden' if n['clip']
  s
end

# Per-node DM Sans optical size where Figma's line breaks show a non-auto value (measured by tools/calibrate_opsz.js)
OPSZ = JSON.parse(File.read('data/opsz.json'))

def text_html(n, pb, cls, extra, inlink)
  segs = n['seg']
  opv = OPSZ[n['id']]
  full = text_of(n)
  dom = segs.max_by { |sg| sg[0].size }
  dlh = lh_ratio(dom[1], dom[3], dom[5])
  al = { 'LEFT' => 'left', 'CENTER' => 'center', 'RIGHT' => 'right', 'JUSTIFIED' => 'justify' }[n['al']]
  ft, fm = fsizes(dom[3])
  lines = n['h'] / (dlh * dom[3])
  c = ['n', 't'] + cls
  c << 'one' if n['ar'] == 'WIDTH_AND_HEIGHT' || (n['ar'] == 'HEIGHT' && lines < 1.6)
  c << %q(nw) if full.strip !~ /\s/ && full.strip.size <= 10
  c << n['_acc'] if n['_acc']
  c << 'vc' if n['va'] == 'CENTER'
  c << 'vb' if n['va'] == 'BOTTOM'
  st = [geom(n, pb), "--fs:#{r(dom[3])};--ft:#{ft};--fm:#{fm};--op:#{opv || r([[dom[3], 9].max, 40].min)}", "line-height:#{dlh}", "text-align:#{al}", fontcss(dom[1], dom[2]).chomp(';')] + extra
  st += deco_css(n).select { |x| x.start_with?('opacity') }
  ex = TX[n['id']]
  span_html = lambda do |ch, fam, sty, fs, col, lh, ls, dec, cs, link|
    t1, m1 = fsizes(fs)
    css = fontcss(fam, sty) + "--fs:#{r(fs)};--ft:#{t1};--fm:#{m1};--op:#{opv || r([[fs, 9].max, 40].min)};line-height:#{lh_ratio(fam, fs, lh)};color:#{color(col)};"
    css += "letter-spacing:#{ls.is_a?(String) ? r(ls.to_f / 100) : r(ls.to_f / fs * 1000) / 1000.0}em;" if ls && ls != 0
    # an underlined word in a headline is the site's pink hand-drawn underline (class u, drawn in by the
    # motion layer); smaller underlined text (links, emails) keeps a plain underline
    hu = dec == 'U' && fs >= 40
    css += 'text-decoration:underline;text-decoration-thickness:0.06em;text-underline-offset:0.12em;' if dec == 'U' && !hu
    css += 'text-decoration:line-through;' if dec == 'S'
    css += 'text-transform:' + { 'U' => 'uppercase', 'L' => 'lowercase', 'T' => 'capitalize', 'S' => 'uppercase' }.fetch(cs, 'none') + ';' if cs && cs != 0
    t = h(ch)
    t = %(<a href="#{h(link)}"#{' target="_blank" rel="noopener"' unless link.start_with?('mailto:')}>#{t}</a>) if link && link != 0 && !inlink
    %(<span#{hu ? ' class="u"' : ''} style="#{css}">#{t}</span>)
  end
  if ex
    # one block per paragraph so Figma paragraph spacing / bullets can be applied
    paras = [[]]
    segs.each do |sg|
      parts = sg[0].split("\n", -1)
      parts.each_with_index do |pt, i|
        paras << [] if i > 0
        paras.last << sg.dup.tap { |x| x[0] = pt } unless pt.empty?
      end
    end
    paras.pop while paras.size > 1 && paras.last.empty?
    gap = ex[3] ? ex[2] : ex[0]
    spans = paras.map do |pa|
      body = pa.empty? ? '&#8203;' : pa.map { |sg| span_html.call(*sg) }.join
      %(<div class="para#{ex[3] ? ' li' : ''}" style="--pg:#{r(gap)}">#{body}</div>)
    end.join
  else
    spans = segs.map { |sg| span_html.call(*sg) }.join
  end
  inner =n['va'] && n['va'] != 'TOP' ? "<div>#{spans}</div>" : spans
  # only small text (nav, footer, inline 'more' links) links; headlines never do, only buttons
  hr = !inlink && full.size < 60 && dom[3] < 28 ? href_for(full) : nil
  attrs = %( data-id="#{n['id']}" data-ar="#{n['ar']}")
  key = full.strip
  attrs += %( data-menu="#{h(key)}") if MENU.key?(key) && n['ay'] < NAV_BOTTOM
  if hr
    ext = hr.start_with?('http') ? ' target="_blank" rel="noopener"' : ''
    %(<a class="#{(c + ['lk']).join(' ')}" href="#{hr}"#{ext}#{attrs} style="#{st.join(';')}">#{inner}</a>)
  else
    %(<div class="#{c.join(' ')}"#{attrs} style="#{st.join(';')}">#{inner}</div>)
  end
end

def svg_html(n, pb, cls, extra)
  sv = SV.fetch(n['id'], '').sub(/<svg([^>]*?) width="[^"]*" height="[^"]*"/) { %(<svg#{$1} width="100%" height="100%" preserveAspectRatio="#{n["w"] > 160 && n["h"] > 160 ? "xMidYMid slice" : "none"}" aria-hidden="true") }
  %(<div class="#{(%w[n sv fx] + cls).join(' ')}" style="#{([geom(n, pb)] + deco_css(n) + extra).join(';')}">#{sv}</div>)
end

# role: :bg, :hide, :flow;  fl: reflow vars for this node
def node_html(n, pb, role, extra = [], inlink = false)
  cls = []
  cls << 'bgl' if role == :bg
  cls << 'hr' if role == :hide
  cls << %q(fh) if role == :hide && n[%q(ay)] && bottom(n) <= NAV_BOTTOM # Figma header: replaced by the shared site header
  cls << %q(dec) if n[%q(nm)] =~ DECOR
  cls.concat(n['cls'].split) if n['cls'] # hooks set by an importer
  return text_html(n, pb, cls, extra, inlink) if n['t'] == 'TEXT'
  return svg_html(n, pb, cls, extra) if n['t'] == 'SVG'
  if n['t'] == 'ICONS'
    body = n['members'].map { |m| node_html(m, n, :flow, [], inlink) }.join
    return %(<div class="#{(%w[n ig] + cls).join(' ')}" style="#{([geom(n, pb)] + extra).join(';')}">#{body}</div>)
  end

  st = [geom(n, pb)] + deco_css(n)
  fill = img_fill(n)
  src = fill && imgsrc(fill['i'])
  if src
    st << "background-image:url('#{src}')"
    cls << 'img'
  else
    layers = bg_layers(n['f'] || [], n)
    st << 'background:' + layers.join(',') unless layers.empty?
  end
  kids = kids_of(n)
  tag = 'div'
  attrs = ''
  if kids.empty?
    cls += src ? %w[im] : %w[fx]
    cls << 'full' if src && pb['w'] && n['w'] >= pb['w'] * 0.45
    return %(<div class="#{(['n'] + cls).join(' ')}" style="#{(st + extra).join(';')}"#{src ? %( role="img" aria-label="#{h(n['nm'])}") : ''}></div>)
  end

  bgs, hidden, flow = organize(n, kids)
  texts = flow.select { |k| k['t'] == 'TEXT' }
  pill = flow.size == 1 && texts.size == 1 && n['h'] < 130 && bgs.none? { |b| image?(b) } &&(n['w'] < 700 || n['nm'] =~ /button|field|input/i)
  field = n['nm'] =~ /field|input/i
  if pill || n['nm'] =~ /button/i
    label = texts.map { |t| text_of(t) }.join(' ')
    label = n['nm'].split(':', 2)[1].to_s.strip if label.empty? && n['nm'].include?(':')
    if !inlink && !field && !label.empty?
      hr = href_for(label) || 'javascript:void(0)'
      tag = 'a'
      attrs = %( href="#{hr}") + (hr.start_with?('http') ? ' target="_blank" rel="noopener"' : '')
      cls << 'btn'
      inlink = true
    end
  end
  cls << 'c'
  cls << n['_acc'] if n['_acc']
  st << "--hc:#{r(n['_hc'])}" if n['_hc']
  # small picture-only frame (avatar, badge): keeps its size instead of stretching to the column
  has_text = lambda { |x| x["t"] == "TEXT" || kids_of(x).any? { |c| has_text.(c) } }
  cls << "sq" if n["w"] <= 200 && n["h"] <= 200 && !pill && !has_text.(n)
  # drawn widgets (embedded calendars, screenshots built from layers): keep the artboard layout,
  # scaled to the available width, instead of reflowing dozens of tiny pieces
  if n["nm"] =~ /^embed/i
    cls << "frz"
    st << "--zw:#{r(n["w"])}"
  end
  cls << (field ? 'field' : 'pill') if pill
  cls << 'sec' if n['w'] >= 2000
  cls << 'cimg' if src
  cls << 'dk' if bgs.any? { |b| image?(b) } && light_text?(flow)
  inner = ''
  if n['_bg']
    # picture that lay under this shape: draw it first, then this shape's own fill on top of it
    zero = { 'ax' => n['ax'], 'ay' => n['ay'], 'w' => n['w'], 'h' => n['h'] }
    inner += n['_bg'].map { |b| node_html(b, zero, :bg, [], inlink) }.join
    own = st.find { |x| x.start_with?('background:') }
    if own
      st.delete(own)
      inner += %(<div class="n bgl" style="--x:0;--y:0;--w:#{r(n['w'])};--h:#{r(n['h'])};#{own}"></div>)
    end
    cls << 'dk' if light_text?(flow) && n['_bg'].any? { |b| image?(b) || b['t'] == 'SVG' }
  end
  inner += bgs.map { |b| node_html(b, n, :bg, [], inlink) }.join
  inner += hidden.map { |b| node_html(b, n, :hide, [], inlink) }.join
  pad, body = flow_html(n, flow, inlink)
  inner += body
  if src && !pad.empty?
    ptv = pad[0][/[\d.]+/].to_f; pbv = pad[1][/[\d.]+/].to_f
    cls << 'jb' if ptv > pbv * 2 + 20
  end
  %(<#{tag} class="#{(['n'] + cls).join(' ')}"#{attrs} style="#{(st + extra + pad).join(';')}">#{inner}</#{tag}>)
end

# Flow children of container cb -> [padding vars for cb, html]
def flow_html(cb, flow, inlink)
  return [[], ''] if flow.empty?
  # photo collage (only pictures, mixed sizes): an even gallery grid once it has to reflow
  pic = ->(u) { !u.is_a?(Unit) && u["t"] != "TEXT" && ((kids_of(u).empty? && (image?(u) || u["nm"] =~ /image|photo|placeholder/i)) || (u["nm"] =~ /placeholder|^IMG\b/i && kids_of(u).all? { |c| c["t"] == "TEXT" })) }
  if flow.size >= 4 && flow.all?(&pic) &&
     flow.map { |u| [u["w"].round, u["h"].round] }.uniq.size > 1
    x0 = flow.map { |u| u["ax"] }.min; x1 = flow.map { |u| right(u) }.max
    y0 = flow.map { |u| u["ay"] }.min; y1 = flow.map { |u| bottom(u) }.max
    pad = ["--pt:#{r([y0 - cb["ay"], 0].max)}", "--pb:#{r([bottom(cb) - y1, 0].max)}", "--pl:#{r([x0 - cb["ax"], 0].max)}", "--pr:#{r([right(cb) - x1, 0].max)}"]
    cw = flow.map { |u| u["w"] }.min
    body = flow.sort_by { |u| [u["ay"], u["ax"]] }.map { |u| unit_html(u, cb, u, [], inlink) }.join
    return [pad, %(<div class="rg gal" style="--g:0;--gx:24;--gy:24;--cw:#{r(cw)};--n:#{flow.size}">#{body}</div>)]
  end
  rows = group_flow(cb, flow)
  # merge consecutive grid rows of the same card size
  merged = []
  rows.each do |rw|
    k = row_kind(rw, cb)
    k = :grid if cb["_lonegrid"] && k == :one
    prev = merged.last
    lone = k == :one && !rw[0].is_a?(Unit) && rw[0]['t'] != 'TEXT' && prev && prev[0] == :grid
    if (k == :grid || lone) && prev && prev[0] == :grid && (prev[1][0]['w'] - rw[0]['w']).abs < 30 && (prev[1][0]['h'] - rw[0]['h']).abs < 30
      prev[1] += rw
    else
      # last row frame holding a single card under full-width rows of cards: lay it out as a grid
      # so the card keeps the same column width as the cards above it
      u0 = rw[0]
      if k == :one && prev && prev[0] == :one && !u0.is_a?(Unit) && (u0["f"] || []).empty? && kids_of(u0).size == 1 &&
         kids_of(u0)[0]["t"] != "TEXT" && !prev[1][0].is_a?(Unit) && prev[1][0]["w"] >= u0["w"] * 2
        u0["_lonegrid"] = true
      end
      merged << [k, rw]
    end
  end
  all = merged.flat_map { |_, rw| rw }
  x0 = all.map { |u| u['ax'] }.min; x1 = all.map { |u| u['ax'] + u['w'] }.max
  y0 = all.map { |u| u['ay'] }.min; y1 = all.map { |u| u['ay'] + u['h'] }.max
  pad = ["--pt:#{r([y0 - cb['ay'], 0].max)}", "--pb:#{r([cb['ay'] + cb['h'] - y1, 0].max)}", "--pl:#{r([x0 - cb['ax'], 0].max)}", "--pr:#{r([cb['ax'] + cb['w'] - x1, 0].max)}"]
  inner = { 'ax' => x0, 'ay' => y0, 'w' => x1 - x0, 'h' => y1 - y0 }
  prev_bottom = y0
  html = merged.map do |k, rw|
    band = unit(:band, rw)
    # a block that sat beside the previous one in Figma (overlapping it vertically) needs real space once stacked
    g = band["ay"] < prev_bottom - 8 ? 64 : r([band["ay"] - prev_bottom, 0].max)
    prev_bottom = band['ay'] + band['h']
    pos = place_vars(band, inner)
    case k
    when :one
      unit_html(rw[0], cb, inner, ["--g:#{g}"], inlink)
    when :grid
      gx = rw.each_cons(2).map { |a, b| b['ax'] - (a['ax'] + a['w']) }.select(&:positive?).min || 24
      ys = rw.map { |u| u['ay'] }.uniq.sort
      gy = ys.size > 1 ? (ys[1] - ys[0] - rw[0]['h']) : gx
      body = rw.map { |u| unit_html(u, cb, u, [], inlink) }.join
      %(<div class="rg n#{rw.size}#{rw.map { |u| u['w'] }.min <= 460 && rw.map { |u| u['h'] }.max <= 320 ? ' nar' : ''}" style="--g:#{g};--gx:#{r(gx)};--gy:#{r([gy, 0].max)};--cw:#{r(rw.map { |u| u['w'] }.min)};--n:#{rw.size}">#{body}</div>)
    when :inline
      gx = rw.each_cons(2).map { |a, b| b['ax'] - (a['ax'] + a['w']) }.min || 16
      body = rw.map { |u| unit_html(u, cb, band, [], inlink) }.join
      %(<div class="ri#{cb['h'] < 130 ? ' rn' : ''} #{pos[:cls]}" style="--g:#{g};--gx:#{r([gx, 4].max)};#{pos[:vars]}">#{body}</div>)
    else
      gx = rw.each_cons(2).map { |a, b| b['ax'] - (a['ax'] + a['w']) }.min || 24
      body = rw.map { |u| unit_html(u, cb, band, ["--fw:#{r(u['w'])}"], inlink) }.join
      %(<div class="rs#{k == :bullet ? ' rb' : ''}" style="--g:#{g};--gx:#{r([gx, 16].max)};#{pos[:vars]}">#{body}</div>)
    end
  end.join
  [pad, html]
end

# alignment of a unit inside the flow box it lives in
def place_vars(u, box)
  ml = u['ax'] - box['ax']
  mr = (box['ax'] + box['w']) - (u['ax'] + u['w'])
  cls = if (ml - mr).abs < 16 && u['w'] < box['w'] * 0.92 then 'ac'
        elsif mr < 8 && ml > 40 then 'ae'
        else 'as'
        end
  { cls: cls, vars: "--ml:#{r([ml, 0].max)};--mr:#{r([mr, 0].max)}" }
end

def unit_html(u, cb, box, extra, inlink)
  pos = place_vars(u, box)
  if u.is_a?(Unit)
    sub = { 'ax' => u.ax, 'ay' => u.ay, 'w' => u.w, 'h' => u.h }
    prev = nil
    body = u.items.map do |m|
      g = prev ? r([m['ay'] - (prev['ay'] + prev['h']), 0].max) : 0
      prev = m
      if u.kind == :inline then unit_html(m, cb, sub, [], inlink)
      else unit_html(m, cb, sub, ["--g:#{g}"], inlink)
      end
    end.join
    if u.kind == :bullet
      gx = r([u.items[1][%q(ax)] - right(u.items[0]), 8].max)
      body = u.items.map { |m| unit_html(m, cb, sub, [], inlink) }.join
      return %(<div class="rs rb #{pos[:cls]}" style="--gx:#{gx};#{pos[:vars]};#{extra.join(%q(;))}">#{body}</div>)
    end
    if u.kind == :inline
      gx = u.items.each_cons(2).map { |a, b| b['ax'] - (a['ax'] + a['w']) }.min || 16
      return %(<div class="ri#{cb['h'] < 130 ? ' rn' : ''} #{pos[:cls]}" style="--gx:#{r([gx, 4].max)};#{pos[:vars]};#{extra.join(';')}">#{body}</div>)
    end
    return %(<div class="st #{pos[:cls]}" style="#{pos[:vars]};#{extra.join(';')}">#{body}</div>)
  end
  cls = u['t'] == 'TEXT' ? 'as' : pos[:cls] # text keeps its own Figma alignment
  node_html(u, cb, :flow, extra + [pos[:vars]], inlink).sub('class="n', %(class="#{cls} n))
end

# ---------- pages ----------
os = []
index = []
P.each do |pid, pg|
  slug = SLUG[pid] or next
  index << slug
  next if !ARGV.empty? && !ARGV.include?(slug)
  $z = 0
  root = { 'ax' => 0, 'ay' => 0, 'w' => pg['w'], 'h' => pg['h'], 'z' => 0 }
  fix_footer_logo(pg)
  pg['k'].each { |c| prep(c, 0, 0) }
  bgs, hidden, flow = organize(root, pg['k'])
  pad, body = flow_html(root, flow, false)
  html = bgs.map { |b| node_html(b, root, :bg) }.join + hidden.map { |b| node_html(b, root, :hide) }.join + body
  f = pg['f'] || [{ 's' => 'ffffff' }]
  pbg = bg_layers(f).join(',')
  pbg = '#fff' if pbg.empty?
  top = pad.empty? ? 0 : [pad[0][/[\d.]+/].to_f - 131, 0].max # space below the (desktop-only) Figma header
  File.write("site/pages/#{slug}.html", %(<div class="pg" style="--h:#{r(pg['h'])};--pt:#{r(top)};background:#{pbg}">#{html}</div>))
end
File.write('site/site.json', JSON.generate({ 'pages' => index, 'titles' => TITLE, 'menu' => MENU }))
total = Dir['site/pages/*.html'].sum { |f| File.size(f) } / 1000
puts "#{index.size} pages, #{total} KB"
