# Development and validation

## API reference

Compatibility target: WoW Forever **1.60.1.70888**, Interface **16001**. Checked on 2026-11-12 against Blizzard's exported UI source in the [Gethe mirror, forever branch](https://github.com/Gethe/wow-ui-source/tree/forever), revision `4cd0ab752a77164f654ccbca9d0c1fe8dafceebe`. Builds 70755–70888 changed no API, constant, template, or keybinding behavior this addon uses.

Relevant client source:

- `Blizzard_Settings_Shared/Blizzard_Keybindings.lua`: `GetBinding(index)` uses the single supported index argument and returns action, category, and keys. The same file binds with `SetBinding(key, action, bindingContext)` using `C_KeyBindings.GetBindingContextForAction`; Forever loads `Blizzard_Gamepad` bindings declared with `bindingContext="GamepadModeInGameCore"`. `GetBindingAction(key)` reads keys bound to SPELL/MACRO/ITEM/CLICK actions, which the command list does not include.
- `Blizzard_Settings_Shared/Blizzard_Settings.lua`: binding selection uses both `LoadBindings` and `SaveBindings`; the final saved set determines the persisted active selection.
- `Blizzard_MacroUI/Blizzard_MacroUI.lua` and `Blizzard_MacroIconSelector.lua`: macro scope, indices, and creation. The macro window saves a body with `EditMacro(index, nil, nil, body)`, keeping the stored icon; restore does the same for `#show` macros.
- `Blizzard_APIDocumentationGenerated/MacroConstantsDocumentation.lua`: `Constants.MacroConsts` has 120 account and 30 character slots. Runtime constants are preferred to fallbacks.
- `Blizzard_APIDocumentationGenerated/SpellDocumentation.lua`: `C_Spell.PickupSpell`.
- `Blizzard_ActionBar/Shared/ActionButton.lua`: action cursor and placement APIs. Its spell-alert handling compares a macro slot's id with a spell id when the sub type is `spell`, so `GetActionInfo` returns the macro index only without a sub type; the slot's macro is found from `C_ActionBar.GetActionText`. `MultiActionBars.lua` puts MultiBar5-7 on pages 13-15 (slots 145-180).
- `Blizzard_APIDocumentationGenerated/AddOnsDocumentation.lua`: addon enumeration and loaded status.
- `Blizzard_SettingsDefinitions_Frame` (files loaded for the camelot game type): the CVar names behind Forever's Settings menu, used for the game-settings list. Extended at revision `e52e9b10ac9a55e7e3a7956f407da0872bf8a922` (1.60.1.71309) with `Nameplates.lua`, `Blizzard_NamePlates/Camelot/Blizzard_NamePlateConstants.lua`, `Mainline/CombatOverrides.lua`, and `Blizzard_SettingsDefinitions_Shared` (`Audio.lua`, `AudioAssist.lua`, `Gamepad.lua`, `Mac.lua`, `Network.lua`). Graphics, language, sound-device, voice-chat and network options are left out because they belong to the computer.
- `Blizzard_Minimap/Camelot/AddonCompartment.xml`: Forever has the addon compartment, which reads `AddonCompartmentFunc` from the TOC.
- `Blizzard_PlayerSpells/Camelot/ClassTalents/Blizzard_ClassTalentsFrame.lua` and `Blizzard_APIDocumentationGenerated/SharedTraitsDocumentation.lua` (read at revision `e52e9b10ac9a55e7e3a7956f407da0872bf8a922`): the talent tree headers come from `C_Traits.GetGroupDisplayInfoByTreeID` and `C_Traits.GetGroupCurrencyInfo`, and the active config from `C_SpecializationInfo.GetCombatConfigIDForSpecGroup(GetActiveSpecGroup())`. The suggested profile name uses the group with the most points spent.
- `Blizzard_EditMode/Shared/EditModeManager.lua` and `Blizzard_APIDocumentationGenerated/EditModeManagerDocumentation.lua` (revision `e52e9b10ac9a55e7e3a7956f407da0872bf8a922`): `C_EditMode.GetLayouts` returns the player's layouts with an `activeLayout` index that counts the presets first; `SaveLayouts` receives presets followed by account then character layouts; `ConvertLayoutInfoToString` and `ConvertStringToLayoutInfo` give the export text; `Constants.EditModeConsts.EditModeMaxLayoutsPerType` is 5. `EDIT_MODE_LAYOUTS_UPDATED` is a synchronous event, so Blizzard's handler may run inside the addon's call; the restore report therefore asks for a reload.
- Installed Interface 16001 TOCs: saved-variable names and scopes. No player saved values were read during development.

Runtime checks still handle missing APIs and report unsupported settings. Source compatibility is not equivalent to live-game validation.

## Data flow

`Registry.lua` defines trusted local addon-to-global mappings. `Caches.lua` is hand-maintained (so the scanners never overwrite it) and marks cache variables that are skipped unless the player opts in. `Codec.lua` encodes primitive data and plain tables using a bounded length-prefixed format, Base64, and Adler-32 calculated in 5552-byte blocks. The checksum detects accidental corruption, not the trustworthiness or authorship of the sender. `Providers.lua` reads, restores, and verifies each category against live values. `Profiles.lua` validates imports, owns the database, preserves successful sections when an optional capture API fails, resolves the newest current-character profile as the startup default, and requires a complete recovery snapshot before restore. Up to five snapshots are kept in `recoveries`; a failed section rolls back every attempted section from the snapshot. `NS.Preview` runs the post-restore comparisons as a dry run for **Review & restore**. `Locales.lua` provides English, Simplified Chinese, and Traditional Chinese text with English fallback. `UI.lua` provides the movable profile manager, selectable saved-data inspector, draggable minimap launcher, persisted layout preferences, and visible checksum status; `Core.lua` initializes storage and handles the slash commands and pending logout writes.

