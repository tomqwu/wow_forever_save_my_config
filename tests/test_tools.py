import importlib.util
from pathlib import Path
import sys
import tempfile
import unittest
from unittest import mock
import zipfile
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
import registry
import package
import install
import release_guard
import shutil
import subprocess
import sync_accounts


class ToolsTests(unittest.TestCase):
    def test_registry_reads_only_declarations_and_scopes(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            addon = root / 'Example'
            addon.mkdir()
            (addon / 'Example.toc').write_text('## Interface: 16001\n## SavedVariables: ExampleDB, Other\n## SavedVariablesPerCharacter: CharDB\n')
            (addon / 'Private.lua').write_text('private configuration must not be read')
            data = registry.scan(root)
            self.assertEqual(data, {'Example': {'ExampleDB': 'account', 'Other': 'account', 'CharDB': 'character'}})
            self.assertNotIn('private', registry.render(data))

    def test_registry_follows_forever_load_conditions_and_symbol_folders(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            grabber = root / '!BugGrabber'
            grabber.mkdir()
            (grabber / '!BugGrabber.toc').write_text('## Interface: 16001\n## SavedVariables: BugGrabberDB\n')
            training = root / 'WhatsTraining'
            training.mkdir()
            # Shape of WhatsTraining's real TOC: one line per game type.
            (training / 'WhatsTraining.toc').write_text(
                '## Interface: 20506, 16001, 11509\n'
                '## SavedVariables: WT_Minimap, WT_EnableProfessions [AllowLoadGameType classic][ExcludeLoadGameType camelot]\n'
                '## SavedVariables: WT_Minimap, WT_TrainAll [AllowLoadGameType camelot][ExcludeLoadGameType classic]\n'
                '## SavedVariables: WT_Shared\n'
                '## SavedVariablesPerCharacter: WT_IgnoredSpells [AllowLoadGameType vanilla, camelot]\n'
                '## SavedVariablesPerCharacter: WT_Mainline [AllowLoadGameType mainline]\n'
                '## OptionalDeps: TomTom [AllowLoadGameType classic][ExcludeLoadGameType camelot]\n')
            data = registry.scan(root)
            self.assertEqual(data['!BugGrabber'], {'BugGrabberDB': 'account'})
            self.assertEqual(data['WhatsTraining'], {'WT_Minimap': 'account', 'WT_TrainAll': 'account',
                                                     'WT_Shared': 'account', 'WT_IgnoredSpells': 'character'})
            self.assertIn('["!BugGrabber"] = {', registry.render(data))
            (root / 'Bad"Name').mkdir()
            with self.assertRaises(ValueError):
                registry.scan(root)

    def test_ambiguous_tocs_and_unsafe_declarations_refused(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            addon = root / 'Example'
            addon.mkdir()
            a = addon / 'Example.toc'
            b = addon / 'Example_Vanilla.toc'
            a.write_text('## Interface: 16001\n## SavedVariables: Good\n')
            b.write_text('## Interface: 16001\n## SavedVariables: Different\n')
            with self.assertRaises(ValueError):
                registry.scan(root)
            b.unlink()
            a.write_text('## Interface: 16001\n## SavedVariables: bad.name\n')
            with self.assertRaises(ValueError):
                registry.scan(root)

    def test_package_is_reproducible_and_exact_standalone_root(self):
        with tempfile.TemporaryDirectory() as directory:
            a = package.package(Path(directory) / 'a.zip')
            b = package.package(Path(directory) / 'b.zip')
            self.assertEqual(a.read_bytes(), b.read_bytes())
            with zipfile.ZipFile(a) as archive:
                for name in archive.namelist():
                    self.assertTrue(name.startswith('ForeverSaveMyConfig/'))
                    self.assertEqual(archive.read(name), (ROOT / 'addons' / name).read_bytes())

    def test_install_preserves_unexpected_local_edits(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            target, manifest = root / 'ForeverSaveMyConfig', root / 'manifest.json'
            install.install(target, manifest)
            changed = target / 'Core.lua'
            changed.write_text('-- local edit')
            with self.assertRaises(SystemExit):
                install.install(target, manifest)
            self.assertEqual(changed.read_text(), '-- local edit')

    def test_install_scan_registers_local_addons_and_survives_updates(self):
        with tempfile.TemporaryDirectory() as directory:
            addons = Path(directory)
            for name, body in (('LFG - How It Should Be', '## Interface: 16001\n## SavedVariables: LFGDB\n'),
                               ('OldOnly', '## Interface: 11509\n## SavedVariables: OldDB\n')):
                (addons / name).mkdir()
                (addons / name / f'{name}.toc').write_text(body)
            target, manifest = addons / 'ForeverSaveMyConfig', addons / 'manifest.json'
            install.install(target, manifest, scan=True)
            local = (target / 'Registry.lua').read_text()
            self.assertIn('["LFG - How It Should Be"] = {', local)
            self.assertIn('["LFGDB"] = "account"', local)
            self.assertNotIn('OldDB', local)
            self.assertNotIn('ForeverSaveMyConfig', local)
            install.install(target, manifest, scan=True)  # its own scanned registry is not an unexpected edit
            install.install(target, manifest)  # without --scan the bundled registry returns
            self.assertEqual((target / 'Registry.lua').read_bytes(), (ROOT / 'addons/ForeverSaveMyConfig/Registry.lua').read_bytes())

    SAVED = (
        'ForeverSaveMyConfigDB = {\n["schema"] = 1,\n["profiles"] = {\n["Tank \\"main\\""] = {\n'
        '["schema"] = 1,\n["name"] = "Tank \\"main\\"",\n["created"] = 1700000000,\n'
        '["source"] = {\n["character"] = "Imp-Realm",\n["class"] = "WARLOCK",\n["build"] = "1.16.1",\n},\n'
        '["data"] = {\n["cvars"] = {\n["scale"] = -0.5,\n["note"] = "a\\\nb",\n["on"] = true,\n},\n'
        '["macros"] = {\n{\n["name"] = "One",\n}, -- [1]\n{\n["name"] = "Two",\n}, -- [2]\n"x", -- [3]\n1e3, -- [4]\nnil, -- [5]\ninf, -- [6]\n-inf, -- [7]\n},\n},\n},\n},\n["ui"] = {\n},\n}\n')

    def client(self, root, accounts):
        (root / 'Interface/AddOns').mkdir(parents=True)
        install.install(root / 'Interface/AddOns/ForeverSaveMyConfig', root / 'manifest.json')
        for name, text in accounts.items():
            folder = root / 'WTF/Account' / name / 'SavedVariables'
            folder.mkdir(parents=True)
            (folder / 'ForeverSaveMyConfig.lua').write_text(text)
            (folder / 'ForeverSaveMyConfig.lua.bak').write_text('not read')
            (folder / 'Private.lua').write_text('SomethingElse = { secret = 1 }')

    def test_sync_accounts_copies_profiles_as_data_and_survives_updates(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            self.client(root, {'111#1': self.SAVED, '222#2': self.SAVED.replace('Imp-Realm', 'Alt-Realm'), '333#3': 'Unrelated = 1\n'})
            sync_accounts.sync(root)
            shared = root / 'Interface/AddOns/ForeverSaveMyConfig/Shared.lua'
            text = shared.read_text()
            self.assertTrue(text.startswith(sync_accounts.MARKER))
            self.assertIn('Imp-Realm', text)
            self.assertIn('Alt-Realm', text)
            for private in ('111#1', '222#2', 'secret', 'SomethingElse'):
                self.assertNotIn(private, text)
            stamp = shared.stat().st_mtime_ns
            sync_accounts.sync(root)
            self.assertEqual(shared.stat().st_mtime_ns, stamp, 'an unchanged result is not rewritten')
            # An addon update keeps the generated file instead of refusing or replacing it.
            install.install(shared.parent, root / 'manifest.json')
            self.assertEqual(shared.read_text(), text)

    def test_sync_accounts_refuses_anything_but_data(self):
        for bad in ('os.execute("x")', 'function() end', 'SomeGlobal', '{ [f()] = 1 }', '{ [nil] = 1 }', '{ [inf] = 1 }', 'math.huge'):
            with tempfile.TemporaryDirectory() as directory:
                root = Path(directory)
                self.client(root, {'111#1': self.SAVED, '222#2': 'ForeverSaveMyConfigDB = {\n["profiles"] = ' + bad + ',\n}\n'})
                shared = root / 'Interface/AddOns/ForeverSaveMyConfig/Shared.lua'
                before = shared.read_text()
                with mock.patch.object(sync_accounts.time, 'sleep'), self.assertRaises(SystemExit):
                    sync_accounts.sync(root)
                self.assertEqual(shared.read_text(), before, bad)

    @unittest.skipUnless(shutil.which('lua5.1'), 'needs lua5.1')
    def test_sync_accounts_output_loads_identically_however_it_is_split(self):
        saved = sync_accounts.parse_saved(self.SAVED)
        profiles = sync_accounts.profiles_of(saved)
        self.assertEqual(len(profiles), 1)
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / 'whole.lua').write_text(sync_accounts.render(profiles, stamp=1))
            (root / 'split.lua').write_text(sync_accounts.render(profiles, chunk=2, stamp=1))
            (root / 'compare.lua').write_text(
                'local function load(name) local NS = {}; assert(loadfile(name))("x", NS); return NS.SharedRaw end\n'
                'local function same(a, b) if type(a) ~= "table" or type(b) ~= "table" then return a == b end\n'
                '  for k, v in pairs(a) do if not same(v, b[k]) then return false end end\n'
                '  for k in pairs(b) do if a[k] == nil then return false end end return true end\n'
                'local a, b = load(arg[1]), load(arg[2])\n'
                'local p = a[1]\n'
                'assert(#a == 1 and same(a, b) and p.name == \'Tank "main"\' and p.created == 1700000000)\n'
                'assert(p.data.cvars.scale == -0.5 and p.data.cvars.note == "a\\nb" and p.data.cvars.on == true)\n'
                'assert(p.data.macros[2].name == "Two" and p.data.macros[3] == "x" and p.data.macros[4] == 1000)\n'
                'assert(p.data.macros[5] == nil and p.data.macros[6] == math.huge and p.data.macros[7] == -math.huge)\n')
            subprocess.run(['lua5.1', str(root / 'compare.lua'), str(root / 'whole.lua'), str(root / 'split.lua')], check=True)

    def test_versions_match(self):
        import re
        toc = (package.ADDON / 'ForeverSaveMyConfig.toc').read_text()
        profiles = (package.ADDON / 'Profiles.lua').read_text()
        self.assertEqual(re.search(r'## Version: (\S+)', toc)[1], re.search(r"NS.Version = '(.*?)'", profiles)[1])

    def test_release_tag_comes_from_toc(self):
        self.assertRegex(release_guard.release_tag(), r'^ForeverSaveMyConfig-v\d+\.\d+\.\d+$')

    def test_release_guard_accepts_missing_tag(self):
        result = mock.Mock(returncode=1, stdout='', stderr='gh: Not Found (HTTP 404)')
        with mock.patch.object(release_guard.subprocess, 'run', return_value=result):
            release_guard.assert_unreleased('owner/repository', 'ForeverSaveMyConfig-v9.9.9')

    def test_release_guard_rejects_existing_tag(self):
        result = mock.Mock(
            returncode=0,
            stdout='{"object":{"sha":"abc123"}}',
            stderr='',
        )
        with mock.patch.object(release_guard.subprocess, 'run', return_value=result):
            with self.assertRaisesRegex(ValueError, 'already exists at abc123'):
                release_guard.assert_unreleased('owner/repository', 'ForeverSaveMyConfig-v9.9.9')

    def test_release_guard_does_not_hide_api_failures(self):
        result = mock.Mock(returncode=1, stdout='', stderr='gh: API rate limit exceeded')
        with mock.patch.object(release_guard.subprocess, 'run', return_value=result):
            with self.assertRaisesRegex(RuntimeError, 'Could not verify'):
                release_guard.assert_unreleased('owner/repository', 'ForeverSaveMyConfig-v9.9.9')


if __name__ == '__main__':
    unittest.main()
