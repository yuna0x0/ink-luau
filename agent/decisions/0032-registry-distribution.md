# 0032. Packages and Studio models

Accepted for 0.2.0. Supersedes the distribution choice in [0031](0031-debugger-module.md). The debugger stays separate.

[0052](0052-rbxts-scope.md) supersedes the npm names below.

## Boundaries

Keep the four registry modules in one repository at a shared version. See [0036](0036-component-versioning.md) for editor and template versions. `modules/ink` is portable. `modules/roblox` consumes ink and exports the multiplayer API. `modules/debugger` takes a server instance and runs in Studio. `modules/cli` uses Lune, the portable compiler and the two translation helpers. The editor, starter, example, site and trailer are applications or templates with their own build targets.

The repository root is private to npm. Each module owns its manifests, source and package README. The staging script builds clean trees, adds the license and notices, writes the platform-specific import and checks the resulting archives. Source folders alone are not publishable builds. The Studio model keeps its own runtime for drag-and-drop use. Registry installs resolve one matching runtime through the package manager. The debugger shares the caller’s server and never starts another one.

Use `ink`, `InkRoblox` and `InkDebugger` in code. Keep the existing compiler names. Use `ink-roblox` and `ink-debugger` on Wally and `ink_roblox` and `ink_debugger` on pesde. On npm, pair `@yuna0x0/ink-roblox` with `@yuna0x0/ink-roblox-debugger`. The shared prefix identifies the Roblox integration the debugger requires. The portable runtime has no debugger dependency. The pesde command is `ink_cli`, with the local alias `ink-luau`.

## Registry rules and choices

- [Wally policies](https://wally.run/policies) scope ownership to GitHub accounts. Content must be safe, authorized and related to Roblox development. Ordinary removal is by yanking a version. Use the [manifest realms](https://github.com/UpliftGames/wally#manifest-format) for shared libraries and server dependencies. Each archive includes its own Rojo project.
- [pesde manifests](https://docs.pesde.dev/reference/manifest/) use underscores in package names. The [publishing rules](https://docs.pesde.dev/guides/publishing/) apply to each name, version and target. Keep the description of ink identical across Luau and Roblox. Use [workspace dependencies](https://docs.pesde.dev/guides/workspaces/) that resolve to exact registry versions in the archive. No local paths or additional registries are needed.
- The [pesde Roblox guide](https://docs.pesde.dev/guides/roblox/) requires `build_files` instead of a published `default.project.json`. It recommends ordinary `roblox` for public packages to simplify linking. InkDebugger deliberately uses `roblox_server` because its module checks ancestry in ServerScriptService and its panel must stay disabled until attached. It has no runtime dependencies to link across targets. Anyone can read the public source. Server placement alone grants no privileges.
- [npm package naming](https://docs.npmjs.com/cli/v11/configuring-npm/package-json/#name) uses lowercase for new packages. Follow the [open source terms](https://docs.npmjs.com/policies/open-source-terms/), including rights to the contents and restrictions on misleading or harmful use. All three scoped packages have public access, type declarations and repository paths. The debugger has a peer dependency for types. Map packages separately in [Rojo](https://rojo.space/docs/v7/project-format/) and test [roblox-ts imports](https://roblox-ts.com/docs/guides/using-existing-luau/) from both sides of the client boundary.
- Use a [pesde binary](https://docs.pesde.dev/guides/binary-packages/) for the Lune commands. A Node launcher and a Wally library would add installation paths without supplying Lune. Keep the plugin on Creator Store and GitHub, the starter in the editor and the playable example on Roblox and GitHub. These are delivery choices, not claims that registries ban templates.

## Ownership

Mark distributed libraries with their kind, version and `InkExternal`. Recognize the installed tree behind aliases. Do not run place code to identify it. Managed Studio models, custom models and external packages can coexist. The starter uses Studio paths. A game using imported modules wires its own server and client. Package versions and local changes belong in the consuming project.

The archive tests cover names, targets, dependencies, allowed files and exact source bytes. Consumer tests cover generated pesde links, simulated Wally aliases, packed npm installs, server placement and an invalid client import. Registry availability and resolution from a clean public project require a separate check after publication.
