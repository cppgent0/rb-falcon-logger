# frozen_string_literal: true
require 'json'

# require 'rb-falcon-logger'
require_relative '../lib/rb_falcon_logger'

# --------------------
## test the logger
class LoggerTester
  # --------------------
  def initialize
    @mode       = nil
    @log        = nil
    @log_format = nil
    @path       = File.join('out', 'sample.log')
  end

  # --------------------
  def init
    # set the log mode if in CLI
    @mode = nil
    _create
    puts("@@@@@@@@@ mode  : #{@mode}")

    # set the log format if in CLI
    _set_format
    puts("@@@@@@@@@ format: #{@log_format}")
    @log.set_format(@log_format)

    # with verbose false, only get: err(), bug(), check(false), check_all(false), error(), critical(), exception()
    # others are suppressed
    @last_verbose = true
    @log.set_verbose(@last_verbose)

    # max entries in the queue when it is checked
    @log.set_max_entries(1)

    # how often to check the queue
    @log.set_loop_delay(0.001)
  end

  # --------------------
  def _create
    if ARGV.empty? || ARGV[0] == 'normal'
      @mode = 'normal'
      @log  = FalconLogger.new
    elsif ARGV[0] == 'file'
      @mode = 'normal'
      FileUtils.rm_f(@path)
      @log = FalconLogger.new(path: @path, mode: @mode)
    elsif ARGV[0] == 'null'
      @mode = 'null'
      @log  = FalconLogger.new(mode: @mode)
    elsif %w[ut mock].include?(ARGV[0])
      @mode = ARGV[0]
      @log  = FalconLogger.new(mode: @mode)
    end
  end

  # --------------------
  def _set_format
    # set the log format if in CLI
    if ARGV.length <= 1 || ARGV[1] == 'elapsed'
      @log_format = 'elapsed'
    elsif ARGV[1] == 'prefix'
      @log_format = 'prefix'
    elsif ARGV[1] == 'none'
      @log_format = 'none'
    else
      puts("Invalid format: #{ARGV[1]}")
      exit(1)
    end
  end

  # --------------------
  def run
    # cycles = int(self._num_lines / 31)
    # if cycles == 0:
    #   cycles = 1

    # TODO: temp
    cycles = 2
    cycles.times do |i|
      @log.set_verbose(@last_verbose)
      puts("@@@@@@@@@ cycle #{i}: verbose: #{@last_verbose} @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@")

      _log_common(i)
      _log_enumerated_lines(i)
      _log_condition_checks(i)
      _log_json(i)
      _log_hex(i)
      _log_compatibility(i)
      _log_exception
      # _check_elapsed_tests(i)
      # _check_empty_lines
      # _check_dots(5)

      # give the logger thread some CPU to write out any entries
      sleep(0.250)
      @log.save

      @last_verbose = !@last_verbose
    end

    if %w[ut mock].include?(@mode)
      # print out ut lines
      puts("@@@@@@@@@ #{@mode}: number lines: #{@log.ut_lines.length}")
      @log.ut_lines.each_with_index do |line, index|
        puts(format('  %-2d] %s', index, line))
      end
    elsif %w[null].include?(@mode)
      # check there's nothing to print
      puts("@@@@@@@@@ #{@mode}: number lines: #{@log.ut_lines.length} (SHOULD BE 0)")
    elsif !ARGV.empty? && ARGV[0] == 'file'
      puts("@@@@@@@@@ #{@mode}: file created") if File.exist?(@path)
    end

    # not needed since at_exit handling it
    # @log.term
  end

  def _log_common(i)
    @log.start("#{i}:", 'start')
    @log.line("#{i}:", 'line')
    @log.highlight("#{i}:", 'highlight')
    @log.ok("#{i}:", 'ok')
    @log.err("#{i}:", 'err')
    @log.warn("#{i}:", 'warn')
    @log.bug("#{i}:", 'bug')
    @log.dbg("#{i}:", 'dbg')
    @log.raw(i.to_s, 'raw', 'line')

    @log.line('next line is a full_dts line')
    @log.full_dts
  end

  def _log_enumerated_lines(i)
    # enumerated lines
    @log.output(nil, "#{i}:", 'output (line nil)')
    @log.output(21, "#{i}:", 'output (line 21)')
    @log.output(22, "#{i}:", 'output (line 22)')
    lines = ["#{i}: num_output (line 1)", "#{i}: num_output (line 2)"]
    @log.num_output(lines)
  end

  # condition checks lines
  def _log_condition_checks(i)
    @log.check(true, "#{i}:", 'check true')
    @log.check(false, "#{i}:", 'check false')
    lines = ["#{i}: check_all (line 1)", "#{i}: check_all (line 2)"]
    @log.check_all(true, 'check_all true title', lines)
    @log.check_all(false, 'check_all false title', lines)
  end

  def _log_json(i)
    info = { 'key1' => ['val1'] }
    @log.json(info, "#{i}:", 'json', 'list (json/hash)')

    info = '{ "key2": ["val2"] }'
    @log.json(info, "#{i}:", 'json', 'list (string)')
  end

  def _log_hex(i)
    val = [0x12, 0x13, 0x14]
    @log.hex(val, "#{i}:", 'hex')

    val = "\x00\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0A\x0B\x0C\x0D\x0E\x0F\x10\x11"
    @log.hex(val, "#{i}:", 'hex long')
  end

  def _log_compatibility(i)
    # compatibility calls
    @log.debug("#{i}:", 'debug')
    @log.info("#{i}:", 'info')
    @log.warning("#{i}:", 'warning')
    @log.error("#{i}:", 'error')
    @log.critical("#{i}:", 'critical')
  end

  def _log_exception
    val = 5
    begin
      val /= 0
    rescue ZeroDivisionError => e
      @log.exception(e)
    end
    @log.line("after excp; val=#{val}")
  end

  # uncomment to check dts values
  def _check_elapsed_tests(i)
    return unless @last_verbose

    @log.start("#{i}:", 'start of dts values')
    sleep(0.250)
    @log.line("#{i}:", 'start + 250ms')
    sleep(0.123)
    @log.line("#{i}:", 'start + 373ms')
    @log.ut_start_time(Time.now - 3599)
    @log.line("#{i}:", 'time - 3599')
    sleep(0.50)
    @log.line("#{i}:", 'time - 3599 + 0.500')
    sleep(0.50)
    @log.line("#{i}:", 'time - 3599 + 1.000')
    sleep(0.001)
    @log.line("#{i}:", 'time - 3599 + 1.001')
  end

  def _check_empty_lines
    # check if empty line works
    @log.debug('before empty line')
    @log.debug
    @log.debug('after  empty line')
  end

  def _check_dots(num_cycles)
    @log.set_max_dots(50)
    @log.line('before dots')
    delay = 0.250
    num_cycles.times do
      @log.dot
      sleep(delay)
      @log.dot
      sleep(delay)
      @log.dot
      @log.dot
      sleep(delay)
      @log.dot
      @log.dot
      sleep(delay)
      @log.dot
    end
    @log.line('after dots1')
    sleep(delay)
    @log.line('after dots2')
  end

end

tester = LoggerTester.new
tester.init
tester.run
