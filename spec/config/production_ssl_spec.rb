# frozen_string_literal: true

require "json"
require "open3"

# Boots the app in the production environment in a subprocess (the SSL
# middleware is configured at boot, so it cannot be toggled inside the test
# process) and sends plain-HTTP requests without X-Forwarded-Proto through the
# full middleware stack, as a reverse proxy might.
RSpec.describe "production SSL configuration" do
  script = <<~RUBY
    require "rack/mock"
    result = {
      assume_ssl: Rails.application.config.assume_ssl,
      force_ssl: Rails.application.config.force_ssl,
      responses: ["/up", "/"].to_h do |path|
        status, headers, _body = Rails.application.call(Rack::MockRequest.env_for("http://coupons.example.com\#{path}", "HTTP_HOST" => "coupons.example.com"))
        [path, {status: status, hsts: headers["strict-transport-security"], location: headers["location"]}]
      end
    }
    puts "RESULT:" + JSON.generate(result)
  RUBY

  def boot_production(script, env)
    env = {
      "RAILS_ENV" => "production",
      "SECRET_KEY_BASE" => "test",
      "DATABASE_URL" => "sqlite3::memory:",
      "RAILS_LOG_LEVEL" => "fatal",
      "FORCE_SSL" => nil
    }.merge(env)
    output, status = Open3.capture2e(env, "bin/rails", "runner", script, chdir: Rails.root.to_s)
    expect(status).to be_success, output

    JSON.parse(output.lines.find { |line| line.start_with?("RESULT:") }.delete_prefix("RESULT:"), symbolize_names: true)
  end

  context "without FORCE_SSL (default)" do
    subject(:result) { boot_production(script, {}) }

    it "assumes SSL, sends HSTS and never redirects, so a proxy without X-Forwarded-Proto cannot loop" do
      expect(result).to include(assume_ssl: true, force_ssl: true)

      expect(result[:responses][:/]).to include(status: 301, location: "https://coupons.example.com/en/pages/home")
      expect(result[:responses][:/][:hsts]).to eq "max-age=31536000"

      expect(result[:responses][:"/up"]).to include(status: 200, location: nil)
      expect(result[:responses][:"/up"][:hsts]).to eq "max-age=31536000"
    end
  end

  context "with FORCE_SSL=false" do
    subject(:result) { boot_production(script, {"FORCE_SSL" => "false"}) }

    it "serves plain HTTP without HSTS" do
      expect(result).to include(assume_ssl: false, force_ssl: false)

      expect(result[:responses][:/]).to include(status: 301, location: "http://coupons.example.com/en/pages/home", hsts: nil)
      expect(result[:responses][:"/up"]).to include(status: 200, hsts: nil)
    end
  end
end
