# frozen_string_literal: true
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
    elsif %w[null ut mock immediate].include?(ARGV[0])
      @mode = ARGV[0]
      @log  = FalconLogger.new(mode: @mode)
    else
      puts("@@@@@@@@@ unknown requested mode: #{ARGV[0]}")
      puts('@@@@@@@@@    use one of: normal, file, null, ut or mock or leave it empty')
      $stdout.flush
      exit(1)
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
      puts('  use one of: elapsed, prefix or none')
      $stdout.flush
      exit(1)
    end
  end

  # --------------------
  def run
    cycles = 2
    cycles.times do |idx|
      @log.set_verbose(@last_verbose)
      puts("@@@@@@@@@ cycle #{idx}: verbose: #{@last_verbose} @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@")

      _log_common(idx)
      _log_enumerated_lines(idx)
      _log_condition_checks(idx)
      _log_json(idx)
      _log_hex(idx)
      _log_compatible(idx)
      _log_exception
      _check_elapsed_tests(idx)
      _check_empty_lines
      _check_dots(5)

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

  # --------------------
  def _log_common(idx)
    @log.start("#{idx}:", 'start')
    @log.line("#{idx}:", 'line')
    @log.highlight("#{idx}:", 'highlight')
    @log.ok("#{idx}:", 'ok')
    @log.err("#{idx}:", 'err')
    @log.warn("#{idx}:", 'warn')
    @log.bug("#{idx}:", 'bug')
    @log.dbg("#{idx}:", 'dbg')
    @log.raw(idx.to_s, 'raw', 'line')

    @log.line('next line is a full_dts line')
    @log.full_dts
  end

  # --------------------
  def _log_enumerated_lines(idx)
    # enumerated lines
    @log.output(nil, "#{idx}:", 'output (line nil)')
    @log.output(21, "#{idx}:", 'output (line 21)')
    @log.output(22, "#{idx}:", 'output (line 22)')
    lines = ["#{idx}: num_output (line 1)", "#{idx}: num_output (line 2)"]
    @log.num_output(lines)
  end

  # --------------------
  def _log_condition_checks(idx)
    @log.check(true, "#{idx}:", 'check true')
    @log.check(false, "#{idx}:", 'check false')
    lines = ["#{idx}: check_all (line 1)", "#{idx}: check_all (line 2)"]
    @log.check_all(true, 'check_all true title', lines)
    @log.check_all(false, 'check_all false title', lines)
  end

  # --------------------
  def _log_json(idx)
    info = { 'key1' => ['val1'] }
    @log.json(info, "#{idx}:", 'json', 'list (json/hash)')

    info = '{ "key2": ["val2"] }'
    @log.json(info, "#{idx}:", 'json', 'list (string)')
  end

  # --------------------
  def _log_hex(idx)
    val = [0x12, 0x13, 0x14]
    @log.hex(val, "#{idx}:", 'hex')

    val = "\x00\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0A\x0B\x0C\x0D\x0E\x0F\x10\x11"
    @log.hex(val, "#{idx}:", 'hex long')
  end

  # --------------------
  def _log_compatible(idx)
    @log.debug("#{idx}:", 'debug')
    @log.info("#{idx}:", 'info')
    @log.warning("#{idx}:", 'warning')
    @log.error("#{idx}:", 'error')
    @log.critical("#{idx}:", 'critical')
  end

  # --------------------
  def _log_exception
    val = 5
    begin
      val /= 0
    rescue ZeroDivisionError => e
      @log.exception(e)
    end
    @log.line("after excp; val=#{val}")
  end

  # --------------------
  def _check_elapsed_tests(idx)
    return unless @last_verbose

    @log.start("#{idx}:", 'start of dts values')
    sleep(0.250)
    @log.line("#{idx}:", 'start + 250ms')
    sleep(0.123)
    @log.line("#{idx}:", 'start + 373ms')
    sleep(0.100)
    @log.ut_start_time(Time.now - 3599)
    @log.line("#{idx}:", 'time - 3599')
    sleep(0.50)
    @log.line("#{idx}:", 'time - 3599 + 0.500')
    sleep(0.50)
    @log.line("#{idx}:", 'time - 3599 + 1.000')
    sleep(0.001)
    @log.line("#{idx}:", 'time - 3599 + 1.001')
  end

  # --------------------
  def _check_empty_lines
    # check if empty line works
    @log.debug('before empty line')
    @log.debug
    @log.debug('after  empty line')
  end

  # --------------------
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
