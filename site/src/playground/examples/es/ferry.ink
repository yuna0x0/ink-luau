// Una opción con * solo se puede elegir una vez. Una opción con + permanece.
VAR coins = 5
VAR ticket = false

El último ferri del día espera en el muelle. # place: pier
-> pier

=== pier ===
* [Preguntar por el faro]
	«Hace años que nadie lo enciende», dice el capitán. # speaker: Capitán
	-> pier
+ {not ticket} [Comprar un pasaje por 3 monedas]
	~ coins -= 3
	~ ticket = true
	Te quedan {coins} monedas.
	-> pier
+ {ticket} [Subir a bordo]
	«¡Te damos la bienvenida!» La cuerda cae al agua con un chapoteo. # speaker: Capitán
	-> END
+ [Mirar el mar]
	{Las olas están en calma.|Una gaviota se posa a tu lado.|Está oscureciendo.}
	-> pier
