# frozen_string_literal: true

require "rails_helper"

RSpec.describe CodeVersion do
  let(:sha) { "0123456789abcdef0123456789abcdef01234567" }
  let(:root) { Pathname.new(Dir.mktmpdir) }

  after { FileUtils.remove_entry(root) }

  around do |example|
    ceiling = ENV["GIT_CEILING_DIRECTORIES"]
    ENV["GIT_CEILING_DIRECTORIES"] = root.realpath.dirname.to_s
    example.run
  ensure
    ENV["GIT_CEILING_DIRECTORIES"] = ceiling
  end

  def compute(env = {})
    described_class.compute(env:, root:)
  end

  def git(*args)
    system("git", "-C", root.to_s, *args, out: File::NULL, err: File::NULL, exception: true)
  end

  describe ".compute" do
    it "returns nil without any source" do
      expect(compute).to be_nil
    end

    context "with CODE_VERSION from the release workflow" do
      it "returns the image tag" do
        expect(compute("CODE_VERSION" => "metikular/coupon-store:v3.0.0")).to eq "v3.0.0"
      end

      it "handles the quoted value the workflow actually produces" do
        expect(compute("CODE_VERSION" => "'metikular/coupon-store:v3.0.0-rc1")).to eq "v3.0.0-rc1"
      end

      it "uses the first of several tags" do
        expect(compute("CODE_VERSION" => "'metikular/coupon-store:v3.1.0\nmetikular/coupon-store:latest'")).to eq "v3.1.0"
      end

      it "wins over a git revision" do
        root.join("REVISION").write("#{sha}\n")

        expect(compute("CODE_VERSION" => "metikular/coupon-store:v3.0.0")).to eq "v3.0.0"
      end
    end

    it "ignores the old 'development' placeholder" do
      expect(compute("CODE_VERSION" => "development")).to be_nil
    end

    it "ignores a blank CODE_VERSION (Dockerfile default)" do
      root.join("REVISION").write("#{sha}\n")

      expect(compute("CODE_VERSION" => "")).to eq "0123456"
    end

    context "with a REVISION file written at build time" do
      it "returns the short SHA" do
        root.join("REVISION").write("#{sha}\n")

        expect(compute).to eq "0123456"
      end

      it "keeps an already short or custom value" do
        root.join("REVISION").write("abc1234\n")

        expect(compute).to eq "abc1234"
      end

      it "wins over environment variables" do
        root.join("REVISION").write("abc1234\n")

        expect(compute("GIT_REV" => sha)).to eq "abc1234"
      end
    end

    %w[GIT_SHA GIT_REV SOURCE_COMMIT SOURCE_VERSION].each do |name|
      it "returns the short SHA from #{name}" do
        expect(compute(name => sha)).to eq "0123456"
      end
    end

    context "with a git checkout" do
      before do
        git("init", "-q")
        git("-c", "user.name=Test", "-c", "user.email=test@example.com", "-c", "commit.gpgsign=false", "commit", "-q", "--allow-empty", "-m", "test")
      end

      it "returns the short SHA of HEAD" do
        head = `git -C #{root} rev-parse HEAD`.strip

        expect(compute).to eq head.first(7)
      end
    end
  end

  describe ".current" do
    after { described_class.reset! }

    it "is memoized" do
      described_class.reset!
      allow(described_class).to receive(:compute).and_return("abc1234")

      2.times { described_class.current }

      expect(described_class.current).to eq "abc1234"
      expect(described_class).to have_received(:compute).once
    end
  end
end
