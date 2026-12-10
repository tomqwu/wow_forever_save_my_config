# Changelog

## 0.28.0

- **A macro restore now replaces the macro list.** Restoring the **Macros** section makes your account and character macros exactly the profile's: matching macros stay, same-named ones are rewritten, missing ones are created, and **macros that are not in the profile are deleted**. Until now a restore only added and updated, so macros from someone else's profile stayed behind.
- **The preview lists every macro that would be deleted**, and such macros count as differences in the "matches your current setup" line.
- **Undo still works.** The recovery snapshot taken before each restore holds every macro, so restoring it from **Snapshots** brings deleted macros back.
- Account macros are shared by every character on the account, so replacing them affects your other characters too.
- Same-named macros are handled as separate macros throughout; the "ambiguous macro name" skip is gone.
- Tested with mocked client APIs only; not yet confirmed in the live game.

## 0.27.4

- **Macro slots no clue identifies are read from the cursor.** For a macro slot that the name, spell, icon and macro text cannot identify, saving now lifts the macro off the button, reads which macro the cursor holds and puts it straight back, as dragging it off and on again would. You may hear the pick-up sound once per such slot. It is skipped when something is already on the cursor; the slot is then left out with the usual warning. If the button does not take the macro back, it is placed again by its index.
- A restore check or the "matches your current setup" comparison no longer reports a difference for a macro slot it has no way to tell apart.
- **Save the profile again** to record slots that earlier saves left out.
- Tested with mocked client APIs only; not yet confirmed in the live game.

## 0.27.3

- **Macro slots are identified by every clue the client gives.** The client does not say which macro is in a slot, and the addon relied mostly on the text under the button, which a macro with a blank name does not have. A slot it could not identify was left out of the save, so a later restore kept whatever was in that slot, for example a spell another profile had put there. The slot's text, the spell or item it reports (including another rank of the same spell), the icon it draws and the spell's name in the macro's text are now all used.
- **A save that misses a macro slot says so.** The message after saving names how many macro slots are not in the save, and the capture note shows what the client reported for the slot.
- **Save the profile again** to record slots that earlier saves left out.
- Tested with mocked client APIs only; not yet confirmed in the live game.

## 0.27.2

- **Sync script accepts gaps in lists.** The game writes `nil` for an empty position in a list, and `inf` or `nan` for those numbers; the script refused the whole file on the first one. They are now copied as data. They are still refused as table keys. The addon itself is unchanged apart from the version.

## 0.27.1

- **Sync script reads the right file.** The game names an addon's saved file after the addon folder, `SavedVariables/ForeverSaveMyConfig.lua`; the script looked for `ForeverSaveMyConfigDB.lua` and found no profiles. The addon itself is unchanged apart from the version.

## 0.27.0

- **Accounts tab.** Profiles saved by your other game accounts on the same computer are listed in a third tab next to **Profiles** and **Snapshots**. They can be inspected, restored and exported, not changed.
- **Sync script.** The game never shows an addon another account's saved data, so `scripts/sync_accounts.py`, run outside the game, reads the addon's own saved file from each account folder and writes the profiles into the installed addon as `Shared.lua`. It copies data only, stops if a file holds anything else, and never writes account folder names. On macOS `--watch-install` adds a launch agent that syncs whenever an account saves; `--watch-remove` removes it.
- A profile from another account is checked like an import when it is first opened and is never stored in the current account's saved data. This account's own profiles are left out of the list.
- `scripts/install.py` keeps a generated `Shared.lua` across updates.
- **Restart the game once** after this update: it adds a file to the addon, which `/reload` does not pick up.
- Tested with mocked client APIs and synthetic saved files only; not yet confirmed in the live game.

## 0.26.5

