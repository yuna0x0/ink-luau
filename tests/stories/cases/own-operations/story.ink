LIST Colour = red, (green), blue
VAR target = -> there
VAR anInt = 3
VAR asTarget = 5
VAR number = 0
VAR text = ""
VAR late = 0
Done.
-> END
== there
-> END
== function noReturn()
~ anInt = 3
=== function f0()
{RANDOM(6, 1)}
=== function f1()
{RANDOM(-2147483647, 2147483647)}
=== function f2()
{RANDOM(0, 2147483647)}
=== function f3()
{RANDOM("a", 1)}
=== function f4()
{RANDOM(1, "a")}
=== function f5()
{RANDOM(number + 1.5, 2)}
=== function f6()
~ SEED_RANDOM("x")
=== function f7()
~ SEED_RANDOM(number + 2.5)
=== function f8()
{Colour("a")}
=== function f9()
{Colour(1.0)}
=== function f10()
{LIST_RANGE(5, 1, 2)}
=== function f11()
{LIST_RANDOM(5)}
=== function f12()
{LIST_RANGE(Colour, "a", "b")}
=== function f13()
{target: yes}
=== function f14()
{not target}
=== function f15()
{target == target} {target != -> there}
=== function f16()
{"a" + Colour} {Colour + "a"} {"a" + target}
=== function f17()
{anInt + target}
=== function f18()
{number: yes|no} {text: yes|no} {Colour: yes|no}
=== function f19()
{1 && Colour} {Colour || 0} {() || ()} {1.5 || 0.0} {0.0 && 1}
=== function f20()
{late}
=== function f21()
{TURNS_SINCE(asTarget)}
=== function f22()
{READ_COUNT(asTarget)}
=== function f23()
{TURNS_SINCE(target)} {READ_COUNT(target)}
=== function f24()
{1 - "a"}
=== function f25()
{MIN(0.0, -0.0)} {MAX("a", 1)}
=== function f26()
{INT(1000000.0 * 1000000.0)} {INT(0.0 / 0.0)}
=== function f27()
{Colour > 3}
=== function f28()
{Colour + 1} {Colour - 1} {LIST_ALL(Colour) + 1}
=== function f29()
{LIST_VALUE(1)}
=== function f30()
{LIST_COUNT("a")}
=== function f31()
{LIST_INVERT("a")}
=== function f32()
{"abc" ? "b"} {"abc" !? "b"} {"" ? ""} {"a" == "A"}
=== function f33()
{noReturn()} {1 + noReturn()}
=== function f34()
~ temp y = noReturn()
=== function f35()
~ anInt = noReturn()
=== function f36()
{POW(0, 0)} {POW(-8, 0.5)} {POW(10, 40)}
=== function f37()
{"" + 1.0} {"" + 1.5} {"" + true} {"" + 1000000000.0}
