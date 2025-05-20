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
# class Testtp005StandardFunctions(unittest.TestCase):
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
#     def test_tp005_standard(self):
#         pth.proto.protocol('tp-005', 'standard calls')
#
# verify all standard logger functions')
#         helper_cleanup
#         log = FalconLogger.new(path: log_path)
#         log.set_format('elapsed')
#         log.debug('debug')
#         log.info('info')
#         log.warning('warning')
#         log.error('error')
#         log.critical('critical')
#         log.term
#
#         lines = helper_readlog
#         assert_equal(6, lines.length)
#         assert_match(/\s+DTS /, lines[0])
#         assert_equal("00:00.000 DBG  debug\n", lines[1])
#         assert_equal("00:00.000      info\n", lines[2])
#         assert_equal("00:00.000 WARN warning\n", lines[3])
#         assert_equal("00:00.000 ERR  error\n", lines[4])
#         assert_equal("00:00.000 CRIT critical\n", lines[5])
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
