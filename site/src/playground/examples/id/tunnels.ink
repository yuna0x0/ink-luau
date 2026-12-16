// Tunnel (-> nama ->) kembali ke tempat ia dipanggil. Fungsi
// mengembalikan sebuah nilai.
VAR energy = 3

Kamu menyusuri jalan setapak ke atas gunung.
-> rest ->
Jalannya makin curam.
~ energy = lower(energy, 2)
-> rest ->
Kamu mencapai puncak dengan sisa energi {energy}.
-> END

=== rest ===
{energy >= 3: Kamu tidak perlu beristirahat. ->->}
Sebuah batu datar terhampar di bawah sinar matahari.
* [Duduk]
	~ energy++
	Badanmu terasa lebih segar.
* [Jalan terus]
- ->->

=== function lower(value, by) ===
{ value > by:
	~ return value - by
}
~ return 0
