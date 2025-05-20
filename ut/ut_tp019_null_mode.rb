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
# class Testtp019NullMode(unittest.TestCase):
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
#     def test_tp019_basic
#         pth.proto.protocol('tp-019', 'null mode')
#
# verify null mode generates no files or UT lines')
#         helper_cleanup
#         log = FalconLogger.new(log_path, mode='null')
#         log.set_format('elapsed')
#         log.set_verbose(True)
#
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
#         integer_list = [72, 101, 108, 108, 111]  # ASCII values for "Hello"
#         val = bytes(integer_list)
#         log.hex(val, "#{i}:", 'bytes 5 ints')
#
#         # dts
#         log.full_dts
#         log.dot()
#
#         # standard
#         log.debug('debug')
#         log.info('info')
#         log.warning('warning')
#         log.error('error')
#         log.critical('critical')
#
#         # ensure does not fail
#         log.save
#         # ensure does not fail
#         log.term
#
#         # ensure log is empty
#         pth.ver.verify_false(File.exist?(log_path))
#
#         # ensure ut_lines contains log lines; no elapsed time or prefix
#         assert_equal(0, len(log.ut_lines))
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
