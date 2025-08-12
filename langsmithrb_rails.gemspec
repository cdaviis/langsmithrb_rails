# frozen_string_literal: true

require_relative "lib/langsmithrb_rails/version"

Gem::Specification.new do |spec|
  spec.name = "langsmithrb_rails"
  spec.version = LangsmithrbRails::VERSION
  spec.authors = ["Protocol Grid"]
  spec.email = ["info@protocolgrid.com"]

  spec.summary = "Rails integration for LangSmith tracing and monitoring"
  spec.description = "Seamlessly integrate LangSmith tracing and monitoring into your Rails applications"
  spec.homepage = "https://github.com/protocolgrid/langsmithrb_rails"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 2.7.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/protocolgrid/langsmithrb_rails"
  spec.metadata["changelog_uri"] = "https://github.com/protocolgrid/langsmithrb_rails/blob/main/CHANGELOG.md"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  spec.files = Dir.chdir(__dir__) do
    `git ls-files -z`.split("\x0").reject do |f|
      (File.expand_path(f) == __FILE__) || f.start_with?(*%w[bin/ test/ spec/ features/ .git .circleci appveyor])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Dependencies
  spec.add_dependency "langsmithrb", "~> 0.1.0"
  spec.add_dependency "rails", ">= 6.0.0"
  
  # Development dependencies
  spec.add_development_dependency "rspec", "~> 3.0"
  spec.add_development_dependency "rspec-rails", "~> 6.0"
  spec.add_development_dependency "generator_spec", "~> 0.9"
  spec.add_development_dependency "yard", "~> 0.9"
  spec.add_development_dependency "rubocop", "~> 1.50"
  spec.add_development_dependency "rubocop-rspec", "~> 2.22"
  spec.add_development_dependency "rubocop-rails", "~> 2.19"
  spec.add_development_dependency "simplecov", "~> 0.22.0"
end
