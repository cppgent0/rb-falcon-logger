# import os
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
#
# # -------------------
# class TestTp017Verbosity(unittest.TestCase):
#     # --------------------
#     @classmethod
#     def setUpClass(cls):
#         pth.init()
#
#     # -------------------
#     def setUp
#         print('')
#         log_path = os.path.join('out', 'ver', 'ver.log')
#
#     # -------------------
#     def tearDown
#         pass
#
#     # --------------------
#     @classmethod
#     def tearDownClass(cls):
#         pth.term()
#
#     # --------------------
#     def test_tp017_verbosity
#         pth.proto.protocol('tp-017', 'verbosity')
#
# verify all functions with verbosity still work')
#         helper_cleanup
#         log = FalconLogger.new(path: log_path)
#         log.set_format('elapsed')
#         log.set_verbose(False)
#         i = 0
#         log.start("#{i}:", 'start')
#         log.line("#{i}:", 'line')
#         log.highlight("#{i}:", 'highlight')
#         log.ok("#{i}:", 'ok')
#         log.err("#{i}:", 'err')
#         log.warn("#{i}:", 'warn')
#         log.bug("#{i}:", 'bug')
#         log.dbg("#{i}:", 'dbg')
#         log.raw("#{i}:", 'raw', 'line')
#
#         # enumerated lines
#         log.output(None, "#{i}:", 'output (line none)')
#         log.output(21, "#{i}:", 'output (line 21)')
#         log.output(22, "#{i}:", 'output (line 22)')
#         lines = [f'{i}: num_output (line 1)', f'{i}: num_output (line 2)']
#         log.num_output(lines)
#
#         # condition checks lines
#         log.check(true, "#{i}:", 'check true')
#         log.check(false, "#{i}:", 'check false')
#         lines = [f'{i}: check_all (line 1)', f'{i}: check_all (line 2)']
#         log.check_all(true, 'check_all true title', lines)
#         log.check_all(false, 'check_all false title', lines)
#
#         # json
#         info = {
#             'key1': ['val1']
#         }
#         log.json(info, "#{i}:", 'json', 'list')
#
#         # excp
#         try:
#             val = 5
#             val = val / 0
#         except ZeroDivisionError as excp:
#             log.exception(excp)
#
#         # hex
#         val = "\x12\x13\x14"
#         log.hex(val, "#{i}:", 'hex 3 bytes')
#         val = "\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0A\x0B\x0C\x0D\x0E\x0F\x10\x11\x12"
#         log.hex(val, "#{i}:", 'hex 18 bytes')
#         val = 'abcd'
#         log.hex(val, "#{i}:", 'str 4 chars')
#
#         log.full_dts
#         log.term
#
#         lines = helper_readlog
#         assert_equal(11, lines.length)
#         # no auto DTS line here
#         grp = 0
#         assert_match(lines[grp + 0], r'\s+DTS  \d\d\d\d/\d\d/\d\d \d\d:\d\d:\d\d\.\d\d\d')
#         assert_equal("00:00.000 ERR  0: err\n", lines[grp + 1])
#         assert_equal("00:00.000 BUG  0: bug\n", lines[grp + 2])
#
#         # output related - none expected
#
#         # check related
#         grp = 3
#         assert_equal("00:00.000 ERR  0: check false\n", lines[grp + 0])
#         assert_equal("00:00.000 ERR  check_all false title: false\n", lines[grp + 1])
#         assert_equal("00:00.000 ERR     - 0: check_all (line 1)\n", lines[grp + 2])
#         assert_equal("00:00.000 ERR     - 0: check_all (line 2)\n", lines[grp + 3])
#
#         # json - none expected
#
#         # excp
#         grp = 7
#         assert_equal("00:00.000 EXCP Traceback (most recent call last):\n", lines[grp + 0])
#         assert_match(lines[grp + 1], r"00:00.000 EXCP   File .*\n")
#         assert_equal("00:00.000 EXCP     val = val / 0\n", lines[grp + 2])
#         assert_equal("00:00.000 EXCP ZeroDivisionError: division by zero\n", lines[grp + 3])
#
#         # hex - none expected
#
#         # full_dts  none expected
#
#     # --------------------
#     def _cleanup
#         if File.exist?(log_path):
#             os.remove(log_path)
#
#     # --------------------
#     def _readlog
#         with open(log_path, 'r', encoding='utf-8') as fp:
#             lines = fp.readlines()
#         return lines
