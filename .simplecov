# frozen_string_literal: true

SimpleCov.coverage_dir('out/coverage')
SimpleCov.enable_coverage(:branch)
SimpleCov.primary_coverage(:branch)
SimpleCov.enable_coverage(:eval)
SimpleCov.formatters = [SimpleCov::Formatter::JSONFormatter.new(silent: true)]
# prepends with '.'
SimpleCov.skip('/ver')
SimpleCov.skip('/ut')
