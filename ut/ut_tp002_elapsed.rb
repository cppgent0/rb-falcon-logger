# frozen_string_literal: true
require 'minitest/autorun'
require_relative 'test_helper'

###
# tp-002: elapsed time and prefix in log lines
class Tp002Elapsed < Minitest::Test
  include TestHelper

  # --------------------
  def test_tp002_elapsed
    # verify logger functions
    helper_cleanup
    log = FalconLogger.new(path: log_path)
    log.set_format('elapsed')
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

    log.save # redundant; only for coverage
    log.term

    lines = helper_readlog
    assert_equal(48, lines.length)
    grp = 0
    # e.g.                   DTS  2025/05/11 13:25:47.965
    assert_match(/\s+DTS  \d\d\d\d\/\d\d\/\d\d \d\d:\d\d:\d\d\.\d\d\d/, lines[grp + 0])
    assert_equal("00:00.000 ==== 0: start\n", lines[grp + 1])
    assert_equal("00:00.000      0: line\n", lines[grp + 2])
    assert_equal("00:00.000 ---> 0: highlight\n", lines[grp + 3])
    assert_equal("00:00.000 OK   0: ok\n", lines[grp + 4])
    assert_equal("00:00.000 ERR  0: err\n", lines[grp + 5])
    assert_equal("00:00.000 WARN 0: warn\n", lines[grp + 6])
    assert_equal("00:00.000 BUG  0: bug\n", lines[grp + 7])
    assert_equal("00:00.000 DBG  0: dbg\n", lines[grp + 8])
    assert_equal("0: raw line\n", lines[grp + 9])

    # output related
    grp = 10
    assert_equal("00:00.000  --       0: output (line none)\n", lines[grp + 0])
    assert_equal("00:00.000  --   21] 0: output (line 21)\n", lines[grp + 1])
    assert_equal("00:00.000  --   22] 0: output (line 22)\n", lines[grp + 2])
    assert_equal("00:00.000  --    1] 0: num_output (line 1)\n", lines[grp + 3])
    assert_equal("00:00.000  --    2] 0: num_output (line 2)\n", lines[grp + 4])

    # check related
    grp = 15
    assert_equal("00:00.000 OK   0: check true\n", lines[grp + 0])
    assert_equal("00:00.000 ERR  0: check false\n", lines[grp + 1])
    assert_equal("00:00.000 OK   check_all true title: true\n", lines[grp + 2])
    assert_equal("00:00.000 OK      - 0: check_all (line 1)\n", lines[grp + 3])
    assert_equal("00:00.000 OK      - 0: check_all (line 2)\n", lines[grp + 4])
    assert_equal("00:00.000 ERR  check_all false title: false\n", lines[grp + 5])
    assert_equal("00:00.000 ERR     - 0: check_all (line 1)\n", lines[grp + 6])
    assert_equal("00:00.000 ERR     - 0: check_all (line 2)\n", lines[grp + 7])

    # json
    grp = 23
    assert_equal("00:00.000      0: json list\n", lines[grp + 0])
    assert_equal("00:00.000  >   {\n", lines[grp + 1])
    assert_equal("00:00.000  >     \"key1\": [\n", lines[grp + 2])
    assert_equal("00:00.000  >       \"val1\"\n", lines[grp + 3])
    assert_equal("00:00.000  >     ]\n", lines[grp + 4])
    assert_equal("00:00.000  >   }\n", lines[grp + 5])

    assert_equal("00:00.000      0: json string\n", lines[grp + 6])
    assert_equal("00:00.000  >   {\n", lines[grp + 7])
    assert_equal("00:00.000  >     \"key2\": [\n", lines[grp + 8])
    assert_equal("00:00.000  >       \"val2\"\n", lines[grp + 9])
    assert_equal("00:00.000  >     ]\n", lines[grp + 10])
    assert_equal("00:00.000  >   }\n", lines[grp + 11])

    # excp
    grp = 35
    assert_equal("00:00.000 EXCP divided by 0\n", lines[grp + 0])
    assert_equal("00:00.000 EXCP Backtrace:\n", lines[grp + 1])
    assert(lines[grp + 2].start_with?('00:00.000 EXCP    '))

    # hex
    grp = 38
    assert_equal("00:00.000      0: hex 3 bytes\n", lines[grp + 0])
    assert_equal("00:00.000          0 0x00: 12 13 14\n", lines[grp + 1])
    assert_equal("00:00.000      0: hex 18 bytes\n", lines[grp + 2])
    assert_equal("00:00.000          0 0x00: 01 02 03 04 05 06 07 08   09 0A 0B 0C 0D 0E 0F 10\n", lines[grp + 3])
    assert_equal("00:00.000         16 0x10: 11 12\n", lines[grp + 4])
    assert_equal("00:00.000      0: str 4 chars\n", lines[grp + 5])
    assert_equal("00:00.000          0 0x00: 61 62 63 64\n", lines[grp + 6])
    assert_equal("00:00.000      0: bytes 5 ints\n", lines[grp + 7])
    assert_equal("00:00.000          0 0x00: 48 65 6C 6C 6F\n", lines[grp + 8])

    grp = 47
    # full_dts e.g.   DTS  2025/05/11 13:25:47.965
    assert_match(/\s+ DTS  \d\d\d\d\/\d\d\/\d\d \d\d:\d\d:\d\d\.\d\d\d\n/, lines[grp + 0])
  end
end