- **Macros with the same or a blank name keep their bar slots.** A slot holding one of several same-named macros (often macros named with a space to hide the text) could not be identified and was left out of the save, so it stayed empty after switching profiles. Such macros are now told apart by the spell or item they show and by their icon, and a slot with no text is identified the same way. **Save the profile again** to record the slots that were left out.
- **Same-named macros are restored as separate macros.** On a character that had none of them, the second macro used to overwrite the first. Each is now created on its own.
- **An edited macro is still placed.** If a macro's text changed after the save and macros are not part of the restore, the macro with that name is put on the bar and the report says its text differs, instead of the slot being skipped.
- **Other addons no longer error after their settings are restored.** Restoring settings saved under an older version of an addon removed options the newer version had added, and the addon failed until the next reload (seen with Questie's item tooltips). For addons that use the AceDB library, their defaults are now laid back over the restored data straight away.
- Tested with mocked client APIs only; not yet confirmed in the live game.

## 0.26.4

- Documentation only: the READMEs and project notes no longer refer to an unrelated addon. Nothing in the addon itself changed.

## 0.26.3

- **The Language button applies at once.** Clicking it used to change nothing until **Reload UI**, which looked broken. The window is now rebuilt in the new language on the click; the name you typed and the selected profile are kept. The minimap button's tooltip follows after the next reload.
- First check in the live game: the 0.26.1 window, its profile panel and the Language button were seen working on a Forever client. Chinese text is drawn in the client's fallback font, which is larger than the English font.
- The rebuild is tested with mocked client APIs only.

## 0.26.2

- The green status line now reads "Matches your current setup." The note "(addon data is not compared)" is gone: it read as if addon data was missing from the profile, which it is not. The status still leaves addon data out of the comparison, because addons rewrite their own data constantly; **Review & restore** shows how addon data differs.

## 0.26.1

Fixes from a review of the step-by-step save and restore added in 0.23.0 and 0.24.0.

- **A reload in the middle of a restore no longer leaves addon data half written.** If the interface reloads or you log out while a restore is writing addon data, the remaining steps are finished at once before the data is saved. A restore or save that has not written anything yet is dropped.
- **Closing the window no longer pauses a save or restore.** The steps used to stop while the window was hidden and continue when it was opened again. They now keep running.
- **Only one save or restore runs at a time.** Pressing Enter in the name box while the progress bar was up could start a second save and abandon the first one halfway. The second one is now refused with a message.
- **The status line refreshes after overwrite, rename and delete.** The dialog cleared a misplaced global variable instead of the cached comparison, so the status could be stale, and the addon leaked a global named `driftProfile`.
- Tested with mocked client APIs only; not checked in the live game.

## 0.26.0

- **Addons on / off.** A new section saves which installed addons are switched on for the character. Restoring switches addons on or off to match, for this character only, and takes effect after **Reload UI**. Addons in the profile that are not installed are skipped and counted in the report; addons installed since the save are left alone. This addon never switches itself off.
- **Talents, for reference.** A new section saves the points in each talent tree and, when the client provides one, the import code of the build. Talents are never applied: spent points cannot be undone from a recovery snapshot. The restore preview and the status line show when your talents differ from the profile, and **Inspect** shows the saved build and its code.
- **Pet autocast.** The pet bar now also saves whether each pet spell autocasts, and a restore sets it back. If the game refuses the change, the report names the slot.
- **Window.** The sections box and **Review & restore** have the two new checkboxes. The profile panel now has four columns to fit the two new cells, with shorter values.
- Exports that include the two new sections or pet autocast cannot be imported by versions before 0.26.0. Older exports still import here.
- The client calls were checked against the Forever interface source. The behaviour itself is tested with mocked client APIs only, not in the live game.

## 0.25.0

- **Language button.** A **Language** button in the window header switches the addon between Auto (the game's language), English, Simplified Chinese and Traditional Chinese. Click it to step through the choices, then click **Reload UI**: the new language applies after the reload. The choice is saved with your profiles and shared by all characters.
- Notes and restore reports already stored in a profile keep the language they were written in.
- Whether an English client draws the Chinese text depends on the client's fonts; this has not been checked in the live game. Tested with mocked client APIs only.

## 0.24.0

- **Restores run in steps too.** **Apply selected** now shows the same progress bar as a save: the recovery snapshot is taken step by step, then the settings are applied, then addon data is written one value at a time, then the result is checked section by section. The result report opens when it finishes.
- **Order and safety are unchanged.** Nothing is written until the recovery snapshot is complete. Key bindings, macros, game settings, action bars, HUD layouts and chat windows are still written together in one step, because the game blocks some of them in combat and no frame may pass in between. Only addon data, which combat does not block, is spread over frames.
- If combat starts while the recovery snapshot is being taken, the restore stops before anything is changed. If it starts later, addon data keeps being written; should an addon step then fail, undoing the combat-protected sections can fail until you leave combat, and the report says so.
- A restore that cannot start (in combat, nothing ticked, a reload pending, an item on the cursor) still says why in the review window.
- Tested with mocked client APIs only; not checked in the live game.

## 0.23.0

- **Saving no longer freezes the game.** **Save current setup** now works in small steps, about 8 ms per frame, behind a progress bar that names the addon being copied. The window cannot be clicked until it finishes. If you enter combat mid-save, the save stops and nothing is stored.
- **Less work per save.** A save used to copy every addon value and then encode the whole profile twice more just to measure it. The sizes are now taken while copying, so those two extra passes are gone.
- The freeze was never disk writing: WoW writes saved data only on `/reload` or logout. It was the copying of addon data, all in one frame.
- One very large addon value is still copied in a single step, so a short hitch can remain on that step. Restores, and the recovery snapshot they take first, still run in one go.
- The size check is now an estimate on the safe side, so a profile very close to the limit may leave out one value it could just have held.
- Tested with mocked client APIs only; the progress bar and the timing have not been checked in the live game.

## 0.22.0

- **The window opens on your current profile.** The addon now remembers, per character, the profile you last picked, saved, renamed or imported. After a login or `/reload` the window selects that profile, whatever it is called. Before, it always picked the newest profile of the character.
- **The name box follows it.** When a profile is selected, the name box shows that profile's name, so **Save current setup** updates it after you confirm. The suggested "Character - Spec - Role" name appears only when the character has no profile yet. A name you typed yourself is still left alone.
- Renaming a profile keeps it as the current profile of every character that used it. If the remembered profile was deleted, the newest profile of the character is selected as before.
- Tested with mocked client APIs only; not checked in the live game.

## 0.21.0

- **Profile panel instead of a text box.** The middle of the window no longer scrolls. It is a fixed panel with one labelled cell per category: key bindings, macros, addon data, game settings, action bars, HUD layouts, chat windows, and what was left out. A category the profile does not hold is greyed as "not in this profile".
- **Status line.** The top line of the panel says whether the profile matches your live setup (green), has a few unsaved changes (yellow) or differs a lot (red). The messages are shorter so they fit on one line. Profiles of other characters and snapshots show no status.
- Full lists, addon names and notes are still under **Inspect**.
- **Quick start is a diagram.** It shows three flows of four steps each (back up, restore, move to another account or computer) as boxes with icons and arrows, plus one line of key facts. The previous long text is under **All details**.
- Tested with mocked client APIs only; the panel layout, the diagram and its icons have not been checked in the live game.

## 0.20.1

- **Saving no longer fails with "Data is too complex".** One profile can hold 400,000 values or 8 MiB. With many addons registered and addon caches included, everything together could pass that limit and the whole save was refused. Now the largest addon values are left out until the profile fits, each with a "NOT saved" note naming the addon and variable. Everything else is saved.
- To make room for a value that was left out, untick addons you do not need in **Addon coverage** or turn off **Include addon caches**.
- A recovery snapshot taken before a restore keeps the values that restore is about to overwrite and leaves out others first. If one of those still cannot be kept, the restore is refused as before rather than overwriting data it could not back up.
- Error messages in dialogs and chat no longer start with a Lua file name and line number.
- Tested with mocked client APIs only; not checked in the live game.

## 0.20.0

- **Short profile overview.** The box in the middle of the window, and the top of **Review & restore**, now show one line per saved section (key bindings, macros, addon count, game settings, action bars, HUD layouts, chat windows) instead of every addon name and every capture note.
- **Notes moved to Inspect.** The overview ends with a single line such as "12 note(s) on what was left out. Click Inspect to read them." **Inspect** still lists every addon and every note.
- Notes about a skipped item no longer start with a Lua file name and line number. Notes in profiles saved earlier keep their old text.
- Tested with mocked client APIs only; not checked in the live game.

## 0.19.0

- **Unsaved-difference alert.** When you select a profile saved from the character you are playing, the window compares it with your live setup. If something differs, an alert icon appears next to the profile name and the details open with a line saying how many settings differ.
  - Fewer than 20: a yellow note that these changes are not backed up, pointing to **Save current setup**.
  - 20 or more: a red note that another profile may have been applied to this character, pointing to **Review & restore**.
- Addon data is not counted, because addons rewrite their own data constantly. Profiles from other characters and snapshots get no alert. Nothing is checked in combat.
- The check runs when the window opens, when you pick a profile, and after a save or restore. There is no login or chat reminder.
- Tested with mocked client APIs only; not checked in the live game.

## 0.18.0

- **Checkboxes in Review & restore.** The preview window now has a checkbox for each section (key bindings, macros, action bars and so on) above the preview. Tick or untick one and the "will restore" list and the preview update at once; **Apply selected** restores exactly what is ticked. Sections the profile does not contain are greyed out. The ticks stay in step with the Sections box in the main window.
- The button that highlights text for copying is now **Select all text**, and it no longer appears in Review & restore, where it looked like it should select sections.
- Tested with mocked client APIs only; the new checkbox rows have not been checked in the live game.

## 0.17.0

- **Role in the suggested profile name.** The name box now suggests `Character - Talent spec - Role`, for example `Imp - Affliction - DPS` or `Tester - Protection - Tank`. The role is Tank, Healer or DPS, taken from what the client reports for the talent tree.
- If the client reports no role, hunters, mages, rogues and warlocks are named DPS, since every tree of theirs deals damage. For other classes the role is left out rather than guessed, and the name stays `Character - Talent spec`.
- Existing profiles keep their names. Tested with mocked client APIs only; whether Forever reports a role for each tree has not been checked in the live game.

## 0.16.2

- Documentation only: the CurseForge description and summary now list everything the addon saves (all action bar slot types, the pet bar, bar visibility, chat windows, HUD layouts, the addon checklist). No change to the addon's behaviour.

## 0.16.1

- **PowerShell tools find the client folder more reliably.** `Backup-WoWConfig.ps1` and `Update-AddonRegistry.ps1` relied on `$PSScriptRoot`, which is empty in some PowerShell hosts, so the WoW folder was not found. They now fall back to the script's own path, and say to pass `-ClientPath` or `-AddOnsPath` when neither is known. Thanks to zaarroc on CurseForge for the report and the fix.
- No in-game change. The Windows tools are tested in CI on synthetic data; the empty `$PSScriptRoot` case itself is not reproduced there.

## 0.16.0

- **Every action bar slot type.** Besides spells, items and macros, the **Action bars** section now saves and places mounts (including the random favourite mount), companion pets, flyouts, equipment sets and outfits. These were previously listed as "not supported" and left alone.
- **How each is placed.** Mounts come from the mount journal, or through the mount's spell when the journal's filters hide it. Pets are matched by their pet ID, equipment sets by name, flyouts through the spellbook, and outfits by ID and then by name. Something the character does not have is reported and the slot keeps what it had.
- **Pet action bar.** With a pet out, the pet bar's commands and spells are saved. On restore an action already on the bar is moved instead of duplicated, a missing one is taken from the pet's spellbook, and slots saved as empty are cleared. A slot holding a command is never emptied to make room, and nothing is changed when no pet is out. Autocast states are not saved.
- **One-button rotation slot.** It is saved as the spell it stands for.
- A client without the journal or spellbook function for a slot type reports that slot and carries on.
- Tested with mocked client APIs only; none of the new slot types or the pet bar has been checked in the live game. Profiles using them cannot be imported by older versions.

## 0.15.1

- **Fixed "Invalid action ID" when saving.** If an action bar slot reported a spell or item without a usable id, the whole save was refused unless **Action bars** was unticked. Such a slot is now listed in the profile's notes and left unchanged on restore, and the rest of the profile is saved. A macro on a bar whose name, icon or text cannot be stored is handled the same way.
- Which kind of slot reports such an id in the live game is not yet known; the note names the slot so it can be reported. Tested with mocked client APIs only.

## 0.15.0

- **Chat windows.** A new section saves every chat window's name, font size, background colour and opacity, whether it is shown, locked, docked or click-through, its saved position and size, and which message types and channels it shows.
- **Restoring chat windows** writes the client's stored chat settings and leaves Blizzard's chat frames alone, so click **Reload UI** before moving or editing chat windows. Windows that the profile does not use are hidden again. A channel the character has not joined cannot be added to a window; the report then lists that window as different.
- **Which action bars are shown.** The **Action bars** section now also saves whether bars 2 to 8 are shown. On restore the setting is written only if it differs, and the bars appear or hide after **Reload UI**.
- **Not covered:** chat text colours, joining or leaving channels, and the main chat window's position, which belongs to Edit Mode and is saved with **HUD layouts**.
- The section list has a third row, and the profile details box is slightly shorter to make room.
- Tested with mocked client APIs only; neither feature has been checked in the live game. Profiles containing chat windows or bar visibility cannot be imported by older versions.

## 0.14.0

- **Addon coverage is a checklist.** It was a block of text with a **Select all** button that only selected the text. It now lists every addon with a checkbox: ticked addons are saved and restored with the **Addon saved variables** section, unticked ones are left out of saves, previews and restores. **Tick all**, **Untick all** and paging are included.
- **Unregistered addons are greyed out** and marked "cannot be saved yet", instead of the instruction "run registry scan" that could not be followed in game. The window says the scan runs outside the game.
- **Profile notes are plainer.** The note for unregistered addons now starts with "NOT saved", and the details heading says the box holds what the profile contains followed by notes on what was left out.
- **Addon folders with spaces** in their name, such as `LFG - How It Should Be`, no longer stop the registry scanners.
- **Developer install:** `scripts/install.py --scan` regenerates the installed registry from that client's TOC declarations after each install, so a local registry is no longer replaced by an update.
- Tested with mocked client APIs only; the checklist window has not been checked in the live game. The PowerShell scanner change is covered by its Windows test in CI.

## 0.13.2

- **The name box follows your profile.** After a rename the name box holds the new name, and clicking a profile in the list puts its name there. **Save current setup** then updates that profile, after the usual overwrite confirmation. Opening the window still suggests "Character - Talent spec".
- Tested with mocked client APIs only.

## 0.13.1

- **Rename has its own name box.** Rename used the large multi-line text box, where pressing Enter added a line break and the name was then refused. It now shows a one-line box holding the current name; press Enter or click **Rename profile** to confirm, Escape to cancel.
- Tested with mocked client APIs only; the rename window has not been checked in the live game.

## 0.13.0

- **Three-step guide.** A strip under the header shows the whole flow at all times: back up, restore, finish. The window is taller to make room for it.
- **Clearer button names.** **Save** is now **Save current setup**, **Review restore** is **Review & restore**, and **Reload** is **Reload UI**. **Reload UI** only reloads the interface; it never applies a profile.
- **Button hints.** Hovering a button shows what it does and whether it changes anything in the game.
- **What a restore will do.** The restore preview now opens with the steps that follow **Apply selected**: the recovery snapshot, which sections are written, the result report and the reload.
- **Restore result.** After **Apply selected** the result opens by itself, with a **Reload UI now** button and a note on how to undo from **Snapshots**. It is the same text as **Last restore report**.
- **Quick start** gained a "What to expect" part, and the message after saving says how to bring the profile back.
- Tested with mocked client APIs only; the taller window, the guide strip and the tooltips have not been checked in the live game.

## 0.12.0

- **HUD layouts (Edit Mode).** A new section saves your own Edit Mode layouts, both account and character ones, and which layout is active. Each layout is stored as the client's own export text.
- **Restore merges.** A layout with the same name and scope is replaced, a missing one is added, and your other layouts are kept. If the client's limit of layouts for that scope is reached, the extra layout is skipped and the report says so. The recovery snapshot holds your previous layouts.
- **Reload after restoring layouts.** The report asks you to reload before combat, so the game applies the layouts from a clean state.
- **Review restore** lists layouts that differ or are missing, and whether a different layout is active.
- The **Include addon caches** checkbox moved up beside the section heading to make room for the sixth section.
- Tested with mocked client APIs only; saving and restoring layouts has not been checked in the live game. Profiles containing HUD layouts cannot be imported by older versions.

## 0.11.0

- **Fixed macros on action bars.** The client reports a macro slot by the spell or item the macro currently resolves to, not by the macro itself. Such slots were left out of a save without any note, and a correct restore was reported as "Client did not place the requested action". The macro is now identified from the slot's name. If several macros share the name and cannot be told apart, the slot is listed in the capture notes instead of being dropped silently.
- **Action bars 6, 7 and 8** (slots 145-180) are saved and restored, for 156 slots in all. Profiles from this version that use those slots cannot be imported by older versions.
- **Talent-replaced spells.** A spell saved as a talent's replacement is placed through its base spell, and a slot showing the replacement counts as restored.
- Still not saved on action bars: flyouts, equipment sets, mounts and pets as their own slot types, the pet bar, and the temporary override and possess bars.
- **More nameplate settings.** Game settings now include the nameplate cast bar, threat, info, enemy and friendly aura display options, simplified and stacking types, forced unit names, personal auras, debuffs on friendly plates, and soft-target nameplate size.
- **More game settings.** Also added: every floating combat text option, emote, pet, error speech, reverb and zone music toggles, combat audio alerts, text to speech and screen narration, gamepad options, camera field of view, advanced combat logging, the bank clean-up confirmation and the Mac options. The list grew from 175 to 273 settings.
- **Still not saved:** graphics and display, language, sound devices and channels, voice chat and network options, because they belong to the computer. Options that are not stored as game settings, such as which extra action bars are shown, are not covered either.
- Profiles saved before this version restore as before; save again to capture the new settings.
- Tested with mocked client APIs only. Settings the client does not have are skipped and counted in the capture notes.

## 0.10.0

- **Rename.** Select a saved profile and click **Rename** to change its name. The saved settings are untouched, and a name that another profile already uses is refused rather than replaced. Recovery snapshots cannot be renamed.
- **Quick start.** A new **Quick start** button in the header opens short steps for saving, restoring and moving a setup, plus hints on overwriting, renaming, how macros merge, addon coverage, limits and slash commands.
- The action buttons are narrower to make room for **Rename**.
- Tested with mocked client APIs only; the new button layout has not been checked in the live game.

## 0.9.1

- **Fixed the list not showing a newly saved or imported profile.** With more than eight profiles, the new one could be on another page while the list stayed where it was, with nothing highlighted. The list now turns to that page.
- **Overwrite warns about dropped sections.** If the saved profile has sections that are not ticked now, the confirmation names them, because the new save will not contain them.
- Pressing **Enter** in the name box saves.
- Clearing the name box brings back the suggested `Character - Talent spec` name the next time the window opens.
- Tested with mocked client APIs only.

## 0.9.0

- **Default profile name.** The name box now suggests `Character - Talent spec`, for example `Tester - Marksmanship`, instead of `My settings` with a timestamp. The spec is the talent tree with the most points in your active spec group. With no points spent it is the character name alone. The suggestion updates when you reopen the window unless you typed your own name.
- **Save can overwrite.** Saving under a name that already exists asks for confirmation and then replaces that profile, instead of refusing until you deleted it. Overwriting works at the 20-profile limit, and the old profile is kept if the new capture fails. The button is now **Save**.
- Tested with mocked client APIs only; the talent lookup has not been checked in the live game.

## 0.8.2

- **Fixed "Invalid profile notes." when saving addon data.** Every unregistered or unloaded addon added its own capture note, so players with many addons exceeded the 200-note limit and the whole save was rejected. The same failure could block the recovery snapshot before an addon restore. Each kind of skipped addon is now listed by name in shared notes.
- If there are still too many notes, for example from many variables that cannot be saved, the last note says that some were left out. Notes about a section that could not be captured come first, so they are kept.
- Importing a profile that already has 200 notes no longer makes it impossible to export, inspect or restore.
- The "Invalid profile notes" error was reported by foopex on CurseForge.

## 0.8.1

- **Addon registry scanner** (`Update-AddonRegistry.ps1` and `scripts/registry.py`) no longer stops on addon folders whose names start with a symbol, such as `!BugGrabber`. Folder names may use letters, digits and `_ - . ! +`; profiles that contain these addons now pass validation too.
- **TOC load conditions.** Lines ending in `[AllowLoadGameType …]` or `[ExcludeLoadGameType …]`, as in WhatsTraining's TOC, are no longer read as variable names. A line counts only when it applies to Forever's `camelot` game type, and repeated `SavedVariables` lines are combined, so WhatsTraining's Forever settings (for example `WT_TrainAll`) are registered and its Classic-only ones are not.
- Reported by kruderf on CurseForge.

## 0.8.0

- **Redesigned window.** It uses art from the Forever HUD set: your class crest in the header, each profile's source class crest in the list, a framed crest on the detail card, gold dividers and trim, and flat gold-outlined buttons. **Profiles** and **Snapshots** tabs replace the single recovery button. The window re-fits on every open, so a resolution or UI-scale change never clips it.
- **Addon caches are excluded by default.** Auctionator's price database, posting history, recent searches and vendor price cache, Baganator's item data, and Syndicator's item data and summaries are listed in the new hand-maintained `Caches.lua`. They are skipped on save, restore, recovery and verification unless **Include addon caches** is ticked. Previously they could push a profile past the 8 MiB limit, failing the whole save or restore, and restoring them replaced newer prices and bag contents.
- **Five recovery snapshots.** Every restore adds one instead of replacing the last. Restoring a snapshot never deletes it. The existing snapshot migrates automatically.
- **Full rollback.** If any section fails, every section already changed (not only keybindings) is restored from the snapshot, and post-load validation is skipped with a clear note.
- **Restore preview.** **Review restore** now lists each binding set, macro, game setting, action slot and addon value that differs, without changing anything.
- **Keybindings** now include keys bound straight to SPELL, MACRO, ITEM and CLICK actions, and keep gamepad-mode keys in their own binding context. Older profiles restore with their original behavior, so keys they never captured are not cleared.
- **Dynamic macro icons.** `#showtooltip`/`#show` macros keep their dynamic "?" icon. Updates change only the body, as Blizzard's macro window does, and missing ones are created with the "?" icon.
- **Addon data after reload.** Restored values are written again as each addon loads after the reload, before that addon reads them. Only addons that load after Save My Config are reached; the report names the rest. Data staged for another character is discarded.
- **Game settings** now cover the options exposed by Forever's Settings menu (1.60.1.70888), including raid/PvP frames, soft targeting, mouse, accessibility and toasts.
- **Addon menu and minimap.** The addon is listed in Forever's addon compartment menu. The minimap button can be hidden with a checkbox or `/fconfig minimap`.
- **Translations.** Every validation, error and report message is now translated to Simplified and Traditional Chinese.
- **Offline backup tool.** It only refuses to run while WoW is running from that client folder, and it refuses to restore an archive without its `.sha256` file unless `-SkipChecksum` is given.
- **CI** uses Node 24 actions (`checkout@v7`, `upload-artifact@v7`, `download-artifact@v8`) on pinned `ubuntu-24.04` and `windows-2025` runners.
- README tool paths now point at the active `_forever_` product folder.

## 0.7.3

- Re-verified the runtime API against Forever **1.60.1.70888**, Interface **16001**, exported UI source commit `4cd0ab752a77164f654ccbca9d0c1fe8dafceebe`. No addon code changes were required: binding, macro, action-bar, cursor, addon-enumeration, and CVar APIs, `Constants.MacroConsts` (120/30), and the UI templates used are unchanged.
- Updated the documented compatibility baseline from 1.60.1.70707.

## 0.7.2

- Verified the runtime API against Forever **1.60.1.70707**, Interface **16001**, exported UI source commit `aff0d8cd53bf4d9ef1c1dd2786b94461a276fb16`.
- Add Questie's current account and character saved-variable declarations while retaining the existing supported-addon registry.
- Record `_forever_` as the active product folder and `_classic_beta_` as historical so future installs reach the running client.

## 0.7.1

- Fixed live Forever profile creation by calling `GetBinding` with the supported single-argument signature.
- A failure in one selected section now records a capture warning and preserves every other successfully captured section instead of discarding the entire profile.
- Recovery snapshots remain strict: restoration is cancelled before mutation if any selected section cannot be backed up completely.
- Reattach the live profile database during both `PLAYER_LOGOUT` and `ADDONS_UNLOADING` so reload and client shutdown use the current table.

Open `/fconfig`, click **Save new**, and then `/reload`. The named profile should remain selected after reload; inspect Capture notes for any skipped section.

## 0.7.0

- Validate selected profile data before restoration and identify unloaded addons or no-longer-registered variables before changing settings.
- Verify processed bindings, macros, addon values, CVars, and action slots against live values immediately after restoration.
- Print the bounded validation report line by line in WoW chat and retain it in **Last restore report**.

## 0.6.0

- Load the current character's default profile during addon initialization.
- Define the default as the newest named profile saved from the exact character and realm, ignoring newer profiles from other characters.
- Open the GUI with that profile selected and focused on its list page after every login or `/reload`; applying settings still requires explicit review and confirmation.

## 0.5.0

- Add locale detection with a complete English fallback.
- Translate the minimap tooltip, profile window, dialogs, summaries, selectable inspector, and primary status text into Simplified Chinese and Traditional Chinese.
- Add localized addon-list title/notes while keeping profile section keys and export data language-neutral.

## 0.4.0

- Add a selectable **Inspect saved data** view for keybindings, macros, addon variables, game settings, action bars, source metadata, and capture notes.
- Render nested addon values as deterministic readable text while retaining Export as the complete exact machine-readable profile.
- Label the main profile details as selectable and retain **Select all** in generated-text and import/export dialogs.

## 0.3.0

- Add a visible minimap icon that opens and closes the profile GUI.
- Let players drag the icon around the minimap and remember its position.
- Include the minimap icon in **Reset layout** and document GUI access.

## 0.2.1

- Enable automatic CurseForge beta publication for project 1704390 after each successful `main` release.
- Publish the same tested ZIP attached to the matching GitHub release and preserve its upload receipt.

## 0.2.0

- Put the Save My Config artwork in the window header and addon metadata.
- Remember the movable main-window and import/export-dialog positions, remember section choices, and add **All**, **None**, and **Reset layout** controls.
- Show the Adler-32 checksum on export and confirm it on import while clearly describing its integrity-only purpose.
- Optimize checksum calculation for large profiles and reject non-canonical Base64 padding.
- Preserve safe capture notes through import and reject unsafe imported display metadata.

## 0.1.2

- Release every successful merge or direct push to `main` from the tested CI package.
- Derive the release tag from the addon's TOC version and target the exact main commit.
- Reject pull requests and main releases that reuse an existing version, preventing release replacement.
- Keep CurseForge publishing behind the explicit publication-hold variable.

## 0.1.1

- Restore changed macro icons even when the macro name and body already match.
- Verify the action ID after placement so rejected same-type replacements are reported.
- Add regression tests for both cases. The release remains a preview pending live-game validation.

## 0.1.0

Initial preview for WoW Forever Interface 16001.

- Movable profile GUI with `/fconfig` and `/fsmc`, named saves, import/export, selectable restore sections, macro inspection, coverage, and restore reports.
- Capture both binding sets, account/character macros, registered addon saved variables, common game CVars, and 120 standard action slots.
- Require a recovery snapshot before restoration, reject combat changes, check macro capacity, preserve unknown globals, and report incomplete operations.
- Versioned, bounded data-only import format with checksum; no execution of imported Lua.
- Include a Windows full-WTF backup/restore tool and saved-variable registry scanner.
- Mocked Lua, Python packaging/install, and synthetic Windows integration tests. Live-game acceptance is still pending.

Install the ZIP's `ForeverSaveMyConfig` folder under `Interface/AddOns`. Restart WoW for initial discovery, then open `/fconfig`. Read the packaged README for coverage and restore limitations. Full-WTF backup and restore require WoW to be closed.
