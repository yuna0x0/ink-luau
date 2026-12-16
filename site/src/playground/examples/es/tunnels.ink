// Un tunnel (-> name ->) vuelve al lugar desde el que se llamó. Una función
// devuelve un valor.
VAR energy = 3

Sigues el sendero que sube por la montaña.
-> rest ->
El sendero se hace más empinado.
~ energy = lower(energy, 2)
-> rest ->
Llegas a la cima con {energy} de energía.
-> END

=== rest ===
{energy >= 3: No necesitas descansar. ->->}
Hay una roca plana al sol.
* [Sentarse]
	~ energy++
	Eso ayudó.
* [Seguir]
- ->->

=== function lower(value, by) ===
{ value > by:
	~ return value - by
}
~ return 0
