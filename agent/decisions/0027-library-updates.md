# 0027 Library updates

Supersedes the version switch in [0021](0021-place-setup.md) and the older build reconstruction in [0026](0026-api-boundaries.md).

## Decision

InkStudio ships one InkRoblox build and its ink runtime. Install and Update target the bundled version. Keep received code out of the plugin. [Studio HTTP permissions](https://devforum.roblox.com/t/introducing-plugin-http-permissions/493269/1) control domain access. The [Creator Store requirements](https://create.roblox.com/docs/production/creator-store#asset-requirements) restrict remote asset loading. The plugin makes no network requests to install libraries.

- Identify the library and declared release with `InkLibrary` and `InkVersion`. `InkManaged` describes ownership. Treat all three as claims. Package-managed copies are read-only.
- Show Update only for verified predecessors. Check saved and pending source against the tree fingerprints in `plugin/Libraries.luau`. A manual install needs confirmation before InkStudio takes ownership. Bundled ink follows InkRoblox.
- Review the source and target versions and Explorer location. Recheck ownership, path, contents and editing state before writing. Replace changed modules and add missing modules in one Studio undo recording.
- A custom copy, an unknown release or a future version cannot be upgraded. Restore applies only to eligible plugin-managed copies of the bundled version and requires its own confirmation and backup.

For another release, set the library, editor and starter attributes together. Add a predecessor fingerprint only after testing its migration. Verify paths, classes, source, notices, existing references and saved games. If a migration needs to rename or remove objects, implement that explicitly before adding the fingerprint. Do not bundle a historical tree.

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
