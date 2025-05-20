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
# class TestTp018Dot(unittest.TestCase):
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
#     def test_tp018_dot(self):
#         pth.proto.protocol('tp-018', 'dot')
#
# verify dot behaviors')
#         helper_cleanup
#         log = FalconLogger.new(path: log_path)
#         log.set_format('elapsed')
#         log.set_verbose(True)
#         log.set_max_dots(3)
#         log.start('start')
#         log.dot()
#         log.dot()
#         log.dot()
#         log.dot()
#         log.dot()
#         log.start('end')
#
#         log.save()  # redundant; only for coverage
#         log.term
#
#         lines = helper_readlog
#         assert_equal(5, lines.length)
#         assert_match(lines[0], r'\s+DTS  \d\d\d\d/\d\d/\d\d \d\d:\d\d:\d\d\.\d\d\d')
#         assert_equal("00:00.000 ==== start\n", lines[1])
#         assert_equal('...\n", lines[2])
#         assert_equal('..\n", lines[3])
#         assert_equal("00:00.000 ==== end\n", lines[4])
#
#         log = FalconLogger.new(path: log_path)
#         log.set_format('elapsed')
#         log.set_verbose(True)
#         log.set_max_dots(3)
#         start = time.time()
#         log.start('start')
#         log.dot()
#         log.dot()
#         log.dot()
#         log.dot()
#         log.dot()
#         log.dot()
#         log.dot()
#         log.dot()
#         log.dot()
#         log.dot()
#         log.start('end')
#         end = time.time()
#
#         log.save()  # redundant; only for coverage
#         log.term
#
#         lines = helper_readlog
#         elapsed = end - start
#         assert_equal(7, lines.length)
#         # faster than 100uS
#         pth.ver.verify_lt(elapsed, 0.000100)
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
