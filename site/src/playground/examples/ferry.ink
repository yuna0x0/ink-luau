// A choice with * can be made once. A choice with + stays.
VAR coins = 5
VAR ticket = false

The last ferry of the day waits at the pier. # place: pier
-> pier

=== pier ===
* [Ask about the lighthouse]
	"Nobody has lit it in years," says the captain. # speaker: Captain
	-> pier
+ {not ticket} [Buy a ticket for 3 coins]
	~ coins -= 3
	~ ticket = true
	You have {coins} coins left.
	-> pier
+ {ticket} [Go aboard]
	"Welcome!" The rope splashes into the water. # speaker: Captain
	-> END
+ [Watch the sea]
	{The waves are calm.|A gull lands next to you.|It is getting dark.}
	-> pier
