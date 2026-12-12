# frozen_string_literal: true

module VersionHelper
  def code_version
    CodeVersion.current
  end
end
