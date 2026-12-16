// Uma escolha com * só pode ser feita uma vez. Uma escolha com + permanece.
VAR coins = 5
VAR ticket = false

A última balsa do dia espera no píer. # place: pier
-> pier

=== pier ===
* [Perguntar sobre o farol]
	“Faz anos que ninguém o acende”, diz o capitão. # speaker: Capitão
	-> pier
+ {not ticket} [Comprar uma passagem por 3 moedas]
	~ coins -= 3
	~ ticket = true
	Você ainda tem {coins} moedas.
	-> pier
+ {ticket} [Subir a bordo]
	“Boas-vindas!” A corda cai na água, espalhando respingos. # speaker: Capitão
	-> END
+ [Olhar o mar]
	{As ondas estão calmas.|Uma gaivota pousa ao seu lado.|Está escurecendo.}
	-> pier
