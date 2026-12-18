# 0036. Component versioning

18 December 2026. Supersedes the combined version rule in [0027](0027-library-updates.md). Limits the shared version in [0032](0032-registry-distribution.md) and [0035](0035-monorepo-tooling.md) to the four registry modules.

## Boundaries

- **Registry modules** share the root `package.json` version and the tag `vX.Y.Z`. Keep ink, InkRoblox, InkDebugger and the CLI aligned with their exact dependencies and the `InkVersion` values in `default.project.json`, `roblox.project.json` and `debugger.project.json`. This keeps runtime, integration and type declarations on tested combinations.
- **InkStudio** uses the root `InkVersion` in `plugin.project.json` and the tag `inkstudio-vX.Y.Z`. Bump it for a changed editor or a changed bundle. A plugin patch alone leaves the registry modules, place models and template at their existing versions.
- **Dialogue starter** uses `InkTemplateVersion` in `starter.project.json` to identify the installed template. Advance it only when the template changes. It ships inside InkStudio and has no separate release tag.
- **Docs and demo** can change independently. Deploy docs for documentation changes. Update the demo when its place contents change.

## Version checks

`Libraries.latest` reads the bundled InkRoblox model. Use it for library comparisons, installation and starter requirements. Reading the editor or template version here can prompt users to replace unchanged libraries or block setup. Inspect each installed library's own metadata and contents. Retain the ownership and migration checks in [0027](0027-library-updates.md).

Test with three different editor, library and template versions. Verify that a matching installed library is reused, the displayed versions are accurate and package-managed copies stay read-only.

## Release boundaries

- An editor tag must match the editor manifest. CI runs the full checks and prepares `InkStudio.rbxm`, `LICENSE`, `THIRD-PARTY-NOTICES.md` and `SHA256SUMS` for review. It publishes nothing.
- Reserve GitHub Latest for shared releases. Mark an editor release [explicitly as non-latest](https://cli.github.com/manual/gh_release_create) and update the existing Creator Store listing. Verify all assets in the draft before [publishing an immutable release](https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository).
- Only a matching, published, immutable `vX.Y.Z` release can stage npm packages. Stage one approved package per run. Wally and pesde publication require separate approval. Skip all registries for an editor-only change.
- Keep published downloads working while a draft is under review. Once the editor asset is available, change `editorDownload` in `site/src/destinations.json`, the README and both installation and plugin guides in every locale. Keep library links on the shared release. Older combined tags remain valid.

This follows the [release group](https://nx.dev/docs/guides/nx-release/release-groups) approach with the existing manifests and CI. The contributor summary is in [CONTRIBUTING.md](../../CONTRIBUTING.md).
