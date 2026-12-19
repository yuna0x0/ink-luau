# InkStudio interface

Apply these rules to every change in the Studio editor.

## Interaction

- Check the existing editor behavior and the relevant [decisions](../decisions/). For a new interaction, compare the same task in Zed or VS Code and check what Studio delivers to a plugin widget. Record deviations and the reason.
- Keep common actions in place. Put secondary actions in the relevant [context menu](https://code.visualstudio.com/api/ux-guidelines/context-menus). Right-click acts on the item under the pointer without opening it or changing the active tab. Keep the existing left-click action.
- Use a short verb that names the action and its scope. Use an ellipsis for a command that opens a review. Name the target in the dialog. Show supporting text only for a consequence the title leaves out.
- For destructive actions without undo, use the shared [confirmation dialog](https://developer.gnome.org/hig/patterns/feedback/dialogs.html). Use a neutral opener, Cancel and a distinct final action such as **Discard all**. Never confirm a destructive action on Enter. Block clicks through the overlay. Recheck the target before applying. Cancel or stale data must preserve edits.
- Keep focus, caret, selection and scroll position when the action leaves them relevant. Keep persistent scope visible separately from the active selection. Check pointer down, hold, release and keyboard operation. Restore focus only where the action needs it.

## Layout and copy

- Use the shared controls, Studio theme roles and font sizes. Align text, icons and checkboxes by their visible centers. Match adjacent padding and hover areas. Keep a clear selected state when the pointer leaves.
- Use icons for familiar compact controls, with localized tooltips. Use text in menus. Avoid permanent instructions beside controls. Put longer explanations in the guide.
- Group related [settings](../decisions/0050-history-settings.md). Align controls on the right. Apply simple preferences immediately. Keep a review step for irreversible changes. Follow the [history rule](user-input-history.md).
- Keep menus inside the widget. Constrain long lists, keep the first and last entries reachable and leave space between hover highlights and scrollbars. Show multiline history on one line and restore the exact original text.
- Localize labels, tooltips, dialogs and instructions together. Treat user text as plain text. Measure translated labels at the selected size and provide a way to read truncated names.

## Verification

Exercise the actual widget with Studio input. Check narrow and wide layouts, large UI text, long translations, empty and populated states, and both themes for changes to colors or contrast. Test cancel, confirm, stale selections and unrelated edits for destructive actions. Capture affected states for review. Update localized screenshots when a displayed state changes. Record any unverified cases.
