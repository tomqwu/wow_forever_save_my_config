# Forever - Save My Config

**Keep your setup. Bring it back when you need it.**

Forever - Save My Config is a standalone profile manager for **WoW Forever 1.60.1**. Save named profiles of your whole setup, see exactly what a restore will change before you apply it, undo a restore from an automatic snapshot, and export a profile as text to move it to another account or computer.

Click the draggable minimap icon, pick it from the addon menu, or type **`/fconfig`** or **`/fsmc`** to get started. The window features your class crest and each profile's class crest in the list. It is movable and remembers its position. The interface includes English, Simplified Chinese, and Traditional Chinese with English fallback for other client locales.

## Your settings, in one place

- **Keybindings:** save both account and current-character binding sets, including direct spell/macro bindings and gamepad-mode keys.
- **Macros:** preserve account and character macros, including their text and icons. Restore replaces the macro list with the saved one; the preview lists every macro that would be deleted, and the recovery snapshot brings them back..
- **Action bars:** every slot type across 156 slots, including bars 6 to 8: spells, items, macros, mounts, companion pets, flyouts, equipment sets and empty slots. Also the pet action bar and which extra bars are shown.
- **Addon settings:** the saved variables of loaded, registered addons, with a checklist to choose which addons are included. Large price, history and bag caches stay out unless you opt in.
- **Game options:** 273 settings from Forever's Settings menu: interface, nameplates, combat text, raid frames, camera, mouse, accessibility and sound. Graphics, sound devices and other computer-specific options are left alone on purpose.
- **HUD layouts:** your own Edit Mode layouts and which one is active.
- **Chat windows:** tabs, message types, channels, font size, background, position and size.

## Save, share, and restore

Create up to **20 named profiles**, rename them, save over them, inspect readable details for every saved section, and choose which sections to restore. A three-step guide in the window and a hint on every button show what each step does. After login or `/reload`, the newest profile saved by the current character is selected automatically without silently applying it. **Export** produces checksummed text you can keep in a file; **Import** verifies the Adler-32 checksum and adds a profile without applying it. The checksum detects damaged copy/paste text and is not an authenticity signature. **Review & restore** previews exactly what will change. A **recovery snapshot** is created before each restore, the last five are kept, and a failed restore rolls back automatically. Pre-load and post-load validation reports unloaded addons, unregistered variables, skipped settings, and live values that did not apply exactly in chat and in **Last restore report**.

The included addon registry covers **Auctionator, Baganator, Forever Classmate, Leatrix Maps, Leatrix Plus, Questie, SilverDragon, and Syndicator**. Other installed addons appear greyed out in **Addon coverage** until you run the included registry scanner (Windows PowerShell, or Python from the repository), which reads only their TOC declarations. Classmate is not required.

## Quick start

1. Install the addon and restart WoW for first-time discovery.
2. Type `/fconfig`, select sections, keep the suggested `Character - Talent spec - Role` name or enter your own, and choose **Save current setup**. Saving under an existing name asks before replacing that profile.
3. Open **Addon coverage** to tick the addons to include, then **Export** a copy somewhere safe.
4. Select a saved or imported profile, choose sections, and use **Review & restore**.
5. Read the result that opens, then click **Reload UI**. Addon settings, HUD layouts, chat windows and bar visibility take effect after the reload.

Save and restore while out of combat. New profiles reach disk on `/reload` or normal logout.

## Full-folder backup included

For settings outside the in-game API, the package includes a separate **Windows PowerShell backup and restore tool** for the entire **WTF folder**. Run it with WoW closed to include all characters' file-backed settings. It creates a ZIP with a checksum and preserves the previous settings during a restore. Instructions are included in the README.

## Preview status and coverage

This is a **beta** with automated tests against a mocked client; several newer parts (HUD layouts, chat windows, mounts and pets on bars, the pet bar) have not yet been confirmed in the live game. Please report what you see.

In-game profiles capture the current character and loaded account data. They do not clone every character, graphics configuration, talents, chat text colours or pet autocast states, and they do not join chat channels for you. Generic addon restoration can be overwritten by an addon's own save behavior, so check settings after reloading. Some addons need a dedicated adapter or an offline WTF restore. Moving profiles between characters does not rewrite addon-specific character associations, and unavailable spells or items are reported.

Recovery restores captured settings but does not delete newly created macros. Exports can contain character names, macro text, and addon data, so review what you share.

## Feedback and support

[Report a problem](https://github.com/tomqwu/wow_forever_save_my_config/issues) · [Source and documentation](https://github.com/tomqwu/wow_forever_save_my_config)

When reporting an issue, include your addon version, client version, the affected setting or addon, and the relevant restore-report message. Avoid posting full profiles or WTF backups that contain private data.
