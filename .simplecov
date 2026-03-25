# frozen_string_literal: true

SimpleCov.start do
  puts 'simplecov start'
  coverage_dir('out/coverage')
  enable_coverage :branch
  primary_coverage :branch
  enable_coverage_for_eval
  # prepends with '.'
  add_filter '/ver'
  add_filter '/ut'
end
