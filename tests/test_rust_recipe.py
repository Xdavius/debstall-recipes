from pathlib import Path
import os
import subprocess
import tempfile
import unittest

ROOT=Path(__file__).resolve().parents[1]
RECIPE=ROOT/'packages/rust-bin/rust-bin.pacscript'
COMPONENTS={'rustc':'rustc','cargo':'cargo','rustfmt':'rustfmt-preview','rust-clippy':'clippy-preview','libstd-rust-dev':'rust-std','rust-src':'rust-src'}

class RustRecipeTests(unittest.TestCase):
    def test_native_payloads_and_exact_dependencies(self):
        for arch,target in [('amd64','x86_64-unknown-linux-gnu'),('i386','i686-unknown-linux-gnu')]:
            with self.subTest(arch=arch), tempfile.TemporaryDirectory() as directory:
                root=Path(directory)
                for name,component in COMPONENTS.items():
                    archive={'rust-clippy':'clippy','libstd-rust-dev':'rust-std'}.get(name,name)
                    suffix='' if name=='rust-src' else '-'+target
                    base=root/f'{archive}-1.93.1{suffix}'
                    payload=base/(component+'-'+target if component=='rust-std' else component)
                    payload.mkdir(parents=True)
                    (payload/'manifest.in').write_text('upstream installer metadata')
                    (base/'LICENSE-MIT').write_text('MIT license')
                    (base/'LICENSE-APACHE').write_text('Apache license')
                    if name=='rustc':
                        files=['bin/rustc','bin/rustdoc','bin/rust-gdb','lib/librustc_driver-test.so','lib/libLLVM.so.21','lib/rustlib/'+target+'/bin/rust-lld','share/doc/rust/COPYRIGHT.html']
                    elif name=='libstd-rust-dev':files=['lib/rustlib/'+target+'/lib/libstd-test.rlib','lib/rustlib/'+target+'/lib/libstd-test.so']
                    elif name=='rust-src':files=['lib/rustlib/src/rust/library/std/src/lib.rs']
                    else:files=['bin/'+{'rust-clippy':'clippy-driver'}.get(name,name)]
                    for relative in files:
                        p=payload/relative;p.parent.mkdir(parents=True,exist_ok=True);p.write_text('payload')
                        if relative.startswith('bin/'):p.chmod(0o755)
                script=r'''
set -euo pipefail
source "$TEST_RECIPE"
prepare
for pacname in rustc cargo rustfmt rust-clippy rust-src libstd-rust-dev; do
 pkgdir="$srcdir/out/$pacname"
 (
   mkdir -p "$pkgdir"
   "package_$pacname"
   declare -p autodepends depends coinstallable custom_fields 2>/dev/null > "$srcdir/$pacname.env" || :
 )
done
'''
                env=dict(os.environ,CARCH=arch,srcdir=str(root),TEST_RECIPE=str(RECIPE))
                result=subprocess.run(['bash','-c',script],env=env,text=True,capture_output=True)
                self.assertEqual(result.returncode,0,result.stderr)
                out=root/'out'
                self.assertTrue((out/'rustc/usr/lib/librustc_driver-test.so').exists())
                self.assertTrue((out/'rustc/usr/lib/libLLVM.so.21').exists())
                self.assertTrue((out/f'libstd-rust-dev/usr/lib/rustlib/{target}/lib/libstd-test.rlib').exists())
                self.assertTrue((out/'rust-src/usr/lib/rustlib/src/rust/library/std/src/lib.rs').exists())
                self.assertFalse(list(out.rglob('manifest.in')))
                for name in ('rustc','cargo','rustfmt','rust-clippy'):
                    metadata=(root/f'{name}.env').read_text()
                    self.assertIn('=1.93.1-pacstall2',metadata)
                    self.assertIn('autodepends="true"',metadata)
                    self.assertNotIn('coinstallable=',metadata)
                    self.assertNotIn('Multi-Arch: same',metadata)
                libstd_metadata=(root/'libstd-rust-dev.env').read_text()
                self.assertIn('Multi-Arch: same',libstd_metadata)
                self.assertNotIn('coinstallable=',libstd_metadata)
                self.assertIn('autodepends="false"',(root/'rust-src.env').read_text())
                owners={}
                for package in out.iterdir():
                    for file in package.rglob('*'):
                        if file.is_file():
                            relative=file.relative_to(package)
                            self.assertNotIn(relative,owners,f'{relative} owned by {package.name} and {owners.get(relative)}')
                            owners[relative]=package.name

    def test_native_recipe_has_no_separate_architecture_recipes(self):
        text=RECIPE.read_text()
        self.assertIn('multiarch=false',text)
        self.assertIn('source_amd64=',text)
        self.assertIn('source_i386=',text)
        self.assertNotIn('aarch64',text)
        self.assertNotIn('SKIP',text)
        self.assertNotIn('CARCH=',text)
        for arch in ('amd64','i386','arm64'):
            self.assertFalse((ROOT/f'packages/libstd-rust-dev-{arch}').exists())

if __name__=='__main__':unittest.main()
