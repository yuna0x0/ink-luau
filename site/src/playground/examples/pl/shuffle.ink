// Tekst, który się zmienia: sekwencja, cykl, losowanie i warunek
VAR gold = 0

-> cave

=== cave ===
{Wchodzisz do jaskini.|Jest tu ciemno.|Twoja pochodnia przygasa.}
{&Kapie woda.|Coś się porusza.|Cisza.}
~ temp found = RANDOM(1, 6)
~ gold += found
{found > 4: W starej skrzyni|Na ziemi} znajdujesz złoto: {found}. {~Masz szczęście!|Nieźle.|No proszę.}
+ {cave < 5} [Szukaj dalej]
	-> cave
+ [Wyjdź]
	Wychodzisz. Zebrane złoto: {gold}{gold > 15:, mała fortuna}.
	-> END
