// Tunnel (-> name ->) wraca do miejsca, z którego został wywołany. Funkcja
// zwraca wartość.
VAR energy = 3

Idziesz ścieżką pod górę.
-> rest ->
Ścieżka robi się bardziej stroma.
~ energy = lower(energy, 2)
-> rest ->
Docierasz na szczyt. Pozostała energia: {energy}.
-> END

=== rest ===
{energy >= 3: Nie potrzebujesz odpoczynku. ->->}
W słońcu leży płaska skała.
* [Usiądź]
	~ energy++
	To pomogło.
* [Idź dalej]
- ->->

=== function lower(value, by) ===
{ value > by:
	~ return value - by
}
~ return 0
