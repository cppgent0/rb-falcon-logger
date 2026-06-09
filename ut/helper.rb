# frozen_string_literal: true
require 'simplecov'
SimpleCov.command_name('ut')
SimpleCov.start do
  add_filter '/ut/' # Exclude UT files from coverage
end

require 'minitest/autorun'

# require 'rb-falcon-logger'
require_relative '../lib/rb_falcon_logger'

### helper functions
module TestHelper
  # --------------------
  def log_path
    File.join('out', 'ut.log')
  end

  # --------------------
  def helper_cleanup
    FileUtils.rm_f(log_path)
  end

  # --------------------
  def helper_readlog
    File.readlines(log_path)
  end
end
