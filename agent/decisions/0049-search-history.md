# 0049. Find and Replace history

InkStudio 0.5.2, 20 December 2026. This updates the history behaviour in [0047](0047-search-commands.md) and follows the [user input history rule](../rules/user-input-history.md).

Each field has a separate list of up to 20 distinct, nonempty entries of up to 4096 bytes each. They live in memory until the project closes or another project loads. **Settings > Clear Search & Replace History** clears either list or both. Forget each cleared list's navigation position and suspended draft, and keep the text on screen. Merely closing Find must leave its cleared list empty. A new search can use the same text again.

In both fields, Up recalls an older entry only from the first line. Down goes forward only from the last line. The next step after the newest entry restores the draft and selection. Count empty first and last lines and use the whole field even when only five lines are visible. A selection extended with Shift stays in the field. Keep the field menus for direct recall and **Insert line break**.

## Studio

A focused Studio TextBox moved its cursor without sending the tested arrow events to the widget. Reuse the [source editor's approach](0014-editor-commands.md#selecting-from-blank-space) while a field has focus and history. Blank lines just outside the text expose vertical moves as cursor changes. Zero-width spaces distinguish Left and Right, and the outer lines distinguish Home and End. Translate selection endpoints and edits to the original text before matching, remembering, copying a selection or replacing story content.

## Checks

The shared tests cover edge lines, UTF-8, the draft, clearing, native cursor positions and outside characters. In an isolated Studio widget, moving up from the middle of three lines stayed within the draft. The next Up recalled a previous entry. Moving forward restored the draft. Checked both fields, clearing one history at a time and clearing both. Closing the bar kept the cleared history empty.
