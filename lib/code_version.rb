# frozen_string_literal: true

require "open3"

module CodeVersion
  LEGACY_DOCKERFILE_DEFAULT_VERSION = "development"
  SHA_ENV_VARS = %w[GIT_SHA GIT_REV SOURCE_COMMIT SOURCE_VERSION].freeze
  SHORT_SHA_LENGTH = 7

  class << self
    def current
      return @current if defined?(@current)

      @current = compute
    end

    def compute(env: ENV, root: Rails.root)
      from_image_tags(env["CODE_VERSION"]) ||
        from_revision_file(root.join("REVISION")) ||
        from_env(env) ||
        from_git(root)
    end

    def reset!
      remove_instance_variable(:@current) if defined?(@current)
    end

    private

    def from_image_tags(image_tags)
      image_tag = first_unquoted(image_tags)
      return if image_tag.blank? || image_tag == LEGACY_DOCKERFILE_DEFAULT_VERSION

      image_tag.split(":").last
    end

    def first_unquoted(list)
      list.to_s.delete("'\"").split.first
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
