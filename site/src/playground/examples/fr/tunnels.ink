// Un tunnel (-> nom ->) revient à l’endroit où il a été appelé. Une fonction
// renvoie une valeur.
VAR energy = 3

Vous suivez le sentier qui monte dans la montagne.
-> rest ->
La pente devient plus raide.
~ energy = lower(energy, 2)
-> rest ->
Vous atteignez le sommet. Énergie restante : {energy}.
-> END

=== rest ===
{energy >= 3: Vous n’avez pas besoin de vous reposer. ->->}
Il y a un rocher plat au soleil.
* [S’asseoir]
	~ energy++
	Cela vous a fait du bien.
* [Continuer]
- ->->

=== function lower(value, by) ===
{ value > by:
	~ return value - by
}
~ return 0
