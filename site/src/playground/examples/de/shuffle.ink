// Text, der sich ändert: eine Folge, ein Zyklus, eine zufällige Auswahl und eine Bedingung
VAR gold = 0

-> cave

=== cave ===
{Du betrittst die Höhle.|Hier ist es dunkel.|Deine Fackel wird schwächer.}
{&Wasser tropft.|Etwas bewegt sich.|Stille.}
~ temp found = RANDOM(1, 6)
~ gold += found
Du findest {found} Gold {found > 4: in einer alten Truhe|auf dem Boden}. {~Glück gehabt!|Nicht schlecht.|Sieh mal an.}
+ {cave < 5} [Weitersuchen]
	-> cave
+ [Hinausgehen]
	Du verlässt die Höhle mit {gold} Gold{gold > 15:, einem kleinen Vermögen}.
	-> END
