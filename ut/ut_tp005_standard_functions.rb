# frozen_string_literal: true
require 'minitest/autorun'
require_relative 'test_helper'

###
# tp-005: standard calls
class Tp005StandardFunctions < Minitest::Test
  include TestHelper

  # --------------------
  def test_tp005_standard
    # verify all standard logger functions (compatibility with python calls)
    helper_cleanup
    log = FalconLogger.new(path: log_path)
    log.set_format('elapsed')
    log.debug('debug')
    log.info('info')
    log.warning('warning')
    log.error('error')
    log.critical('critical')
    log.term

    lines = helper_readlog
    assert_equal(6, lines.length)
    assert_match(/\s+DTS /, lines[0])
    assert_equal("00:00.000 DBG  debug\n", lines[1])
    assert_equal("00:00.000      info\n", lines[2])
    assert_equal("00:00.000 WARN warning\n", lines[3])
    assert_equal("00:00.000 ERR  error\n", lines[4])
    assert_equal("00:00.000 CRIT critical\n", lines[5])
  end
end
