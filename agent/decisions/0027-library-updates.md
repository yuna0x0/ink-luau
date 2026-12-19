# 0027 Library updates

Supersedes the version switch in [0021](0021-place-setup.md) and the older build reconstruction in [0026](0026-api-boundaries.md).

## Decision

InkStudio ships one InkRoblox build and its ink runtime. Install and Update target the bundled version. Keep received code out of the plugin. [Studio HTTP permissions](https://devforum.roblox.com/t/introducing-plugin-http-permissions/493269/1) control domain access. The [Creator Store requirements](https://create.roblox.com/docs/production/creator-store#asset-requirements) restrict remote asset loading. The plugin makes no network requests to install libraries.

- Identify the library and declared release with `InkLibrary` and `InkVersion`. `InkManaged` describes ownership. Treat all three as claims. Package-managed copies are read-only.
- Show Update only for verified predecessors. Check saved and pending source against the tree fingerprints in `plugin/Libraries.luau`. A manual install needs confirmation before InkStudio takes ownership. Bundled ink follows InkRoblox.
- Review the source and target versions and Explorer location. Recheck ownership, path, contents and editing state before writing. Replace changed modules and add missing modules in one Studio undo recording.
- A custom copy, an unknown release or a future version cannot be upgraded. Restore applies only to eligible plugin-managed copies of the bundled version and requires its own confirmation and backup.

Follow [0036](0036-component-versioning.md) for component versions. Add a predecessor fingerprint only after testing its migration. Verify paths, classes, source, notices, existing references and saved games. If a migration needs to rename or remove objects, implement that explicitly before adding the fingerprint. Do not bundle a historical tree.

## Studio history

Studio's [place history](https://create.roblox.com/docs/reference/engine/classes/ChangeHistoryService) can undo a module swap. In Studio tests neither direct source edits nor `UpdateSourceAsync` restored the previous source with the rest of the place. See the [engine report](https://devforum.roblox.com/t/4590702).

Update and Restore keep the same paths. Changed ModuleScripts get new identities. Keep their attributes, tags and unchanged children. Redirect place ObjectValues in the same recording. Stop before writing if a detected package owns a link. Other plugins holding in-memory handles to replaced scripts must look them up again.

## Studio checks

Download the original `ink.rbxm` and `InkRoblox.rbxm` from [v0.1.0](https://github.com/yuna0x0/ink-luau/releases/tag/v0.1.0) into a local folder. The test helper verifies both file hashes and adds them to the disposable test place only.

```sh
rojo build tests/overwrite.project.json -o StudioBase.rbxl
lune run tools/lune/prepare-studio-tests StudioBase.rbxl /path/to/v0.1.0 StudioChecks.rbxl
```

Open `StudioChecks.rbxl` in Edit mode and run the [Studio checks](0021-place-setup.md#checks). Use a fresh output filename each time.

## A release with the same code

Shared release 0.2.1 changes only the command line tools. The four registry modules share one version ([0036](0036-component-versioning.md)), so ink, InkRoblox and InkDebugger carry 0.2.1 with the tree of 0.2.0. InkStudio 0.5.0 bundles them.

- `releases` and `packages` list the 0.2.0 fingerprints of ink and InkRoblox, computed from the published v0.2.0 models. `releases` lists the 0.2.0 fingerprint of InkDebugger, computed from the model bundled in InkStudio 0.2.0. No package fingerprint is listed for InkDebugger: its package tree was not compared.
- A tree that equals the bundled build is read as the earlier release only when its `InkVersion` label names a listed release with the same fingerprint. Without a label it is the bundled version, as before. Any other label leaves it as modified or incompatible, as before.
- The update of such a copy changes the labels in one undo recording and keeps every module. `LibraryHealth` reports `same` for a tree that equals the target and holds nothing that blocks a repair, and `Libraries.update` accepts it in place of `repairable`.
- Consequences for a place at 0.2.0 that is opened with InkStudio 0.5.0: **Project > Libraries** shows **Update** for InkRoblox and InkDebugger. Until the update, the dialogue starter setup asks for it (`starterVersion`), and the debugger settings and its removal are not offered, because `Libraries.debugMode` requires the bundled version. The game itself runs unchanged. Runtime code does not compare versions.
- The three cases in `tests/roblox-libraries.luau` build the 0.2.0 copies from the bundled build with another label. They stop being valid when a later release changes library code. Replace them then with the published v0.2.0 models, as `Release010` does for v0.1.0.

Checked in Studio on copies of a place that InkStudio 0.2.0 set up and with the published v0.2.0 models: the copies are read as 0.2.0, the update keeps the identity of every module and the debugger mode, Undo restores the labels, and a model placed by hand needs adoption first.
