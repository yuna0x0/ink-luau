# 0006: Package names and roblox-ts

Requested by the owner on 2026-12-16. Supersedes the package naming part of [0002](0002-name.md). The project and repository remain `ink-luau`.

[0052](0052-rbxts-scope.md) supersedes the npm name below.

| Registry | Name | Manifest |
| --- | --- | --- |
| Wally | `yuna0x0/ink` | `wally.toml` |
| pesde | `yuna0x0/ink` | `pesde.toml` |
| npm | `@yuna0x0/ink-luau` | `package.json` |

Wally and pesde already target Luau. Omit the language from their package names and descriptions. Keep the `-luau` suffix on the npm package name under `@yuna0x0`. Keep the three versions in sync.

## Packaging

[0032](0032-registry-distribution.md) replaces the original layout below. The manifests and TypeScript declarations for ink now live in `modules/ink/`.

- All three packages use `src/init.luau` and include the licence and third-party notices. Keep the runtime free of host and package dependencies.
- pesde has one active target at a time. Use the commented Roblox target in a separate copy when checking both archives. Keep the Luau target active in the repository.
- Follow the package layout of `../dollcode-luau`. Track `pnpm-lock.yaml` for the test toolchain. Ignore `pesde.lock` and `wally.lock` for the dependency-free library.
- Run `python3 tools/check-packages.py` to inspect local package archives. Publishing requires separate approval.

## roblox-ts

Keep `index.d.ts` in sync with the API in `src/init.luau`, `Story.luau`, `StoryState.luau` and `InkList.luau`. Use method signatures for calls that take a Luau receiver and function properties for callbacks and static functions. Check both the returned value and output text of `EvaluateFunction`.

Run `pnpm install --frozen-lockfile` and `pnpm test:roblox-ts`. The latter packs the module, installs the local tarball offline with npm, compiles `tests/roblox-ts` and builds `build/ink-roblox-ts.rbxl`. Run that place in Studio and check Output for `ink roblox-ts tests passed`. The test uses the compiled stories in `tests/data/stories.luau`.
