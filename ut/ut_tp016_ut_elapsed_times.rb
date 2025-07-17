# frozen_string_literal: true
require 'minitest/autorun'
require_relative 'test_helper'

###
# tp-016: ut mode with elapsed timing of DTS reported
class Tp016UtModeElapsedTimes < Minitest::Test
  include TestHelper

  # --------------------
  def test_tp016_0normal
    # verify ut mode with none format generates appropriate UT lines
    helper_cleanup
    log = FalconLogger.new(path: log_path, max_entries: 1, loop_delay: 0.001, mode: 'ut')
    log.set_format('none')
    log.set_verbose(true)

    # verify ut mode with elapsed format generates correct elapsed times
    helper_cleanup
    log = FalconLogger.new(path: log_path, mode: 'ut')
    log.set_format('elapsed')
    log.set_verbose(true)

    lineno = 0
    log.ok('ok')
    assert_equal('00:00.000 OK   ok', log.ut_lines[lineno])

    sleep(0.025)
    log.err('err')
    lineno += 1
    assert_equal('ERR  err', log.ut_lines[lineno][10...])
    # assert_equal('00:00.025 ERR  err', log.ut_lines[lineno])

    sleep(0.010)
    log.line('line')
    lineno += 1
    # these can be a millisecond or so off
    assert_equal('     line', log.ut_lines[lineno][10...])
    # assert_equal('00:00.035      line', log.ut_lines[lineno])

    sleep(0.100)
    log.warn('warn')
    lineno += 1
    assert_equal('WARN warn', log.ut_lines[lineno][10...])
    # assert_equal('00:00.135 WARN warn', log.ut_lines[lineno])

    # simulate an hour going by
    log.ut_start_time(Time.now - 3600)
    log.dbg('dbg')
    lineno += 1
    assert_equal('00:00.000 DBG  dbg', log.ut_lines[lineno])
  end

  # --------------------
  def test_tp016_1normal
    # verify normal mode with elapsed format generates correct elapsed times')
    helper_cleanup
    log = FalconLogger.new(path: log_path, max_entries: 1, loop_delay: 0.001, mode: 'normal')
    log.set_format('elapsed')
    log.set_verbose(true)

    log.ok('ok')
    sleep(0.025)
    log.err('err')

    sleep(0.010)
    log.line('line')

    sleep(0.100)
    log.warn('warn')

    sleep(0.100) # make sure thread catches up
    # simulate an hour going by
    log.ut_start_time(Time.now - 3600)
    log.dbg('dbg')

    log.save
    log.term

    lines = helper_readlog
    assert_equal(7, lines.length)
    # uncomment to debug
    # log.ut_lines.each_with_index do |line, posn|
    #   puts(format('%3d] %s', posn, line))
    # end

    assert_match(/\s+DTS  \d\d\d\d\/\d\d\/\d\d \d\d:\d\d:\d\d\.\d\d\d/, lines[0])
    assert_equal("00:00.000 OK   ok\n", lines[1])
    assert_equal("ERR  err\n", lines[2][10...])
    assert_in_delta(tm_to_float(lines[2][0..9]), 0.025, 0.005)
    # assert_equal("00:00.025 ERR  err\n", lines[2])
    assert_equal("     line\n", lines[3][10...])
    assert_in_delta(tm_to_float(lines[3][0..9]), 0.035, 0.009)
    # assert_equal("00:00.035      line\n", lines[3])
    assert_equal("WARN warn\n", lines[4][10...])
    assert_in_delta(tm_to_float(lines[4][0..9]), 0.135, 0.015)
    # assert_equal("00:00.135 WARN warn\n", lines[4])
    assert_match(/\s+DTS  \d\d\d\d\/\d\d\/\d\d \d\d:\d\d:\d\d\.\d\d\d/, lines[5])
    assert_equal("00:00.000 DBG  dbg\n", lines[6])
  end

  # --------------------
  def tm_to_float(tm_str)
    parts   = tm_str.split(':')
    minutes = Float(parts[0])
    seconds = Float(parts[1])
    minutes + seconds
    # puts("#{tm_str} => #{minutes + seconds} ")
  end
end
