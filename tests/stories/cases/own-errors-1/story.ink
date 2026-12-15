-> start
== start
Before.
* [Missing target] {VAR_(-> nowhere_to_go)} -> DONE
* [Void] {nothing()} {nothing() + 1}
  after -> start
* [Run out]
  No ending
* [Division] {1 / zero()} never
* [Text number] {INT("abc")} -> DONE
== function zero()
~ return 0
== function nothing()
~ temp a = 1
== function VAR_(x)
~ return x
== nowhere_to_go
Never.
-> END
