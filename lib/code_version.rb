# frozen_string_literal: true

require "open3"

# The version shown in the footer. Sources, in order of precedence:
#
# 1. CODE_VERSION: set by the release workflow (Docker Hub images) to the
#    image tag, e.g. "metikular/coupon-store:v3.0.0". The tag is shown.
# 2. REVISION file in the app root: written by the Dockerfile at build time
#    from the GIT_SHA build arg, or from the .git directory in the build context.
# 3. GIT_SHA, GIT_REV (Dokku), SOURCE_COMMIT (Coolify) or SOURCE_VERSION
#    (Heroku-style) environment variables.
# 4. `git rev-parse` in the app root (checkouts that include .git).
#
# Returns nil if none of them is available; the footer then shows no version.
module CodeVersion
  # Older images set this as the default when no CODE_VERSION was given.
  PLACEHOLDER = "development"
  SHA_ENV_VARS = %w[GIT_SHA GIT_REV SOURCE_COMMIT SOURCE_VERSION].freeze
  SHORT_SHA_LENGTH = 7

  class << self
    def current
      return @current if defined?(@current)

      @current = compute
    end

    def compute(env: ENV, root: Rails.root)
      from_tag(env["CODE_VERSION"]) ||
        from_revision_file(root.join("REVISION")) ||
        from_env(env) ||
        from_git(root)
    end

    def reset!
      remove_instance_variable(:@current) if defined?(@current)
    end

    private

    # The release workflow passes the docker/metadata-action tags, which may be
    # quoted and contain several tags ("'metikular/coupon-store:v3.0.0"); the
    # first one wins.
    def from_tag(tag)
      tag = tag.to_s.delete("'\"").split.first
      return if tag.blank? || tag == PLACEHOLDER

      tag.split(":").last
    end

    def from_revision_file(path)
      shorten(File.read(path)) if File.file?(path)
    end

    def from_env(env)
      SHA_ENV_VARS.lazy.filter_map { |name| shorten(env[name]) }.first
    end

    def from_git(root)
      output, status = Open3.capture2e("git", "-C", root.to_s, "rev-parse", "HEAD")
      shorten(output) if status.success?
    rescue SystemCallError
      nil
    end

    def shorten(value)
      value = value.to_s.strip
      return if value.blank?

      value.match?(/\A\h{40}\z/) ? value.first(SHORT_SHA_LENGTH) : value
    end
  end
end
