# frozen_string_literal: true
require 'json'
require 'singleton'

# import atexit
# import copy
# import queue
# import threading

# -------------------
## Sample gem source
class Logger
  include Singleton

  ## logging formats
  class LogFormat
    include Enumerable

    ## logging format with elapsed time and prefixes
    ELAPSED = 1
    ## logging format with prefixes only
    PREFIX = 2
    ## logging format with no prefixes or elapsed time
    NONE = 3
  end

  attr_writer :verbose
  attr_accessor :ut_lines

  ###
  ## constructor
  # @param path         nil for stdout, or full path to the logger file
  # @param max_entries  (optional) maximum number of entries before a flush is done; default 10
  # @param loop_delay   (optional) time between checking queue; default 0.250 seconds
  # @param mode         (optional) logging mode:
  #                      nil or "normal": (default) log all lines as set by configuration, format, etc.
  #                      "ut" or "mock": for UT purposes, saves lines in ut_lines array
  #                      "null": do no logging; see verbosity for an alternative
  def initialize(path = nil,
                 max_entries = 10,
                 loop_delay = 0.250,
                 mode = nil)
    ## the full path to the log file (if any)
    @path = path
    ## file pointer to destination file or stdout
    @fp = nil
    ## holds the logging mode (nil, normal, ut, etc.
    @logging_mode = mode
    ## holds the function that handles the logging of the current mode and format
    @log_it = nil

    ## flag to log to stdout or not
    @verbose = true
    ## for UT only
    @ut_mode = false
    ## for UT only
    @ut_lines = []

    # === log formatting related

    ## verbosity; if true print all lines, if not print only errors, excp ad bug lines
    @verbose = true
    ## the log display format to use; default: elapsed time + prefixes
    @log_format = LogFormat::ELAPSED
    ## holds the last time a full DTS was written to the log;
    # printed at the beginning and once per hour
    @start_time = Time.now
    ## current number of dots printed
    @dots = 0
    ## max number of dots to display
    @max_dots = 25

    # === runner() related
    #         ## configuration values used by runner()
    #         @runner_cfg = nil
    #         ## backup of runner_cfg
    #         @backup_cfg = nil
    #         ## the bg thread used to run
    #         @thread = nil
    #         ## the queue used
    #         @queue = nil
    #         ## flag to the thread to end the loop
    #         @finished = false
    #
    #         # === UT related
    #
    #         ## holds lines during UTs; must be a public attribute
    #         self.ut_lines = []

    # === log_mode related
    if mode.nil? || (mode == 'normal')
      @logging_mode = 'normal'
      # @log_it = @log_it_normal
      # TODO: temp
      @log_it = method(:_save)

      # initialize destination file pointer
      @fp = $stdout
      # if @path.nil?
      #     @fp = sys.stdout
      # else
      #     @fp = open(@path, 'w', encoding='UTF-8')  # pylint: disable=consider-using-with
      #
      # @init_cfg(max_entries, loop_delay)
      # @init_thread()
    elsif mode in ['ut', 'mock']
      # @set_log_it_fn()
      # TODO: temp
      @log_it = method(:_save)
    elsif mode == 'null'
      # @log_it = @log_it_null
      # TODO: temp
      @log_it = method(:_save)
    else
      raise(Exception('Unknown mode: "{mode}", choose "normal", "ut", "mock" or "null"'))
    end

    # try ensure at least one save() and thread cleanup is done
    ## term(), see below
    # atexit.register(self.term)
  end

  #     # --------------------
  #     ## initialize the configuration variables for the loop
  #     #
  #     # @param max_entries   the max number of entries in the queue
  #     # @param loop_delay    how long to wait between checks of the queue
  #     # @return nil
  #     def _init_cfg(max_entries, loop_delay):
  #         @dataclass
  #         class RunnerCfg:
  #             ## the maximum entries to hold in the queue before saving to the file
  #             max_entries: int
  #             ## the maximum number of loops before the queue is emptied
  #             max_count: int
  #             ## the delay between checking the queue for entries to save
  #             loop_delay: float
  #
  #         @runner_cfg = RunnerCfg(0, 0, 0.0)
  #         self.set_max_entries(max_entries)
  #         self.set_loop_delay(loop_delay)
  #         @backup_cfg = copy.deepcopy(@runner_cfg)
  #
  #     # --------------------
  #     ## initialize and start the thread
  #     #
  #     # @return nil
  #     def _init_thread
  #         @queue = queue.Queue()
  #         @finished = false
  #
  #         @thread = threading.Thread(target=@runner)
  #         @thread.daemon = true
  #         @thread.start()
  #
  #         # wait for thread to start
  #         time.sleep(0.1)

  # --------------------
  ## UT only; clears ut_lines
  # for backwards compatibility with python version
  #
  # @return nil
  def ut_clear
    @ut_lines = []
  end

  # --------------------
  # for UT only; set the start_time to the given value
  def ut_start_time(new_time)
    if new_time.is_a?(Float)
      @start_time = Time.at(new_time)
    else
      # assume it's a Time
      @start_time = new_time
    end
  end

  # --------------------
  ## set verbosity
  # for backwards compatibility with python version
  #
  # @param value  (bool) verbosity level
  # @return nil
  def set_verbose(value)
    @verbose = value
  end

  #     # --------------------
  #     ## set log line format.
  #     #
  #     # @param form  (str) either "elapsed" or "prefix" or throws excp
  #     # @return nil
  #     def set_format(form):
  #         if form == 'elapsed':
  #             @log_format = LogFormat::Elapsed
  #         elsif form == 'prefix':
  #             @log_format = LogFormat::PREFIX
  #         elsif form == 'none':
  #             @log_format = LogFormat::NONE
  #         else:
  #             raise Exception(f'Unknown format: "{form}", '  # pylint: disable=broad-exception-raised
  #                             'choose "elapsed", "prefix" or "none"')
  #
  #         if @logging_mode in ['ut', 'mock']:
  #             @set_log_it_fn()
  #
  #     # --------------------
  #     ## set the log_it function to call based on the current logging format
  #     #
  #     # @return nil
  #     def _set_log_it_fn
  #         if @log_format == LogFormat::Elapsed:
  #             @log_it = @log_it_ut_elapsed
  #         elsif @log_format == LogFormat::PREFIX:
  #             @log_it = @log_it_ut_prefix
  #         elsif @log_format == LogFormat::NONE:
  #             @log_it = @log_it_ut_none
  #         else:  # pragma: no cover
  #             print(f'BUG in _set_log_it_fn: unhandled log format {@log_format}')
  #
  #     # --------------------
  #     ## set max entries to allow in the queue before printing them
  #     #
  #     # @param value  (int) number of entries; default: 10
  #     # @return nil
  #     def set_max_entries(value):
  #         @runner_cfg.max_entries = value
  #         if @runner_cfg.max_entries <= 0:
  #             raise Exception('max_entries must be greater than 0')  # pylint: disable=broad-exception-raised
  #
  #     # --------------------
  #     ## set loop delay to check the queue
  #     #
  #     # @param loop_delay (float) number of seconds; default: 0.250
  #     # @return nil
  #     def set_loop_delay(loop_delay):
  #         @runner_cfg.loop_delay = loop_delay
  #         if @runner_cfg.loop_delay < 0.001:
  #             raise Exception('loop_delay must be >= 0.001 seconds')  # pylint: disable=broad-exception-raised
  #
  #         # print every loop_delay seconds even if less than max_entries are in the queue
  #         @runner_cfg.max_count = int(round(1 / @runner_cfg.loop_delay, 1))

  # --------------------
  ## set how many dots to print on one line before printing a newline
  #
  # @param value  (int) number of dots
  # @return nil
  def set_max_dots(value)
    @max_dots = value
    raise(Exception('max_dots must be greater than 0')) unless @max_dots.positive?
  end

  #     # === cleanup functions
  #
  #     # --------------------
  #     ## terminate
  #     # stop the thread, save any remaining line in the internal queue
  #     #
  #     # @return nil
  #     def term
  #         try:
  #             # since this will be called during atexit() handling,
  #             # stdout and/or file can be closed. Protect against this case.
  #             @save()
  #         except Exception:  # pylint: disable=broad-exception-caught
  #             pass
  #         @finished = true
  #         if @thread is not nil and @thread.is_alive():  # pragma: no cover
  #             # coverage: always taken in tests
  #             @thread.join(5)

  # --------------------
  ## do a save at this point
  #
  # @return nil
  attr_reader :save

  #     # === log modes
  #
  #     # --------------------
  #     ## since it's normal mode, put the logging info on the queue.
  #     #
  #     # @param info  the line info
  #     # @return nil
  #     def _log_it_normal(info):
  #         @queue.put(info)
  #
  #     # --------------------
  #     ## since it's ut mode and no prefixes, add the line to ut_lines
  #     #
  #     # @param info  the line info
  #     # @return nil
  #     def _log_it_ut_none(info):
  #         if info[3].nil? and info[4] == (nil,):
  #             line = 'DTS'
  #         elsif info[3] == '.' and info[4] == (nil,):
  #             line = '.'
  #         else:
  #             line = ' '.join(map(str, info[4]))
  #         self.ut_lines.append(line)
  #
  #     # --------------------
  #     ## since it's ut mode and prefix mode add the line with prefix to ut_lines
  #     #
  #     # @param info  the line info
  #     # @return nil
  #     def _log_it_ut_prefix(info):
  #         prefix = info[3]
  #         if prefix.nil? and info[4] == (nil,):
  #             line = 'DTS'
  #             self.ut_lines.append(f'{" ": <4} {line}')
  #         elsif info[3] == '.' and info[4] == (nil,):
  #             self.ut_lines.append('.')
  #         elsif prefix.nil?:
  #             line = ' '.join(map(str, info[4]))
  #             self.ut_lines.append(line)
  #         else:
  #             line = ' '.join(map(str, info[4]))
  #             self.ut_lines.append(f'{prefix: <4} {line}')
  #
  #     # --------------------
  #     ## since it's ut mode and elapsed mode add the line with elapsed and prefix to ut_lines
  #     #
  #     # @param info  the line info
  #     # @return nil
  #     def _log_it_ut_elapsed(info):
  #         dts = info[2]
  #         elapsed = dts - @start_time
  #         if elapsed >= 3600.0:
  #             @start_time = dts
  #             elapsed = 0
  #         t_str = get_elapsed_str(elapsed)
  #
  #         prefix = info[3]
  #         if prefix.nil? and info[4] == (nil,):
  #             line = 'DTS'
  #             self.ut_lines.append(f'{" ": <4} {line}')
  #         elsif info[3] == '.' and info[4] == (nil,):
  #             self.ut_lines.append('.')
  #         elsif prefix.nil?:  # raw line
  #             line = ' '.join(map(str, info[4]))
  #             self.ut_lines.append(f'{line}')
  #         else:
  #             line = ' '.join(map(str, info[4]))
  #             self.ut_lines.append(f'{t_str} {prefix: <4} {line}')
  #
  #     # --------------------
  #     ## since it's null mode, ignore the line
  #     #
  #     # @param info  (ignored)
  #     # @return nil
  #     def _log_it_null(info):
  #         # logging ignored
  #         pass

  # === log lines with prefixes and elapsed times

  # --------------------
  ## add an item to write the full date-time-stamp to the log
  #
  # @return nil
  def full_dts
    # the nil args/line causes the full dts to display
    @log_it.call([false, @verbose, Time.now, nil, [nil]])
  end

  # -------------------
  ## write a "start" line with the given message
  #
  # @param args  the message to log
  # @return nil
  def start(*args)
    @log_it.call([false, @verbose, Time.now, '====', args].freeze)
  end

  # --------------------
  ## write a line with the given message
  #
  # @param args  the message to log
  # @return nil
  def line(*args)
    @log_it.call([false, @verbose, Time.now, '', args].freeze)
  end

  # -------------------
  ## write a "warn" line with the given message
  #
  # @param args  the message to log
  # @return nil
  def highlight(*args)
    @log_it.call([false, @verbose, Time.now, '--->', args].freeze)
  end

  # -------------------
  ## write a "ok" line with the given message
  #
  # @param args  the message to log
  # @return nil
  def ok(*args)
    @log_it.call([false, @verbose, Time.now, 'OK', args].freeze)
  end

  # -------------------
  ## write an "err" line with the given message
  #
  # @param args  the message to log
  # @return nil
  def err(*args)
    @log_it.call([true, @verbose, Time.now, 'ERR', args].freeze)
  end

  # -------------------
  ## write a "warn" line with the given message
  #
  # @param args  the message to log
  # @return nil
  def warn(*args)
    @log_it.call([false, @verbose, Time.now, 'WARN', args].freeze)
  end

  # -------------------
  ## write a "bug" line with the given message
  #
  # @param args  the message to log
  # @return nil
  def bug(*args)
    @log_it.call([true, @verbose, Time.now, 'BUG', args].freeze)
  end

  # -------------------
  ## write a "dbg" line with the given message
  #
  # @param args  the message to log
  # @return nil
  def dbg(*args)
    @log_it.call([false, @verbose, Time.now, 'DBG', args].freeze)
  end

  # -------------------
  ## write a raw line (no prefix or elapsed)
  #
  # @param args  the message to log
  # @return nil
  def raw(*args)
    @log_it.call([false, @verbose, Time.now, nil, args].freeze)
  end

  # -------------------
  ## write an output line with the given message
  #
  # @param lineno  (optional) the current line number for each line printed
  # @param args    the message to write
  # @return nil
  def output(lineno, *args)
    if lineno.nil?
      new_args = ['    ']
    else
      new_args = [format('%3d]', lineno)]
    end
    new_args.append(args)
    @log_it.call([false, @verbose, Time.now, ' --', new_args].freeze)
  end

  # -------------------
  ## write a list of lines using output()
  #
  # @param lines   the lines to write
  # @return nil
  def num_output(lines)
    lineno = 0
    lines.each do |line|
      lineno += 1
      output(lineno, line)
    end
  end

  # --------------------
  ## if ok is true, write an OK line, otherwise an ERR line.
  #
  # @param ok   condition indicating ok or err
  # @param args  the message to log
  # @return nil
  def check(ok, *args)
    if ok
      ok(args)
    else
      err(args)
    end
  end

  # --------------------
  ## log a series of messages. Use ok() or err() as appropriate.
  #
  # @param ok      the check state
  # @param title   the line indicating what the check is about
  # @param lines   individual list of lines to print
  # @return nil
  def check_all(ok, title, lines)
    check(ok, "#{title}: #{ok}")
    lines.each do |line|
      check(ok, "   - #{line}")
    end
  end

  # -------------------
  ## add an item to write a 'line' message and a json object to the log
  #
  # @param j_data  the json object to write
  # @param args    the message to write
  # @return nil
  def json(j_data, *args)
    now = Time.now
    @log_it.call([false, @verbose, now, ' ', args].freeze)

    j_data = JSON.parse(j_data) if j_data.is_a?(String)
    JSON.pretty_generate(j_data).split("\n").each do |line|
      @log_it.call([false, @verbose, now, ' >', [line]].freeze)
    end
  end

  # -------------------
  ## add an item to write a 'line' message and a data buffer to the log in hex
  #
  # @param data    the data buffer to write; can be a string or a bytes array
  # @param args    the message to write
  # @return nil
  def hex(data, *args)
    now = Time.now
    @log_it.call([false, @verbose, now, ' ', args].freeze)
    line = format('%3d 0x%02X:', 0, 0) # ''"#{i:>3} 0x#{i:02X}:"
    data = data.bytes.to_a if data.is_a?(String)

    # data.each_char
    col = 0
    data.each_with_index do |ch, i|
      if col >= 16
        @log_it.call([false, @verbose, now, '', [' ', line]].freeze)
        col  = 0
        line = format('%3d 0x%02X:', i, i) # f'{i:>3} 0x{i:02X}:'
      end

      line += format(' %02X', ch) # f' {ch:02X}'
      col  += 1
      line += '  ' if col == 8
    end

    # print if there's something left over
    @log_it.call([false, @verbose, now, ' ', [' ', line]].freeze)
  end

  # --------------------
  ## write a dot to stdout
  #
  # @return nil
  def dot
    @log_it.call([false, @verbose, Time.now, '.', [nil]].freeze)
  end

  # === (some) compatibility with python logger

  # -------------------
  ## write a "debug" line with the given message
  #
  # @param args  the message to log
  # @return nil
  def debug(*args)
    @log_it.call([false, @verbose, Time.now, 'DBG', args].freeze)
  end

  # --------------------
  ## write a line with the given message
  #
  # @param args  the message to log
  # @return nil
  def info(*args)
    @log_it.call([false, @verbose, Time.now, '', args].freeze)
  end

  # -------------------
  ## write a "warn" line with the given message
  #
  # @param args  the message to log
  # @return nil
  def warning(*args)
    @log_it.call([false, @verbose, Time.now, 'WARN', args].freeze)
  end

  # -------------------
  ## write an "err" line with the given message
  #
  # @param args  the message to log
  # @return nil
  def error(*args)
    @log_it.call([true, @verbose, Time.now, 'ERR', args].freeze)
  end

  # -------------------
  ## write an "err" line with the given message
  #
  # @param args  the message to log
  # @return nil
  def critical(*args)
    @log_it.call([true, @verbose, Time.now, 'CRIT', args].freeze)
  end

  # --------------------
  ## log an exception
  #
  # @param excp the exception to print
  # @return nil
  def exception(excp)
    now = Time.now

    @log_it.call([true, @verbose, now, 'EXCP', [excp.message]].freeze)
    @log_it.call([true, @verbose, now, 'EXCP', ['Backtrace:']].freeze)
    excp.backtrace.each do |line|
      @log_it.call([true, @verbose, now, 'EXCP', ['  ', line]].freeze)
    end
  end

  private

  # === logging functions

  # -------------------
  ## write the given line to stdout
  #
  # @param tuple  set of data to print
  # @return nil
  def _save(tuple)
    #     # --------------------
    #     ## save any entries in the queue to the file
    #     #
    #     # @return nil
    #     def _save
    #         # if stdout or file is none/closed then nothing to do
    #         if @fp.nil?:  # pragma: no cover
    #             # coverage: can not be replicated
    #             # probably redundant to finish but do it anyway
    #             @finished = true
    #             return

    #         count = @queue.qsize()
    count = 1
    while count.positive?
      # in some closing/race conditions, the file may be closed in the middle of a loop
      # note this can be applied to stdout as well.
      break if @fp.closed?

      # tuple = @queue.get_nowait()
      # (always_print, verbose, dts, prefix, args)
      always_print = tuple[0]
      verbose      = tuple[1]
      dts          = tuple[2]
      prefix       = tuple[3]
      args         = tuple[4]
      count        -= 1

      # uncomment to debug
      # puts("#{always_print} #{verbose} '#{prefix}'  #{dts}  '#{args}'")

      # not verbose and ok not to print
      next unless verbose || always_print

      if args[0].nil? && prefix == '.'
        # dots used to log waiting periods, so okay to call fn
        _handle_dots
        next
      end

      # at this point, not a dot

      # last call was a dot, so reset and print a newline ready for the new log line
      if @dots != 0
        @dots = 0
        @fp.write("\n")
        # @runner_cfg = copy.deepcopy(@backup_cfg)
      end

      # print the full DTS requested by the user
      if args[0].nil? && prefix.nil?
        # rare request, so okay to call fn
        _handle_full_dts(dts)
        next
      end

      #             # print with the prefix, but no elapsed time
      #             if @log_format == LogFormat::NONE:
      #                 line = ' '.join(map(str, args))
      #                 @fp.write(line)
      #                 @fp.write("\n")
      #                 continue
      #
      #             # print with the prefix, but no elapsed time
      #             if @log_format == LogFormat::PREFIX:
      #                 line = ' '.join(map(str, args))
      #                 if prefix.nil?:
      #                     msg = line
      #                 else:
      #                     msg = f'{prefix:<4} {line}'
      #                 @fp.write(msg)
      #                 @fp.write("\n")
      #                 continue
      #

      # at this point, mode is LogFormat.ELAPSED

      # print prefix and elapsed time
      line = args.join(' ')

      # approximately once an hour, restart the time period
      elapsed = Time.at(dts - @start_time)
      if elapsed.to_f >= 3600.0
        # rare, so okay to call fn
        _handle_full_dts(dts)
        @start_time = Time.now

        # recalc the elapsed time, should be 0
        elapsed = Time.at(dts - @start_time)
      end

      # log the line
      if prefix.nil?
        msg = line
      else
        t_str = _get_elapsed_str(elapsed)
        msg   = format('%s %-4s %s', t_str, prefix, line)
      end

      # assume @fp is not closed
      @fp.write(msg)
      @fp.write("\n")
    end

    # uncomment to debug
    # @fp.close

    # flush lines to stdout/file; protect with except in case
    begin
      @fp.flush
    rescue IOError
      # coverage: rare case: if stdout/file is closed this will throw an exception
    end
  end

  # --------------------
  ## If past max_dots, print a newline. Then print a dot.
  #
  # @return none
  def _handle_dots
    if @dots.zero?
      # save delay and count
      # @backup_cfg             = copy.deepcopy(@runner_cfg)
      # @runner_cfg.loop_delay  = 0.100
      # @runner_cfg.max_entries = 1
      # @runner_cfg.max_count   = 1
    end

    if @dots >= @max_dots
      @fp.write("\n")
      @dots = 0
    end

    @fp.write('.')
    @dots += 1
  end

  # --------------------
  ## print full DTS stamp
  #
  # @param dts   the dts of the current log line
  # @return nil
  def _handle_full_dts(dts)
    # restart the timer; user wants the full DTS and elapsed is since that absolute time
    @start_time = dts

    full_dts = format('%-4s %s', 'DTS', dts.strftime('%4Y/%2m/%2d %2H:%2M:%2S.%3N'))
    full_dts = format('%9s %s', '', full_dts) if @log_format == LogFormat::ELAPSED
    @fp.write(full_dts)
    @fp.write("\n")
  end

  # --------------------
  ## generate the string of the given elapsed time
  #
  # @param elapsed   the elapsed time to format
  # @return the string ("MM.SS.nnn")
  def _get_elapsed_str(elapsed)
    elapsed.strftime('%2M:%2S.%3N')
  end

  #
  #     # --------------------
  #     ## the thread runner
  #     # wakes periodically to check if the queue has max_entries or more in it
  #     # if so, the lines are written to the file
  #     # if not, it sleeps
  #     #
  #     # @return nil
  #     def _runner
  #         # wrap with try/except for catching ctrl-c
  #         # usually fails in sleep() so may not call finally clause
  #         try:
  #             count = 0
  #             while not @finished:
  #                 # sleep until:
  #                 #  - there are enough entries in the queue
  #                 #  - the max delay is reached
  #                 if @queue.qsize() < @runner_cfg.max_entries and count < @runner_cfg.max_count:
  #                     count += 1
  #                     time.sleep(@runner_cfg.loop_delay)
  #                     continue
  #
  #                 # write out all the current entries
  #                 count = 0
  #                 @save()
  #         finally:
  #             # save any remaining entries
  #             @save()
  #
  #             # close the file if necessary
  #             if @path and @fp is not nil:  # pragma: no cover
  #                 # coverage: can't be replicated in UTs
  #                 @fp.close()
  #                 @fp = nil
end
