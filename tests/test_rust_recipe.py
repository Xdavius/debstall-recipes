from pathlib import Path
import tomllib
import unittest

ROOT = Path(__file__).resolve().parents[1]
RECIPE = ROOT / "packages/rust-latest-bin/rust-latest-bin.debscript"
COMPONENTS = ("rustc", "cargo", "rustfmt", "rust-clippy", "rust-src", "libstd-rust-dev")


class RustRecipeTests(unittest.TestCase):
    def setUp(self):
        self.recipe = tomllib.loads(RECIPE.read_text())

    def test_followed_sources_and_architectures(self):
        recipe = self.recipe
        self.assertEqual(recipe["pkgname"], "rust-latest-bin")
        self.assertEqual(recipe["pkgver"], "latest")
        self.assertEqual(recipe["type"], "binary")
        self.assertEqual(recipe["repology"], ["project: rust"])
        self.assertEqual(recipe["sha256"], "remote:${source}.sha256")
        self.assertEqual(recipe["arch"], ["amd64", "i386"])
        self.assertEqual(recipe["packages"], list(COMPONENTS))
        for name in COMPONENTS:
            with self.subTest(package=name):
                package = recipe["package"][name]
                self.assertNotIn("sha256", package)
                if name == "rust-src":
                    self.assertEqual(package["arch"], ["all"])
                    sources = [package["source"]]
                else:
                    self.assertEqual(set(package["source"]), {"amd64", "i386"})
                    self.assertIn("x86_64-unknown-linux-gnu", package["source"]["amd64"])
                    self.assertIn("i686-unknown-linux-gnu", package["source"]["i386"])
                    sources = package["source"].values()
                for source in sources:
                    self.assertIn("https://static.rust-lang.org/dist/", source)
                    self.assertIn("${pkgver}", source)
        self.assertFalse((ROOT / "packages/rust-bin").exists())
        for arch in ("amd64", "i386", "arm64"):
            self.assertFalse((ROOT / f"packages/libstd-rust-dev-{arch}").exists())

    def test_native_payloads_and_exact_dependencies(self):
        packages = self.recipe["package"]
        self.assertEqual(self.recipe["dh_libdir"], ["debian/rustc/usr/lib"])
        self.assertIn("libstd-rust-dev=${version}", packages["rustc"]["depends"])
        self.assertEqual(packages["cargo"]["depends"], ["rustc=${version}"])
        for name in ("rustfmt", "rust-clippy"):
            self.assertEqual(packages[name]["depends"], ["rustc=${version}", "cargo=${version}"])
        self.assertTrue(packages["libstd-rust-dev"]["coinstallable"])
        for name in COMPONENTS:
            if name != "libstd-rust-dev":
                self.assertFalse(packages[name].get("coinstallable", False))
        self.assertIn("rustc/lib:/usr/lib", packages["rustc"]["folders"])
        self.assertIn("rustc/bin:/usr/bin", packages["rustc"]["folders"])
        self.assertIn("rustc/libexec:/usr/libexec", packages["rustc"]["folders"])
        self.assertIn("cargo/bin:/usr/bin", packages["cargo"]["folders"])
        self.assertIn("rustfmt-preview/bin:/usr/bin", packages["rustfmt"]["folders"])
        self.assertIn("clippy-preview/bin:/usr/bin", packages["rust-clippy"]["folders"])
        self.assertIn("rust-src/lib:/usr/lib", packages["rust-src"]["folders"])
        self.assertEqual(packages["libstd-rust-dev"]["folders"], ["lib:/usr/lib"])
        self.assertIn("x86_64-unknown-linux-gnu", packages["libstd-rust-dev"]["sourcedir"]["amd64"])
        self.assertIn("i686-unknown-linux-gnu", packages["libstd-rust-dev"]["sourcedir"]["i386"])
        self.assertIn("@rustc/LICENSE-MIT:/usr/share/doc/libstd-rust-dev/LICENSE-MIT", packages["libstd-rust-dev"]["files"])
        for package in packages.values():
            for mapping in package.get("folders", []) + package.get("files", []):
                self.assertNotIn("manifest.in", mapping)


if __name__ == "__main__":
    unittest.main()
