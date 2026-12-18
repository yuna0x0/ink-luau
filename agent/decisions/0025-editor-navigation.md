# 0025 Editor cursor movement

2026-12-17. Extends [file editing](0016-editor-save-import.md).

## Behaviour

The reference behaviours are [Zed's movement tests](https://github.com/zed-industries/zed/blob/main/crates/editor/src/editor_tests.rs#L2681-L2796), [Zed's vertical movement](https://github.com/zed-industries/zed/blob/main/crates/editor/src/movement.rs#L108-L173) and [VS Code's cursor operations](https://github.com/microsoft/vscode/blob/main/src/vs/editor/common/cursor/cursorMoveOperations.ts#L141-L234).

| Input | Expected result |
| --- | --- |
| Up, Down | Keep the preferred screen position through shorter lines, empty lines and the final newline. |
| Up on the first line, Down on the last | Reach the respective end of the document. Reversing restores the preferred horizontal position. |
| Shift with vertical movement | Keep the original anchor while crossing it or reaching a file boundary. |
| Horizontal movement, word jump or click | Use the new position as the next starting point. |
| Native selection, editing or clipboard | Use only source text. No extra newlines in the selection or the saved file. |
| Font, tab or document change | Reset the preferred position. Use the current font and grapheme boundaries for hit testing. |

## Studio input

In a [Studio widget](https://create.roblox.com/docs/studio/build-studio-widgets), the focused multiline [TextBox](https://create.roblox.com/docs/reference/engine/classes/TextBox) consumed navigation keys during testing. Up on the first line could leave the cursor unchanged and produce no position event.

Keep the native field for system input. A blank row above the input and two below distinguish movement beyond the document from moving to the end of the last line. Only the transparent native field contains these rows. Translate the cursor and selection to one-based source bytes before updating history. Group text and position notifications before applying an edit.

Direction is inferred from native position changes. Studio owns shortcuts, word breaks, composition and page movement. A word jump and a vertical move with identical positions cannot always be distinguished. Test the native widget in addition to the pure movement cases.
