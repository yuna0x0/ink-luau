// A tunnel (-> name ->) comes back to where it was called. A function
// returns a value.
VAR energy = 3

You follow the path up the mountain.
-> rest ->
The path gets steeper.
~ energy = lower(energy, 2)
-> rest ->
You reach the top with {energy} energy.
-> END

=== rest ===
{energy >= 3: You do not need a rest. ->->}
A flat rock lies in the sun.
* [Sit down]
	~ energy++
	That helped.
* [Go on]
- ->->

=== function lower(value, by) ===
{ value > by:
	~ return value - by
}
~ return 0
