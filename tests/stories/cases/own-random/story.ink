VAR seedless = 0
-> loop
== loop
{RANDOM(1, 6)} {RANDOM(-10, 10)} {RANDOM(0, 1000000)} {RANDOM(3, 3)}
{~one|two|three|four} {&a|b|c} {!x|y} {stop|going|on}
{shuffle once:
- p
- q
- r
}
{shuffle stopping:
- first
- second
- last
}
{TURNS()} {CHOICE_COUNT()} {TURNS_SINCE(-> loop)} {loop}
{loop == 4: 
~ SEED_RANDOM(99)
}
+ {loop < 12} [again] -> loop
+ {loop >= 12} [stop] -> END
