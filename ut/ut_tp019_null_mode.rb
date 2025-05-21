# frozen_string_literal: true
require 'minitest/autorun'
require_relative 'test_helper'

###
# tp-019: null mode
class Tp019NullMode < Minitest::Test
  include TestHelper

  # --------------------
  def test_tp019_basic
    # verify null mode generates no files or UT lines
    helper_cleanup
    log = FalconLogger.new(path: log_path, mode: 'null')
    log.set_format('elapsed') # should have no effect
    log.set_verbose(true) # should have no effect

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

    # ensure no ut_lines used
    assert_equal(0, log.ut_lines.length)
  end
end
