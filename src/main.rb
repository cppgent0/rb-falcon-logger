# frozen_string_literal: true
require 'json'

# require 'rb-falcon-logger'
require_relative '../lib/rb_falcon_logger'

# set the log mode if in CLI
mode = nil
if ARGV.empty?
  mode = 'normal'
  log  = FalconLogger.new
elsif ARGV[0] == 'null'
  mode = 'null'
  log  = FalconLogger.new(mode: mode)
elsif %w[ut mock].include?(ARGV[0])
  mode = ARGV[0]
  log  = FalconLogger.new(mode: mode)
end
puts("@@@@@@@@@ mode  : #{mode}")

# set the log format if in CLI
if ARGV.length <= 1 || ARGV[1] == 'elapsed'
  log_format = 'elapsed'
elsif ARGV[1] == 'prefix'
  log_format = 'prefix'
elsif ARGV[1] == 'none'
  log_format = 'none'
else
  puts("Invalid format: #{ARGV[1]}")
  exit 1
end
puts("@@@@@@@@@ format: #{log_format}")
log.set_format(log_format)

# with verbose false, only get: err(), bug(), check(false), check_all(false), error(), critical(), exception()
# others are suppressed
last_verbose = true
log.set_verbose(last_verbose)

# prefix  for prefixes, no elapsed time
# elapsed for prefix and elapsed time
# log.set_format('elapsed')

# max entries in the queue when it is checked
# log.set_max_entries(1)

# how often to check the queue
# log.set_loop_delay(0.001)

# cycles = int(self._num_lines / 31)
# if cycles == 0:
#   cycles = 1

# # TODO: temp
cycles = 1
cycles.times do |i|
  log.set_verbose(last_verbose)
  puts("@@@@@@@@@ cycle #{i}: verbose: #{last_verbose} @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@")

  log.start("#{i}:", 'start')
  log.line("#{i}:", 'line')
  log.highlight("#{i}:", 'highlight')
  log.ok("#{i}:", 'ok')
  log.err("#{i}:", 'err')
  log.warn("#{i}:", 'warn')
  log.bug("#{i}:", 'bug')
  log.dbg("#{i}:", 'dbg')
  log.raw(i.to_s, 'raw', 'line')

  log.line('next line is a full_dts line')
  log.full_dts

  # enumerated lines
  log.output(nil, "#{i}:", 'output (line nil)')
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

  info = { 'key1' => ['val1'] }
  log.json(info, "#{i}:", 'json', 'list (json/hash)')

  info = '{ "key2": ["val2"] }'
  log.json(info, "#{i}:", 'json', 'list (string)')

  val = "\x12\x13\x14"
  log.hex(val, "#{i}:", 'hex')
  val = "\x00\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0A\x0B\x0C\x0D\x0E\x0F\x10\x11"
  log.hex(val, "#{i}:", 'hex long')

  # compatibility calls
  log.debug("#{i}:", 'debug')
  log.info("#{i}:", 'info')
  log.warning("#{i}:", 'warning')
  log.error("#{i}:", 'error')
  log.critical("#{i}:", 'critical')

  val = 5
  begin
    val /= 0
  rescue ZeroDivisionError => e
    log.exception(e)
  end
  log.line("after excp; val=#{val}")

  # do a save
  log.save

  #   # uncomment to check dts values
  #   # if last_verbose
  #   #   log.start("#{i}:", 'start of dts values')
  #   #   sleep(0.250)
  #   #   log.line("#{i}:", 'start + 250ms')
  #   #   sleep(0.123)
  #   #   log.line("#{i}:", 'start + 373ms')
  #   #   log.ut_start_time(Time.now - 3599)
  #   #   log.line("#{i}:", 'time - 3599')
  #   #   sleep(0.50)
  #   #   log.line("#{i}:", 'time - 3599 + 0.500')
  #   #   sleep(0.50)
  #   #   log.line("#{i}:", 'time - 3599 + 1.000')
  #   #   sleep(0.001)
  #   #   log.line("#{i}:", 'time - 3599 + 1.001')
  #   # end
  #
  #   # check if empty line works
  #   log.debug('before empty line')
  #   log.debug
  #   log.debug('after  empty line')
  #
  # uncomment to test dots
  # log.set_max_dots(50)
  # log.line('before dots')
  # delay = 0.250
  # 5.times do
  #   log.dot
  #   sleep(delay)
  #   log.dot
  #   sleep(delay)
  #   log.dot
  #   log.dot
  #   sleep(delay)
  #   log.dot
  #   log.dot
  #   sleep(delay)
  #   log.dot
  # end
  # log.line('after dots1')
  # # sleep(delay)
  # log.line('after dots2')

  last_verbose = !last_verbose
end

if %w[ut mock].include?(mode)
  # print out ut lines
  puts("@@@@@@@@@ #{mode}: number lines: #{log.ut_lines.length}")
  log.ut_lines.each_with_index do |line, index|
    puts(format('  %-2d] %s', index, line))
  end
elsif %w[null].include?(mode)
  # check there's nothing to print
  puts("@@@@@@@@@ #{mode}: number lines: #{log.ut_lines.length} (SHOULD BE 0)")
end
