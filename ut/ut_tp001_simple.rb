# frozen_string_literal: true
require 'minitest/autorun'
require_relative 'test_helper'

###
# test of Logger as an example ut file
class Tp001Simple < Minitest::Test
  include TestHelper

  ### create parser
  def after_setup
    super
    @log = FalconLogger.new(mode: 'ut')
  end

  # === empty lines

  ### check verbose true
  def test_tp001_verbose
    @log.ut_clear
    @log.set_format('elapsed')
    # NOTE: need to explicitly set verbose since Singletons retain their values
    # If the function below runs first, then verbose is false here
    @log.verbose = true

    @log.line('line1')
    @log.warn('line2')
    @log.dbg('line3')

    assert_equal(3, @log.ut_lines.length)
    assert_equal('00:00.000      line1', @log.ut_lines[0])
    assert_equal('00:00.000 WARN line2', @log.ut_lines[1])
    assert_equal('00:00.000 DBG  line3', @log.ut_lines[2])
  end

  ### check verbose false
  def test_tp001_quiet
    @log.set_format('prefix')
    @log.ut_lines = []
    @log.verbose  = false

    @log.line('line1')
    @log.warn('line2')
    @log.bug('line3')
    @log.critical('line4')

    assert_equal(2, @log.ut_lines.length)
    assert_equal('BUG  line3', @log.ut_lines[0])
    assert_equal('CRIT line4', @log.ut_lines[1])
  end
end
