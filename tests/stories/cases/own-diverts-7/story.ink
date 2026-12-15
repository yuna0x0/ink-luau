VAR target = -> there
VAR count = 0
-> menu
== menu
+ [Variable] -> target
+ [Number] 
  ~ target = 0
  -> target
+ [Text]
  ~ target = "text"
  -> target
+ [Return]
  ->->
+ [Unfinished tunnel]
  -> unfinished ->
+ [Override]
  -> override ->
+ [Parameter] -> with(-> there)
+ [Condition] {target: yes}
== there
There {count}.
~ count++
{count < 3: -> menu}
-> END
== with(-> x)
With.
-> x
== unfinished
No return.
== override
Over.
->-> there
