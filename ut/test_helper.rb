# frozen_string_literal: true
require 'simplecov'
SimpleCov.external_at_exit = true # don't move to .simplecov

require_relative '../lib/rb_falcon_logger'
#  require 'rb-falcon-logger'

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
