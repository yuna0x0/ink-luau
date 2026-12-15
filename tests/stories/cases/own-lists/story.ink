LIST Kettle = cold, (boiling) = 5, recently = 3
LIST Days = (mon), tue = 2, (wed), thu, fri
LIST Other = cold_tea = 2, wednesday, (Z), a
VAR everything = ()
VAR empty = ()
~ everything = LIST_ALL(Kettle) + LIST_ALL(Days) + LIST_ALL(Other)
{everything}
{Kettle + Days + Other}
{LIST_COUNT(everything)} {LIST_VALUE(boiling)} {LIST_MIN(everything)} {LIST_MAX(everything)}
{LIST_INVERT(Days)} {LIST_INVERT(empty)} {LIST_ALL(Days)}
{LIST_RANGE(everything, 2, 4)} {LIST_RANGE(Days, tue, wed)} {LIST_RANGE(LIST_ALL(Days), tue, fri)}
{Days ? mon} {Days ? (mon, wed)} {Days !? tue} {Days ^ (mon, tue)} {Days == (wed, mon)} {Days != ()}
{Days > mon} {Days >= mon} {Days < fri} {Days <= tue} {(mon, tue) < (wed, thu)}
~ Days++
{Days}
~ Days -= thu
{Days} {Days(2)} {Days(9)}.
~ Days = LIST_ALL(Days)
{LIST_RANDOM(Days)} {LIST_RANDOM(Days)} {LIST_RANDOM(())}
~ everything -= (cold, mon, Z)
{everything}
{not empty: empty is false} {Days: days is true}
-> END
