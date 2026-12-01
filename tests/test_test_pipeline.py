"""Meaningful failure/fallback tests, no paid provider requests."""
import json
from pathlib import Path
import subprocess
import sys
from contextlib import contextmanager
import uuid
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import test_pipeline as pipeline
from copilot_quota import quota_decision
TEST_TMP = pipeline.ROOT / '.godot/pipeline-fixtures'
TEST_TMP.mkdir(parents=True, exist_ok=True)

@contextmanager
def fixture_folder():
    folder = TEST_TMP / uuid.uuid4().hex
    folder.mkdir()
    # Keep evidence under ignored .godot; avoid Windows private-temp ACL changes.
    yield folder


class PipelineTests(unittest.TestCase):
    def test_godot_exit_zero_does_not_hide_script_error(self):
        self.assertEqual(pipeline.classify_test(0, "PASS one\nSCRIPT ERROR: broken")['status'], 'fail')

    def test_empty_output_is_not_pass(self):
        self.assertEqual(pipeline.classify_test(0, '')['status'], 'fail')

    def test_assertion_failure_and_failure_summary(self):
        for output in ['PASS a\nFAIL b', 'PASS a\nFailures: 2']:
            self.assertEqual(pipeline.classify_test(0, output)['status'], 'fail')

    def test_known_environment_diagnostic_does_not_hide_success(self):
        self.assertEqual(pipeline.classify_test(0, 'ERROR: Failed to read the root certificate store.\nPASS a\nFailures: 0')['status'], 'pass')

    def test_timeout_fails_even_with_pass_lines(self):
        self.assertEqual(pipeline.classify_test(0, 'PASS a', True)['status'], 'fail')

    def test_nonzero_test_exit_fails(self):
        self.assertEqual(pipeline.classify_test(1, 'PASS a')['status'], 'fail')

    def test_exhausted_credits_and_rate_limit(self):
        for message in ['quota exceeded', 'insufficient credits', 'premium requests exhausted', 'rate limit reached']:
            self.assertEqual(pipeline.classify_provider(1, message), 'quota_or_rate_limit')

    def test_authentication_and_empty_provider_response(self):
        self.assertEqual(pipeline.classify_provider(1, 'not logged in'), 'authentication_required')
        self.assertEqual(pipeline.classify_provider(0, ''), 'empty_response')

    def test_provider_error_and_timeout(self):
        self.assertEqual(pipeline.classify_provider(1, 'network unavailable'), 'provider_error')
        self.assertEqual(pipeline.classify_provider(0, 'partial review', True), 'timeout')

    def test_unknown_quota_does_not_spend(self):
        for value in [{}, {'quotaSnapshots': {}}, {'quotaSnapshots': {'premium_interactions': {'entitlementRequests': True, 'usedRequests': 0}}}]:
            self.assertFalse(quota_decision(value)['eligible'])

    def test_quota_decisions(self):
        for entitlement, used, expected in [(100, 99, True), (100, 100, False), (100, 101, False), (-1, 500, True), (0, 0, False)]:
            self.assertEqual(quota_decision({'quotaSnapshots': {'premium_interactions': {'entitlementRequests': entitlement, 'usedRequests': used}}})['eligible'], expected)

    def test_invalid_context_cannot_leave_repo_or_read_secrets(self):
        for path in ['../secret.gd', '.env', 'README.md']:
            with self.assertRaises(ValueError):
                pipeline.review_packet([], [path])

    def test_missing_cli_creates_handoff_without_overriding_failed_test(self):
        with fixture_folder() as temporary:
            root = Path(temporary)
            (root / 'tests').mkdir()
            (root / 'tests/sample.gd').touch()
            with patch.object(pipeline, 'ROOT', root), patch.object(pipeline, 'run_command', return_value=(0, 'FAIL regression', False)):
                code = pipeline.main(['--suite', 'sample', '--copilot', str(root / 'absent.exe')])
            report = json.loads(next(root.glob('.godot/test-runs/*/report.json')).read_text())
            self.assertEqual(code, 1)
            self.assertEqual(report['review']['fallback'], 'codex_current_session')
            self.assertTrue(list(root.glob('.godot/test-runs/*/CODEX_HANDOFF.md')))

    def test_exhausted_quota_skips_ai_call(self):
        with fixture_folder() as temporary:
            root = Path(temporary)
            (root / 'tests').mkdir()
            (root / 'tests/sample.gd').touch()
            cli = root / 'copilot.exe'
            cli.touch()
            with patch.object(pipeline, 'ROOT', root), patch.object(pipeline, 'run_command', return_value=(0, 'PASS regression', False)) as execute, patch.object(pipeline, 'probe', return_value={'status': 'quota_exhausted', 'eligible': False}):
                self.assertEqual(pipeline.main(['--suite', 'sample', '--copilot', str(cli)]), 0)
                self.assertEqual(execute.call_count, 1)
            report = json.loads(next(root.glob('.godot/test-runs/*/report.json')).read_text())
            self.assertEqual(report['review']['status'], 'quota_exhausted')

    def test_available_quota_invokes_reviewer_with_no_tools(self):
        with fixture_folder() as root:
            (root / 'tests').mkdir()
            (root / 'tests/sample.gd').touch()
            cli = root / 'copilot.exe'
            cli.touch()
            with patch.object(pipeline, 'ROOT', root), patch.object(pipeline, 'run_command', side_effect=[(0, 'PASS regression', False), (0, 'No blocking issue found in supplied evidence.', False)]) as execute, patch.object(pipeline, 'probe', return_value={'status': 'available', 'eligible': True}):
                self.assertEqual(pipeline.main(['--suite', 'sample', '--copilot', str(cli)]), 0)
                self.assertEqual(execute.call_count, 2)
                self.assertEqual(execute.call_args.args[0][-1], '--available-tools')
            report = json.loads(next(root.glob('.godot/test-runs/*/report.json')).read_text())
            self.assertEqual(report['review']['status'], 'completed')
            self.assertIsNone(report['review']['fallback'])

    def test_unknown_quota_skips_reviewer(self):
        with fixture_folder() as root:
            (root / 'tests').mkdir()
            (root / 'tests/sample.gd').touch()
            cli = root / 'copilot.exe'
            cli.touch()
            with patch.object(pipeline, 'ROOT', root), patch.object(pipeline, 'run_command', return_value=(0, 'PASS regression', False)) as execute, patch.object(pipeline, 'probe', return_value={'status': 'quota_unknown', 'eligible': False}):
                self.assertEqual(pipeline.main(['--suite', 'sample', '--copilot', str(cli)]), 0)
                self.assertEqual(execute.call_count, 1)


if __name__ == '__main__':
    unittest.main()
