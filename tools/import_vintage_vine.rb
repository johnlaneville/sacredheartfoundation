#!/usr/bin/env ruby
# Vintage & Vine pages (main, Sip, Savor, Support, Stay): turns the Figma export in data/vintage_vine_figma.json into
# pages in data/site_pages.json, so tools/render.rb lays them out like the rest of the site.
#   ruby tools/import_vintage_vine.rb && ruby tools/render.rb vintage-and-vine vintage-and-vine-sip vintage-and-vine-savor vintage-and-vine-support vintage-and-vine-stay
# The export holds each page's sections; the header and footer are the ones every event page shares (Golf Classic's).
require 'json'
Dir.chdir(File.expand_path('..', __dir__))
X = JSON.parse(File.read('data/vintage_vine_figma.json'))
D = JSON.parse(File.read('data/site_pages.json'))
SV = JSON.parse(File.read('data/site_svgs.json'))
GR = JSON.parse(File.read('data/gradients.json'))
GOLF = D.fetch('246:893')
IMG = X.fetch('images')
CROPPED = { '459:293' => 'vv-celebration-wide' } # photos cropped inside their Figma frame
# "Book Now" goes to each hotel. Hilton's 2026 group page and the email-filter link for Fairfield on the old site are not used.
BOOK = {
  'Oyster Bay' => 'https://www.stayoysterbay.com/',
  'Hilton' => 'https://www.hilton.com/en/hotels/pnspehf-hilton-pensacola-beach/',
  'Holiday Inn' => 'https://www.ihg.com/holidayinnresorts/hotels/us/en/pensacola-beach/pnspb/hoteldetail?qSlH=PNSPB&qGrpCd=WOW',
  'Fairfield' => 'https://www.marriott.com/en-us/hotels/pnsfb-fairfield-inn-and-suites-pensacola-beach/overview/'
}
ALT = {
  'Hero photo' => 'Wine glass on the rail overlooking the ballpark', 'Previous year photo 1' => 'Guests talking under the tents',
  'Previous year photo 2' => 'Guest holding a tasting glass', 'Previous year photo 3' => 'Fresh oysters on ice',
  'Previous year photo 4' => 'Event tote bag on the stadium field', 'Previous year photo 5' => 'Dinner under string lights at sunset',
  'Photo: Pensacola map' => 'Downtown Pensacola from the air'
}

def frame(id, nm, kids)
  x = kids.map { |k| k['x'] }.min; y = kids.map { |k| k['y'] }.min
  w = kids.map { |k| k['x'] + k['w'] }.max - x; h = kids.map { |k| k['y'] + k['h'] }.max - y
  kids.each { |k| k['x'] -= x; k['y'] -= y }
  { 'id' => id, 't' => 'FRAME', 'nm' => nm, 'x' => x, 'y' => y, 'w' => w, 'h' => h, 'k' => kids }
end

def conv(n, hotel = nil)
  return nil if n['nm'] == 'Space' # auto-layout spacers
  return nil if n['nm'] == 'Leaf branch pattern' && n['k'].size == 1 # its line art was removed; only the white backing is left
  hotel = n['nm'] if n['nm'].start_with?('Hotel:')
  (n['f'] || []).each do |f|
    f['i'] = CROPPED[n['id']] || (n['nm'] == 'Stay photo' ? 'vv-stay-card' : IMG.fetch(f['i'])) if f['i']
    if (gt = f.delete('gt')) then GR[n['id']] = gt end
  end
  n['f'] ||= [{ 's' => n['seg'].max_by { |s| s[0].size }[4] }] if n['seg']
  if (rot = n.delete('rot')) # keep the unrotated box, centred where Figma draws it, and turn it in CSS
    deg, w, h, m = rot
    n['x'] += (n['w'] - w) / 2.0; n['y'] += (n['h'] - h) / 2.0; n['w'] = w; n['h'] = h
    n['tf'] = m[0][0] < 0 && m[1][1] > 0 ? 'scaleX(-1)' : "rotate(#{(-deg).round(2)}deg)"
  end
  n['nm'] = ALT[n['nm']] || n['nm'].sub(/\A(Photo|Logo): /, '')
  if n['nm'] == 'Link: Book Now'
    url = BOOK.find { |k, _| hotel.include?(k) }[1]
    n['seg'].each { |s| s[9] = url }
  end
  if n['nm'] == 'Sponsorship contact'
    n['seg'].each { |s| s[9] = "mailto:#{s[0]}" if s[0] =~ /\A\S+@\S+\z/ }
  end
  if n['id'] == '457:730' # the 1915 badge is loose rotated letters in Figma; use the flattened vector
    n.delete('k'); n['t'] = 'SVG'; n['nm'] = '1915 badge'
    SV[n['id']] = X['svgs'][n['id']]
  end
  # hooks for the tablet/phone rules in site/app.html ("Vintage & Vine pages")
  n['cls'] = 'vvw' if n['nm'] == 'Sponsor wall'
  n['cls'] = n['w'] < 600 ? 'vvl half' : 'vvl' if n['nm'].start_with?('Level:')
  n['cls'] = 'vvt half' if n['nm'].start_with?('Logo tile') && n['w'].between?(400, 600)
  n['cls'] = 'vvt' if n['nm'].start_with?('Logo tile') && n['w'] > 600
  n['nm'] = 'Embed: Sponsorship packets' if n['nm'] == 'Sponsorship packets' # stays one picture on phones
  if n['k']
    n['k'] = n['k'].map { |c| conv(c, hotel) }.compact
    if n['nm'] == 'Sponsor wall' # levels that share a line travel together
      n['k'] = n['k'].group_by { |c| c['y'] }.map { |y, g| g.size > 1 ? frame("#{n['id']}-l#{y.to_i}", 'Levels', g) : g[0] }
    end
    tiles, rest = n['k'].partition { |c| c['nm'].start_with?('Logo tile') && c['w'] < 300 }
    if tiles.size > 3 # walls of small tiles: one frame per line, so phones and tablets re-flow each as a grid
      rows = tiles.group_by { |c| c['y'] }.map { |y, g| frame("#{n['id']}-r#{y.to_i}", 'Row', g) }
      n['k'] = rest + rows
    end
  end
  n
end

X['svgs'].each { |id, s| SV[id] = s }
X['pages'].each do |id, p|
  secs = p['k'].map { |s| conv(s) }.compact
  secs.each { |s| s['nm'] = 'Section: Hotels' if s['nm'].start_with?('OPTION B') }
  nav = GOLF['k'].find { |k| k['nm'] == 'Nav' }
  footer = Marshal.load(Marshal.dump(GOLF['k'].find { |k| k['nm'] == 'Footer' }))
  footer['y'] = secs.map { |s| s['y'] + s['h'] }.max
  D[id] = { 'id' => id, 'nm' => p['nm'], 'w' => 2240, 'h' => footer['y'] + footer['h'], 'f' => p['f'], 'n' => secs.size + 2, 'k' => [nav, *secs, footer] }
end
File.write('data/site_pages.json', JSON.generate(D))
File.write('data/site_svgs.json', JSON.generate(SV))
File.write('data/gradients.json', JSON.generate(GR))
puts X['pages'].map { |id, p| "#{p['nm']}: #{D[id]['h'].round}px" }
