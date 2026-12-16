// Text that changes: a sequence, a cycle, a shuffle and a condition
VAR gold = 0

-> cave

=== cave ===
{You enter the cave.|It is dark here.|Your torch is getting weak.}
{&Water drips.|Something moves.|Silence.}
~ temp found = RANDOM(1, 6)
~ gold += found
You find {found} gold {found > 4: in an old chest|on the ground}. {~Lucky you!|Not bad.|Well, well.}
+ {cave < 5} [Look further]
	-> cave
+ [Leave]
	You leave with {gold} gold{gold > 15:, a small fortune}.
	-> END
