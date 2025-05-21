# frozen_string_literal: true
require 'minitest/autorun'
require_relative 'test_helper'

###
# tp-017: verbosity
class Tp017Verbosity < Minitest::Test
  include TestHelper

  # --------------------
  def test_tp017_0verbosity
    # verify all functions with false verbosity still work
    helper_cleanup
    log = FalconLogger.new(path: log_path)
    log.set_format('elapsed')
    log.set_verbose(false)

    i = 0
    log.start("#{i}:", 'start')
    log.line("#{i}:", 'line')
    log.highlight("#{i}:", 'highlight')
    log.ok("#{i}:", 'ok')
    log.err("#{i}:", 'err')
    log.warn("#{i}:", 'warn')
    log.bug("#{i}:", 'bug')
    log.dbg("#{i}:", 'dbg')
    log.raw("#{i}:", 'raw', 'line')

    # enumerated lines
    log.output(nil, "#{i}:", 'output (line none)')
    log.output(21, "#{i}:", 'output (line 21)')
    log.output(22, "#{i}:", 'output (line 22)')
    lines = ["#{i}: num_output (line 1)", "#{i}: num_output (line 2)"]
    log.num_output(lines)

    # condition checks lines
    log.check(true, "#{i}:", 'check true')
    log.check(false, "#{i}:", 'check false')
    lines = ["#{i}: check_all (line 1)", "#{i}: check_all (line 2)"]
    log.check_all(true, 'check_all true title', lines)
    log.check_all(false, 'check_all false title', lines)

    # json
    info = {
      key1: ['val1'],
    }
    log.json(info, "#{i}:", 'json', 'list')

    # excp
    val = 5
    begin
      val /= 0
    rescue ZeroDivisionError => e
      log.exception(e, max_lines: 1)
    end

    # hex
    val = [0x12, 0x13, 0x14]
    log.hex(val, "#{i}:", 'hex 3 bytes')
    val = "\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0A\x0B\x0C\x0D\x0E\x0F\x10\x11\x12"
    log.hex(val, "#{i}:", 'hex 18 bytes')
    val = 'abcd'
    log.hex(val, "#{i}:", 'str 4 chars')
    integer_list = [72, 101, 108, 108, 111] # ASCII values for "Hello"
    val          = integer_list.pack('C*')
    log.hex(val, "#{i}:", 'bytes 5 ints')

    log.full_dts

    # standard
    log.debug('debug')
    log.info('info')
    log.warning('warning')
    log.error('error')
    log.critical('critical')

    log.term

    lines = helper_readlog
    assert_equal(12, lines.length)

    grp = 0
    # no auto DTS line here
    assert_equal("00:00.000 ERR  0: err\n", lines[grp + 1])
    assert_equal("00:00.000 BUG  0: bug\n", lines[grp + 2])

    # output related - none expected

    # check related
    grp = 3
    assert_equal("00:00.000 ERR  0: check false\n", lines[grp + 0])
    assert_equal("00:00.000 ERR  check_all false title: false\n", lines[grp + 1])
    assert_equal("00:00.000 ERR     - 0: check_all (line 1)\n", lines[grp + 2])
    assert_equal("00:00.000 ERR     - 0: check_all (line 2)\n", lines[grp + 3])

    # json - none expected

    # excp
    grp = 7
    assert_equal("00:00.000 EXCP divided by 0\n", lines[grp + 0])
    assert_equal("00:00.000 EXCP Backtrace:\n", lines[grp + 1])
    assert(lines[grp + 2].start_with?('00:00.000 EXCP    '))

    # hex - none expected

    # full_dts  none expected

    # standard
    grp = 10
    assert_equal("00:00.000 ERR  error\n", lines[grp + 0])
    assert_equal("00:00.000 CRIT critical\n", lines[grp + 1])
  end

  # --------------------
  def test_tp017_1verbosity_ut_mode_none
    # verify ut_mode with false verbosity works
    helper_cleanup
    log = FalconLogger.new(mode: 'ut')
    log.set_format('none')
    log.set_verbose(false)
    log.ut_clear

    log.start('start')
    log.line('line')
    log.highlight('highlight')
    log.ok('ok')
    log.err('err')
    log.warn('warn')

    log.check(false, 'check false')
    lines = ['check_all (line 1)', 'check_all (line 2)']
    log.check_all(false, 'check_all false title', lines)

    log.bug('bug')
    log.dbg('dbg')
    log.raw('raw', 'line')
    log.error('error')
    log.critical('critical')

    # excp
    val = 5
    begin
      val /= 0
    rescue ZeroDivisionError => e
      log.exception(e, max_lines: 1)
    end

    log.full_dts
    log.dot

    log.term

    # ensure log is not created
    assert(!File.exist?(log_path))
    # ensure ut_lines
    assert_equal(11, log.ut_lines.length)
    # uncomment to debug
    # log.ut_lines.each_with_index do |line, posn|
    #   puts(format('%3d] %s', posn, line))
    # end

    assert_equal('err', log.ut_lines[0])
    assert_equal('check false', log.ut_lines[1])

    assert_equal('check_all false title: false', log.ut_lines[2])
    assert_equal('   - check_all (line 1)', log.ut_lines[3])
    assert_equal('   - check_all (line 2)', log.ut_lines[4])

    assert_equal('bug', log.ut_lines[5])
    assert_equal('error', log.ut_lines[6])
    assert_equal('critical', log.ut_lines[7])

    assert_equal('divided by 0', log.ut_lines[8])
    assert_equal('Backtrace:', log.ut_lines[9])
    assert(log.ut_lines[10].start_with?('   '))
  end

  # --------------------
  def test_tp017_2verbosity_ut_mode_prefix
    # verify ut_mode with false verbosity works
    helper_cleanup
    log = FalconLogger.new(mode: 'ut')
    log.set_format('prefix')
    log.set_verbose(false)
    log.ut_clear

    log.start('start')
    log.line('line')
    log.highlight('highlight')
    log.ok('ok')
    log.err('err')
    log.warn('warn')

    log.check(false, 'check false')
    lines = ['check_all (line 1)', 'check_all (line 2)']
    log.check_all(false, 'check_all false title', lines)

    log.bug('bug')
    log.dbg('dbg')
    log.raw('raw', 'line')
    log.error('error')
    log.critical('critical')

    # excp
    val = 5
    begin
      val /= 0
    rescue ZeroDivisionError => e
      log.exception(e, max_lines: 1)
    end

    log.full_dts
    log.dot

    log.term

    # ensure log is not created
    assert(!File.exist?(log_path))
    # ensure ut_lines
    assert_equal(11, log.ut_lines.length)
    # uncomment to debug
    # log.ut_lines.each_with_index do |line, posn|
    #   puts(format('%3d] %s', posn, line))
    # end

    assert_equal('ERR  err', log.ut_lines[0])
    assert_equal('ERR  check false', log.ut_lines[1])

    assert_equal('ERR  check_all false title: false', log.ut_lines[2])
    assert_equal('ERR     - check_all (line 1)', log.ut_lines[3])
    assert_equal('ERR     - check_all (line 2)', log.ut_lines[4])

    assert_equal('BUG  bug', log.ut_lines[5])
    assert_equal('ERR  error', log.ut_lines[6])
    assert_equal('CRIT critical', log.ut_lines[7])

    assert_equal('EXCP divided by 0', log.ut_lines[8])
    assert_equal('EXCP Backtrace:', log.ut_lines[9])
    assert(log.ut_lines[10].start_with?('EXCP '))
  end

  # --------------------
  def test_tp017_3verbosity_ut_mode_elapsed
    # verify ut_mode with false verbosity works
    helper_cleanup
    log = FalconLogger.new(mode: 'ut')
    log.set_format('elapsed')
    log.set_verbose(false)
    log.ut_clear

    log.start('start')
    log.line('line')
    log.highlight('highlight')
    log.ok('ok')
    log.err('err')
    log.warn('warn')

    log.check(false, 'check false')
    lines = ['check_all (line 1)', 'check_all (line 2)']
    log.check_all(false, 'check_all false title', lines)

    log.bug('bug')
    log.dbg('dbg')
    log.raw('raw', 'line')
    log.error('error')
    log.critical('critical')

    # excp
    val = 5
    begin
      val /= 0
    rescue ZeroDivisionError => e
      log.exception(e, max_lines: 1)
    end

    log.full_dts
    log.dot

    log.term

    # ensure log is not created
    assert(!File.exist?(log_path))
    # ensure ut_lines
    assert_equal(11, log.ut_lines.length)
    # uncomment to debug
    # log.ut_lines.each_with_index do |line, posn|
    #   puts(format('%3d] %s', posn, line))
    # end

    assert_equal('00:00.000 ERR  err', log.ut_lines[0])
    assert_equal('00:00.000 ERR  check false', log.ut_lines[1])

    assert_equal('00:00.000 ERR  check_all false title: false', log.ut_lines[2])
    assert_equal('00:00.000 ERR     - check_all (line 1)', log.ut_lines[3])
    assert_equal('00:00.000 ERR     - check_all (line 2)', log.ut_lines[4])

    assert_equal('00:00.000 BUG  bug', log.ut_lines[5])
    assert_equal('00:00.000 ERR  error', log.ut_lines[6])
    assert_equal('00:00.000 CRIT critical', log.ut_lines[7])

    assert_equal('00:00.000 EXCP divided by 0', log.ut_lines[8])
    assert_equal('00:00.000 EXCP Backtrace:', log.ut_lines[9])
    assert(log.ut_lines[10].start_with?('00:00.000 EXCP '))
  end
end
