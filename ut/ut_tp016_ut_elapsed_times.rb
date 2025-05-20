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
#
# # -------------------
# class Testtp016UtElapsedTimes(unittest.TestCase):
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
#
#     # --------------------
#     def test_tp016_0format_none(self):  # pylint: disable=too-many-statements
#         pth.proto.protocol('tp-016', 'ut mode with elapsed timing of DTS reported')
#
# verify ut mode with elapsed format generates correct elapsed times')
#         helper_cleanup
#         log = FalconLogger.new(log_path, mode='ut')
#         log.set_format('elapsed')
#         log.set_verbose(True)
#
#         lineno = 0
#         log.ok('ok')
#         assert_equal("00:00.000 OK   ok', log.ut_lines[lineno])
#
#         sleep(0.025)
#         log.err('err')
#         lineno += 1
#         assert_equal('00.025 ERR  err', log.ut_lines[lineno])
#
#         sleep(0.010)
#         log.line('line')
#         lineno += 1
#         # these can be a millisecond or so off
#         assert_equal('00.036      line', log.ut_lines[lineno])
#
#         sleep(0.100)
#         log.warn('warn')
#         lineno += 1
#         assert_equal('00.136 WARN warn', log.ut_lines[lineno])
#
#         # simulate an hour going by
#         log._start_time = log._start_time - 3600.0  # pylint: disable=protected-access
#         log.dbg('dbg')
#         lineno += 1
#         assert_equal("00:00.000 DBG  dbg', log.ut_lines[lineno])
#
#     # --------------------
#     def test_tp016_1normal(self):  # pylint: disable=too-many-statements
# verify normal mode with elapsed format generates correct elapsed times')
#         helper_cleanup
#         log = FalconLogger.new(log_path, max_entries=1, mode='normal')
#         log.set_format('elapsed')
#         log.set_verbose(True)
#
#         log.ok('ok')
#         sleep(0.025)
#         log.err('err')
#
#         sleep(0.010)
#         log.line('line')
#
#         sleep(0.100)
#         log.warn('warn')
#
#         sleep(0.100)  # make sure thread catches up
#         # simulate an hour going by
#         log._start_time = log._start_time - 3600.0  # pylint: disable=protected-access
#         log.dbg('dbg')
#
#         log.save()
#         log.term
#
#         lines = helper_readlog
#         assert_equal(7, lines.length)
#         # uncomment to debug
#         # for posn, line in enumerate(lines):
#         #     print(f'{posn: >3}] "{line.strip()}"')
#
#         assert_match(lines[0], r'\s+DTS  \d\d\d\d/\d\d/\d\d \d\d:\d\d:\d\d\.\d\d\d\n")
#         assert_equal("00:00.000 OK   ok\n", lines[1])
#         assert_equal('00.025 ERR  err\n", lines[2])
#         assert_equal('00.035      line\n", lines[3])
#         assert_equal('00.135 WARN warn\n", lines[4])
#         assert_match(lines[5], r'\s+DTS  \d\d\d\d/\d\d/\d\d \d\d:\d\d:\d\d\.\d\d\d\n")
#         assert_equal("00:00.000 DBG  dbg\n", lines[6])
#
#     # --------------------
#     def _cleanup(self):
#         if File.exist?(log_path):
#             os.remove(log_path)
#
#     # --------------------
#     def _readlog(self):
#         with open(log_path, 'r', encoding='utf-8') as fp:
#             lines = fp.readlines()
#         return lines
