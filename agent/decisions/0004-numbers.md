# 0004: Numbers follow .NET 8

Date: 2026-12-16. For the owner's review.

- Integers wrap at 32 bits and floats are rounded to 32 bits. Each ink value carries its type.
- Floats are printed as .NET 8 does with the invariant culture: shortest round-trip text, `1E+09`, `Infinity`. Unity's Mono prints 7 digits, and C# uses the culture of the machine when it prints; neither is copied.
- `RANDOM`, shuffles and `LIST_RANDOM` use a port of .NET's seeded generator, so results and saves match.
- A whole Luau number from the game becomes an integer and others a float. `ink.int` and `ink.float` force a type. A whole number assigned to a variable that holds a float stays a float.
