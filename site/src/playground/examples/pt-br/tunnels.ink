// Um tunnel (-> name ->) volta ao lugar de onde foi chamado. Uma função
// retorna um valor.
VAR energy = 3

Você segue a trilha que sobe a montanha.
-> rest ->
A trilha fica mais íngreme.
~ energy = lower(energy, 2)
-> rest ->
Você chega ao topo com {energy} de energia.
-> END

=== rest ===
{energy >= 3: Você não precisa descansar. ->->}
Há uma pedra plana ao sol.
* [Sentar]
	~ energy++
	Isso ajudou.
* [Seguir em frente]
- ->->

=== function lower(value, by) ===
{ value > by:
	~ return value - by
}
~ return 0
