// Wybór z * jest dostępny tylko raz. Wybór z + pozostaje.
VAR coins = 5
VAR ticket = false

Ostatni tego dnia prom czeka przy pomoście. # place: pier
-> pier

=== pier ===
* [Zapytaj o latarnię morską]
	„Od lat nikt jej nie zapalał”, mówi kapitan. # speaker: Kapitan
	-> pier
+ {not ticket} [Kup bilet za 3 monety]
	~ coins -= 3
	~ ticket = true
	Pozostałe monety: {coins}.
	-> pier
+ {ticket} [Wejdź na pokład]
	„Witaj!” Lina z pluskiem wpada do wody. # speaker: Kapitan
	-> END
+ [Popatrz na morze]
	{Fale są spokojne.|Obok ciebie ląduje mewa.|Robi się ciemno.}
	-> pier
