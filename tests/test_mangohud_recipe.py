"""Exercise the recipe's real build/package functions for both native ABIs."""
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
RECIPE = ROOT / 'packages/mangohud/mangohud.pacscript'


class MangoHudTests(unittest.TestCase):
    def run_recipe(self, triplet):
        with tempfile.TemporaryDirectory() as directory:
            work = Path(directory)
            script = r'''
set -euo pipefail
source "$1"
mkdir -p "${pkgname}~${pkgver}"
pkgdir="$PWD/stage"
libdir="/usr/lib/$TEST_TRIPLET"
NCPU=2
TEST_LOG="$PWD/commands"
meson() {
    printf '%s\n' "$*" >> "$TEST_LOG"
    if [[ $1 == install ]]; then
        mkdir -p "$pkgdir/usr/lib/$TEST_TRIPLET/mangohud"
        touch "$pkgdir/usr/lib/$TEST_TRIPLET/mangohud/libMangoHud.so"
    fi
}

build
cd ..
package
[[ $autodepends == true && $coinstallable == true ]]
printf '%s\n' "${depends[@]}" > "$TEST_DEPS"
'''
            import os
            env = dict(os.environ, TEST_TRIPLET=triplet, TEST_DEPS=str(work/'depends'))
            result = subprocess.run(['bash','-c',script,'test',str(RECIPE)],cwd=work,env=env,text=True,capture_output=True)
            commands = (work/'commands').read_text()
            deps = (work/'depends').read_text() if (work/'depends').exists() else ''
            return result, commands, deps

    def test_native_build_and_runtime_dependencies_for_both_architectures(self):
        for triplet in ('x86_64-linux-gnu','i386-linux-gnu'):
            with self.subTest(triplet=triplet):
                result, commands, deps = self.run_recipe(triplet)
                self.assertEqual(result.returncode,0,result.stderr)
                self.assertIn('--libdir=/usr/lib/'+triplet,commands)
                self.assertIn('-Ddynamic_string_tokens=true',commands)
                self.assertIn('-Dwith_nvml=enabled',commands)
                self.assertNotIn('-m32',commands)
                self.assertIn('libxnvctrl0',deps)

    def test_no_duplicate_recipe_in_repository_index(self):
        self.assertFalse((ROOT/'packages/mangohud-lib32').exists())
        self.assertNotIn('mangohud-lib32',(ROOT/'packagelist').read_text())


if __name__ == '__main__':
    unittest.main()
