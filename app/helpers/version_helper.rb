# frozen_string_literal: true

module VersionHelper
  FULL_GIT_SHA = /\A\h{40}\z/
  SHORT_GIT_SHA_LENGTH = 7

  def code_version
    first_image_tag = ENV["CODE_VERSION"].to_s.delete("'\"").split.first
    return if first_image_tag.blank?

    version = first_image_tag.split(":").last
    version.match?(FULL_GIT_SHA) ? version.first(SHORT_GIT_SHA_LENGTH) : version
  end
end
