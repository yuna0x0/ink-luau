// Ein Tunnel (-> name ->) kehrt dorthin zurück, wo er aufgerufen wurde. Eine
// Funktion gibt einen Wert zurück.
VAR energy = 3

Du folgst dem Pfad den Berg hinauf.
-> rest ->
Der Pfad wird steiler.
~ energy = lower(energy, 2)
-> rest ->
Du erreichst den Gipfel mit {energy} Energie.
-> END

=== rest ===
{energy >= 3: Du brauchst keine Pause. ->->}
Ein flacher Felsen liegt in der Sonne.
* [Hinsetzen]
	~ energy++
	Das hat geholfen.
* [Weitergehen]
- ->->

=== function lower(value, by) ===
{ value > by:
	~ return value - by
}
~ return 0
