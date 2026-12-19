# 0045. Search button toggle and Escape

InkStudio 0.4.5, 19 December 2026. Extends the search controls in [0014](0014-editor-commands.md#find-and-replace). Requested by the owner.

The magnifier in the top bar opens the search bar when it is closed and closes it when it is open, whether the replacement row is shown or not. Closing from the button does the same as the close button of the search bar: the matches are cleared and the focus returns to the source.

While the search bar is open the magnifier is drawn as selected: the button background is filled and the icon uses the accent color. This is the color the footer toggles for the file list and the preview use for their on state.

## Escape in the source

Escape closes one layer for each press, the innermost first: the context menu, then the suggestions, then the search bar. The source keeps the focus when a layer was closed, so typing continues. With nothing open, Escape releases the focus as Studio does for any text box.

Both reference editors close the search from the focused editor. The search box of Inky [binds Esc on the editor while the box is shown](https://github.com/inkle/inky/blob/3d46aa92bf1572797f35d338bf75e37bb047f2e3/app/renderer/acesrc/ext-searchbox.js#L249-L255). Visual Studio Code [binds Escape to closing the find widget when the editor has the focus](https://github.com/microsoft/vscode/blob/main/src/vs/editor/contrib/find/browser/findController.ts) and gives [hiding its suggestion list](https://github.com/microsoft/vscode/blob/main/src/vs/editor/contrib/suggest/browser/suggestController.ts) a higher weight for the same key.

Before 0.4.5 the source handled Escape in `InputBegan` only. Sent as Studio input, the press reached the text box as a loss of focus and not as `InputBegan`, so the search bar stayed open and the source lost the focus.

## What stays as it was

- The Find and Replace shortcuts, the Edit menu and the right-click menu only open the search bar. Find on an open bar moves the focus to the query and takes over a selection of one line, so a second press does not close it.
- Escape in the query or the replacement field, the close button, a tab switch and closing the last tab close the search bar.

## Implementation

`Commands` owns the open state. Its `layout` function is the only place that shows or hides the bar, and it reports each change through one callback. `Studio` sets `Selected` and the icon color of the button from that callback, so every way of closing the bar clears the highlight. `Controls.tint` repaints the icon of a button and is shared with the footer toggles.

`CodeView.cancel` handles Escape for the source. It is called from `FocusLost`, which reports the key that took the focus, and from `InputBegan`. A second call within 0.1 s is ignored, so one press closes one layer whichever signals Studio sends. The context menu reports through `cancel` whether it took the press, including when its own input handler closed it just before. The focus returns to the source on the next resumption cycle.

## Verification

Studio 0.751 on macOS, Edit mode, Dark theme, with the plugin modules mounted in a dock widget of a local test place. Clicks, text and keys were sent as Studio input.

- A click on the magnifier opened the bar and put the focus in the query. A second click closed it and returned the focus to the source, also with the replacement row open.
- The Find and Replace actions opened the bar and left an open bar open.
- The highlight followed the bar after the close button, Escape in the query, Escape in the source, a tab switch, closing the last tab, and hiding and showing the editor.
- Escape in the source closed the search bar and kept the focus. With suggestions or the context menu open over an open bar, the first press closed that layer only and the second closed the bar. Text typed after a press went into the source. With nothing open, the press released the focus.
- The fill and accent colors were read for the Light theme without switching to it.

Not exercised: Escape on a physical keyboard, the Light theme on screen, other locales, Windows and a Store installation.
