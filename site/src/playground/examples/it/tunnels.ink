// Un tunnel (-> nome ->) torna al punto in cui è stato chiamato. Una funzione
// restituisce un valore.
VAR energy = 3

Segui il sentiero che sale sulla montagna.
-> rest ->
Il sentiero si fa più ripido.
~ energy = lower(energy, 2)
-> rest ->
Raggiungi la cima. Energia rimasta: {energy}.
-> END

=== rest ===
{energy >= 3: Non hai bisogno di riposare. ->->}
C'è una roccia piatta al sole.
* [Siediti]
	~ energy++
	Ti ha fatto bene.
* [Prosegui]
- ->->

=== function lower(value, by) ===
{ value > by:
	~ return value - by
}
~ return 0
