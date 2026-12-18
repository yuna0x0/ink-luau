# Contributing to ink-luau

Describe the behavior you changed, include a regression test for a fix and list the checks you ran. Add user-facing changes under **Unreleased** in [the changelog](CHANGELOG.md). Leave version bumps and tags to the maintainer unless the change is a release update.

## Which version changes?

| Change | Version | Distribution |
| --- | --- | --- |
| ink, InkRoblox, InkDebugger or the CLI | One shared version in the root `package.json` and module manifests | `vX.Y.Z` and the applicable registries |
| InkStudio or anything shipped inside its plugin file | `InkVersion` in `plugin.project.json` | `inkstudio-vX.Y.Z` and the existing Creator Store plugin |
| Dialogue starter contents | `InkTemplateVersion` in `starter.project.json` | Bundled with the next InkStudio build |
| Documentation or The Last Ferry | No package bump | Update the site or demo when it changes |

For example, a selection fix can ship as InkStudio 0.2.1 with the 0.2.0 libraries and starter. Users update the plugin once. Their place libraries stay current.

If a library changes, keep the exact dependencies and model versions together. Shipping that library in InkStudio also requires a new editor version. See [component versioning](agent/decisions/0036-component-versioning.md) for details.

## GitHub release files

CI prepares the following files for review on a tag push. Verify the draft against that build before publishing.

| Tag | Models | Other files |
| --- | --- | --- |
| Shared `vX.Y.Z` | `ink.rbxm`, `InkRoblox.rbxm`, `InkDebugger.rbxm` | `LICENSE`, `THIRD-PARTY-NOTICES.md`, `SHA256SUMS` |
| Editor `inkstudio-vX.Y.Z` | `InkStudio.rbxm` | `LICENSE`, `THIRD-PARTY-NOTICES.md`, `SHA256SUMS` |

Install the CLI through pesde. The [Ferry place](example/Ferry.rbxl) follows `main`. Older combined releases retain their original files.

## Local checks

Install [Rokit](https://github.com/rojo-rbx/rokit) and run these commands from the repository root.

```sh
rokit install
lune run tests/run
luau tests/run.luau
```

For InkStudio changes, check the built models and try the affected workflow in a disposable Studio place.

```sh
rojo build plugin.project.json -o InkStudio.rbxm
rojo build debugger.project.json -o InkDebugger.rbxm
lune run tools/lune/check-plugin InkStudio.rbxm InkDebugger.rbxm
```

For other changes, run the checks that apply.

- Follow the [archive and consumer checks](README.md#build-and-test) for packages.
- When the example or its bundled libraries change, run `rojo build example.project.json -o example/Ferry.rbxl` and include the updated place with the source. CI compares it with a fresh build.
- Document public API members in source. The site generates the reference from these comments.
- Update translations for editor text and check the layout in Studio.
- Keep translated pages in sync. In `site/`, run `pnpm install --frozen-lockfile`, `pnpm build` and `pnpm test`.
