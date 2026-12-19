# 0050. History controls in Settings

InkStudio 0.5.3, 20 December 2026. Replaces the submenu in [0049](0049-search-history.md). The retention, field and arrow rules still apply.

[Zed](https://zed.dev/blog/settings-ui) groups preferences by category. [VS Code](https://code.visualstudio.com/docs/configure/settings) applies changes to preferences immediately. [Unity](https://docs.unity3d.com/2022.3/Documentation/Manual/Preferences.html) places a Clean Cache button and cache information in its GI Cache preferences. InkStudio has four rows, so use dividers for related settings and keep the controls on the right as in [Microsoft's settings guidance](https://learn.microsoft.com/en-us/windows/apps/design/app-settings/guidelines-for-app-settings). Center the build checkbox on its row. Use the single label **Rebuild on external edits**. Keep the details in the Rojo guide.

The old action label opened a menu that could extend past the bottom of Settings. Use **Find and replace history** as the row label. Show the retention period when entries exist and an empty state otherwise. **Clear…** opens a choice inside the same overlay.

[Firefox](https://support.mozilla.org/en-US/kb/how-clear-firefox-cache) lets users choose categories before clearing data. [GNOME](https://developer.gnome.org/hig/patterns/feedback/dialogs.html) recommends confirmation for destructive actions without undo. Retaining a second copy for undo would keep the cleared text in memory. Show each field's count and check each nonempty history when opening the view. Disable empty histories and disable **Clear** when nothing is selected. **Cancel** returns to Settings without changing history. **Clear** removes the selected entries and keeps both fields intact.

## History previews and selection

[IntelliJ IDEA](https://www.jetbrains.com/help/idea/finding-and-replacing-text-in-file.html) exposes previous searches from the field. [Windows menu sizing](https://learn.microsoft.com/en-us/windows/win32/api/winuser/ns-winuser-menuinfo) allows the list to scroll at its maximum height. Position InkStudio's field menu below the button or above it when necessary. Reserve space for the scrollbar as described in [Roblox scrolling frames](https://create.roblox.com/docs/ui/scrolling-frames). Limit the list to the height of the line break command and seven history entries.

Studio rendered the Unicode return arrow as a Roblox logo in the tested menu font. Use the [escape notation for a newline](https://intellij-support.jetbrains.com/hc/en-us/community/posts/206072599-Way-to-do-do-search-replace-adding-linebreaks) in the one-line preview. Render a literal backslash as `\\` to distinguish it from `\n`. Recall the original string directly. The search stays literal.

[VS Code](https://code.visualstudio.com/api/references/theme-color#editor-colors) uses separate highlights for the search range and the current match. Paint the saved range from [0047](0047-search-commands.md) behind the current selection and matches. Reuse the visible rows when scrolling. Turning the toggle off or closing Find removes the range.
