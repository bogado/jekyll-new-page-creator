Gem::Specification.new do |s|
  s.name        = "jekyll_new_page"
  s.version     = "0.0.1"
  s.summary     = "Create a new page, based on a template stored on a '_template' directory."
  s.description = "Makes it easy to create a new page, without adding a bunch of boiler plate manually."
  s.authors     = ["Victor Bogado da Silva Lins"]
  s.email       = "victor@bogado.net"
  s.files       = [
    "lib",
    "lib/new_page",
    "lib/new_page/process_template.rb",
    "lib/new_page/input_hash.rb",
    "lib/jekyll_new_page.rb",
  ]
  s.homepage    =
    "https://www.github.com/bogado/jekyll-new-page-creator"
  s.license       = "MIT"
  s.requirements << 'reline'
  s.requirements << 'rb-readline'
  s.requirements << 'liquid'
  s.requirements << 'jekyll'
end

