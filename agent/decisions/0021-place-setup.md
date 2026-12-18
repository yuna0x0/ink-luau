# 0021 Place setup and library versions

2026-12-17. Extends [editor projects](0015-editor-projects.md) and the [Roblox layer](0009-roblox-layer.md).

## One repository, separate builds

Keep the compiler and runtime in `src/` for all hosts. Keep the Roblox adapter in `roblox/`. Compose those two targets once with [Rojo project paths](https://rojo.space/docs/v7/project-format/). The plugin uses the runtime inside the adapter. The starter and Ferry share prompt handling through `Interaction`. The pier, camera and ticket stay in the example. The site and trailer have their own builds. Package archives continue to ship the portable library.

[ink](https://github.com/inkle/ink) keeps the compiler and runtime together. [Rojo](https://github.com/rojo-rbx/rojo) maintains the CLI and Studio plugin together. One change here can update source, editor, fixtures, places and documentation together without adding a second workspace tool.

## First run

[0040](0040-optional-starter.md) supersedes the first-run screen and script permission guidance.

Use a skippable setup screen in an empty place. Show the NPC and one action to install it. Keep versions under **Libraries**. Setup is always available from **Project**. This follows the short, illustrated tasks in [VS Code walkthroughs](https://code.visualstudio.com/api/ux-guidelines/walkthroughs) and the separate version view in [Unity Package Manager](https://docs.unity3d.com/6000.0/Documentation/Manual/upm-ui-details.html).

The editor belongs to Studio. [Roblox's plugin tutorial](https://create.roblox.com/docs/studio/plugins) removes the source from the place after installing it. Only the game scripts, story, NPC and libraries go into the game. Each developer installs the plugin separately.

Explain script access before making changes. Wait for an explicit action. Save stories as folders without script access. A failed installation rolls back through [ChangeHistoryService](https://create.roblox.com/docs/reference/engine/classes/ChangeHistoryService). The user can grant access in Studio and retry.

## Versions and repairs

When the starter cannot install, keep **Add dialogue** visible and disable interaction, activation and selection. Show the reason and the next step in place of installation and play instructions. Use a red heading for a blocking error, with text that also conveys its meaning without color. See [Carbon notification status](https://carbondesignsystem.com/patterns/notification-pattern/) and [W3C error suggestions](https://www.w3.org/WAI/WCAG22/Understanding/error-suggestion.html). Recheck before applying and refresh a stale setup instead of installing a different plan.

Show each installed copy with its own version and path. Name InkStudio or the detected manager in the label. Use “Managed externally” when the provider is unknown. Keep one accent for InkStudio and reserve amber for warnings. Other labels use Studio’s normal text color. Follow [Roblox accessibility guidance](https://create.roblox.com/docs/production/publishing/accessibility#color-non-reliance) and check [text contrast](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html) against both themes. Keep update and restore controls on the copy that can be changed. Bundled ink points to InkRoblox. External copies have no write controls.

[Creator Store requirements](https://create.roblox.com/docs/production/creator-store#asset-requirements) restrict loading remote executable assets. Ship one tested build. The [library update policy](0027-library-updates.md) supersedes the version picker.

- Compare saved and open source without requiring place code. Leave package layouts and [linked assets](https://create.roblox.com/docs/reference/engine/classes/PackageLink) to their owners. Use `InkExternal` on unrecognized layouts. Studio has no access to the user's package manifests through this workflow.
- Only adopt an exact manual copy with confirmation. Keep module paths and preserve unchanged instances. See [Studio history](0027-library-updates.md#studio-history).
- `InkCustom` declares intentional edits. Check names, structure, required files and known versions. Never claim compatibility of arbitrary code. Restore only an unchanged, plugin-owned selection after confirmation. Keep the original in ServerStorage and preserve additional files.
- Unversioned projects are stamped on a full save. Refuse unknown formats. Converting the v0.1.0 Ferry requires its original server script. Preserve the loose story. Only the original story gets preview choices. The converter keeps the old gameplay code. Use the rebuilt place for the new inventory.

For an older shared library missing `Interaction`, check the initial imports of enabled scripts in ServerScriptService. Show the missing module when detected. Dynamic imports can go undetected. Never run place code or infer a dependency from a project name or tag.

## Checks

Run `lune run tools/lune/check-plugin InkStudio.rbxm` and `lune run tools/lune/check-ferry Ferry.rbxl` after the corresponding Rojo builds. For Studio, [prepare a local test place with the release models](0027-library-updates.md#studio-checks) and open it in Edit mode. Run these checks in order. The last one installs the example.

```luau
local storage = game:GetService("ServerStorage")
require(storage.CheckSave)()
require(storage.CheckLibraries)()
require(storage.CheckSetup)()
```
