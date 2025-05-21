# frozen_string_literal: true
require 'minitest/autorun'
require_relative 'test_helper'

###
# tp-018: dot
class Tp018Dot < Minitest::Test
  include TestHelper

  # --------------------
  def test_tp018_dot
    # verify dot behaviors
    helper_cleanup
    log = FalconLogger.new(path: log_path)
    log.set_format('elapsed')
    log.set_verbose(true)
    log.set_max_dots(3)
    log.start('start')
    log.dot
    log.dot
    log.dot
    log.dot
    log.dot
    log.start('end')

    log.save # redundant; only for coverage
    log.term

    lines = helper_readlog
    assert_equal(5, lines.length)
    assert_match(/\s+DTS  \d\d\d\d\/\d\d\/\d\d \d\d:\d\d:\d\d\.\d\d\d/, lines[0])
    assert_equal("00:00.000 ==== start\n", lines[1])
    assert_equal("...\n", lines[2])
    assert_equal("..\n", lines[3])
    assert_equal("00:00.000 ==== end\n", lines[4])
  end

  # --------------------
  def test_tp018_dot_speed
    # check dots are fast
    log = FalconLogger.new(path: log_path)
    log.set_format('elapsed')
    log.set_verbose(true)
    log.set_max_dots(3)
    start_time = Time.now
    log.start('start')
    log.dot
    log.dot
    log.dot
    log.dot
    log.dot
    log.dot
    log.dot
    log.dot
    log.dot
    log.dot
    log.start('end')
    end_time = Time.now

    log.term

    lines   = helper_readlog
    elapsed = end_time - start_time
    assert_equal(7, lines.length)
    # faster than 100uS
    assert_operator(elapsed, :<, 0.000100)
  end
end
