# Builds site/index.html (the homepage) from site/home/source.html, the Netlify prototype download:
# swaps its nav for the shared site header, points paths at home/, moves its desktop breakpoint to
# 1280px like the rest of the site, and sends its links/buttons to the matching prototype pages.
#   ruby tools/build_home.rb
require 'json'
Dir.chdir(File.expand_path('../site', __dir__))
s = File.read('home/source.html', encoding: 'utf-8')
def cut(s, a, b) i = s.index(a) or raise "nf #{a[0,60]}"; j = s.index(b, i) or raise "nf #{b[0,60]}"; s[0...i] + s[j..] end
def rep(s, a, b, all: false) s.include?(a) or raise "nf #{a[0,60]}"; all ? s.gsub(a) { b } : s.sub(a) { b } end
# files now live under home/
s = s.gsub(/(["'`(])assets\//) { "#{$1}home/assets/" }
s = rep(s, 'href="motion.css"', 'href="home/motion.css"')
s = rep(s, 'src="motion.js"', 'src="home/motion.js"')
# desktop layout starts at 1280px everywhere on the site (was 1200 here)
s = s.gsub('max-width:1199px', 'max-width:1279px').gsub('min-width:1200px', 'min-width:1280px').gsub('w>=1200', 'w>=1280').gsub('1200px and wider', '1280px and wider').gsub('Under 1200px', 'Under 1280px').gsub('(1200px and up)', '(1280px and up)')
# html.nz: the page scales itself with CSS zoom; old /#page links go to the page app
s = rep(s, '<html lang="en">', '<html lang="en" class="nz">')
pages = JSON.parse(File.read('site.json'))['pages'] - ['home']
s = rep(s, "<link rel=\"stylesheet\" href=\"home/motion.css\">",
  "<link rel=\"stylesheet\" href=\"home/motion.css\">\n<link rel=\"stylesheet\" href=\"chrome.css?v=2\">\n" \
  "<script>/* links to the old single-page address (/#bay-gala) open that page in app.html */\n" \
  "(function(){var p=#{pages.to_json},h=location.hash.slice(1);if(p.indexOf(h)>=0)location.replace('app.html'+location.search+'#'+h)})();</script>")
# the site header replaces this page's own nav
s = cut(s, '<header class="nav" id="nav">', '<main id="top">')
s = cut(s, "  // Nav\n", "  // Stub links")
s = s.sub(/\n<script async src="\/\.netlify\/scripts\/hud[^\n]*<\/script>/, '')
s = rep(s, '<footer id="contact">', '<footer id="site-footer">')
# every link and button that has a matching page in the prototype goes there
go = ->(el, slug) { el.sub(/ class="([^"]*)"/) { %( class="#{$1.split.reject { |c| c == 'stub' }.join(' ')}") }.sub(/ data-page="[^"]*"/, '').sub(/<(button|a)\b/) { "<#{$1} data-go=\"#{slug}\"" } }
map = {
  'data-donate="personal"' => 'individual-giving', 'data-donate="corporate"' => 'corporate-giving',
  'data-page="Upcoming Events"' => 'events', 'data-page="Start a Fundraiser"' => 'fundraise', 'data-page="Volunteer"' => 'volunteer',
  'data-page="About the Foundation"' => 'who-we-are', 'data-page="All Stories"' => 'community-impact', 'data-page="Contact Us"' => 'contact',
  'data-page="Individual Giving"' => 'individual-giving', 'data-page="Corporate Giving"' => 'corporate-giving',
  'data-page="Planned Giving"' => 'planned-giving', 'data-page="In-Kind Donations"' => 'in-kind-gifts', 'data-page="Shop for a Cause"' => 'shop-for-a-cause',
  'data-page="Annual Reports"' => 'annual-reports', 'data-page="Board of Directors"' => 'board-of-directors', 'data-page="Foundation Team"' => 'foundation-team',
  'data-page="Privacy Policy"' => 'privacy-policy', 'id="heroStory"' => 'story', 'id="openShare"' => 'share-your-story',
}
map.each do |attr, slug|
  n = 0
  s = s.gsub(/<(?:a|button)\b[^>]*#{Regexp.escape(attr)}[^>]*>/) { |el| n += 1; go.(el, slug) }
  raise "no match #{attr}" if n == 0
end
s = rep(s, '<a href="#about">Who We Are</a>', '<a href="#about" data-go="who-we-are">Who We Are</a>')
s = rep(s, '<a href="#impact">Our Impact</a>', '<a href="#impact" data-go="community-impact">Our Impact</a>')
s = rep(s, '<a href="#stories">Patient Stories</a>', '<a href="#stories" data-go="community-impact">Patient Stories</a>')
s = rep(s, '`<button class="story" data-story="${i}">', '`<button class="story" data-story="${i}" data-go="story">')
# shared header + link handling: runs in the capture phase, before this page's own dialog handlers
s = rep(s, "<script src=\"home/motion.js\"></script>",
  "<script src=\"home/motion.js\"></script>\n<script src=\"chrome.js?v=2\"></script>\n<script>\n" \
  "/* links into the rest of the prototype; real URLs on <a>, so hovering shows where they go */\n" \
  "document.querySelectorAll('a[data-go]').forEach(a=>a.href=Chrome.link(a.dataset.go));\n" \
  "document.addEventListener('click',e=>{const el=e.target.closest('[data-go]');if(!el||e.metaKey||e.ctrlKey)return;e.preventDefault();e.stopPropagation();location.href=Chrome.link(el.dataset.go)},true);\n" \
  "Chrome.setCurrent('home');\n</script>")
File.write('index.html', s)
puts s.scan(/data-go="[^"]*"/).group_by(&:itself).map { |k, v| [k, v.size] }.inspect
puts "stubs left: " + s.scan(/<[^>]*\bstub\b[^>]*>/).map { |x| x[/data-page="[^"]*"/] }.inspect
s = File.read('index.html', encoding: 'utf-8')
s = s.sub("<div class=\"proto\">Prototype</div>\n", '').sub('<title>Sacred Heart Foundation Prototype</title>', '<title>Home — Sacred Heart Foundation</title>')
File.write('index.html', s)
