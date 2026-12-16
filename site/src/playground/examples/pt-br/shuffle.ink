// Texto que muda: uma sequência, um ciclo, texto aleatório e uma condição
VAR gold = 0

-> cave

=== cave ===
{Você entra na caverna.|Está escuro aqui.|Sua tocha está se apagando.}
{&Água goteja.|Algo se mexe.|Silêncio.}
~ temp found = RANDOM(1, 6)
~ gold += found
Você encontra {found} de ouro {found > 4: em um baú velho|no chão}. {~Que sorte!|Nada mal.|Ora, ora.}
+ {cave < 5} [Continuar procurando]
	-> cave
+ [Sair]
	Você vai embora com {gold} de ouro{gold > 15:, uma pequena fortuna}.
	-> END
