# frozen_string_literal: true
require 'minitest/autorun'
require_relative 'test_helper'

###
# tp-010: ut mode with elapsed
class Tp010UtModeElapsed < Minitest::Test
  include TestHelper

  # --------------------
  def test_tp010_ut_elapsed
    # verify ut mode with elapsed format generates appropriate UT lines
    helper_cleanup
    log = FalconLogger.new(path: log_path, mode: 'ut')
    log.set_format('elapsed')
    log.set_verbose(true)

    log.ut_clear # not needed, used for coverage only

    i = 0
    log.start("#{i}:", 'start')
    log.line('line')
    log.highlight('highlight')
    log.ok('ok')
    log.err('err')
    log.warn('warn')
    log.bug('bug')
    log.dbg('dbg')
    log.raw('raw', 'line')

    # reset time to ensure dts is 00:00.000
    log.ut_start_time(Time.now)

    # enumerated lines
    log.output(nil, 'output (line none)')
    log.output(21, 'output (line 21)')
    log.output(22, 'output (line 22)')
    lines = ['num_output (line 1)', 'num_output (line 2)']
    log.num_output(lines)

    # condition checks lines
    log.check(true, 'check true')
    log.check(false, 'check false')
    lines = ['check_all (line 1)', 'check_all (line 2)']
    log.check_all(true, 'check_all true title', lines)
    log.check_all(false, 'check_all false title', lines)

    # json
    info = {
      key1: ['val1'],
    }
    log.json(info, 'json', 'list')

    # excp
    val = 5
    begin
      val /= 0
    rescue ZeroDivisionError => e
      log.exception(e, max_lines: 1)
    end

    # reset time to ensure dts is 00:00.000
    log.ut_start_time(Time.now)

    # hex
    val = [0x12, 0x13, 0x14]
    log.hex(val, 'hex 3 bytes')
    val = "\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0A\x0B\x0C\x0D\x0E\x0F\x10\x11\x12"
    log.hex(val, 'hex 18 bytes')
    val = 'abcd'
    log.hex(val, 'str 4 chars')
    integer_list = [72, 101, 108, 108, 111] # ASCII values for "Hello"
    val          = integer_list.pack('C*')
    log.hex(val, 'bytes 5 ints')

    # dts
    log.full_dts
    log.dot

    # standard
    log.debug('debug')
    log.info('info')
    log.warning('warning')
    log.error('error')
    log.critical('critical')

    # ensure does not fail, if these are called
    log.save
    log.term

    # ensure log is not created
    assert(!File.exist?(log_path))

    # ensure ut_lines
    assert_equal(47, log.ut_lines.length)
    # uncomment to debug
    # log.ut_lines.each_with_index do |line, posn|
    #   puts(format('%3d] %s', posn, line))
    # end

    grp = 0
    assert_equal('00:00.000 ==== 0: start', log.ut_lines[grp + 0])
    assert_equal('00:00.000      line', log.ut_lines[grp + 1])
    assert_equal('00:00.000 ---> highlight', log.ut_lines[grp + 2])
    assert_equal('00:00.000 OK   ok', log.ut_lines[grp + 3])
    assert_equal('00:00.000 ERR  err', log.ut_lines[grp + 4])
    assert_equal('00:00.000 WARN warn', log.ut_lines[grp + 5])
    assert_equal('00:00.000 BUG  bug', log.ut_lines[grp + 6])
    assert_equal('00:00.000 DBG  dbg', log.ut_lines[grp + 7])
    assert_equal('raw line', log.ut_lines[grp + 8])

    grp = 9
    assert_equal('00:00.000  --       output (line none)', log.ut_lines[grp + 0])
    assert_equal('00:00.000  --   21] output (line 21)', log.ut_lines[grp + 1])
    assert_equal('00:00.000  --   22] output (line 22)', log.ut_lines[grp + 2])
    assert_equal('00:00.000  --    1] num_output (line 1)', log.ut_lines[grp + 3])
    assert_equal('00:00.000  --    2] num_output (line 2)', log.ut_lines[grp + 4])

    grp = 14
    assert_equal('00:00.000 OK   check true', log.ut_lines[grp + 0])
    assert_equal('00:00.000 ERR  check false', log.ut_lines[grp + 1])
    assert_equal('00:00.000 OK   check_all true title: true', log.ut_lines[grp + 2])
    assert_equal('00:00.000 OK      - check_all (line 1)', log.ut_lines[grp + 3])
    assert_equal('00:00.000 OK      - check_all (line 2)', log.ut_lines[grp + 4])
    assert_equal('00:00.000 ERR  check_all false title: false', log.ut_lines[grp + 5])
    assert_equal('00:00.000 ERR     - check_all (line 1)', log.ut_lines[grp + 6])
    assert_equal('00:00.000 ERR     - check_all (line 2)', log.ut_lines[grp + 7])

    grp = 22
    assert_equal('00:00.000      json list', log.ut_lines[grp + 0])
    assert_equal('00:00.000  >   {', log.ut_lines[grp + 1])
    assert_equal('00:00.000  >     "key1": [', log.ut_lines[grp + 2])
    assert_equal('00:00.000  >       "val1"', log.ut_lines[grp + 3])
    assert_equal('00:00.000  >     ]', log.ut_lines[grp + 4])
    assert_equal('00:00.000  >   }', log.ut_lines[grp + 5])

    # excp
    grp = 28
    assert_equal('00:00.000 EXCP divided by 0', log.ut_lines[grp + 0])
    assert_equal('00:00.000 EXCP Backtrace:', log.ut_lines[grp + 1])
    assert(log.ut_lines[grp + 2].start_with?('00:00.000 EXCP    '))

    grp = 31
    assert_equal('00:00.000      hex 3 bytes', log.ut_lines[grp + 0])
    assert_equal('00:00.000          0 0x00: 12 13 14', log.ut_lines[grp + 1])
    assert_equal('00:00.000      hex 18 bytes', log.ut_lines[grp + 2])
    assert_equal('00:00.000          0 0x00: 01 02 03 04 05 06 07 08   09 0A 0B 0C 0D 0E 0F 10', log.ut_lines[grp + 3])
    assert_equal('00:00.000         16 0x10: 11 12', log.ut_lines[grp + 4])
    assert_equal('00:00.000      str 4 chars', log.ut_lines[grp + 5])
    assert_equal('00:00.000          0 0x00: 61 62 63 64', log.ut_lines[grp + 6])
    assert_equal('00:00.000      bytes 5 ints', log.ut_lines[grp + 7])
    assert_equal('00:00.000          0 0x00: 48 65 6C 6C 6F', log.ut_lines[grp + 8])

    grp = 40
    # UT doesn't do DTS, but does indicate it is a DTS line
    assert_equal('     DTS', log.ut_lines[grp + 0])
    assert_equal('.', log.ut_lines[grp + 1])

    grp = 42
    assert_equal('00:00.000 DBG  debug', log.ut_lines[grp + 0])
    assert_equal('00:00.000      info', log.ut_lines[grp + 1])
    assert_equal('00:00.000 WARN warning', log.ut_lines[grp + 2])
    assert_equal('00:00.000 ERR  error', log.ut_lines[grp + 3])
    assert_equal('00:00.000 CRIT critical', log.ut_lines[grp + 4])
  end
end
