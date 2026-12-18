# 0039. Plain text story sources

InkStudio 0.4.0, 19 December 2026. Supersedes the source storage and Explorer shortcut decisions in [0008](0008-studio-plugin.md) and [0015](0015-editor-projects.md). See [file saves](0016-editor-save-import.md) and [place history](0028-studio-history.md).

## Permission boundary

Editing dialogue needs text and a compiled story. Studio's [script modification permission](https://devforum.roblox.com/t/introducing-plugin-script-modification-permissions/877312) covers adding and modifying scripts, including operations on Source and Parent. A generated ModuleScript used to trigger [TextDocumentDidOpen](https://create.roblox.com/docs/reference/engine/classes/ScriptEditorService#TextDocumentDidOpen) only after Studio had opened a script tab.

| Action | What the editor changes |
| --- | --- |
| Browse, preview, select or open a current file | No place writes. Use Open project, the sidebar or an [explicit action on the selection](https://create.roblox.com/docs/studio/plugins#check-user-selection). |
| Save new or edited text | Write data. Never probe script access, create a shortcut or upgrade an older file as a side effect. |
| Update and open an older project | After explicit review, move existing text values and detach old containers. Both supported layouts converted with Script Injection denied in [the 0.4.0 Store check](0040-optional-starter.md). |
| Rename or remove a file, overwrite a project or delete it | Deleting an older project can remove scripts. Protect custom content and references before removal. |
| Install, update, repair or remove the starter or libraries | These operations can change executable code. Keep their existing reviews and let Studio enforce permissions. |

No new permission setting or duplicate permission prompt. A text write failure must remain a failed save.

## Storage

[Roblox folders](https://create.roblox.com/docs/projects/data-model#object-organization) group related objects. [Rojo](https://rojo.space/docs/v7/sync-details/#plain-text) maps plain text to StringValue. [Dialogic](https://docs.dialogic.pro/timeline-text-syntax.html) uses editable timeline files and [ink for Unity](https://github.com/inkle/ink-unity-integration) compiles ink sources to a playable story. The choice of Roblox instance is specific to this editor.

Keep the project folder and its Sources folder. Only the project gets the logo. In Studio 0.751 [Explorer icons](../knowledge/roblox-limits.md#explorer) work on Folder and Model. StringValue uses Studio's built-in icon. Save each new source as a StringValue named after its file. A folder per file adds an extra level to hold the same text. A script per file needs extra access only for double-click. Keep Compiled as a separate StringValue so editing, including a failed build, does not require replacing the last successful output. Respect the [StringValue size limit](https://create.roblox.com/docs/reference/engine/classes/StringValue) with the existing UTF-8 chunks of up to 180,000 bytes, followed by child values named 2, 3 and so on.

Version 1 already supports all three source representations in Stories.inspect, Stories.locate and the editor reader. Stories.read uses Compiled. No project version bump, package upgrade or runtime API change is needed. Previously released editors can recreate wrappers when saving, so update collaborators' editors before converting.

## Update on open

Offer **Update and open** or **Cancel** only when opening a project with old containers. Follow the [upgrade guide](https://docs.godotengine.org/en/4.2/tutorials/migrating/upgrading_to_godot_4.html) on backups and [dialog guidance](https://learn.microsoft.com/en-us/windows/apps/develop/ui/controls/dialogs-and-flyouts/dialogs) on explicit actions. Combine the outgoing draft notice and the update into one decision. A draft backup or update failure leaves the current project open. Block saving over older layouts even after Undo or draft recovery. Remove the legacy writers and script tab interception.

Back up the place and change custom lookups from `file.Text.Value` to `file.Value`. Dynamic lookups cannot be detected. Use the public story API for compiled data.

At review and confirmation check the project, saved contents, names, ownership, original containers and their text values. Reject ambiguous structures, package management, customized or open scripts, extra children, container metadata and incoming ObjectValues targeting containers that would disappear. References to the project, text values or chunks can remain. Never run a source module.

Move the original values inside one [Studio recording](https://create.roblox.com/docs/reference/engine/classes/ChangeHistoryService). Verify that the saved content is unchanged before committing. [Cancel](https://create.roblox.com/docs/reference/engine/enums/FinishRecordingOperation) on failure. No compile, automatic save, fallback copy or change to starter links. Undo restores the old structure and detaches the open draft. Redo restores direct values and can reconnect that draft to the same project.

Run CheckConversion, CheckSave and CheckProjects in the prepared overwrite test place. Verify both old layouts after closing and reopening a place, including a failed build, a multi-part source, interrupted conversion, late references and the active editor's unsaved changes. Studio's native permission prompt requires a published plugin to test.
