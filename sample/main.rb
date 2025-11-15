# frozen_string_literal: true
require 'json'

# require 'rb-falcon-logger'
require_relative '../lib/rb_falcon_logger'
require_relative 'logger_tester'
require_relative 'multithreaded_tester'

if !ARGV.empty? && ARGV[0] == 'thread'
  test = MultiThreadedTester.new
  test.run
else
  tester = LoggerTester.new
  tester.init
  tester.run
end

puts('@@@@@@@@@ Exiting main thread.')
$stdout.flush
exit(0)
