# frozen_string_literal: true
require 'minitest/autorun'
require_relative 'test_helper'

###
# tp-020: invalid params
class Tp030ImmediateMode < Minitest::Test
  include TestHelper

  # --------------------
  def test_tp030_elapsed
    # verify logger functions
    helper_cleanup
    lines = get_lines('elapsed')

    assert_equal(48, lines.length)
    grp = 0
    # e.g.                   DTS  2025/05/11 13:25:47.965
    assert_match(/\s+DTS  \d\d\d\d\/\d\d\/\d\d \d\d:\d\d:\d\d\.\d\d\d/, lines[grp + 0])
    assert_equal('00:00.000 ==== 0: start', lines[grp + 1])
    assert_equal('     0: line', lines[grp + 2][10...])
    assert_equal('---> 0: highlight', lines[grp + 3][10...])
    assert_equal('OK   0: ok', lines[grp + 4][10...])
    assert_equal('ERR  0: err', lines[grp + 5][10...])
    assert_equal('WARN 0: warn', lines[grp + 6][10...])
    assert_equal('BUG  0: bug', lines[grp + 7][10...])
    assert_equal('DBG  0: dbg', lines[grp + 8][10...])
    assert_equal('0: raw line', lines[grp + 9])

    # output related
    grp = 10
    assert_equal(' --       0: output (line none)', lines[grp + 0][10...])
    assert_equal(' --   21] 0: output (line 21)', lines[grp + 1][10...])
    assert_equal(' --   22] 0: output (line 22)', lines[grp + 2][10...])
    assert_equal(' --    1] 0: num_output (line 1)', lines[grp + 3][10...])
    assert_equal(' --    2] 0: num_output (line 2)', lines[grp + 4][10...])

    # check related
    grp = 15
    assert_equal('OK   0: check true', lines[grp + 0][10...])
    assert_equal('ERR  0: check false', lines[grp + 1][10...])
    assert_equal('OK   check_all true title: true', lines[grp + 2][10...])
    assert_equal('OK      - 0: check_all (line 1)', lines[grp + 3][10...])
    assert_equal('OK      - 0: check_all (line 2)', lines[grp + 4][10...])
    assert_equal('ERR  check_all false title: false', lines[grp + 5][10...])
    assert_equal('ERR     - 0: check_all (line 1)', lines[grp + 6][10...])
    assert_equal('ERR     - 0: check_all (line 2)', lines[grp + 7][10...])

    # json
    grp = 23
    assert_equal('     0: json list', lines[grp + 0][10...])
    assert_equal(' >   {', lines[grp + 1][10...])
    assert_equal(' >     "key1": [', lines[grp + 2][10...])
    assert_equal(' >       "val1"', lines[grp + 3][10...])
    assert_equal(' >     ]', lines[grp + 4][10...])
    assert_equal(' >   }', lines[grp + 5][10...])

    assert_equal('     0: json string', lines[grp + 6][10...])
    assert_equal(' >   {', lines[grp + 7][10...])
    assert_equal(' >     "key2": [', lines[grp + 8][10...])
    assert_equal(' >       "val2"', lines[grp + 9][10...])
    assert_equal(' >     ]', lines[grp + 10][10...])
    assert_equal(' >   }', lines[grp + 11][10...])

    # excp
    grp = 35
    assert_equal('EXCP divided by 0', lines[grp + 0][10...])
    assert_equal('EXCP Backtrace:', lines[grp + 1][10...])
    assert(lines[grp + 2][10...].start_with?('EXCP    '))

    # hex
    grp = 38
    assert_equal('     0: hex 3 bytes', lines[grp + 0][10...])
    assert_equal('         0 0x00: 12 13 14', lines[grp + 1][10...])
    assert_equal('     0: hex 18 bytes', lines[grp + 2][10...])
    assert_equal('         0 0x00: 01 02 03 04 05 06 07 08   09 0A 0B 0C 0D 0E 0F 10', lines[grp + 3][10...])
    assert_equal('        16 0x10: 11 12', lines[grp + 4][10...])
    assert_equal('     0: str 4 chars', lines[grp + 5][10...])
    assert_equal('         0 0x00: 61 62 63 64', lines[grp + 6][10...])
    assert_equal('     0: bytes 5 ints', lines[grp + 7][10...])
    assert_equal('         0 0x00: 48 65 6C 6C 6F', lines[grp + 8][10...])

    grp = 47
    # full_dts e.g.   DTS  2025/05/11 13:25:47.965
    assert_match(/\s+ DTS  \d\d\d\d\/\d\d\/\d\d \d\d:\d\d:\d\d\.\d\d\d/, lines[grp + 0])
  end

  # --------------------
  def test_tp030_prefix
    # verify logger functions
    helper_cleanup
    lines = get_lines('prefix')

    assert_equal(47, lines.length)
    grp = 0
    assert_equal('==== 0: start', lines[grp + 0])
    assert_equal('     0: line', lines[grp + 1])
    assert_equal('---> 0: highlight', lines[grp + 2])
    assert_equal('OK   0: ok', lines[grp + 3])
    assert_equal('ERR  0: err', lines[grp + 4])
    assert_equal('WARN 0: warn', lines[grp + 5])
    assert_equal('BUG  0: bug', lines[grp + 6])
    assert_equal('DBG  0: dbg', lines[grp + 7])
    assert_equal('0: raw line', lines[grp + 8])

    # output related
    grp = 9
    assert_equal(' --       0: output (line none)', lines[grp + 0])
    assert_equal(' --   21] 0: output (line 21)', lines[grp + 1])
    assert_equal(' --   22] 0: output (line 22)', lines[grp + 2])
    assert_equal(' --    1] 0: num_output (line 1)', lines[grp + 3])
    assert_equal(' --    2] 0: num_output (line 2)', lines[grp + 4])

    # check related
    grp = 14
    assert_equal('OK   0: check true', lines[grp + 0])
    assert_equal('ERR  0: check false', lines[grp + 1])
    assert_equal('OK   check_all true title: true', lines[grp + 2])
    assert_equal('OK      - 0: check_all (line 1)', lines[grp + 3])
    assert_equal('OK      - 0: check_all (line 2)', lines[grp + 4])
    assert_equal('ERR  check_all false title: false', lines[grp + 5])
    assert_equal('ERR     - 0: check_all (line 1)', lines[grp + 6])
    assert_equal('ERR     - 0: check_all (line 2)', lines[grp + 7])

    # json
    grp = 22
    assert_equal('     0: json list', lines[grp + 0])
    assert_equal(' >   {', lines[grp + 1])
    assert_equal(' >     "key1": [', lines[grp + 2])
    assert_equal(' >       "val1"', lines[grp + 3])
    assert_equal(' >     ]', lines[grp + 4])
    assert_equal(' >   }', lines[grp + 5])

    assert_equal('     0: json string', lines[grp + 6])
    assert_equal(' >   {', lines[grp + 7])
    assert_equal(' >     "key2": [', lines[grp + 8])
    assert_equal(' >       "val2"', lines[grp + 9])
    assert_equal(' >     ]', lines[grp + 10])
    assert_equal(' >   }', lines[grp + 11])

    # excp
    grp = 34
    assert_equal('EXCP divided by 0', lines[grp + 0])
    assert_equal('EXCP Backtrace:', lines[grp + 1])
    assert(lines[grp + 2].start_with?('EXCP    '))

    # hex
    grp = 37
    assert_equal('     0: hex 3 bytes', lines[grp + 0])
    assert_equal('         0 0x00: 12 13 14', lines[grp + 1])
    assert_equal('     0: hex 18 bytes', lines[grp + 2])
    assert_equal('         0 0x00: 01 02 03 04 05 06 07 08   09 0A 0B 0C 0D 0E 0F 10', lines[grp + 3])
    assert_equal('        16 0x10: 11 12', lines[grp + 4])
    assert_equal('     0: str 4 chars', lines[grp + 5])
    assert_equal('         0 0x00: 61 62 63 64', lines[grp + 6])
    assert_equal('     0: bytes 5 ints', lines[grp + 7])
    assert_equal('         0 0x00: 48 65 6C 6C 6F', lines[grp + 8])

    grp = 46
    # full_dts e.g.   DTS  2025/05/11 13:25:47.965
    assert_match(/DTS  \d\d\d\d\/\d\d\/\d\d \d\d:\d\d:\d\d\.\d\d\d/, lines[grp + 0])
  end

  # --------------------
  def test_tp030_none
    # verify logger functions
    helper_cleanup
    lines = get_lines('none')

    assert_equal(47, lines.length)
    grp = 0
    assert_equal('0: start', lines[grp + 0])
    assert_equal('0: line', lines[grp + 1])
    assert_equal('0: highlight', lines[grp + 2])
    assert_equal('0: ok', lines[grp + 3])
    assert_equal('0: err', lines[grp + 4])
    assert_equal('0: warn', lines[grp + 5])
    assert_equal('0: bug', lines[grp + 6])
    assert_equal('0: dbg', lines[grp + 7])
    assert_equal('0: raw line', lines[grp + 8])

    # output related
    grp = 9
    assert_equal('     0: output (line none)', lines[grp + 0])
    assert_equal(' 21] 0: output (line 21)', lines[grp + 1])
    assert_equal(' 22] 0: output (line 22)', lines[grp + 2])
    assert_equal('  1] 0: num_output (line 1)', lines[grp + 3])
    assert_equal('  2] 0: num_output (line 2)', lines[grp + 4])

    # check related
    grp = 14
    assert_equal('0: check true', lines[grp + 0])
    assert_equal('0: check false', lines[grp + 1])
    assert_equal('check_all true title: true', lines[grp + 2])
    assert_equal('   - 0: check_all (line 1)', lines[grp + 3])
    assert_equal('   - 0: check_all (line 2)', lines[grp + 4])
    assert_equal('check_all false title: false', lines[grp + 5])
    assert_equal('   - 0: check_all (line 1)', lines[grp + 6])
    assert_equal('   - 0: check_all (line 2)', lines[grp + 7])

    # json
    grp = 22
    assert_equal('0: json list', lines[grp + 0])
    assert_equal('{', lines[grp + 1])
    assert_equal('  "key1": [', lines[grp + 2])
    assert_equal('    "val1"', lines[grp + 3])
    assert_equal('  ]', lines[grp + 4])
    assert_equal('}', lines[grp + 5])

    assert_equal('0: json string', lines[grp + 6])
    assert_equal('{', lines[grp + 7])
    assert_equal('  "key2": [', lines[grp + 8])
    assert_equal('    "val2"', lines[grp + 9])
    assert_equal('  ]', lines[grp + 10])
    assert_equal('}', lines[grp + 11])

    # excp
    grp = 34
    assert_equal('divided by 0', lines[grp + 0])
    assert_equal('Backtrace:', lines[grp + 1])
    assert('EXCP ', lines[grp + 2])

    # hex
    grp = 37
    assert_equal('0: hex 3 bytes', lines[grp + 0])
    assert_equal('    0 0x00: 12 13 14', lines[grp + 1])
    assert_equal('0: hex 18 bytes', lines[grp + 2])
    assert_equal('    0 0x00: 01 02 03 04 05 06 07 08   09 0A 0B 0C 0D 0E 0F 10', lines[grp + 3])
    assert_equal('   16 0x10: 11 12', lines[grp + 4])
    assert_equal('0: str 4 chars', lines[grp + 5])
    assert_equal('    0 0x00: 61 62 63 64', lines[grp + 6])
    assert_equal('0: bytes 5 ints', lines[grp + 7])
    assert_equal('    0 0x00: 48 65 6C 6C 6F', lines[grp + 8])

    grp = 46
    # full_dts e.g.   DTS  2025/05/11 13:25:47.965
    assert_match(/DTS  \d\d\d\d\/\d\d\/\d\d \d\d:\d\d:\d\d\.\d\d\d/, lines[grp + 0])
  end

  ###
  def get_lines(log_format)
    out, _err = capture_io do # rubocop:disable Metrics/BlockLength
      log = FalconLogger.new(mode: 'immediate')
      log.set_format(log_format)
      log.set_verbose(true)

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

      info = '{ "key2": ["val2"] }'
      log.json(info, "#{i}:", 'json', 'string')

      # excp
      val = 5
      begin
        val / 0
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

      log.save # redundant; only for coverage
      log.term
    end

    out.split("\n")
  end
end
