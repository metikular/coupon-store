# frozen_string_literal: true

require "rails_helper"

RSpec.describe "locales" do
  it "renders pages in a supported locale" do
    get "/en/pages/home"

    expect(response).to have_http_status :ok
  end

  it "returns 404 for an unsupported locale in the path" do
    get "/de/pages/home"

    expect(response).to have_http_status :not_found
  end

  it "returns 404 for an unsupported locale on a protected page" do
    get "/xx/coupons"

    expect(response).to have_http_status :not_found
  end

  it "returns 404 for an unsupported locale passed as a query parameter" do
    get "/users/sign_in", params: {locale: "de"}

    expect(response).to have_http_status :not_found
  end

  it "uses the default locale when no locale is given" do
    get "/users/sign_in"

    expect(response).to have_http_status :ok
  end
end
