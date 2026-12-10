# Run with the HTTPS origin assigned to your Render service before deploying this directory.
require "json"
require "uri"
origin = URI(ARGV.fetch(0))
abort "Expected the HTTPS origin of your Render web service" unless origin.is_a?(URI::HTTPS) &&
  origin.host&.match?(/\A[a-z0-9-]+\.onrender\.com\z/) && origin.userinfo.nil? &&
  ["", "/"].include?(origin.path) && !origin.query && !origin.fragment && origin.port == 443

config = {
  "framework" => nil,
  "rewrites" => [{ "source" => "/", "destination" => "https://#{origin.host}/" }, { "source" => "/:path*", "destination" => "https://#{origin.host}/:path*" }]
}
File.write(File.join(__dir__, "vercel.json"), JSON.pretty_generate(config) + "\n")
