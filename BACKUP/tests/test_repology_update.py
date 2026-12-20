import hashlib
import importlib.util
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import urllib.error

SPEC = importlib.util.spec_from_file_location('updater', Path(__file__).resolve().parents[1] / 'scripts/repology-update.py')
u = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(u)

RECIPE = '''pkgname="probe"
repology=("project: probe")
pkgver="1.0"
pkgrel=4
source=("@probe::https://example.org/probe-${pkgver}.tar.gz")
sha256sums=("old")
package() {
  echo "${pkgver}"
}
'''


class FakeAPI:
    def __init__(self, data=None):
        self.data = data if data is not None else [{'version': '2.0', 'status': 'newest'}]

    def get(self, project):
        return self.data


class UpdaterTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.path = self.root / 'packages/probe/probe.pacscript'
        self.path.parent.mkdir(parents=True)
        self.path.write_text(RECIPE)
        self.urls = []

    def fetch(self, url):
        self.urls.append(url)
        return {key: hashlib.new(algo, b'new upstream archive').hexdigest() for key, algo in u.HASHES.items()}

    def scan(self, api=None, apply=True):
        return u.scan(self.root, api or FakeAPI(), apply, self.fetch)

    def test_update_version_release_checksum_and_keep_functions(self):
        report, body, paths = self.scan()
        text = self.path.read_text()
        self.assertIn('pkgver="2.0"', text)
        self.assertIn('pkgrel="1"', text)
        self.assertIn(hashlib.sha256(b'new upstream archive').hexdigest(), text)
        self.assertIn('echo "${pkgver}"', text)
        self.assertEqual(self.urls, ['https://example.org/probe-2.0.tar.gz'])
        self.assertEqual(paths, [self.path])
        self.assertEqual(report, u.EMPTY_REPORT)
        self.assertIn('compilation à valider', body)

    def test_check_does_not_change_files_or_download(self):
        self.scan(apply=False)
        self.assertEqual(self.path.read_text(), RECIPE)
        self.assertFalse(self.urls)

    def test_equal_or_older_version_never_downgrades(self):
        for version in ('1.0', '0.9', '1.0.0'):
            with self.subTest(version=version):
                self.scan(FakeAPI([{'version': version, 'status': 'newest'}]))
                self.assertEqual(self.path.read_text(), RECIPE)
        self.assertFalse(self.urls)

    def test_ignore_devel_and_untrusted_versions(self):
        self.scan(FakeAPI([{'version': '1.0', 'status': 'newest'},
                           {'version': '3.0', 'status': 'devel'},
                           {'version': '9.0', 'status': 'untrusted'}]))
        self.assertEqual(self.path.read_text(), RECIPE)

    def test_ambiguous_stable_versions_require_review(self):
        report, _, paths = self.scan(FakeAPI([{'version': v, 'status': 'newest'} for v in ('2.0','3.0')]))
        self.assertIn('unique', report)
        self.assertFalse(paths)

    def test_non_numeric_versions_require_review(self):
        report, _, paths = self.scan(FakeAPI([{'version': '2.0rc1', 'status': 'newest'}]))
        self.assertIn('comparaison manuelle', report)
        self.assertFalse(paths)

    def test_debian_source_requires_manual_update(self):
        self.path.write_text(RECIPE.replace('source=(', 'debian_source="probe_${pkgver}.dsc"\nsource=('))
        report, _, paths = self.scan()
        self.assertIn('.dsc', report)
        self.assertFalse(paths)

    def test_git_is_reported_even_when_version_matches(self):
        self.path = self.path.rename(self.path.with_name('probe-git.pacscript'))
        report, _, paths = self.scan(FakeAPI([{'version':'1.0','status':'newest'}]))
        self.assertIn('suivi des commits', report)
        self.assertFalse(paths)

    def test_local_patch_requires_review(self):
        self.path.write_text(RECIPE.replace('tar.gz")', 'tar.gz" "fix.patch")').replace('("old")', '("old" "patchhash")'))
        report, _, paths = self.scan()
        self.assertIn('patch', report)
        self.assertFalse(paths)
        self.assertEqual(u.literal(u.assignments(self.path.read_text()), 'pkgver'), '1.0')

    def test_hardcoded_version_requires_review(self):
        self.path.write_text(RECIPE.replace('echo "${pkgver}"', 'echo "1.0"'))
        report, _, paths = self.scan()
        self.assertIn('écrite en dur', report)
        self.assertFalse(paths)

    def test_fixed_source_url_requires_review(self):
        self.path.write_text(RECIPE.replace('probe-${pkgver}.tar.gz', 'latest.tar.gz'))
        report, _, paths = self.scan()
        self.assertIn('URL', report)
        self.assertFalse(paths)

    def test_download_failure_leaves_recipe_unchanged(self):
        with patch.object(self, 'fetch', side_effect=urllib.error.URLError('missing archive')):
            report, _, paths = self.scan()
        self.assertIn('missing archive', report)
        self.assertFalse(paths)
        self.assertEqual(self.path.read_text(), RECIPE)

    def test_unknown_project_and_missing_metadata_are_reported(self):
        self.assertIn('absent de Repology', self.scan(FakeAPI([]))[0])
        self.path.write_text(RECIPE.replace('repology=("project: probe")\n', ''))
        self.assertIn('identifiant repology', self.scan()[0])

    def test_all_architecture_checksums_updated(self):
        self.path.write_text(RECIPE.replace('source=', 'source_amd64=').replace('sha256sums=', 'sha256sums_amd64=').replace('package()', 'source_i386=("https://example.org/i386-${pkgver}.tar.gz")\nsha512sums_i386=("SKIP")\npackage()'))
        self.scan()
        self.assertEqual(len(self.urls), 2)
        fields = u.assignments(self.path.read_text())
        self.assertEqual(fields['sha512sums_i386'][0], [hashlib.sha512(b'new upstream archive').hexdigest()])

    def test_shared_download_is_cached_and_nested_recipes_scanned(self):
        nested = self.path.parent / 'dep/dep.pacscript'
        nested.parent.mkdir()
        nested.write_text(RECIPE)
        _, _, paths = self.scan()
        self.assertEqual(len(paths), 2)
        self.assertEqual(len(self.urls), 1)

    def test_shell_commands_are_not_executed(self):
        marker = self.root / 'executed'
        self.path.write_text(RECIPE.replace('pkgver="1.0"', f'pkgver="$(touch {marker})"'))
        report, _, paths = self.scan()
        self.assertIn('littérale', report)
        self.assertFalse(marker.exists())
        self.assertFalse(paths)

    def test_api_failure_prevents_partial_writes(self):
        second = self.path.parent / 'z.pacscript'
        second.write_text(RECIPE.replace('project: probe','project: unavailable'))
        api = u.StrictRepology()
        with patch.object(u.Repology, 'get', side_effect=[FakeAPI().data, urllib.error.URLError('offline')]):
            with self.assertRaises(u.APIError):
                self.scan(api)
        self.assertEqual(self.path.read_text(), RECIPE)

    def test_single_quoted_and_escaped_variables_are_not_expanded(self):
        for source in ("source=('https://example.org/${pkgver}.tar.gz')", 'source=("https://example.org/\\$pkgver.tar.gz")'):
            with self.subTest(source=source):
                self.path.write_text(RECIPE.replace('source=("@probe::https://example.org/probe-${pkgver}.tar.gz")', source))
                report, _, paths = self.scan()
                self.assertIn('vérification manuelle', report)
                self.assertFalse(paths)

    def test_real_repository_metadata_covers_every_active_recipe(self):
        packages = Path(__file__).resolve().parents[1] / 'packages'
        recipes = list(packages.rglob('*.pacscript'))
        self.assertTrue(recipes)
        for recipe in recipes:
            with self.subTest(recipe=recipe):
                fields = u.assignments(recipe.read_text())
                projects = [v for v in fields.get('repology', ([],))[0] if v.startswith('project: ')]
                self.assertEqual(len(projects), 1)

    def test_api_deduplicates_project_queries(self):
        fixtures = self.root / 'api'
        fixtures.mkdir()
        source = fixtures / 'probe.json'
        source.write_text(json.dumps(FakeAPI().data))
        api = u.Repology(fixtures)
        self.assertEqual(api.get('probe'), FakeAPI().data)
        source.unlink()
        self.assertEqual(api.get('probe'), FakeAPI().data)


if __name__ == '__main__':
    unittest.main()
