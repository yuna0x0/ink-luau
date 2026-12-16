// The story of the example place. The functions below belong to the game: the
// coins of the player, and the items in the backpack. The ones at the end are
// used where the game is missing, such as in the preview of the Studio plugin.
EXTERNAL coins()
EXTERNAL pay(amount)
EXTERNAL has(item)
EXTERNAL give(item)
EXTERNAL take(item)

VAR trips = 0
VAR preview_ticket = false

=== captain ===
{trips > 0:
	Back again! # speaker: Captain # loc: captain.again # anim: wave
- else:
	Ahoy! The ferry leaves soon. # speaker: Captain # loc: captain.hello # anim: wave
}
-> questions

= questions
* [Where does the ferry go? # loc: captain.ask_where]
	Across the bay, to the old lighthouse. # speaker: Captain # loc: captain.where # anim: point
	-> questions
+ {has("Ticket")} [Here is my ticket. # loc: captain.ask_board]
	~ take("Ticket")
	~ trips += 1
	Welcome aboard! This is trip number {trips}. # speaker: Captain # loc: captain.aboard # arg trips: {trips} # anim: cheer
+ {not has("Ticket")} [May I come aboard? # loc: captain.ask_free]
	Only with a ticket. The clerk sells them. # speaker: Captain # loc: captain.no_ticket
+ [Goodbye. # loc: captain.ask_bye]
	Fair winds! # speaker: Captain # loc: captain.bye
- -> END

=== clerk ===
{has("Ticket"):
	You have a ticket. The captain is waiting. # speaker: Clerk # loc: clerk.has_ticket
	-> END
}
~ temp purse = coins()
A ticket is 3 coins. You have {purse}. # speaker: Clerk # loc: clerk.offer # arg purse: {purse}
+ [Buy a ticket. # loc: clerk.ask_buy]
	{pay(3):
		~ give("Ticket")
		Here you are. Show it to the captain. # speaker: Clerk # loc: clerk.sold # anim: wave
	- else:
		That is not enough, sorry. # speaker: Clerk # loc: clerk.poor
	}
+ [Not now. # loc: clerk.ask_no]
	The ferry will not wait forever. # speaker: Clerk # loc: clerk.no
- -> END

=== function coins()
~ return 10

=== function pay(amount)
~ return true

=== function has(item)
~ return preview_ticket

=== function give(item)
~ preview_ticket = true

=== function take(item)
~ preview_ticket = false
