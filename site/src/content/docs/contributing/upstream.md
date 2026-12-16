---
title: Compare with official ink
description: How the port is tested against inkle's compiler and runtime.
sidebar:
  order: 3
---

The stories in `tests/stories` were compiled and played by the official C# program. The tests compare the compiled JSON, text, tags, choices, errors and saves of this port with its output.

## Add a story

1. Add a folder to `tests/stories/cases` with a `story.ink` like the others.
2. Put a copy of [ink](https://github.com/inkle/ink) next to this repository, at the commit in `agent/knowledge/upstream.md`.
3. With the .NET 8 SDK or later, rebuild the expected results:

   ```sh
   cd tools/reference
   dotnet build -c Release
   dotnet bin/Release/net8.0/ink-reference.dll tests ../../tests
   ```

4. Run the tests.

## Follow a new version of ink

`agent/knowledge/upstream.md` names the ported commit and has the steps. In short: read the changes of `ink-engine-runtime` and `compiler` since that commit, port them, add stories for the new behaviour and rebuild the results.
