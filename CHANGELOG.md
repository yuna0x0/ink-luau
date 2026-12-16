# Changelog

## Unreleased

- Added the [documentation](https://ink-luau.yuna0x0.com) with guides in 15 languages, an API reference and a playground.
- Added `InkRoblox`: runs a story for each player on the server, with saves, a dialogue UI and translations, and an example place.
- Added the Lune command `strings`, which collects the texts of a story for translation.
- Added a Roblox Studio plugin for editing, compiling, previewing and saving ink stories in a place, in 15 languages.
- Added the ink compiler, source diagnostics, roblox-ts declarations and a Lune command for compiling `.ink` files to JSON.
- The ink runtime: plays stories compiled by the official ink compiler, and saves and loads their state. Ported from ink 1.2.1 plus one commit (`4011b8c0a0`).
- Added roblox-ts declarations for the runtime and preserved subnormal floats in Roblox Studio.
