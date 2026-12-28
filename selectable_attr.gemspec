# -*- encoding: utf-8 -*-
$LOAD_PATH.unshift(File.expand_path('lib', __dir__))
require 'selectable_attr/version'

Gem::Specification.new do |s|
  s.name        = "selectable_attr"
  s.version     = SelectableAttr::VERSION
  s.authors     = ["Takeshi Akima"]
  s.email       = "akm2000@gmail.com"
  s.summary     = "selectable_attr generates extra methods dynamically"
  s.description = "selectable_attr generates extra methods dynamically for attribute which has options"
  s.homepage    = "https://github.com/densya203/selectable_attr"
  s.licenses    = ["MIT"]

  s.required_ruby_version = ">= 3.1"
  s.require_paths = ["lib"]
  s.extra_rdoc_files = ["README.md"]
  # cwd に依存しないように gem のルートを基準にします
  s.files = Dir.chdir(__dir__) do
    Dir["lib/**/*.rb"] +
      %w[MIT-LICENSE README.md Rakefile init.rb selectable_attr.gemspec]
  end

  s.add_runtime_dependency "i18n"
  # Ruby 4.0 で default gem から外れたため、Bundler 経由で使うには明示が必要です
  s.add_runtime_dependency "logger"

  s.add_development_dependency "rake"
  s.add_development_dependency "rspec", "~> 3.13"
  s.add_development_dependency "rspec-its"
  s.add_development_dependency "activerecord"
  s.add_development_dependency "sqlite3"
  s.add_development_dependency "yard"
  s.add_development_dependency "simplecov"
end
