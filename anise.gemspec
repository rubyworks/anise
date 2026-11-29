require_relative 'lib/anise/version'

Gem::Specification.new do |s|
  s.name        = 'anise'
  s.version     = Anise::VERSION
  s.summary     = 'Dynamic annotations for Ruby'
  s.description = 'Anise is an annotations system for the Ruby programming ' \
                  'language. Annotations are data attached at runtime to the ' \
                  'methods, attributes and other parts of a class or module.'

  s.authors  = ['Trans']
  s.email    = ['transfire@gmail.com']
  s.homepage = 'https://github.com/rubyworks/anise'
  s.license  = 'BSD-2-Clause'

  s.metadata = {
    'source_code_uri'   => 'https://github.com/rubyworks/anise',
    'bug_tracker_uri'   => 'https://github.com/rubyworks/anise/issues',
    'changelog_uri'     => 'https://github.com/rubyworks/anise/blob/master/HISTORY.md',
    'documentation_uri' => 'https://rubydoc.info/gems/anise'
  }

  s.required_ruby_version = '>= 3.1'

  s.files         = Dir['lib/**/*.rb', 'README.md', 'HISTORY.md', 'LICENSE.txt']
  s.require_paths = ['lib']

  s.add_development_dependency 'rake', '>= 13'
  s.add_development_dependency 'rubytest', '>= 0.11.1'
  s.add_development_dependency 'spectrum', '>= 0.2'
  s.add_development_dependency 'assay', '>= 0.5.1'
  s.add_development_dependency 'qed', '>= 3.0'
  s.add_development_dependency 'ae', '>= 1.9'
end
