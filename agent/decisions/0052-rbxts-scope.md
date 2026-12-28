# 0052. The roblox-ts packages use the @rbxts scope

28 December 2026. Supersedes the npm names in [0006](0006-packages.md) and [0032](0032-registry-distribution.md). The [shared module version](0036-component-versioning.md) and [per-package review](0035-monorepo-tooling.md) still apply.

| Module | npm | Relationship |
| --- | --- | --- |
| ink | `@rbxts/ink` | Portable compiler and runtime, no dependencies |
| InkRoblox | `@rbxts/ink-roblox` | Exact dependency on `@rbxts/ink` |
| InkDebugger | `@rbxts/ink-debugger` | Exact peer dependency on `@rbxts/ink-roblox` |

The [roblox-ts scope](https://roblox-ts.com/docs/guides/typescript-packages/) supplies the language context. The names after the slash now match Wally. The project, GitHub repository, author, CLI, pesde and Wally identities stay the same. The debugger attaches to an InkRoblox server in Studio. It does not start a second server.

## Consumers

Use one runtime. The npm adapter resolves the sibling `ink/src` in the same scope and checks the installed version. A forwarding package under the old name would leave the old Rojo paths and the new sibling lookup in different directories. Keep published archives available for existing lockfiles. The [migration guide](../../site/src/content/docs/roblox/roblox-ts.md#migration) lists the dependency, import and mapping changes together.

Map shared libraries individually in [Rojo](../../tests/roblox-ts/default.project.json). Mapping the whole `node_modules/@rbxts` directory under ReplicatedStorage would replicate InkDebugger. Only ServerScriptService gets the debugger. The packed test consumer links the two compiler type packages separately because npm already created the scope directory. InkStudio recognizes both npm scopes and leaves external copies read-only.

## Studio models and example

The new names start at 0.2.2. Only the npm adapter changes how it finds ink. The three Studio models have the same trees as 0.2.0 and 0.2.1. InkStudio 0.5.4 recognizes both labels against the verified fingerprints in [Libraries](../../plugin/Libraries.luau). The [update checks](../../tests/roblox-libraries.luau) cover adoption, edited copies, module identity, Undo and debugger settings for both versions. When the library code changes, use the published models as fixtures in place of relabelled copies, following [0027](0027-library-updates.md).

[The Last Ferry](0041-ferry-download.md) embeds InkRoblox and ink through Rojo. Rebuilding changes both version labels. The story, translations, game scripts and saves keep their existing formats. The example has no npm dependencies.

## Publication boundary

Each new npm name has its own versions, package access and trusted publishers. [First staging](https://docs.npmjs.com/staged-publishing/) creates a public placeholder. The [Actions workflow](../../.github/workflows/npm-publish.yml) requires a published stable version before it can stage an update. Keep maintainer approval separate from [trusted staging](https://docs.npmjs.com/trusted-publishers/). Only point users of the old packages to verified replacements with [npm deprecation notices](https://docs.npmjs.com/deprecating-and-undeprecating-packages-or-package-versions/).
