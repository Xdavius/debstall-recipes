"""Exercise the recipe's real build/package functions for both native ABIs."""
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
RECIPE = ROOT / 'packages/mangohud/mangohud.pacscript'


class MangoHudTests(unittest.TestCase):
    def run_recipe(self, triplet, shlib_status=0):
        with tempfile.TemporaryDirectory() as directory:
            work = Path(directory)
            script = r'''
set -euo pipefail
source "$1"
mkdir -p "${pkgname}~${pkgver}"
pkgdir="$PWD/stage"
safeenv="$PWD/safeenv"
NCPU=2
TEST_LOG="$PWD/commands"
dpkg-architecture() { printf '%s\n' "$TEST_TRIPLET"; }
meson() {
    printf '%s\n' "$*" >> "$TEST_LOG"
    if [[ $1 == install ]]; then
        mkdir -p "$pkgdir/usr/lib/$TEST_TRIPLET/mangohud"
        touch "$pkgdir/usr/lib/$TEST_TRIPLET/mangohud/libMangoHud.so"
    fi
}
dpkg-shlibdeps() {
    [[ $* == *"usr/lib/$TEST_TRIPLET/mangohud/libMangoHud.so"* ]] || return 99
    printf 'shlibs:Depends=libc6 (>= 2.36), libspdlog1.15-fmt10\n'
    return "$TEST_SHLIB_STATUS"
}
build
cd ..
package
source "$safeenv"
printf '%s\n' "${depends[@]}" > "$TEST_DEPS"
'''
            import os
            env = dict(os.environ, TEST_TRIPLET=triplet, TEST_SHLIB_STATUS=str(shlib_status), TEST_DEPS=str(work/'depends'))
            result = subprocess.run(['bash','-c',script,'test',str(RECIPE)],cwd=work,env=env,text=True,capture_output=True)
            commands = (work/'commands').read_text()
            deps = (work/'depends').read_text() if (work/'depends').exists() else ''
            return result, commands, deps

    def test_native_build_and_runtime_dependencies_for_both_architectures(self):
        for triplet in ('x86_64-linux-gnu','i386-linux-gnu'):
            with self.subTest(triplet=triplet):
                result, commands, deps = self.run_recipe(triplet)
                self.assertEqual(result.returncode,0,result.stderr)
                self.assertIn('--libdir=lib/'+triplet,commands)
                self.assertIn('-Ddynamic_string_tokens=true',commands)
                self.assertIn('-Dwith_nvml=enabled',commands)
                self.assertNotIn('-m32',commands)
                self.assertIn('libc6>=2.36',deps)
                self.assertIn('libspdlog1.15-fmt10',deps)
                self.assertIn('libxnvctrl0',deps)

    def test_unresolved_runtime_dependencies_fail_packaging(self):
        result, _, deps = self.run_recipe('i386-linux-gnu',1)
        self.assertNotEqual(result.returncode,0)
        self.assertEqual(deps,'')

    def test_no_duplicate_recipe_in_repository_index(self):
        self.assertFalse((ROOT/'packages/mangohud-lib32').exists())
        self.assertNotIn('mangohud-lib32',(ROOT/'packagelist').read_text())


if __name__ == '__main__':
    unittest.main()
