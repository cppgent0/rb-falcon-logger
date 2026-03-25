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
  s.name        = 'rb_falcon_logger'
  s.version     = '0.3.1'
  s.description = 'fast logger with multiple modes and formats'
  s.author      = 'J. Arrizza'
  s.email       = 'cppgent0@gmail.com'
  s.homepage    = 'https://rubygems.org/gems/rb_falcon_logger'
  s.license     = 'MIT'
  s.metadata    = {
    'homepage_uri'    => 'https://arrizza.com/rb-falcon-logger',
    'source_code_uri' => 'https://bitbucket.org/arrizza-public/rb-falcon-logger/src/master',
  }
end
