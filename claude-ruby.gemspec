# frozen_string_literal: true

require_relative "lib/claude/ruby/version"

Gem::Specification.new do |spec|
  spec.name = "claude-ruby"
  spec.version = Claude::Ruby::VERSION
  spec.authors = ["Web Ventures Ltd"]
  spec.email = ["gems@dev.webven.nz"]

  spec.summary     = "Deprecated unofficial Claude client. Use Anthropic's official 'anthropic' gem."
  spec.description = "This unofficial Ruby client for the Anthropic API is retired. For new development, install the 'anthropic' gem."
  spec.homepage = "https://github.com/webventures/claude-ruby.git"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.0.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/webventures/claude-ruby.git"
  spec.metadata["changelog_uri"] = "https://github.com/webventures/claude-ruby/blob/main/CHANGELOG.md"

  spec.post_install_message = <<~MSG
    ======================================================================
    DEPRECATION NOTICE: The 'claude-ruby' gem is deprecated.

    Anthropic now provides an official Ruby SDK. Please migrate to:
      gem install anthropic

    More info: https://github.com/anthropics/anthropic-sdk-ruby
    ======================================================================
  MSG

  spec.files = Dir.chdir(__dir__) do
    `git ls-files -z`.split("\x0").reject do |f|
      (f == __FILE__) || f.match(%r{\A(?:(?:bin|test|spec|features)/|\.(?:git|travis|circleci)|appveyor)})
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency 'httparty', '>= 0.24.0'
end
