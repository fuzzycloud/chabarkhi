import base64
import importlib.util
import json
from pathlib import Path
import stat
import tempfile
import unittest

TOOL = Path(__file__).resolve().parents[1]


def module(name):
    spec = importlib.util.spec_from_file_location(name, TOOL / (name + '.py'))
    result = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(result)
    return result


report = module('quality_report')
signing = module('prepare_signing')
release = module('release_metadata')
site = module('build_site')


class ReportsTest(unittest.TestCase):
    def test_lcov_merges_records_and_counts_unhit_branches(self):
        text = 'SF:lib/a.dart\nDA:1,1\nDA:2,0\nBRDA:1,0,0,1\nBRDA:1,0,1,-\nend_of_record\nSF:lib/a.dart\nDA:2,2\nend_of_record\n'
        result = report.parse_lcov(text)
        self.assertEqual(report.metric(result, 'lines'), (2, 2))
        self.assertEqual(report.metric(result, 'branches'), (1, 2))

    def test_external_sources_are_not_read_or_counted(self):
        result = report.parse_lcov('SF:../../outside.dart\nDA:1,1\nend_of_record\n')
        self.assertEqual(result, {})

    def test_interrupted_test_run_cannot_look_green(self):
        events = [
            {'type': 'testStart', 'test': {'id': 1, 'name': 'A test'}},
            {'type': 'testDone', 'testID': 1, 'result': 'success'},
        ]
        tests, complete = report.parse_tests('\n'.join(map(json.dumps, events)))
        self.assertEqual(len(tests), 1)
        self.assertFalse(complete)

    def test_failure_and_hidden_tests_are_handled(self):
        events = [
            {'type': 'testStart', 'test': {'id': 1, 'name': 'A test'}},
            {'type': 'error', 'testID': 1, 'error': '<failed>', 'stackTrace': 'trace'},
            {'type': 'testDone', 'testID': 1, 'result': 'failure'},
            {'type': 'testDone', 'testID': 2, 'result': 'success', 'hidden': True},
            {'type': 'done', 'success': False},
        ]
        tests, complete = report.parse_tests('\n'.join(map(json.dumps, events)))
        self.assertEqual(len(tests), 1)
        self.assertIn('<failed>', tests[0]['error'])
        self.assertFalse(complete)


class SigningTest(unittest.TestCase):
    def environment(self, directory):
        return {'ANDROID_KEYSTORE_BASE64': base64.b64encode(b'private test bytes').decode(),
                'ANDROID_KEYSTORE_PASSWORD': 'test-only', 'ANDROID_KEY_ALIAS': 'test',
                'ANDROID_KEY_PASSWORD': 'test-only', 'RUNNER_TEMP': directory}

    def test_missing_or_bad_signing_configuration_fails_closed(self):
        with self.assertRaisesRegex(ValueError, 'Missing release signing'):
            signing.prepare({})
        with tempfile.TemporaryDirectory() as directory:
            environment = self.environment(directory)
            environment['ANDROID_KEYSTORE_BASE64'] = 'not base64!'
            with self.assertRaisesRegex(ValueError, 'valid base64'):
                signing.prepare(environment)
            self.assertFalse((Path(directory) / 'chabarkhi-signing/release.jks').exists())

    def test_keystore_is_private_and_never_overwrites_an_existing_file(self):
        with tempfile.TemporaryDirectory() as directory:
            destination = signing.prepare(self.environment(directory))
            self.assertEqual(destination.read_bytes(), b'private test bytes')
            self.assertEqual(stat.S_IMODE(destination.stat().st_mode), 0o600)
            with self.assertRaises(FileExistsError):
                signing.prepare(self.environment(directory))


class ReleaseTest(unittest.TestCase):
    def test_tag_matches_pubspec_and_has_an_android_build_number(self):
        self.assertEqual(release.metadata('version: 1.2.3+4\n', 'tag', 'v1.2.3'), ('1.2.3', '4'))
        with self.assertRaisesRegex(ValueError, 'must match'):
            release.metadata('version: 1.2.3+4\n', 'tag', 'v1.2.4')
        with self.assertRaises(ValueError):
            release.metadata('version: 1.2.3+0\n')
        with self.assertRaises(ValueError):
            release.metadata('version: 1.2.3+2100000001\n')


class SiteTest(unittest.TestCase):
    def test_site_generation_cannot_delete_the_build_root_or_an_external_folder(self):
        for destination in [site.ROOT, site.ROOT / 'build', Path('/tmp')]:
            with self.assertRaises(ValueError):
                site.build(destination)

    def test_local_links_must_exist_and_stay_within_the_site(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / 'index.html').write_text('<a href="missing.html">Missing</a>')
            with self.assertRaisesRegex(ValueError, 'Broken local link'):
                site.validate_links(root)
            (root / 'index.html').write_text('<a href="../outside.html">Escape</a>')
            with self.assertRaisesRegex(ValueError, 'escapes'):
                site.validate_links(root)
            (root / 'index.html').write_text('<a href="https://example.com/">External</a>')
            site.validate_links(root)


if __name__ == '__main__':
    unittest.main()
