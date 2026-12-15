VAR trust = 1.5
VAR target = -> second
LIST Mood = calm, (wary)
Start # top
-> tunnel("first", 2) ->
-> hub
== hub
{&A|B|C} at the hub. {hub} visits, {TURNS_SINCE(-> second)} turns since.
<- talk("Ann", trust)
<- talk("Bob", 3)
+ [Go on{hub > 1: again} # tag on choice] -> target
* -> END
== talk(name, t)
~ temp local = t * 2
* Ask {name} about {local} # ask # {name}
  {name} says {local}. <>
  ~ trust += 0.25
  And smiles.
  ** {trust > 1.6} "Really?"
     ~ Mood += calm
  ** [Nod]
     Nod{Mood ? calm: calmly}.
  -- -> hub
== second
Second. {trust} {Mood}
-> tunnel("again", 1) -> other
== other
~ target = -> last
-> hub
== last
Last.
+ [Back] -> hub
+ [End] -> END
== tunnel(text, depth)
In {text} {depth}
{depth > 0: -> tunnel(text, depth - 1) ->}
Out {depth}
->->
