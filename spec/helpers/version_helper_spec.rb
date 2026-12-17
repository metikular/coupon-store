# frozen_string_literal: true

require "rails_helper"

RSpec.describe VersionHelper do
  def code_version_for(value)
    allow(ENV).to receive(:[]).and_call_original
    allow(ENV).to receive(:[]).with("CODE_VERSION").and_return(value)

    helper.code_version
  end

  it "returns nil without a CODE_VERSION" do
    expect(code_version_for(nil)).to be_nil
  end

  it "returns nil for a blank CODE_VERSION" do
    expect(code_version_for(" ")).to be_nil
  end

  it "returns the tag of an image reference" do
    expect(code_version_for("metikular/coupon-store:v3.0.0")).to eq "v3.0.0"
  end

  it "handles a quoted image reference" do
    expect(code_version_for("'metikular/coupon-store:v3.0.0'")).to eq "v3.0.0"
  end

  it "handles the release workflow value cut off after the first of several tags" do
    expect(code_version_for("'metikular/coupon-store:v3.0.0-rc1")).to eq "v3.0.0-rc1"
  end

  it "uses the first of several image references" do
    expect(code_version_for("'metikular/coupon-store:v3.1.0\nmetikular/coupon-store:latest'")).to eq "v3.1.0"
  end

  it "returns a short git revision as is" do
    expect(code_version_for("abc1234")).to eq "abc1234"
  end

  it "shortens a full git revision" do
    expect(code_version_for("0123456789abcdef0123456789abcdef01234567")).to eq "0123456"
  end

  it "returns the Dockerfile default when no build argument was given" do
    expect(code_version_for("development")).to eq "development"
  end
end
