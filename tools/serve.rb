# Local preview server for the prototype: serves site/ on port 8001 (all interfaces, so phones/tablets on the
# same Wi-Fi can open it) and tells browsers never to reuse an old copy, so every refresh shows the latest build.
# usage: ruby tools/serve.rb [port]
require 'webrick'
root = File.expand_path('../site', __dir__)
port = (ARGV[0] || 8001).to_i
srv = WEBrick::HTTPServer.new(Port: port, BindAddress: '0.0.0.0', DocumentRoot: root,
                              AccessLog: [], Logger: WEBrick::Log.new($stderr, WEBrick::Log::WARN))
class << srv
  def service(req, res)
    super
    res['Cache-Control'] = 'no-store, must-revalidate'
    res['Pragma'] = 'no-cache'
    res['Expires'] = '0'
    res.header.delete('etag'); res.header.delete('last-modified')
  end
end
trap('INT') { srv.shutdown }
trap('TERM') { srv.shutdown }
puts "Serving #{root} at http://localhost:#{port}"
srv.start
