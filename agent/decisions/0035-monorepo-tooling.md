# 0035. Monorepo tools and package checks

18 December 2026. Extends [0032](0032-registry-distribution.md).

## Tools

- [Rokit](https://github.com/rojo-rbx/rokit) pins the Luau and Roblox tools for contributors and CI. Use the Node.js version from CI, npm with staging support, Python 3.11+ and the pnpm version from each project's `package.json`.
- Keep the root roblox-ts tests, documentation site and trailer independently installable. Each has its own frozen lockfile. The site and trailer already have local pnpm settings.
- The four Luau modules have different installation targets. The package builder generates imports, metadata and notices. A [pnpm workspace](https://pnpm.io/workspaces) linking raw modules would skip those files. Test consumers against installed tarballs. Consider a shared workspace when JavaScript projects depend on shared workspace packages.
- Revisit [Nx](https://nx.dev/docs/getting-started/intro) if the build needs a task graph or shared cache. [mise](https://mise.jdx.dev/dev-tools/) can manage host tools if contributors need a common Node.js and Python environment. Neither is required to build the current targets.

## One npm package per run

Keep one version across the four registry modules as defined in [0036](0036-component-versioning.md). InkRoblox needs the matching ink runtime. InkDebugger has a matching InkRoblox peer for its types. Select one package from an immutable release and check its dependency on npm. Retrying a missing package leaves the others alone. Independent version numbers would require changing the compatibility rules and testing version combinations.

The unprivileged job builds and tests all archives. It passes the selected tarball and its SHA-256 to the staging job. Only that job can request an OIDC token. It checks the digest, package name and version, then submits the archive for maintainer review. No checkout, dependency install or lifecycle scripts run there.

Follow [GitHub Actions security guidance](https://docs.github.com/en/actions/reference/security/secure-use), [npm trusted publishing](https://docs.npmjs.com/trusted-publishers/) and [staged publishing](https://docs.npmjs.com/staged-publishing/). Keep approval separate from CI.
