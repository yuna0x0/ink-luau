# Changelog

## Unreleased

- The Studio editor asks before replacing a saved project with a restored draft or import. Choose **Save as…** to keep both versions.

## 0.1.0 (2026-12-17)

- Added the [documentation](https://ink-luau.yuna0x0.com) with guides in 15 languages, an API reference and a playground.
- Added `InkRoblox`: runs a story for each player on the server, with saves, a dialogue UI and translations, and an example place.
- Added the Lune command `strings`, which collects the texts of a story for translation.
- Added a Studio editor in 15 languages with named projects, multi-file import, an outline, movable tabs, find and replace, and separate interface and code size settings.
- Preview choices and tags, step back, inspect variables and jump to diagnostics. Save a project or an individual file to the place and recover local drafts.
- Protected a newer player save from an older server retrying a timed-out release.
- Added the ink compiler, source diagnostics, roblox-ts declarations and a Lune command for compiling `.ink` files to JSON.
- The ink runtime: plays stories compiled by the official ink compiler, and saves and loads their state. Ported from ink 1.2.1 plus one commit (`4011b8c0a0`).
- Preserved subnormal floats in Roblox Studio.
