# frozen_string_literal: true
Gem::Specification.new do |s|
  s.required_ruby_version = '>= 3.2.0'
  s.summary               = 'fast logger, several modes and formats'

  s.files = []
  s.files += Dir['lib/rb_falcon_logger.rb']
  s.files += Dir['lib/**/*.rb']
  s.files += ['README.md']
  s.files += ['LICENSE.txt']

  # s.add_dependency 'n/a'

  # common from here on
  s.name        = '$$mod_dir_name$$'
  s.version     = '$$version$$'
  s.description = '$$desc$$'
  s.author      = '$$author$$'
  s.email       = '$$email$$'
  s.homepage    = 'https://rubygems.org/gems/$$mod_dir_name$$'
  s.license     = '$$license$$'
  s.metadata    = {
    'homepage_uri'    => '$$web_url$$',
    'source_code_uri' => '$$source_url$$',
  }
end
