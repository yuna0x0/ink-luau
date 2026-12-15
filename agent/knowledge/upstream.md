# Upstream ink

**Ported version: ink 1.2.1 plus one commit, `4011b8c0a01828c61dd2331613c1038a3a5f294b` (2026-11-16).** Story format 21 (accepts 18 and later), save format 10 (accepts 8 and later).

This file is the source of truth for the ported commit. `README.md` and `CHANGELOG.md` repeat it for users; change all three together.

## Moving to a newer commit

1. Update `../ink`, then read `git -C ../ink diff <ported commit>..<new commit> -- ink-engine-runtime compiler`.
2. Port the changes. Check the format and save versions at the top of `Story.cs` and `StoryState.cs`.
3. Add stories for new behaviour to `tests/stories/cases`, and rebuild the records: `dotnet build -c Release` in `tools/reference`, then `dotnet bin/Release/net8.0/ink-reference.dll tests ../../tests`.
4. Run the tests, then update the commit here, in `README.md` and in `CHANGELOG.md`.

## Facts

- Reference commit: `4011b8c0a0` on `master` (2026-11-16), one commit after tag `v1.2.1`. The local clone `../ink` was fast-forwarded to it on 2026-12-16.
- Compiled story format: version 21. The runtime accepts 18 and later.
- Lines of C#: `compiler/InkParser` 3,286, `compiler/StringParser` 856, `compiler/ParsedHierarchy` 5,223, `compiler/Plugins` 89, `ink-engine-runtime` 10,645.
- `tests/Tests.cs` has 180 test methods. The fixture runs in two modes: normal, and with a JSON round trip.
- `chromy/ink-proof` has 135 ink stories with input and expected transcripts, and a smaller set of compiled JSON cases (not counted).
- Documents in `../ink/Documentation`: `ArchitectureAndDevOverview.md`, `ink_JSON_runtime_format.md`, `RunningYourInk.md`, `WritingWithInk.md`.

Check whether the clone is current without changing it:

```sh
git -C ../ink rev-parse HEAD
git -C ../ink ls-remote origin refs/heads/master
```
