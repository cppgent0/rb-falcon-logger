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
# class TestTp020BadParams(unittest.TestCase):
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
#     def test_tp020_invalid_params(self):
#         pth.proto.protocol('tp-020', 'invalid params')
#
# verify max_entries must be greater than 0')
#         helper_cleanup
#         excp_raised = False
#         try:
#             FalconLogger.new(log_path, max_entries=0)
#         except Exception as excp:  # pylint: disable=broad-exception-caught
#             excp_raised = True
#             assert_equal('max_entries must be greater than 0', str(excp))
#         assert(excp_raised)
#
# verify loop_delay must be 0.100 or greater')
#         helper_cleanup
#         excp_raised = False
#         try:
#             FalconLogger.new(log_path, loop_delay=0.00099)
#         except Exception as excp:  # pylint: disable=broad-exception-caught
#             excp_raised = True
#             assert_equal('loop_delay must be >= 0.001 seconds', str(excp))
#         assert(excp_raised)
#
# verify set_format')
#         helper_cleanup
#         excp_raised = False
#         try:
#             log = FalconLogger.new()
#             log.set_format('bad_format')
#         except Exception as excp:  # pylint: disable=broad-exception-caught
#             excp_raised = True
#             assert_equal('Unknown format: "bad_format", choose "elapsed", "prefix" or "none"', str(excp))
#         assert(excp_raised)
#
# verify mode')
#         helper_cleanup
#         excp_raised = False
#         try:
#             log = FalconLogger.new(mode='bad_mode')
#         except Exception as excp:  # pylint: disable=broad-exception-caught
#             excp_raised = True
#             assert_equal('Unknown mode: "bad_mode", choose "normal", "ut", "mock" or "null"', str(excp))
#         assert(excp_raised)
#
# verify set_max_dots')
#         helper_cleanup
#         excp_raised = False
#         try:
#             log = FalconLogger.new()
#             log.set_max_dots(0)
#         except Exception as excp:  # pylint: disable=broad-exception-caught
#             excp_raised = True
#             assert_equal('max_dots must be greater than 0', str(excp))
#         assert(excp_raised)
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
