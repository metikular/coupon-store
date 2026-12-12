# frozen_string_literal: true

require "json"
require "open3"

RSpec.describe "production SSL configuration" do
  script = <<~RUBY
    require "rack/mock"
    result = {
      assume_ssl: Rails.application.config.assume_ssl,
      force_ssl: Rails.application.config.force_ssl,
      responses: ["/up", "/en/pages/home"].to_h do |path|
        status, headers, _body = Rails.application.call(Rack::MockRequest.env_for("http://coupons.example.com\#{path}", "HTTP_HOST" => "coupons.example.com"))
        [path, {status: status, hsts: headers["strict-transport-security"], location: headers["location"], set_cookie: Array(headers["set-cookie"]).join("\\n")}]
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

    result_line = output.lines.find { |line| line.start_with?("RESULT:") }
    expect(result_line).not_to be_nil, output

    JSON.parse(result_line.delete_prefix("RESULT:"), symbolize_names: true)
  end

  def home(result)
    result[:responses][:"/en/pages/home"]
  end

  def health_check(result)
    result[:responses][:"/up"]
  end

  shared_examples "HTTPS only" do
    it "treats plain HTTP requests as HTTPS, sends HSTS and marks the session cookie Secure" do
      expect(result).to include(assume_ssl: true, force_ssl: true)

      expect(home(result)).to include(status: 200, location: nil, hsts: "max-age=31536000")
      expect(home(result)[:set_cookie]).to match(/_session=.*; secure/i)

      expect(health_check(result)).to include(status: 200, location: nil, hsts: "max-age=31536000")
    end
  end

  context "without FORCE_SSL" do
    subject(:result) { boot_production(script, {}) }

    include_examples "HTTPS only"
  end

  context "with an empty FORCE_SSL" do
    subject(:result) { boot_production(script, {"FORCE_SSL" => ""}) }

    include_examples "HTTPS only"
  end

  context "with FORCE_SSL=false" do
    subject(:result) { boot_production(script, {"FORCE_SSL" => "false"}) }

    it "serves plain HTTP without HSTS and without Secure cookies" do
      expect(result).to include(assume_ssl: false, force_ssl: false)

      expect(home(result)).to include(status: 200, location: nil, hsts: nil)
      expect(home(result)[:set_cookie]).to match(/_session=/)
      expect(home(result)[:set_cookie]).not_to match(/; secure/i)

      expect(health_check(result)).to include(status: 200, location: nil, hsts: nil)
    end
  end
end
