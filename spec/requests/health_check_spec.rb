# frozen_string_literal: true

require "rails_helper"

RSpec.describe "health check" do
  it "responds with 200 at /up without authentication" do
    get "/up"

    expect(response).to have_http_status :ok
  end

  it "is reachable via the rails_health_check route helper" do
    expect(rails_health_check_path).to eq "/up"
  end
end
