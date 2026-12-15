# Where Luau and C# differ

## From the source

- The runtime creates `System.Random` from a seed for `RANDOM`, list randomness and shuffles (`Story.cs` near lines 1506, 1628 and 2804), and for the initial story seed (`StoryState.cs` near line 483). Matching shuffles needs the same generator in Luau.
- `ContinueAsync` limits work by elapsed milliseconds.
- `SimpleJson.cs` reads and writes ints and floats as separate types, with culture-invariant formatting.

## Verified on 2026-12-16

- Number rules: `decisions/0004-numbers.md`. Checked against .NET 8 with about 100,000 samples.
- In Studio on macOS, both `buffer.readf32` and `buffer.writef32` flushed subnormals to signed zero. The largest subnormal (`007fffff`) became zero and the smallest normal (`00800000`) survived. Below 2^-126, `Numbers.toFloat` rounds in steps of 2^-149 with ties to even. The tests decode the reference bits independently.
- `HttpService:JSONDecode` is not used. `src/SimpleJson.luau` keeps `1` and `1.0` apart and keeps the order of keys.
- C# finds the index of an object with `IndexOf`, and diverts with the same target are equal. The path of a divert in a save is that of the first equal one. The port does the same.
- Assigning the same value to a variable still calls its observers, as in C#.
- An endless ink recursion ends the process of the C# runtime (`ink-proof` I131), so that story has a `skip` file.
