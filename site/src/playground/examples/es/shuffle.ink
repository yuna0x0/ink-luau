// Texto que cambia: una secuencia, un ciclo, texto al azar y una condición
VAR gold = 0

-> cave

=== cave ===
{Entras en la cueva.|Aquí está oscuro.|Tu antorcha se está apagando.}
{&Gotea agua.|Algo se mueve.|Silencio.}
~ temp found = RANDOM(1, 6)
~ gold += found
Encuentras {found} de oro {found > 4: en un cofre viejo|en el suelo}. {~¡Qué suerte!|Nada mal.|Vaya, vaya.}
+ {cave < 5} [Seguir buscando]
	-> cave
+ [Salir]
	Te vas con {gold} de oro{gold > 15:, una pequeña fortuna}.
	-> END
