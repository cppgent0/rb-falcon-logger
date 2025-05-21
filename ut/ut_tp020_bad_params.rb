# frozen_string_literal: true
require 'minitest/autorun'
require_relative 'test_helper'

###
# tp-020: invalid params
class Tp020BadParams < Minitest::Test
  include TestHelper

  # --------------------
  def test_tp020_invalid_params
    # verify logger functions
    helper_cleanup

    # verify max_entries must be greater than 0')
    helper_cleanup
    excp = assert_raises(Exception) do
      FalconLogger.new(path: log_path, max_entries: 0)
    end
    assert_equal('max_entries must be greater than 0', excp.message)
    lines = helper_readlog
    assert_equal(0, lines.length)

    # verify loop_delay must be 0.100 or greater')
    helper_cleanup
    excp = assert_raises(Exception) do
      FalconLogger.new(path: log_path, loop_delay: 0.00099)
    end
    assert_equal('loop_delay must be >= 0.001 seconds', excp.message)
    lines = helper_readlog
    assert_equal(0, lines.length)

    # verify set_format
    helper_cleanup
    excp = assert_raises(Exception) do
      log = FalconLogger.new
      log.set_format('bad_format')
    end
    assert_equal('Unknown format: "bad_format", choose "elapsed", "prefix" or "none"', excp.message)
    assert(!File.exist?(log_path))

    # verify mode
    helper_cleanup
    excp = assert_raises(Exception) do
      FalconLogger.new(mode: 'bad_mode')
    end
    assert_equal('Unknown mode: "bad_mode", choose "normal", "ut", "mock" or "null"', excp.message)
    assert(!File.exist?(log_path))

    # verify set_max_dots
    excp = assert_raises(Exception) do
      log = FalconLogger.new
      log.set_max_dots(0)
    end
    assert_equal('max_dots must be greater than 0', excp.message)
    assert(!File.exist?(log_path))
  end
end
