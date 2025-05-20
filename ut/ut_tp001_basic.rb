# import os
# import time
# import unittest
#
# from medver_pytest import pth
#
# from tools import loader
#
# loader.loader_init()
#
# from src.falcon_logger import FalconLogger  # pylint: disable=wrong-import-position # noqa: E402
#

# frozen_string_literal: true
require 'minitest/autorun'
require_relative 'test_helper'

###
# test of Logger as an example ut file
class Tp001Basic < Minitest::Test
  include TestHelper

  # # -------------------
  # class TestTp001Basic(unittest.TestCase):
  #     # --------------------
  #     @classmethod
  #     def setUpClass(cls):
  #         pth.init()
  #
  #     # -------------------
  #     def setUp(self):
  #         print('')
  #         log_path = os.path.join('out', 'ver', 'ver.log')
  #
  #     # -------------------
  #     def tearDown(self):
  #         pass
  #
  #     # --------------------
  #     @classmethod
  #     def tearDownClass(cls):
  #         pth.term()

  # === tp-001: basic calls

  # --------------------
  def test_tp001_basic
    # verify empty file is created
    helper_cleanup
    log = FalconLogger.new(path: log_path)
    log.set_format('elapsed')
    log.term

    # the file exists and it is empty
    assert(File.exist?(log_path))
    lines = helper_readlog
    assert_equal(0, lines.length)
  end

  # --------------------
  def test_tp001_basic2
    # verify one line in file
    helper_cleanup
    log = FalconLogger.new(path: log_path)
    log.set_format('elapsed')
    log.debug('line1')
    log.term
    # the file exists and it has 2 lines
    assert(File.exist?(log_path))
    lines = helper_readlog
    assert_equal(2, lines.length)
    assert_match(/\s+DTS /, lines[0])
    assert_equal("00:00.000 DBG  line1\n", lines[1])
  end

  # --------------------
  def test_tp001_basic3
    # verify line is held for max 1 second in queue
    helper_cleanup
    log = FalconLogger.new(path: log_path)
    log.set_format('elapsed')
    log.debug('line2')
    assert(File.exist?(log_path))

    lines1 = helper_readlog
    assert_equal(0, lines1.length)
    sleep(1.1)

    lines2 = helper_readlog
    assert_equal(2, lines2.length)
    assert_match(/\s+DTS /, lines2[0])
    assert_equal("00:00.000 DBG  line2\n", lines2[1])
    log.term
  end

  # --------------------
  def test_tp001_basic5
    # loop_delay is >= 1 ms
    helper_cleanup
    excp = assert_raises(Exception) do
      FalconLogger.new(path: log_path, loop_delay: 0.00099)
    end
    assert_equal('loop_delay must be >= 0.001 seconds', excp.message)

    begin
      log = FalconLogger.new(path: log_path, loop_delay: 0.00100)
      log.term
    rescue Exception => e
      flunk(e.message)
    end
  end

  # --------------------
  def test_tp001_basic6
    # verify multiple term() are okay
    helper_cleanup
    log = FalconLogger.new(path: log_path)
    log.set_format('elapsed')
    log.debug('line3')
    log.term
    log.term

    lines3 = helper_readlog
    assert_equal(2, lines3.length)
    assert_match(/\s+DTS /, lines3[0])
    assert_equal("00:00.000 DBG  line3\n", lines3[1])
  end

  # --------------------
  def test_tp001_basic7
    # verify no lines are okay
    helper_cleanup
    log = FalconLogger.new(path: log_path)
    log.set_format('elapsed')
    log.term
    log.term
    lines4 = helper_readlog
    assert_equal(0, lines4.length)
  end
end
