"""Escopo do repository-check: arquivos versionáveis e registros históricos com contagem preservada."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

W = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(W / 'scripts'))
from repository_checks import REQUIRED, check

PERSONAL = '/home/' + 'someone/'


class RepositoryCheckScopeTests(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory(prefix='repository-checks-')
        self.root = Path(self.temporary.name)
        for name in REQUIRED:
            (self.root / name).parent.mkdir(parents=True, exist_ok=True)
            (self.root / name).write_text('x\n')
        (self.root / '.gitignore').write_text('private/\n')
        subprocess.run(['git', 'init', '-q', str(self.root)], check=True)

    def tearDown(self):
        self.temporary.cleanup()

    def write(self, relative, text):
        path = self.root / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)
        return path

    def declare(self, files):
        self.write('governance/repository.json', json.dumps({'role': 'administration',
                                                             'historical_host_paths': {'files': files}}))

    def problems(self):
        return check(self.root)['problems']

    def test_clean_repository_passes(self):
        self.assertEqual(check(self.root)['status'], 'PASS')

    def test_ignored_private_evidence_is_out_of_scope_but_versionable_files_are_not(self):
        self.write('private/evidence.json', f'"{PERSONAL}x"')
        self.assertEqual(self.problems(), [])
        self.write('docs/new.md', f'{PERSONAL}x')  # não rastreado e não ignorado: versionável
        self.assertEqual(self.problems(), ['Personal host path: docs/new.md'])

    def test_historical_record_capped_at_preserved_count(self):
        self.write('HISTORY.md', f'{PERSONAL}a {PERSONAL}b\n')
        self.declare({'HISTORY.md': 2})
        self.assertEqual(self.problems(), [])
        self.write('HISTORY.md', f'{PERSONAL}a {PERSONAL}b\nnova entrada {PERSONAL}c\n')
        self.assertEqual(self.problems(), ['Personal host path: HISTORY.md (3 > 2 preserved)'])

    def test_code_cannot_be_declared_historical(self):
        self.write('scripts/tool.py', f'ROOT = "{PERSONAL}x"\n')
        self.declare({'scripts/tool.py': 1})
        self.assertIn('Invalid historical host-path declaration: scripts/tool.py', self.problems())
        self.assertIn('Personal host path: scripts/tool.py', self.problems())

    def test_stale_or_invalid_declarations_fail(self):
        self.declare({'GONE.md': 1, 'ZERO.md': 0})
        self.write('ZERO.md', 'x')
        self.assertEqual(sorted(self.problems()), ['Declared historical record missing: GONE.md',
                                                   'Invalid historical host-path declaration: ZERO.md'])

    def test_without_git_the_whole_tree_is_scanned(self):
        subprocess.run(['rm', '-rf', str(self.root / '.git')], check=True)
        self.write('private/evidence.json', f'"{PERSONAL}x"')
        self.assertEqual(self.problems(), ['Personal host path: private/evidence.json'])


if __name__ == '__main__':
    unittest.main()
