# 0023 Starter tour and Explorer locations

2026-12-17. Extends [place setup](0021-place-setup.md).

## When to offer setup

An older Roblox place can be new to ink. Use the contents of the place to decide. An open or selected project and recoverable drafts take priority. The first check looks for ink project and starter markers, recognized libraries and occupied destinations. It does not read script source or create instances in the place.

Offer setup once per editor session. For places with an ID, remember dismissal in the user's local plugin settings. Local files share ID zero, so skipping in one file must not suppress setup in every other file. Keep **Project > Place setup** available for manual use.

Only **Add dialogue** installs the starter. Recheck the plan before changing the place. Use the existing [Studio undo recording](https://create.roblox.com/docs/studio/plugins#support-undo-and-redo). Look up an installed starter by its marked scripts and the actual character and story references. A missing or ambiguous link must not start a second installation.

## Guidance after installation

Each successful installation opens one optional tour. The character, the project and an in-game choice each have one screenshot and an action, following the [VS Code walkthrough guidance](https://code.visualstudio.com/api/ux-guidelines/walkthroughs). Users can choose a step directly. Finishing or skipping the tour opens the new project through the usual unsaved-work check. Replaying the tour goes back to the overview.

Keep scene locations, selection and opening the project available outside the tour. Show the actual Explorer hierarchy in a monospace face. Get names from the instances so punctuation inside a name stays intact. Escape dynamic names in rich text.

## Images

Run `node tools/tour-images.mjs FOLDER` with 2x Studio captures of the selected character, the translated starter story and the two choices. Only cropped RGBA pixels ship in the plugin. Rojo imports these as StringValues. [EncodingService](https://create.roblox.com/docs/reference/engine/classes/EncodingService) checks the frame size before decoding. Only the active step has an [EditableImage](https://create.roblox.com/docs/reference/engine/classes/EditableImage). Keep instructions and navigation usable if an image cannot be displayed.

The tour does not load remote scripts or write images into a game. Review assets against the [Creator Store restrictions](https://create.roblox.com/docs/production/creator-store) and [Community Standards](https://about.roblox.com/community-standards). The project folder icon uses a separate Roblox asset. [PreloadAsync](https://create.roblox.com/docs/reference/engine/classes/ContentProvider#PreloadAsync) runs once in the background when the editor opens.
