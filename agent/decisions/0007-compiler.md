# 0007: Compile ink source to runtime objects in Luau

Date: 2026-12-16. For the owner's review.

## API

- `ink.Compiler.new(source, options):Compile()` creates a new playable story on each call. `story:ToJson()` writes ink format 21. The compiler passes containers and list definitions to `Story.fromContainer` internally.
- `sourceFilename` identifies the main source in diagnostics. `countAllVisits` enables counting on all flows and weave points.
- The optional `errorHandler(message, severity)` receives errors, warnings and author notes. After the first error, `Compile` returns nil. Without a handler it raises the error.
- Only the host can resolve and load `INCLUDE`. The API uses the two methods from ink's `IFileHandler`. The Lune command resolves names relative to the main file, rejects absolute paths and parent traversal above that directory, and follows filesystem links. Use trusted files.
- See `README.md` for the Lune command and `index.d.ts` for roblox-ts.

## Implementation

`src/compiler/Source.luau` reads comments, logical lines and includes. `Parser` collects declarations and flows. `Expression` parses ink operators in precedence order. `Weave` and `Branches` build the paths through a story. `Emitter` generates runtime instructions and resolves references after flattening anonymous containers. The compiler uses the runtime's objects, numeric conversions and JSON writer.

Source locations stay on objects in memory. The ink JSON format omits them. Loading the JSON can also change the printed paths of relative diverts. Compare a direct compile to a direct compile, and a story loaded from JSON to a story loaded from JSON.

## Verification

Rebuild the fixtures as described in `knowledge/upstream.md`. `tools/reference` uses the pinned C# compiler. `tests/data/sources.luau` stores the source, include files, visit settings and the lines of the direct trace that differ from the JSON trace. `tests/conformance.luau` checks compiled JSON, hierarchy, text, choices, tags, errors, saved state and reloads. The API examples and the recursive `proof-I131` case have compiler JSON checks only in this suite. Never play `proof-I131` as a conformance case.

## Limits

- The compiler stops at the first error. Diagnostic wording and recovery differ from C#. File and line locations are available. Character ranges and editor source mapping are not implemented.
- The public interface covers compilation. C# parser tree access, compiler plugins, immediate command evaluation (`HandleInput` and `EvaluateExpression`) and the interactive player are outside this interface. `tools/lune/compile` writes JSON.
- The port bounds nested includes, delimiters, expressions and weave depth. The conformance tests cover the checked-in stories, with separate examples of rejected inputs. They do not establish parity for all malformed or deeply nested sources.