An import never changes player settings. Restore uses only the explicitly selected sections and still requires registered, loaded addons. Generic addon restore mutates existing tables to preserve AceDB references; a final logout pass mitigates later in-session cache writes, but does not guarantee event ordering against another addon's logout handler. The restored values are also saved in `staged` and written again on each addon's `ADDON_LOADED` after the reload. This relies on frames receiving events in registration order, so it reaches only addons that load after Save My Config; `PLAYER_LOGIN` reports the rest and clears the staged data. Staged data is dropped if a different character logs in.

## Validation

`python3 scripts/check.py` checks Lua 5.1 syntax and runs mocked Lua and Python tests. Lua tests cover serialization, malformed imports, resource limits, both binding scopes, active-set persistence, rollback, combat rejection, macro replacement/capacity, action-bar restoration, missing actions, safe addon globals, preserved table references, recovery snapshots, profile limits, and GUI construction/callbacks. The mocked renderer cannot verify actual layout, font clipping, client taint, or protected API behavior.

`tests/test_powershell.ps1` runs Windows backup/restore and registry integration tests using synthetic fixtures. It shadows the process query only inside the test so a running real game does not block fake-data tests; a separate test proves the production running-game guard rejects a WoW process. No real WTF file is read or changed.

CI checks Linux tests, Windows offline-tool tests, and ZIP construction. Every
successful push to `main` creates `ForeverSaveMyConfig-vX.Y.Z` from the tested
artifact and targets that exact commit. Pull-request CI rejects a TOC version
whose tag already exists, so every merge must include a fresh semantic version
and matching changelog entry. Release creation fails rather than overwriting an
existing tag or release. Initial releases remain prereleases until live
acceptance is complete.

## Live acceptance checklist (pending)

1. Restart the client for first discovery; check the addon list and open `/fconfig` on a test character. Check scaling at the user's resolution and that all dialogs, text areas, and scrolling work.
2. Save a small profile. Reload and verify persistence. Export, import, and compare its source, section counts, and macro text.
3. Back up the full WTF folder with WoW closed before deliberately changing real settings. Keep that archive outside the addon folder.
4. Change a known key and verify binding restore in both account and character mode, including multiple keys for one action. Check that the original active scope persists through reload.
5. Test unique macro updates and creation in each scope. Check full macro capacity, duplicate names, non-ASCII bodies, and action slots referring to macros after IDs reorder.
6. Confirm direct (SPELL/MACRO/CLICK) bindings and gamepad-mode bindings survive save, restore and reload. Confirm a `#showtooltip` macro keeps its dynamic icon after restore.
7. Change one registered setting in Classmate and Questie. Restore addon data, reload, and check both the UI and persistence across a second reload. Exercise load-on-demand addon coverage. Confirm Auctionator's price database is excluded by default, and check the "After reload" lines in **Last restore report**. Do not claim universal compatibility from these samples.
8. Test known spell/item/macro slots, saved empty slots, and unavailable spells on a different character. Check cursor preservation and protected-action errors.
9. Enter combat and verify saves/restores are blocked before mutation. Leave combat and test recovery and restore error reporting.
10. Check the redesigned window at the user's resolution and UI scale: crest textures, button text, tabs, checkbox labels in Chinese locales, and the addon compartment entry.
11. Test the full offline backup and restore on a disposable copy of a client directory, not the only copy of real settings.

## CurseForge publishing

The repository secret `CURSE_FORGE` is consumed only inside GitHub Actions.
Repository variable `CURSEFORGE_PROJECT_ID` is set to **1704390**, supplied by
the owner. Project 1700438, which belongs to a different addon, is explicitly rejected.
`CURSEFORGE_PUBLISH_ENABLED=true` enables publication after the owner explicitly
resumed it on 2026-09-20. Every successful `main` release uploads its tested ZIP;
manual dry runs remain available for credential and game-version validation.

Run **Publish Save My Config to CurseForge** with an existing GitHub release tag.
The manual workflow defaults to a dry run: it verifies the released ZIP, token,
and exact game-version lookup without uploading. A dry run can run before the
project ID is configured; it does not verify project-specific upload permission.
Set `dry_run=false` only for a configured destination after publishing is enabled.
Future main releases call the publisher automatically after the GitHub release
succeeds when `CURSEFORGE_PUBLISH_ENABLED=true`.

Uploads use the official [CurseForge upload API](https://support.curseforge.com/support/solutions/articles/9000197321-curseforge-api)
and the existing GitHub ZIP, not a rebuilt artifact. The API must expose the
exact Forever game version. Preview files are uploaded as beta. Success writes a
receipt containing file ID, project ID, game-version ID, tag, and ZIP SHA-256 to
the GitHub release and workflow artifacts. Existing matching receipts skip repeat
uploads. A failed or uncertain POST must not be retried without checking the
project's Files page; the API does not offer an idempotency key. File acceptance
does not imply moderation approval or an update to project-page metadata.

`python3 scripts/install.py '<AddOns>' --scan` installs and then regenerates the installed `Registry.lua` from the TOC declarations in that client folder. The scanned file's digest goes into the install manifest, so the next install recognises it as its own. The repository's bundled registry is not changed. The installed `Registry.lua` then differs from the source by design; every other file must still match byte for byte.
