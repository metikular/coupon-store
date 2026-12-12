# frozen_string_literal: true

require "rails_helper"

RSpec.describe "importmap" do
  it "serves every pinned package from the app itself, not from a CDN" do
    remote = Rails.application.importmap.packages.values.select { |package| package.path.match?(%r{\A(https?:)?//}) }

    expect(remote.map(&:name)).to be_empty
  end

  it "serves @rails/ujs from vendor/javascript" do
    get root_path(locale: :en)
    follow_redirect! while response.redirect?

    expect(response.body).to match(%r{"@rails/ujs": "/assets/@rails--ujs-[0-9a-f]+\.js"})
    expect(response.body).not_to include("ga.jspm.io")
  end
end
