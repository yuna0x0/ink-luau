# 0001: Port ink instead of Yarn Spinner

**Status:** accepted by the owner, 2026-12-16

## Decision

The project ports ink to Roblox. The Yarn Spinner port is dropped.

## Why

- **Licence:** ink, its Unity integration and Inky are stated to be MIT. Yarn Spinner's core and Unity package are MIT, but the GDScript and Unreal versions are under a licence that excludes competing Yarn compilers and runtimes.
- **Name:** Yarn Spinner's branding page requires written permission for "Yarn" in a product name. No equivalent policy was found for ink.
- **AI-written code:** Yarn Spinner states that it does not accept contributions known to contain generated material. No statement was found for ink.
- **Port size:** ink has a hand-written parser, about 9,500 lines of compiler and 10,600 lines of runtime (C#). Yarn Spinner also needs replacements for an ANTLR grammar, a type solver and a protobuf program format.

## Cost

Yarn Spinner includes commands, line IDs, localisation, dialogue UI and voice-over. ink does not, so those need original design for Roblox.

## Rejected

- **Yarn Spinner from its MIT sources, under another name.** The licences appear to allow it. It was not chosen for the reasons above.
