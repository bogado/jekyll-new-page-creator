require_relative 'lib/version'

Gem::Specification.new do |s|
  s.name        = NAME
  s.version     = VERSION
  s.summary     = "Create a new page, based on a template stored on a '_template' directory."
  s.description = "Makes it easy to create a new page, without adding a bunch of boiler plate manually."
  s.authors     = ["Victor Bogado da Silva Lins"]
  s.email       = "victor@bogado.net"
  s.required_ruby_version = '>=3.0'
  s.files       = [
    "bin/new_from_template",
    "lib",
    "lib/new_page",
    "lib/new_page/process_template.rb",
    "lib/new_page/input_hash.rb",
    "lib/jekyll_new_page.rb",
  ]
  s.executables = s.files.grep( %r/^bin\// ).map() { | f| File.basename f }
  s.homepage    = "https://www.github.com/bogado/jekyll-new-page-creator"
  s.license       = "MIT"
  s.requirements << 'reline'
  s.requirements << 'readline'
  s.requirements << 'liquid'
  s.requirements << 'jekyll'

  s.add_development_dependency(%q<bundler>)
  s.add_development_dependency(%q<test-unit>)
  s.add_development_dependency(%q<rake-compiler>)
end

