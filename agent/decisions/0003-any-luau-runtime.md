# 0003: Support any Luau runtime, not only Roblox

**Status:** requested by the owner, 2026-12-16

## Decision

The project is an all-in-one port of ink for the Roblox and Luau ecosystems. The runtime and the compiler run in Roblox and in standalone Luau runtimes such as Lune and the Luau CLI.

## What follows from it

- `src/` uses only the Luau standard library: no Roblox API, no Lune API, no `HttpService:JSONDecode`.
- Code that needs a host (Studio plugin, networking, saves, UI, file access, a command line tool) lives outside `src/` and depends on it, never the other way round.
- Every test runs under Lune, the Luau CLI and Roblox Studio.
- Modules require each other with string paths that work in all of them.
- Packages are prepared for Wally and pesde. Publishing still needs the owner's approval.
