LIST Colour = red, (green), blue = 5, shared = 7
LIST Size = (small), medium, large = 10, shared
VAR colours = (red, blue)
VAR sizes = (medium)
VAR mixed = (green, large, blue)
VAR anInt = 7
VAR aFloat = 2.25
VAR aString = "text"
VAR aBool = true
Done.
-> END
== there
-> END
=== function f0()
{((LIST_ALL(red) + (small, large)) !? not 65536)}
=== function f1()
{("a" ? "true")}
=== function f2()
{not 3}
=== function f3()
{(((1000000.0 * 12345.0) + 1234567.0) + (10 * 0))}
=== function f4()
{POW(0.1, 0.5)}
=== function f5()
{Colour(1)}
=== function f6()
{RANDOM(-5, 6)}
=== function f7()
{((0.5 - 3) || ("1" < "2.5"))}
=== function f8()
{CEILING((3 + 65536))}
=== function f9()
{(((0.5 % 2147483647) % (16777217.0 + 16777217.0)) % (((1000000.0 * 12345.0) - (1000000.0 * 12345.0)) - (0.00001 / 1.0)))}
=== function f10()
{LIST_INVERT(LIST_ALL(red))}
=== function f11()
{((((1000000.0 * 12345.0) % 1234567.0) / MAX(1234567.0, 2)) - (INT(-2.5) + FLOOR(-2.5)))}
=== function f12()
{((3 + 3) * Colour(5))}
=== function f13()
{(((3 % anInt) / (65536 / -2147483647)) < ((0 == aBool) + LIST_COUNT(())))}
=== function f14()
{(mixed - 2)}
=== function f15()
{((-7 * 0.1) + (0.00001 * 0.0001))}
=== function f16()
{RANDOM(1, 100)}
=== function f17()
{not -0.3}
=== function f18()
{(3 % aFloat)}
=== function f19()
{(LIST_RANDOM(blue) && ((small, large) - mixed))}
=== function f20()
{(blue == -2147483647)}
=== function f21()
{(LIST_ALL(red) - 1)}
=== function f22()
{((Size.small + 2) + 3)}
=== function f23()
{((1000000 + 100000.0) == ("true" != ""))}
=== function f24()
{LIST_ALL((red, small))}
=== function f25()
{("hello world" ? "a")}
=== function f26()
{LIST_VALUE(LIST_RANDOM(LIST_RANGE((red, small), 1, 2)))}
=== function f27()
{(LIST_RANGE((red, small), 1, 3) ^ LIST_ALL((red, small)))}
=== function f28()
{0}
=== function f29()
{(((red, green) + mixed) - (() + (red, green)))}
=== function f30()
{("hello world" == "B")}
=== function f31()
{((blue + sizes) <= (-7 - 2147483647))}
=== function f32()
{LIST_RANDOM(LIST_MIN(LIST_ALL(red)))}
=== function f33()
{((LIST_MAX(red) + 2) >= ((0.1 % -1) / (0.1 / 3)))}
=== function f34()
{("1" !? "2.5")}
=== function f35()
{POW(((10 - -2.5) % (0.5 * 1.0)), 0.5)}
=== function f36()
{(1 || 1000000)}
=== function f37()
{((blue - red) && (colours ^ (red, green)))}
=== function f38()
{LIST_RANDOM(mixed)}
=== function f39()
{(MIN(0.1, (1000000.0 * 12345.0)) < (10 + ()))}
=== function f40()
{((red, green) <= "")}
=== function f41()
{INT((LIST_INVERT((small, large)) ^ LIST_INVERT(colours)))}
=== function f42()
{((-7 == colours) > (65536 / 255))}
=== function f43()
{LIST_RANGE((red, small), 1, 2)}
=== function f44()
{((2 % 2147483647) * (0.00001 / -7))}
=== function f45()
{INT((10 / 10))}
=== function f46()
{(0 !? -2.5)}
=== function f47()
{(2 && false)}
=== function f48()
{(-1 + 0)}
=== function f49()
{("2.5" ? "B")}
=== function f50()
{(() ^ (red, green))}
=== function f51()
{not Size.small}
=== function f52()
{(3.14159 + -0.3)}
=== function f53()
{((0.5 || 65536) >= ("2.5" - true))}
=== function f54()
{FLOOR(((-7 * anInt) % (-1 / 1.0)))}
=== function f55()
{((0.0001 - -1) || FLOAT(-0.3))}
=== function f56()
{(-2147483647 + -2.5)}
=== function f57()
{LIST_RANDOM(LIST_RANDOM((small, large)))}
=== function f58()
{RANDOM(0, 1)}
=== function f59()
{("hello world" ? "")}
=== function f60()
{(not -1 >= (255 * -0.3))}
=== function f61()
{CEILING(((1 % 1234567.0) + (-1 * 100000.0)))}
=== function f62()
{(mixed + LIST_ALL(red))}
=== function f63()
{INT((0.5 % -0.3))}
=== function f64()
{POW(-aFloat, 2)}
=== function f65()
{(0 / 10)}
=== function f66()
{(-2147483647 * anInt)}
=== function f67()
{("a" > "a")}
=== function f68()
{((aFloat || blue) / INT("hello world"))}
=== function f69()
{((0.1 % 0.1) % POW(65536, 2))}
=== function f70()
{MIN(-2147483647, anInt)}
=== function f71()
{((2147483647 % 0) * (16777217.0 + 2))}
=== function f72()
{(LIST_MIN(LIST_MIN(colours)) < (INT(0.5) && MIN(-7, -1)))}
=== function f73()
{LIST_MIN(red)}
=== function f74()
{0}
=== function f75()
{(LIST_RANGE((Size.small - LIST_ALL(red)), colours, blue) + 1)}
=== function f76()
{MIN(MIN(CEILING(aFloat), (0 + 0.0001)), (MIN(1.0, anInt) % (-7 * 100000.0)))}
=== function f77()
{("2.5" !? "true")}
=== function f78()
{0}
=== function f79()
{0}
=== function f80()
{0}
=== function f81()
{MIN((65536 && aString), RANDOM(-5, 1))}
=== function f82()
{RANDOM(0, 6)}
=== function f83()
{("2.5" >= "")}
=== function f84()
{(mixed || sizes)}
=== function f85()
{(LIST_RANDOM(red) + LIST_MIN((red, green)))}
=== function f86()
{RANDOM(-5, 100)}
=== function f87()
{LIST_RANGE(((blue + 3) - 2), 1, 2)}
=== function f88()
{("a" !? "a")}
=== function f89()
{Colour(5)}
=== function f90()
{(() ^ aBool)}
=== function f91()
{(("hello world" <= "B") < Colour(1))}
=== function f92()
{0}
=== function f93()
{((blue + (small, large)) >= (sizes + (small, large)))}
=== function f94()
{(MIN((0.5 * 10), MAX(0.0, 255)) == ((1234567.0 % -2147483647) + (0.0001 - 1.0)))}
=== function f95()
{((() ^ colours) - (-2.5 * 100000.0))}
=== function f96()
{(POW(0.00001, 0.5) || (3 % 3))}
=== function f97()
{(LIST_RANGE((red, green), 2, 2) - LIST_MAX(colours))}
=== function f98()
{("true" || "1")}
=== function f99()
{LIST_MIN(mixed)}
=== function f100()
{INT(((-7 * 16777217.0) % (0.1 % 0.0001)))}
=== function f101()
{FLOOR((-2147483647 + -2147483647))}
=== function f102()
{CEILING(INT(aFloat))}
=== function f103()
{LIST_MIN(LIST_ALL(red))}
=== function f104()
{((1234567.0 % -7) % (aFloat * 65536))}
=== function f105()
{LIST_MIN(LIST_RANGE((() - (small, large)), 2, 2))}
=== function f106()
{("a" < "2.5")}
=== function f107()
{LIST_COUNT(LIST_RANDOM((blue ^ red)))}
=== function f108()
{LIST_MAX((colours - 2))}
=== function f109()
{0}
=== function f110()
{((1234567.0 / 16777217.0) / INT(0.0001))}
=== function f111()
{(FLOOR(0.1) - (0.0 + aFloat))}
=== function f112()
{0}
=== function f113()
{(255 >= 1.0)}
=== function f114()
{((1000000.0 * 12345.0) && 3.14159)}
=== function f115()
{(LIST_ALL(red) ^ (small, large))}
=== function f116()
{(1234567.0 >= -2.5)}
=== function f117()
{(((red, green) + 2) - 2)}
=== function f118()
{(((blue - 1) + 3) ^ (((red, green) ^ mixed) + (colours ^ LIST_ALL(red))))}
=== function f119()
{(false == -2147483647)}
=== function f120()
{((red - -7) % (LIST_ALL(red) + (small, large)))}
=== function f121()
{not MAX(FLOOR(10), ((1000000.0 * 12345.0) * aFloat))}
=== function f122()
{LIST_RANGE(LIST_ALL(blue), (red, green), 3)}
=== function f123()
{((-2147483647 - 65536) / (255 % (1000000.0 * 12345.0)))}
=== function f124()
{LIST_COUNT(((red, green) - 2))}
=== function f125()
{(LIST_ALL((red, green)) - (blue - 3))}
=== function f126()
{(-aFloat - FLOAT(2147483647))}
=== function f127()
{(0.0001 * aFloat)}
=== function f128()
{(((1234567.0 % 0.5) % ((1000000.0 * 12345.0) + -2.5)) * (MAX(-0.3, 16777217.0) * (100000.0 - 100000.0)))}
=== function f129()
{0}
=== function f130()
{(10 && colours)}
=== function f131()
{not -1}
=== function f132()
{((blue ^ ()) <= (1000000 || sizes))}
=== function f133()
{((colours - Size.small) >= (1000000 <= 1000000))}
=== function f134()
{MIN(MAX(1, 3.14159), (255 / 1234567.0))}
=== function f135()
{(colours == 16777217.0)}
=== function f136()
{LIST_RANGE(mixed, 1, 2)}
=== function f137()
{LIST_COUNT(((red, small) + ()))}
=== function f138()
{(LIST_MIN((small, large)) > LIST_MAX((small, large)))}
=== function f139()
{LIST_INVERT((Size.small ^ (red, small)))}
=== function f140()
{CEILING(0.00001)}
=== function f141()
{not ("1" - "1")}
=== function f142()
{((0.1 % 16777217.0) < LIST_RANDOM(sizes))}
=== function f143()
{0}
=== function f144()
{-anInt}
=== function f145()
{FLOAT((16777217.0 % 0.00001))}
=== function f146()
{(0.0001 < mixed)}
=== function f147()
{0}
=== function f148()
{LIST_VALUE(red)}
=== function f149()
{(255 || -2147483647)}
=== function f150()
{((aFloat + (1000000.0 * 12345.0)) + (255 / 1))}
=== function f151()
{((blue - mixed) ^ (colours - mixed))}
=== function f152()
{((Size.small - (red, green)) + LIST_MIN((red, green)))}
=== function f153()
{(LIST_RANGE(blue, 2, 3) - CEILING(0.00001))}
=== function f154()
{(-1 / (1000000.0 * 12345.0))}
=== function f155()
{MIN(((1.0 - 100000.0) - (0.1 % 2)), ((0.0001 + 0.00001) * MIN(0.0001, 2147483647)))}
=== function f156()
{(LIST_ALL(red) < (small, large))}
=== function f157()
{LIST_COUNT((LIST_MAX(blue) ^ LIST_INVERT(colours)))}
=== function f158()
{((1 * 1.0) / (-2147483647 ? 0.0001))}
=== function f159()
{(LIST_RANDOM(()) >= LIST_MIN(()))}
=== function f160()
{Colour(2)}
=== function f161()
{0}
=== function f162()
{(2 >= true)}
=== function f163()
{(colours + LIST_ALL(red))}
=== function f164()
{(0 % 65536)}
=== function f165()
{((LIST_ALL(red) ^ sizes) || ((small, large) + ()))}
=== function f166()
{(POW(1.0, 2) + (-2147483647 / -2.5))}
=== function f167()
{0}
=== function f168()
{LIST_RANGE((() - (red, green)), 1, 3)}
=== function f169()
{(Size.small - Size.small)}
=== function f170()
{(10 * -2147483647)}
=== function f171()
{LIST_ALL((small, large))}
=== function f172()
{(((100000.0 / 65536) - (1.0 * 0)) * (FLOOR((1000000.0 * 12345.0)) % (3 + 3)))}
=== function f173()
{LIST_MAX(blue)}
=== function f174()
{("1" < 255)}
=== function f175()
{(MAX(1, 1.0) * (-2147483647 / 0.0))}
=== function f176()
{(-2147483647 + -2.5)}
=== function f177()
{(blue ^ (red, small))}
=== function f178()
{((Size.small - ()) + 3)}
=== function f179()
{(((small, large) < (red, small)) < (3 != 2))}
=== function f180()
{MIN(2, -7)}
=== function f181()
{0}
=== function f182()
{not colours}
=== function f183()
{(LIST_RANGE(red, (red, green), 3) - 2)}
=== function f184()
{0}
=== function f185()
{((100000.0 / (1000000.0 * 12345.0)) - (-1 % 3))}
=== function f186()
{((1000000.0 * 12345.0) % 1.0)}
=== function f187()
{0}
=== function f188()
{Colour(2)}
=== function f189()
{((LIST_COUNT(red) < (0.5 * 0.00001)) ? (LIST_MAX(mixed) - (LIST_ALL(red) - blue)))}
=== function f190()
{(0.0 + -2.5)}
=== function f191()
{RANDOM(1, 1)}
=== function f192()
{((blue - mixed) == (1000000 + 65536))}
=== function f193()
{INT(FLOAT(anInt))}
=== function f194()
{(0.1 + 2147483647)}
=== function f195()
{(POW(0.0001, -1) >= FLOOR(2147483647))}
=== function f196()
{(-1 % 1.0)}
=== function f197()
{(0.0001 - 255)}
=== function f198()
{((1000000 + 0.1) / (16777217.0 - 65536))}
=== function f199()
{(sizes + (small, large))}
=== function f200()
{(-2.5 != 1)}
=== function f201()
{((INT(10) + -aFloat) - ((aFloat + 65536) % (0.5 % (1000000.0 * 12345.0))))}
=== function f202()
{LIST_ALL(sizes)}
=== function f203()
{(255 + 0.5)}
=== function f204()
{(0.0001 - 255)}
=== function f205()
{FLOAT(MIN(-1, 3.14159))}
=== function f206()
{(RANDOM(0, 6) <= (MIN(-7, aFloat) - (-2147483647 + 3.14159)))}
=== function f207()
{0}
=== function f208()
{-anInt}
=== function f209()
{(LIST_INVERT(LIST_MAX((red, green))) <= (FLOAT(100000.0) + (colours + (small, large))))}
=== function f210()
{((255 / -2147483647) % MIN(anInt, 2))}
=== function f211()
{((red, green) - (red, green))}
=== function f212()
{("1" ? "2.5")}
=== function f213()
{0}
=== function f214()
{LIST_RANGE(Size.small, 1, 2)}
=== function f215()
{0}
=== function f216()
{0}
=== function f217()
{LIST_RANGE((colours - 3), blue, mixed)}
=== function f218()
{(false * 16777217.0)}
=== function f219()
{("" >= "")}
=== function f220()
{((1234567.0 * 3) || (2 - (1000000.0 * 12345.0)))}
=== function f221()
{("2.5" > "hello world")}
=== function f222()
{(LIST_RANGE(((red, small) ^ red), 1, 3) || POW((255 / 1234567.0), -1))}
=== function f223()
{((100000.0 / 1234567.0) || (0.5 - 0.5))}
=== function f224()
{(((mixed + 3) ^ ((red, small) - (red, small))) ? (((small, large) + Size.small) || not -7))}
=== function f225()
{LIST_RANDOM(colours)}
=== function f226()
{RANDOM(1, 6)}
=== function f227()
{(((0.00001 + anInt) - -anInt) + CEILING((1 * 0)))}
=== function f228()
{LIST_COUNT((colours + 2))}
=== function f229()
{RANDOM(0, 6)}
=== function f230()
{(sizes + colours)}
=== function f231()
{not (LIST_ALL(red) - 1)}
=== function f232()
{RANDOM(-5, 1)}
=== function f233()
{LIST_RANGE((red, small), 2, Size.small)}
=== function f234()
{(2 || 1)}
=== function f235()
{INT((MIN(1, 65536) % -anInt))}
=== function f236()
{(-aFloat % ("B" || "1"))}
=== function f237()
{((65536 + 2) ^ RANDOM(-5, 100))}
=== function f238()
{(1 * (red, small))}
=== function f239()
{(POW(65536, 3) || (-0.3 * -2147483647))}
=== function f240()
{(POW((-2147483647 - (1000000.0 * 12345.0)), 0.5) <= (LIST_VALUE(red) % (LIST_ALL(red) + 2)))}
=== function f241()
{(1 / 100000.0)}
=== function f242()
{INT(LIST_ALL((Size.small - mixed)))}
=== function f243()
{0}
=== function f244()
{(LIST_MAX(colours) - 2)}
=== function f245()
{(((1.0 + 100000.0) % (10 * 2147483647)) + CEILING((0.5 + 100000.0)))}
=== function f246()
{not ((red, small) ^ (small, large))}
=== function f247()
{(((aFloat / 0.0001) - (0.5 * 3)) * CEILING(POW(1000000, 3)))}
=== function f248()
{(red > (red, small))}
=== function f249()
{(("hello world" !? "") - (sizes - 2))}
=== function f250()
{(1.0 - "2.5")}
=== function f251()
{(LIST_RANGE(Size.small, 1, 2) < (0.5 * 1))}
=== function f252()
{(blue + 2)}
=== function f253()
{((red, small) / 1)}
=== function f254()
{0}
=== function f255()
{Colour(2)}
=== function f256()
{(0.0001 - -2147483647)}
=== function f257()
{("hello world" == "a")}
=== function f258()
{((-7 - -1) % (65536 * 100000.0))}
=== function f259()
{LIST_RANDOM(LIST_RANGE(sizes, mixed, 2))}
=== function f260()
{(LIST_RANGE((red, green), (), 3) + 2)}
=== function f261()
{LIST_RANGE(LIST_ALL(red), colours, 2)}
=== function f262()
{0}
=== function f263()
{(0.0001 - 0.5)}
=== function f264()
{LIST_MIN(LIST_RANDOM(sizes))}
=== function f265()
{0}
=== function f266()
{((MIN(colours, 0.5) > INT(-7)) * FLOOR((-2.5 / 1)))}
=== function f267()
{LIST_RANDOM(Size.small)}
=== function f268()
{LIST_MIN((sizes ^ (red, small)))}
=== function f269()
{(blue <= (red, green))}
=== function f270()
{((-2.5 * -0.3) + MIN(65536, 0.0))}
=== function f271()
{LIST_MAX(red)}
=== function f272()
{(3 % -2.5)}
=== function f273()
{((65536 - 255) % (16777217.0 * anInt))}
=== function f274()
{0}
=== function f275()
{(255 * -7)}
=== function f276()
{not true}
=== function f277()
{((-7 + 100000.0) * MIN(anInt, "B"))}
=== function f278()
{(mixed + 2)}
=== function f279()
{not (3 * 1)}
=== function f280()
{((small, large) !? red)}
=== function f281()
{(sizes ^ (red, green))}
=== function f282()
{(0.00001 % 0)}
=== function f283()
{-aFloat}
=== function f284()
{((blue ^ (red, small)) != LIST_INVERT(colours))}
=== function f285()
{Colour(9)}
=== function f286()
{((3 - (1000000.0 * 12345.0)) / POW(65536, -1))}
=== function f287()
{MIN(FLOAT(2), (0.5 % 0.00001))}
=== function f288()
{((1234567.0 - 16777217.0) - LIST_RANDOM(colours))}
=== function f289()
{((colours ^ mixed) ^ (() - 3))}
=== function f290()
{(-7 && 1)}
=== function f291()
{(2147483647 * 0.00001)}
=== function f292()
{MIN(-2147483647, 3.14159)}
=== function f293()
{POW(0.0, 2)}
=== function f294()
{(colours + 2)}
=== function f295()
{(2 * 0.0001)}
=== function f296()
{(0.1 * -1)}
=== function f297()
{(LIST_ALL(((shared, Size.shared) + Size.small)) || LIST_MAX((colours + 2)))}
=== function f298()
{(((3 - 2147483647) % -aFloat) <= ((mixed + 2) + (Size.small ^ (red, green))))}
=== function f299()
{((0 - 10) * (0.0 / 100000.0))}
=== function f300()
{((2 % blue) ^ (255 > 100000.0))}
=== function f301()
{((colours + 1) + 3)}
=== function f302()
{((anInt % 1) != (255 < sizes))}
=== function f303()
{((small, large) - Size.small)}
=== function f304()
{POW(0.1, 2)}
=== function f305()
{not (LIST_MIN(LIST_ALL(red)) != (LIST_ALL(red) + mixed))}
=== function f306()
{RANDOM(-5, 1)}
=== function f307()
{(((10 * aFloat) - POW(1.0, -1)) % (FLOAT(0) + (65536 + 0.0001)))}
=== function f308()
{(LIST_MAX(red) + (red - ()))}
=== function f309()
{RANDOM(-5, 1)}
=== function f310()
{((0.0001 % 0.5) - (2 - -7))}
=== function f311()
{(MIN(255, 0.0) + INT((1000000.0 * 12345.0)))}
=== function f312()
{(sizes || red)}
=== function f313()
{FLOOR((-2.5 * 0.5))}
=== function f314()
{(1 > aString)}
=== function f315()
{((1000000 * -2.5) / (-7 * -2.5))}
=== function f316()
{((16777217.0 / 100000.0) ^ (LIST_ALL(red) % aFloat))}
=== function f317()
{0}
=== function f318()
{LIST_INVERT((Size.small + 2))}
=== function f319()
{(255 - 0.00001)}
=== function f320()
{(true && sizes)}
=== function f321()
{(("" > "hello world") !? ((mixed + Size.small) !? (mixed - 1)))}
=== function f322()
{not 0}
=== function f323()
{((red, small) + sizes)}
=== function f324()
{(0.1 * 100000.0)}
=== function f325()
{((3 % 0.0) != (1000000 <= 2))}
=== function f326()
{(POW(anInt, 2) + (3 % 0.1))}
=== function f327()
{(LIST_ALL(red) + (red, small))}
=== function f328()
{("" == "a")}
=== function f329()
{("1" || "a")}
=== function f330()
{(LIST_MIN(LIST_ALL(red)) - LIST_RANGE(sizes, 1, 2))}
=== function f331()
{(((-0.3 - anInt) % POW(2, 0.5)) / ((16777217.0 / 2) - (1.0 - -1)))}
=== function f332()
{((mixed > mixed) % (1.0 * 65536))}
=== function f333()
{0}
=== function f334()
{((3 % 255) - LIST_MIN(()))}
=== function f335()
{("a" && mixed)}
=== function f336()
{INT(65536)}
=== function f337()
{(blue ^ blue)}
=== function f338()
{(LIST_RANGE(LIST_RANGE((small, large), 2, ()), 2, 3) >= LIST_INVERT((blue ^ Size.small)))}
=== function f339()
{(blue < false)}
=== function f340()
{LIST_MIN(LIST_INVERT((red, green)))}
=== function f341()
{((3 * 0.0) - (1234567.0 - 0.0))}
=== function f342()
{((sizes == "B") % MAX(65536, 2147483647))}
=== function f343()
{("1" ^ 10)}
=== function f344()
{(anInt / 16777217.0)}
=== function f345()
{0}
=== function f346()
{0}
=== function f347()
{((POW(-0.3, 3) * (10 * -7)) / CEILING((10 * 1.0)))}
=== function f348()
{INT((-anInt * CEILING(-2.5)))}
=== function f349()
{(((red, small) ^ sizes) + (LIST_ALL(red) ^ colours))}
=== function f350()
{LIST_VALUE((sizes - 2))}
=== function f351()
{0}
=== function f352()
{RANDOM(-5, 1)}
=== function f353()
{((2147483647 / aFloat) - (aFloat + 100000.0))}
=== function f354()
{(2147483647 - 10)}
=== function f355()
{(((1000000.0 * 12345.0) >= mixed) - LIST_INVERT(Size.small))}
=== function f356()
{(0.5 - 16777217.0)}
=== function f357()
{-anInt}
=== function f358()
{-anInt}
=== function f359()
{(sizes ^ sizes)}
=== function f360()
{(red ^ colours)}
=== function f361()
{LIST_INVERT((sizes - mixed))}
=== function f362()
{(LIST_COUNT(LIST_ALL(red)) ? LIST_COUNT((red, small)))}
=== function f363()
{(mixed ^ blue)}
=== function f364()
{0}
=== function f365()
{(FLOAT(3.14159) + (16777217.0 - (1000000.0 * 12345.0)))}
=== function f366()
{0}
=== function f367()
{(10 < 1.0)}
=== function f368()
{("" && "hello world")}
=== function f369()
{(10 / -7)}
=== function f370()
{LIST_COUNT((sizes + 3))}
=== function f371()
{(("B" == 0.00001) >= -aFloat)}
=== function f372()
{RANDOM(-5, 100)}
=== function f373()
{(3 > 1.0)}
=== function f374()
{((3.14159 % 0.5) != (1 + -0.3))}
=== function f375()
{not false}
=== function f376()
{(FLOAT(0) % (-0.3 * -1))}
=== function f377()
{0}
=== function f378()
{(1000000 ? anInt)}
=== function f379()
{LIST_RANDOM(LIST_RANDOM(mixed))}
=== function f380()
{(0.5 * 10)}
=== function f381()
{((red, small) + LIST_ALL(red))}
=== function f382()
{(not -0.3 ? (1000000 % 2))}
=== function f383()
{((small, large) ^ (red, green))}
=== function f384()
{(LIST_INVERT((LIST_ALL(red) - colours)) ^ ((colours - (small, large)) + LIST_INVERT(colours)))}
=== function f385()
{((10 * -7) / (3.14159 + 1000000))}
=== function f386()
{(red - 2)}
=== function f387()
{not red}
=== function f388()
{((LIST_RANGE((red, green), 1, 3) + ((small, large) ^ (small, large))) ^ LIST_MIN((LIST_ALL(red) ^ blue)))}
=== function f389()
{LIST_MAX(((red, green) ^ (red, green)))}
=== function f390()
{(MIN(0, 1000000) + -aFloat)}
=== function f391()
{((1 - 0) != (0 + 1.0))}
=== function f392()
{(LIST_RANDOM(LIST_INVERT(())) - LIST_MAX(LIST_MIN(Size.small)))}
=== function f393()
{Colour(2)}
=== function f394()
{LIST_INVERT(LIST_MIN((sizes + red)))}
=== function f395()
{LIST_VALUE((blue ^ blue))}
=== function f396()
{LIST_MAX((((small, large) + LIST_ALL(red)) + LIST_ALL((small, large))))}
=== function f397()
{LIST_VALUE((sizes ^ blue))}
=== function f398()
{(LIST_ALL(colours) ? (LIST_ALL(red) - 2))}
=== function f399()
{((colours - 3) + ((red, small) - mixed))}
=== function f400()
{(("" || "") != (aFloat && ""))}
=== function f401()
{((1000000 + 3) < (1234567.0 - 0))}
=== function f402()
{(0.1 ? 0.00001)}
=== function f403()
{(LIST_MAX(blue) - 2)}
=== function f404()
{LIST_RANDOM((small, large))}
=== function f405()
{((red + sizes) + 1)}
=== function f406()
{0}
=== function f407()
{0}
=== function f408()
{(LIST_MIN((red, small)) - (() + 2))}
=== function f409()
{("" ? "2.5")}
=== function f410()
{(((-2147483647 % 2) * CEILING(1000000)) % CEILING((2 % 1234567.0)))}
=== function f411()
{((POW(-2147483647, -1) + (1000000 % 100000.0)) * MAX((-0.3 % 0), MAX(0.1, 10)))}
=== function f412()
{((1 + 65536) - (3 + -0.3))}
=== function f413()
{(1000000 + 255)}
=== function f414()
{("a" / 2)}
=== function f415()
{LIST_ALL(sizes)}
=== function f416()
{((1.0 * 2) || LIST_VALUE((red, green)))}
=== function f417()
{LIST_INVERT(colours)}
=== function f418()
{Colour(9)}
=== function f419()
{(MIN(0.0001, 10) == (3 + 3.14159))}
=== function f420()
{((10 / 1.0) * (0.5 + aFloat))}
=== function f421()
{(2 / aString)}
=== function f422()
{(0 * 1000000)}
=== function f423()
{(100000.0 / (1000000.0 * 12345.0))}
=== function f424()
{(FLOOR(-7) - (1000000 - -0.3))}
=== function f425()
{(0.5 - mixed)}
=== function f426()
{(LIST_MIN(mixed) > (red ^ Size.small))}
=== function f427()
{((colours + red) - LIST_ALL((red, green)))}
=== function f428()
{MIN(((1000000.0 * 12345.0) + 100000.0), (-7 / 1234567.0))}
=== function f429()
{(((1234567.0 / 1234567.0) * (0.5 * 3)) / ("2.5" != "hello world"))}
=== function f430()
{-anInt}
=== function f431()
{(LIST_RANGE(Size.small, 1, mixed) - 3)}
=== function f432()
{LIST_RANDOM(LIST_MAX(mixed))}
=== function f433()
{0}
=== function f434()
{((1234567.0 + -0.3) ? MIN(65536, -1))}
=== function f435()
{INT(((2147483647 % 0.0001) / (3 % 2)))}
=== function f436()
{(((-0.3 % -7) * INT(-7)) / ((0.1 + 0.0) / (2 - 16777217.0)))}
=== function f437()
{MIN(((2 - 100000.0) + (0.0001 * 10)), ((-7 % 1000000) !? (1234567.0 * 0.00001)))}
=== function f438()
{((1.0 / 2147483647) - (aFloat % 0.5))}
=== function f439()
{(((1234567.0 % 3.14159) * (-1 % 16777217.0)) + ((0 / 1000000) + (10 - 1)))}
=== function f440()
{MIN(0.1, -2147483647)}
=== function f441()
{MIN((2 / -0.3), INT(true))}
=== function f442()
{((red, small) ^ LIST_ALL(red))}
=== function f443()
{LIST_VALUE((mixed ^ Size.small))}
=== function f444()
{INT(3.14159)}
=== function f445()
{(-2.5 * (1000000.0 * 12345.0))}
=== function f446()
{(mixed && "B")}
=== function f447()
{(1.0 * 100000.0)}
=== function f448()
{(-2.5 + -7)}
=== function f449()
{(((-7 - 3.14159) % INT(aFloat)) + INT((1.0 + 10)))}
=== function f450()
{(((2147483647 % 255) % (-2.5 / 10)) * -anInt)}
=== function f451()
{MIN((MAX(1000000, 100000.0) % FLOOR(-1)), FLOAT((0.1 + -2147483647)))}
=== function f452()
{(3.14159 - anInt)}
=== function f453()
{((colours - (small, large)) + 1)}
=== function f454()
{LIST_MIN(())}
=== function f455()
{((10 - 0.0) + (1000000 / (1000000.0 * 12345.0)))}
=== function f456()
{LIST_ALL(blue)}
=== function f457()
{POW((POW(anInt, 0.5) % (1 / 0)), 3)}
=== function f458()
{LIST_COUNT((red, green))}
=== function f459()
{(((Size.small - mixed) * ((1000000.0 * 12345.0) || 255)) < ((1.0 / 3.14159) ? (-1 - -2.5)))}
=== function f460()
{("1" % "2.5")}
=== function f461()
{Colour(9)}
=== function f462()
{(red - LIST_ALL(red))}
=== function f463()
{(-0.3 % 1000000)}
=== function f464()
{((LIST_MIN(red) ^ LIST_RANDOM((small, large))) - LIST_MAX((colours - colours)))}
=== function f465()
{(1.0 * 100000.0)}
=== function f466()
{(0.1 || -2147483647)}
=== function f467()
{(Size.small - (red, green))}
=== function f468()
{(INT(0.5) !? RANDOM(-5, 1))}
=== function f469()
{((0.0 / 10) - (1000000 % 0.5))}
=== function f470()
{LIST_VALUE(LIST_RANGE((small, large), 1, 3))}
=== function f471()
{(-2.5 > aFloat)}
=== function f472()
{((1000000.0 * 12345.0) > 16777217.0)}
=== function f473()
{0}
=== function f474()
{FLOAT(((1000000.0 * 12345.0) % 100000.0))}
=== function f475()
{("2.5" ^ 1000000)}
=== function f476()
{(MIN(-2147483647, aFloat) && INT(0.0001))}
=== function f477()
{CEILING((1000000 - 0.0001))}
=== function f478()
{((-0.3 + -2.5) + (0.1 / 65536))}
=== function f479()
{LIST_MIN(LIST_RANGE(LIST_RANGE(colours, 1, 2), LIST_ALL(red), mixed))}
=== function f480()
{((255 - 100000.0) - (-7 + -1))}
=== function f481()
{("2.5" && Size.small)}
=== function f482()
{(sizes ^ (small, large))}
=== function f483()
{CEILING(100000.0)}
=== function f484()
{MAX((-7 * 16777217.0), INT(-0.3))}
=== function f485()
{((1000000.0 * 12345.0) + 1)}
=== function f486()
{0}
=== function f487()
{RANDOM(-5, 1)}
=== function f488()
{INT((-2.5 < 1))}
=== function f489()
{(LIST_RANGE(red, 1, 3) - LIST_RANDOM(sizes))}
=== function f490()
{LIST_RANGE(((colours - 2) - 2), 1, 2)}
=== function f491()
{LIST_COUNT(LIST_RANGE(sizes, 2, 3))}
=== function f492()
{INT((2147483647 / 1234567.0))}
=== function f493()
{((red, green) - 2)}
=== function f494()
{(POW(3.14159, 2) >= (0.00001 / -0.3))}
=== function f495()
{FLOOR(((1.0 - anInt) - (2 - 10)))}
=== function f496()
{LIST_RANDOM(LIST_MIN((Size.small ^ sizes)))}
=== function f497()
{0}
=== function f498()
{LIST_RANGE((red, small), 1, 3)}
=== function f499()
{LIST_COUNT(LIST_RANGE(LIST_RANDOM(colours), (small, large), 3))}
=== function f500()
{("1" <= "a")}
=== function f501()
{Colour(2)}
=== function f502()
{((RANDOM(1, 100) % (sizes + 3)) ? (MIN(-2.5, 0.1) !? LIST_MIN(red)))}
=== function f503()
{(true - 2147483647)}
=== function f504()
{(Size.small != sizes)}
=== function f505()
{LIST_MIN((red, small))}
=== function f506()
{LIST_RANDOM((sizes ^ ()))}
=== function f507()
{(((65536 % 0.0) * (3.14159 % 2)) <= MIN((1 / 0.0001), MIN(-0.3, 65536)))}
=== function f508()
{LIST_RANGE((mixed + red), 1, 2)}
=== function f509()
{LIST_RANGE(mixed, 1, 3)}
=== function f510()
{(Size.small + 3)}
=== function f511()
{INT(aString)}
=== function f512()
{LIST_COUNT((Size.small + colours))}
=== function f513()
{(100000.0 ? 1)}
=== function f514()
{LIST_ALL(red)}
=== function f515()
{((LIST_ALL(red) + 1) + (blue ^ blue))}
=== function f516()
{MIN(((10 ? 2) == (1 / 0.5)), RANDOM(-5, 100))}
=== function f517()
{("" == "B")}
=== function f518()
{INT(Colour(5))}
=== function f519()
{((1000000.0 * 12345.0) < -2.5)}
=== function f520()
{((LIST_MIN(colours) ^ LIST_RANDOM((red, small))) ^ LIST_ALL((blue ^ LIST_ALL(red))))}
=== function f521()
{(0 % 1.0)}
=== function f522()
{(16777217.0 % -0.3)}
=== function f523()
{((blue - 3) <= LIST_ALL(colours))}
=== function f524()
{(sizes >= red)}
=== function f525()
{LIST_RANGE(LIST_RANGE(LIST_ALL(mixed), 2, 3), 2, 2)}
=== function f526()
{(INT(FLOAT(3.14159)) || MIN((0.00001 * 0), LIST_ALL(colours)))}
=== function f527()
{((2147483647 % 0.00001) !? ("a" ? "hello world"))}
=== function f528()
{(1000000 % 3.14159)}
=== function f529()
{INT(3)}
=== function f530()
{((2 > 0.00001) || ("a" !? aBool))}
=== function f531()
{LIST_VALUE(LIST_RANGE(LIST_INVERT(blue), (small, large), 2))}
=== function f532()
{((2 == true) <= (3.14159 + 1000000))}
=== function f533()
{((0 + 1000000) / (3.14159 % 255))}
=== function f534()
{((colours ^ (small, large)) + (red - (red, small)))}
=== function f535()
{RANDOM(1, 6)}
=== function f536()
{not false}
=== function f537()
{((1.0 - 16777217.0) - INT(65536))}
=== function f538()
{(((-7 - aFloat) % (-0.3 * 0.1)) / MAX((0.0001 % 2), FLOOR(2)))}
=== function f539()
{LIST_ALL(LIST_ALL(red))}
=== function f540()
{LIST_RANDOM(LIST_MAX((() - 3)))}
=== function f541()
{(((small, large) ^ red) - ((red, green) + 2))}
=== function f542()
{0}
=== function f543()
{(((red, green) ^ blue) + (Size.small - Size.small))}
=== function f544()
{0}
=== function f545()
{LIST_RANDOM(((red, green) + 3))}
=== function f546()
{((LIST_ALL(red) + LIST_ALL(red)) + 1)}
=== function f547()
{((() ^ (red, small)) + 1)}
=== function f548()
{(((red, small) ? mixed) / MAX(2147483647, (1000000.0 * 12345.0)))}
=== function f549()
{(((1.0 % 16777217.0) - (2 - 65536)) / (MIN(255, aFloat) / MIN((1000000.0 * 12345.0), aFloat)))}
=== function f550()
{((red, green) == red)}
=== function f551()
{((red, green) && aBool)}
=== function f552()
{LIST_MIN(())}
=== function f553()
{(LIST_ALL(Size.small) < MIN(-7, -2147483647))}
=== function f554()
{((0 % (1000000.0 * 12345.0)) - (0.00001 % 100000.0))}
=== function f555()
{(((-7 - 0.1) - (1.0 + 1.0)) - MIN(MAX(0.5, 16777217.0), (0.5 * 1234567.0)))}
=== function f556()
{CEILING(((255 - 2147483647) + (255 + 255)))}
=== function f557()
{((1000000.0 * 12345.0) / 2)}
=== function f558()
{POW((MIN(0.5, 1000000) + (-2147483647 * 2)), -1)}
=== function f559()
{(LIST_RANGE((small, large), 2, (small, large)) - 3)}
=== function f560()
{(-0.3 < 255)}
=== function f561()
{(red / 3.14159)}
=== function f562()
{(((3 + 65536) - (1000000 * 1)) - ((anInt * 100000.0) - (0.1 + -7)))}
=== function f563()
{MIN(aString, (red, small))}
=== function f564()
{(sizes ^ ())}
=== function f565()
{(((2147483647 / 100000.0) % (0.0 - 100000.0)) || CEILING((3 / 255)))}
=== function f566()
{(1000000 % 3)}
=== function f567()
{MIN(LIST_RANDOM(red), LIST_RANGE(red, blue, (small, large)))}
=== function f568()
{MIN((1.0 >= 1), (-2.5 * 3.14159))}
=== function f569()
{(255 && 3.14159)}
=== function f570()
{LIST_VALUE(red)}
=== function f571()
{CEILING(MIN(1.0, -1))}
=== function f572()
{(INT(blue) <= (255 - 16777217.0))}
=== function f573()
{(2147483647 + 0.0)}
=== function f574()
{(sizes + blue)}
=== function f575()
{(0.5 || 10)}
=== function f576()
{0}
=== function f577()
{((-anInt + (anInt + aFloat)) - ((1.0 % 10) / (0.0 % -7)))}
=== function f578()
{LIST_ALL(LIST_ALL(red))}
=== function f579()
{RANDOM(0, 6)}
=== function f580()
{RANDOM(1, 6)}
=== function f581()
{((3 * (1000000.0 * 12345.0)) % FLOAT(255))}
=== function f582()
{("hello world" < "true")}
=== function f583()
{(LIST_MIN((mixed + LIST_ALL(red))) != ((100000.0 * 255) + MIN(anInt, -7)))}
=== function f584()
{((100000.0 <= 65536) && (0 != -1))}
=== function f585()
{((("true" ? "2.5") * ("2.5" >= "B")) > Colour(1))}
=== function f586()
{((red, green) + 2)}
=== function f587()
{0}
=== function f588()
{RANDOM(1, 100)}
=== function f589()
{((MAX(0.0001, 0) % (aFloat - 0.0001)) / ((-7 - 16777217.0) + (-7 % 1)))}
=== function f590()
{(anInt + 16777217.0)}
=== function f591()
{(aFloat == 1.0)}
=== function f592()
{(-0.3 * -1)}
=== function f593()
{POW(-2.5, 2)}
=== function f594()
{((2 % aFloat) / (0.0 - 2147483647))}
=== function f595()
{(aFloat + 65536)}
=== function f596()
{(-1 - 2147483647)}
=== function f597()
{(LIST_RANGE((Size.small ^ blue), red, 3) || ((colours - Size.small) ^ LIST_ALL(LIST_ALL(red))))}
=== function f598()
{LIST_VALUE(LIST_ALL(red))}
=== function f599()
{(((0.0001 / -1) * (16777217.0 - -7)) % MIN((0.0001 * (1000000.0 * 12345.0)), (3.14159 + -1)))}
=== function f600()
{MIN((2147483647 - 1234567.0), (Size.small + blue))}
=== function f601()
{("" == 65536)}
=== function f602()
{((10 / 10) + (-2.5 * 0.00001))}
=== function f603()
{FLOOR((0.0 / 0.0))}
=== function f604()
{(LIST_VALUE((red, small)) ^ (0.0001 % 0.0))}
=== function f605()
{MIN((MAX(16777217.0, 1000000) + (1234567.0 % -2147483647)), ((10 - 3) - (-2147483647 % 1234567.0)))}
=== function f606()
{LIST_MAX((red - 2))}
=== function f607()
{((0.5 / 1234567.0) > (1234567.0 - 2147483647))}
=== function f608()
{(16777217.0 || false)}
=== function f609()
{(colours + LIST_ALL(red))}
=== function f610()
{((() - 3) + LIST_INVERT((red, small)))}
=== function f611()
{(((0.1 != mixed) < ((red, small) + ())) == LIST_VALUE(((small, large) ^ ())))}
=== function f612()
{(LIST_RANGE((red, small), 2, 2) || LIST_MIN((shared, Size.shared)))}
=== function f613()
{(LIST_RANGE((mixed - (small, large)), 2, 3) + LIST_RANGE(LIST_RANGE(colours, (red, small), 3), 2, 3))}
=== function f614()
{(aString > 2147483647)}
=== function f615()
{(LIST_ALL((red, green)) + (sizes + (small, large)))}
=== function f616()
{((LIST_MAX(LIST_ALL(red)) - 3) + 1)}
=== function f617()
{((3.14159 - -0.3) / INT(aFloat))}
=== function f618()
{LIST_COUNT(blue)}
=== function f619()
{(("a" == "1") >= RANDOM(-5, 100))}
=== function f620()
{MAX(FLOOR(3), (-2147483647 * 10))}
=== function f621()
{(3 * 1.0)}
=== function f622()
{not (-2147483647 + 10)}
=== function f623()
{(1.0 % -7)}
=== function f624()
{((65536 % 0.0001) + CEILING(16777217.0))}
=== function f625()
{INT((0.0 - 0.0))}
=== function f626()
{((-anInt * (65536 % 255)) * ((16777217.0 % 255) + (1000000 + 0.0)))}
=== function f627()
{0}
=== function f628()
{LIST_INVERT((LIST_MIN((red, small)) + LIST_RANGE((small, large), 2, 3)))}
=== function f629()
{(false <= 10)}
=== function f630()
{("hello world" < "a")}
=== function f631()
{(((Size.small + blue) + (blue ^ sizes)) || LIST_ALL(((small, large) + (shared, Size.shared))))}
=== function f632()
{LIST_ALL(((red, green) + LIST_ALL(red)))}
=== function f633()
{not ("hello world" && ())}
=== function f634()
{(255 || "2.5")}
=== function f635()
{0}
=== function f636()
{MAX(-anInt, (16777217.0 + 0.0))}
=== function f637()
{FLOOR((-aFloat % (3 + -2147483647)))}
=== function f638()
{(LIST_COUNT(()) < (0.1 != -1))}
=== function f639()
{0}
=== function f640()
{LIST_MAX((LIST_RANGE(red, 2, 2) - (blue - 2)))}
=== function f641()
{LIST_ALL(((red, small) + ()))}
=== function f642()
{0}
=== function f643()
{(65536 / 1234567.0)}
=== function f644()
{(LIST_RANDOM((red, green)) >= LIST_MAX(Size.small))}
=== function f645()
{(LIST_MIN(LIST_MAX((red, small))) - 3)}
=== function f646()
{((2 / (1000000.0 * 12345.0)) > (-2.5 + 0.00001))}
=== function f647()
{((red && "") <= (-1 >= 3))}
=== function f648()
{(65536 % true)}
=== function f649()
{(anInt != 3.14159)}
=== function f650()
{(((red, green) ^ Size.small) != LIST_COUNT((red, small)))}
=== function f651()
{((1 % 10) > (1 % 2147483647))}
=== function f652()
{(() + 2)}
=== function f653()
{((100000.0 % -0.3) - (0.0 - 0.0001))}
=== function f654()
{((() - ()) + LIST_ALL(mixed))}
=== function f655()
{LIST_VALUE((LIST_MAX(blue) + LIST_MIN((red, small))))}
=== function f656()
{(((1.0 % -2147483647) + (0 * 0.0)) == ((3 + -7) - (2 - (1000000.0 * 12345.0))))}
=== function f657()
{(LIST_MAX((red - mixed)) - ((-0.3 % 3) % ((1000000.0 * 12345.0) + 0.0001)))}
=== function f658()
{LIST_MIN((red, small))}
=== function f659()
{(((red, small) - (small, large)) ^ LIST_ALL(colours))}
=== function f660()
{RANDOM(-5, 100)}
=== function f661()
{LIST_VALUE(((red, small) + 3))}
=== function f662()
{(((red, small) - red) - (Size.small ^ red))}
=== function f663()
{MIN(1, 2147483647)}
=== function f664()
{(("B" - (small, large)) * (100000.0 <= -0.3))}
=== function f665()
{(((blue - colours) - (LIST_ALL(red) - blue)) - ((sizes - 1) ^ (red ^ Size.small)))}
=== function f666()
{0}
=== function f667()
{MIN(false, 1.0)}
=== function f668()
{(0.1 - 0.5)}
=== function f669()
{(CEILING(POW(-1, 0.5)) % (FLOOR(-1) % CEILING(0.0001)))}
=== function f670()
{LIST_RANGE(LIST_MIN(LIST_MAX(())), 2, 3)}
=== function f671()
{(0.1 % false)}
=== function f672()
{LIST_INVERT(LIST_ALL(red))}
=== function f673()
{((() - mixed) || (() && mixed))}
=== function f674()
{(POW(-2.5, -1) && (16777217.0 + 2147483647))}
=== function f675()
{(LIST_ALL((red, green)) ^ (Size.small + 3))}
=== function f676()
{(1.0 < aString)}
=== function f677()
{(3.14159 == anInt)}
=== function f678()
{(LIST_RANGE((() + (small, large)), blue, 3) * (LIST_RANGE(blue, 1, 2) + 3))}
=== function f679()
{((mixed - 1) + LIST_RANGE(red, 2, (red, green)))}
=== function f680()
{(blue + 3)}
=== function f681()
{FLOAT(MIN((1234567.0 * (1000000.0 * 12345.0)), (0.1 - 1.0)))}
=== function f682()
{((((red, small) + colours) + 3) - LIST_RANGE((colours + 3), (red, green), 3))}
=== function f683()
{(255 && -2.5)}
=== function f684()
{POW(-7, 2)}
=== function f685()
{(((LIST_ALL(red) + 1) ^ (() + (red, small))) ? Colour(2))}
=== function f686()
{POW(16777217.0, 3)}
=== function f687()
{((1 + 0.0) * POW((1000000.0 * 12345.0), 3))}
=== function f688()
{((1000000 / 0.5) > (1000000 * 0.00001))}
=== function f689()
{RANDOM(-5, 100)}
=== function f690()
{("true" != "B")}
=== function f691()
{("hello world" || "hello world")}
=== function f692()
{not red}
=== function f693()
{((LIST_ALL(Size.small) ^ (mixed ^ blue)) ^ (FLOOR(65536) < (blue - 2)))}
=== function f694()
{0}
=== function f695()
{((1234567.0 !? 1234567.0) !? ("a" >= ()))}
=== function f696()
{((red, green) > (red, small))}
=== function f697()
{(((0.5 - -2.5) - (-7 + 1000000)) - ((-1 - -0.3) * FLOAT(0.0001)))}
=== function f698()
{0}
=== function f699()
{((-anInt * (-0.3 / -2.5)) < POW((1000000 - 0.00001), 3))}
=== function f700()
{((1.0 % 100000.0) <= (3.14159 - 0.5))}
=== function f701()
{0}
=== function f702()
{(FLOAT((10 - 0.5)) / ((0.5 * 0.00001) * ((1000000.0 * 12345.0) - -2147483647)))}
=== function f703()
{((() != 100000.0) ? FLOAT(0.0))}
=== function f704()
{((-2147483647 - -2.5) / (1000000 + -2147483647))}
=== function f705()
{(() - 2)}
=== function f706()
{(0.5 ^ 2)}
=== function f707()
{((1000000.0 * 12345.0) % -0.3)}
=== function f708()
{((LIST_RANDOM(colours) - 2) - ((blue - ()) ^ LIST_MAX(colours)))}
=== function f709()
{0}
=== function f710()
{INT((FLOAT(1234567.0) / ((1000000.0 * 12345.0) + 2)))}
=== function f711()
{(255 - 16777217.0)}
=== function f712()
{(-1 + 3.14159)}
=== function f713()
{INT(-1)}
=== function f714()
{LIST_RANGE((small, large), 2, 3)}
=== function f715()
{0}
=== function f716()
{(255 + aFloat)}
=== function f717()
{LIST_RANGE((((red, green) + 1) ^ LIST_INVERT(())), LIST_ALL(red), 3)}
=== function f718()
{(LIST_RANGE(((red, small) + colours), 1, mixed) ^ (((small, large) - blue) ^ (Size.small ^ mixed)))}
=== function f719()
{(((colours - colours) - LIST_MIN(sizes)) ^ ((colours ^ ()) - (Size.small + red)))}
=== function f720()
{((small, large) ^ (red, green))}
=== function f721()
{INT((blue ^ (small, large)))}
=== function f722()
{(LIST_RANDOM((colours - sizes)) <= ((LIST_ALL(red) >= LIST_ALL(red)) < FLOOR(-2.5)))}
=== function f723()
{0}
=== function f724()
{0}
=== function f725()
{((LIST_RANGE(mixed, 2, 3) + (sizes + 1)) - 1)}
=== function f726()
{(POW(0.0001, -1) + (1.0 - 0.0))}
=== function f727()
{((0.0001 + -7) + ("1" ? ""))}
=== function f728()
{("a" && "1")}
=== function f729()
{Colour(9)}
=== function f730()
{(-aFloat * (2147483647 * -2147483647))}
=== function f731()
{(((blue ^ red) + (mixed + 2)) ^ ((LIST_ALL(red) + LIST_ALL(red)) - (blue + 3)))}
=== function f732()
{(0 / 2147483647)}
=== function f733()
{(((3.14159 - 2147483647) % FLOOR(-2147483647)) - ((-0.3 % 1234567.0) - (1 / 65536)))}
=== function f734()
{(((3 % 0.0) - (1234567.0 * 0.0001)) < ((1234567.0 / 3.14159) % (-7 * 100000.0)))}
=== function f735()
{((colours > colours) == (1000000 ^ false))}
=== function f736()
{0}
=== function f737()
{(not "2.5" >= LIST_MAX(mixed))}
=== function f738()
{(((1234567.0 * 3.14159) % (anInt * 10)) / (MAX(-0.3, 255) % (-2147483647 / 0.0001)))}
=== function f739()
{((aFloat / -0.3) + (65536 / (1000000.0 * 12345.0)))}
=== function f740()
{(LIST_ALL(((red, green) + 2)) - ((red ^ (red, small)) + (colours - (red, green))))}
=== function f741()
{(FLOAT(3) || (() >= sizes))}
=== function f742()
{MIN(1000000, 3)}
=== function f743()
{((-0.3 % 2147483647) > (0.0001 * 0.0))}
=== function f744()
{(LIST_ALL(red) >= mixed)}
=== function f745()
{0}
=== function f746()
{0}
=== function f747()
{(10 / 10)}
=== function f748()
{LIST_RANDOM(LIST_ALL((colours ^ colours)))}
=== function f749()
{(LIST_ALL(red) - LIST_ALL(red))}
=== function f750()
{(((anInt % 1234567.0) ^ (0.0 % 1.0)) - RANDOM(0, 1))}
=== function f751()
{0}
=== function f752()
{0}
=== function f753()
{LIST_INVERT((red, small))}
=== function f754()
{(red == (red, green))}
=== function f755()
{RANDOM(-5, 100)}
=== function f756()
{(LIST_ALL(()) ^ (blue + 1))}
=== function f757()
{(((-7 % 3.14159) - (0.5 - 1.0)) * (("true" || "") < (1000000 * 2147483647)))}
=== function f758()
{(((2 * 1234567.0) / (0.1 + anInt)) % ((0.5 - (1000000.0 * 12345.0)) % -aFloat))}
=== function f759()
{("true" || "1")}
=== function f760()
{(0.0 > 100000.0)}
=== function f761()
{(10 < 3)}
=== function f762()
{LIST_INVERT((mixed - 3))}
=== function f763()
{((FLOAT((1000000.0 * 12345.0)) / CEILING(3.14159)) > (CEILING(65536) < LIST_MAX(red)))}
=== function f764()
{LIST_RANDOM(blue)}
=== function f765()
{LIST_VALUE((LIST_RANDOM(sizes) + 3))}
=== function f766()
{0}
=== function f767()
{(((small, large) * -2.5) !? (3 - 2147483647))}
=== function f768()
{FLOOR(-2147483647)}
=== function f769()
{CEILING(3.14159)}
=== function f770()
{(mixed - (red, green))}
=== function f771()
{FLOAT((-1 * 0.00001))}
=== function f772()
{((red + 1) + LIST_RANGE(LIST_ALL(red), 2, 3))}
=== function f773()
{INT(())}
=== function f774()
{LIST_COUNT(sizes)}
=== function f775()
{(INT((1.0 / 16777217.0)) !? ((aFloat * 16777217.0) / (0.0 / 100000.0)))}
=== function f776()
{(0.0 !? "")}
=== function f777()
{-aFloat}
=== function f778()
{((mixed ^ ()) + LIST_RANDOM(()))}
=== function f779()
{0}
=== function f780()
{LIST_RANGE(sizes, 2, mixed)}
=== function f781()
{0}
=== function f782()
{(mixed - LIST_ALL(red))}
=== function f783()
{(colours > true)}
=== function f784()
{("true" || "hello world")}
=== function f785()
{(mixed <= 1)}
=== function f786()
{INT(-2147483647)}
=== function f787()
{LIST_RANDOM((LIST_INVERT(blue) - (colours + LIST_ALL(red))))}
=== function f788()
{((small, large) + 1)}
=== function f789()
{MAX((65536 / -0.3), (3.14159 % 16777217.0))}
=== function f790()
{LIST_COUNT(LIST_MIN((red + Size.small)))}
=== function f791()
{(FLOAT(1000000) % LIST_RANGE((), 1, 3))}
=== function f792()
{LIST_RANDOM((red, green))}
=== function f793()
{(0.0 / false)}
=== function f794()
{(-aFloat * (aFloat + 255))}
=== function f795()
{(MIN(aFloat, sizes) == (2147483647 * 0))}
=== function f796()
{LIST_INVERT((Size.small + mixed))}
=== function f797()
{(LIST_VALUE(Size.small) || CEILING(-2147483647))}
=== function f798()
{(((red, green) - 2) <= LIST_RANGE(red, 2, 3))}
=== function f799()
{((() ^ Size.small) || (LIST_ALL(red) + (small, large)))}
=== function f800()
{((2 / -7) - (0.5 + (1000000.0 * 12345.0)))}
=== function f801()
{((aFloat - false) + LIST_INVERT(()))}
=== function f802()
{("a" / 0.5)}
=== function f803()
{LIST_RANGE(LIST_INVERT((small, large)), 2, (red, green))}
=== function f804()
{(LIST_RANGE((LIST_ALL(red) + 2), 2, 2) < (((small, large) - 255) * (true ^ 0.0)))}
=== function f805()
{INT(0.00001)}
=== function f806()
{-aFloat}
=== function f807()
{0}
=== function f808()
{(0 - -1)}
=== function f809()
{(LIST_MAX(Size.small) + 3)}
=== function f810()
{0}
=== function f811()
{(((LIST_ALL(red) ^ red) - LIST_RANGE((red, small), 2, 2)) + ((() ^ ()) + 1))}
=== function f812()
{LIST_VALUE((blue + 2))}
=== function f813()
{RANDOM(-5, 100)}
=== function f814()
{LIST_MIN(mixed)}
=== function f815()
{0}
=== function f816()
{(((red, green) ^ (small, large)) + (mixed + colours))}
=== function f817()
{not (-1 !? 2)}
=== function f818()
{(MAX((anInt + 1000000), (-2147483647 + (1000000.0 * 12345.0))) <= (LIST_VALUE((red, small)) + ((red, small) ^ (red, small))))}
=== function f819()
{INT((-2147483647 * 1))}
=== function f820()
{((MAX(0.0001, 2) - FLOOR(-7)) - (-anInt % (-2.5 * -2.5)))}
=== function f821()
{LIST_VALUE(Size.small)}
=== function f822()
{("B" != "2.5")}
=== function f823()
{(((LIST_ALL(red) + 1) ^ (colours + LIST_ALL(red))) && LIST_RANGE(LIST_ALL((red, green)), 1, blue))}
=== function f824()
{((-0.3 + 1.0) % (0.0 / 16777217.0))}
=== function f825()
{((aFloat + 0.0001) / (-0.3 + 0.1))}
=== function f826()
{((small, large) + 1)}
=== function f827()
{((0.0 ? true) >= (2 + 0.0001))}
=== function f828()
{(0.1 < 1000000)}
=== function f829()
{0}
=== function f830()
{((LIST_MAX(LIST_ALL(red)) + 2) - 3)}
=== function f831()
{(((16777217.0 - 3) % (0.0001 + 255)) + FLOAT(INT(1)))}
=== function f832()
{MIN(anInt, LIST_ALL(red))}
=== function f833()
{-anInt}
=== function f834()
{((2147483647 / 3.14159) !? (1 / 1234567.0))}
=== function f835()
{((-1 * -2147483647) % (3 + 0.0))}
=== function f836()
{(red == false)}
=== function f837()
{RANDOM(-5, 1)}
=== function f838()
{(LIST_ALL(()) ^ LIST_ALL((red, green)))}
=== function f839()
{(1 + 10)}
=== function f840()
{((255 * 1000000) * FLOOR((1000000.0 * 12345.0)))}
=== function f841()
{(((red, small) - sizes) + LIST_MIN(()))}
=== function f842()
{(INT(3.14159) - FLOAT(anInt))}
=== function f843()
{(LIST_RANDOM(sizes) == (100000.0 >= aString))}
=== function f844()
{((1000000 % 1234567.0) - INT(-2.5))}
=== function f845()
{(("a" < "true") >= LIST_VALUE(()))}
=== function f846()
{(255 != 1.0)}
=== function f847()
{((1.0 % 0.5) % (65536 - 1000000))}
=== function f848()
{("hello world" >= "a")}
=== function f849()
{INT(1.0)}
=== function f850()
{INT((aFloat / -0.3))}
=== function f851()
{0}
=== function f852()
{(((small, large) - Size.small) - LIST_ALL(LIST_ALL(red)))}
=== function f853()
{(colours + 3)}
=== function f854()
{(((small, large) ^ Size.small) + (LIST_ALL(red) + 1))}
=== function f855()
{Colour(9)}
=== function f856()
{("" == "B")}
=== function f857()
{not (colours - sizes)}
=== function f858()
{0}
=== function f859()
{("true" > "1")}
=== function f860()
{((-7 + 0.5) - (255 + -1))}
=== function f861()
{((1 + 65536) + (1 - 16777217.0))}
=== function f862()
{(255 * 0)}
=== function f863()
{(LIST_RANGE(((small, large) - (red, small)), 2, 3) ^ (LIST_MAX(mixed) ^ LIST_MIN((small, large))))}
=== function f864()
{(sizes - LIST_ALL(red))}
=== function f865()
{((LIST_RANDOM((small, large)) + LIST_RANDOM(())) ^ ((sizes - blue) - (blue + mixed)))}
=== function f866()
{(-aFloat >= INT(-> there))}
=== function f867()
{(INT(2) != (1 * 0.0))}
=== function f868()
{((0.1 / 65536) % POW(-1, 0.5))}
=== function f869()
{CEILING((-2.5 / 1000000))}
=== function f870()
{(INT(mixed) <= ((small, large) - Size.small))}
=== function f871()
{(mixed + LIST_ALL(red))}
=== function f872()
{(0 > -7)}
=== function f873()
{-anInt}
=== function f874()
{(1000000 - 65536)}
=== function f875()
{(Colour(2) || (16777217.0 * 16777217.0))}
=== function f876()
{((red, small) + colours)}
=== function f877()
{((sizes + sizes) + 2)}
=== function f878()
{(-2147483647 % 2147483647)}
=== function f879()
{0}
=== function f880()
{(10 / 2)}
=== function f881()
{0}
=== function f882()
{LIST_MIN(Size.small)}
=== function f883()
{(3.14159 % 1000000)}
=== function f884()
{(0 / -2147483647)}
=== function f885()
{(mixed + sizes)}
=== function f886()
{("hello world" && "hello world")}
=== function f887()
{(LIST_RANGE(LIST_ALL(red), 2, 2) != MIN((small, large), 255))}
=== function f888()
{((red, green) + colours)}
=== function f889()
{(((colours + colours) + (blue ^ (red, green))) ^ ((blue + 2) + LIST_RANGE((), blue, (red, small))))}
=== function f890()
{((small, large) - 2)}
=== function f891()
{0}
=== function f892()
{((-2147483647 - 0.0) - (-2.5 - -1))}
=== function f893()
{((((red, green) + 2) + LIST_INVERT((red, small))) ^ (LIST_MIN(mixed) ^ (LIST_ALL(red) + (small, large))))}
=== function f894()
{(10 && -1)}
=== function f895()
{(3 <= "")}
=== function f896()
{Colour(1)}
=== function f897()
{((2 + 3.14159) >= (-0.3 != aString))}
=== function f898()
{(((3.14159 + 100000.0) * (1.0 + 16777217.0)) * (((1000000.0 * 12345.0) + -2.5) - (255 / anInt)))}
=== function f899()
{0}
=== function f900()
{(((red, green) + 2) - LIST_RANGE((red, green), (small, large), 3))}
=== function f901()
{not ("1" != "2.5")}
=== function f902()
{FLOOR((65536 % 1000000))}
=== function f903()
{((2 / 16777217.0) - FLOAT(3))}
=== function f904()
{((10 + 1234567.0) % (1000000 / 2147483647))}
=== function f905()
{(aFloat * 1234567.0)}
=== function f906()
{not "2.5"}
=== function f907()
{LIST_VALUE((colours - (red, small)))}
=== function f908()
{((3 + 2) + (65536 * 2))}
=== function f909()
{(0 + -0.3)}
=== function f910()
{((small, large) + LIST_ALL(red))}
=== function f911()
{(3.14159 % 2)}
=== function f912()
{(0.00001 % -2147483647)}
=== function f913()
{0}
=== function f914()
{0}
=== function f915()
{(-0.3 != 2)}
=== function f916()
{LIST_MIN((colours + (red, green)))}
=== function f917()
{((0.1 - 0.5) && RANDOM(0, 100))}
=== function f918()
{(((red, small) + 1) == (() - ()))}
=== function f919()
{((10 != (small, large)) != (0 % 255))}
=== function f920()
{((() - (red, small)) + LIST_ALL(()))}
=== function f921()
{((() + ()) + (() - LIST_ALL(red)))}
=== function f922()
{((((1000000.0 * 12345.0) / 0.0) - MIN(0.1, 10)) / ((0.00001 + -1) + FLOOR(10)))}
=== function f923()
{LIST_RANDOM((colours - 1))}
=== function f924()
{0}
=== function f925()
{(LIST_RANDOM((colours ^ ())) + (((small, large) - Size.small) + ((small, large) - (red, small))))}
=== function f926()
{(colours - 3)}
=== function f927()
{(RANDOM(1, 1) && Colour(1))}
=== function f928()
{(((red, green) + 2) <= (0.00001 ? -0.3))}
=== function f929()
{(1000000 % 0.5)}
=== function f930()
{(((1.0 % 1.0) - CEILING(1.0)) != (FLOAT(-2.5) + POW(-7, 2)))}
=== function f931()
{0}
=== function f932()
{LIST_VALUE(((red, small) + (red, small)))}
=== function f933()
{INT((100000.0 + (1000000.0 * 12345.0)))}
=== function f934()
{(POW(16777217.0, -1) < (10 + 255))}
=== function f935()
{(MAX((3 * -0.3), FLOAT(1000000)) / MAX((3.14159 / -0.3), (0 + 16777217.0)))}
=== function f936()
{(16777217.0 % 0.0001)}
=== function f937()
{("2.5" ? "hello world")}
=== function f938()
{(("a" ? "hello world") && (colours - 1))}
=== function f939()
{LIST_RANGE((), LIST_ALL(red), 3)}
=== function f940()
{LIST_ALL(sizes)}
=== function f941()
{0}
=== function f942()
{LIST_COUNT(((red, green) - LIST_ALL(red)))}
=== function f943()
{0}
=== function f944()
{(-2.5 / 10)}
=== function f945()
{INT(((-1 - (1000000.0 * 12345.0)) + CEILING(3.14159)))}
=== function f946()
{("a" !? aFloat)}
=== function f947()
{(() + LIST_ALL(red))}
=== function f948()
{(Size.small >= true)}
=== function f949()
{("a" !? "hello world")}
=== function f950()
{LIST_ALL((mixed + LIST_ALL(red)))}
=== function f951()
{(LIST_COUNT(colours) / (-1 && 255))}
=== function f952()
{(red > "2.5")}
=== function f953()
{(((10 / 0.5) / CEILING(-0.3)) % INT((1234567.0 + -1)))}
=== function f954()
{(((255 - -2147483647) / (1.0 % 1)) + ((65536 - -1) / (0.1 - -7)))}
=== function f955()
{LIST_VALUE(LIST_RANGE(colours, 1, 3))}
=== function f956()
{POW((1234567.0 - 10), 3)}
=== function f957()
{(10 ^ Size.small)}
=== function f958()
{LIST_ALL(colours)}
=== function f959()
{((red + (small, large)) ^ ((red, green) + 1))}
=== function f960()
{(colours <= (small, large))}
=== function f961()
{((LIST_INVERT(LIST_ALL(red)) ^ (blue - mixed)) - (((small, large) + sizes) ^ LIST_ALL(mixed)))}
=== function f962()
{(-7 <= 0.0)}
=== function f963()
{((((small, large) ^ mixed) != LIST_VALUE((red, small))) ^ (LIST_ALL(red) + 3))}
=== function f964()
{(() + 1)}
=== function f965()
{((0.1 / anInt) + (2147483647 + 10))}
=== function f966()
{(LIST_RANGE((red ^ red), 2, 3) - 1)}
=== function f967()
{INT(LIST_ALL(red))}
=== function f968()
{(colours - red)}
=== function f969()
{("2.5" <= "B")}
=== function f970()
{((-0.3 * aFloat) <= ((1000000.0 * 12345.0) !? 2))}
=== function f971()
{(65536 % -1)}
=== function f972()
{(0 || 1)}
=== function f973()
{-aFloat}
=== function f974()
{(2147483647 % 1)}
=== function f975()
{MIN(2, 16777217.0)}
=== function f976()
{(3.14159 + 65536)}
=== function f977()
{RANDOM(0, 1)}
=== function f978()
{(0.0 >= 2)}
=== function f979()
{(-2.5 % 0.0)}
=== function f980()
{LIST_VALUE(sizes)}
=== function f981()
{((mixed - LIST_ALL(red)) <= (255 - 255))}
=== function f982()
{((MIN(2, -1) % (0.00001 / aFloat)) * ((anInt * 0.1) - (-2147483647 - 16777217.0)))}
=== function f983()
{(0 > 2)}
=== function f984()
{((1000000 + 0) / MIN(0.0001, 1.0))}
=== function f985()
{0}
=== function f986()
{MIN(2, 65536)}
=== function f987()
{(true && -2147483647)}
=== function f988()
{(2147483647 == -0.3)}
=== function f989()
{(("1" > "2.5") - ((16777217.0 || LIST_ALL(red)) && MIN(3, aBool)))}
=== function f990()
{("1" && "hello world")}
=== function f991()
{(((small, large) == Size.small) || LIST_INVERT(colours))}
=== function f992()
{FLOOR(((1000000.0 * 12345.0) / -7))}
=== function f993()
{(((small, large) ^ ()) ^ ((red, small) + blue))}
=== function f994()
{((1234567.0 + 16777217.0) - (100000.0 * -0.3))}
=== function f995()
{(FLOOR(CEILING(-7)) * ((65536 * 0.5) * MIN(255, (1000000.0 * 12345.0))))}
=== function f996()
{not -1}
=== function f997()
{LIST_RANGE((LIST_RANDOM((red, green)) + LIST_ALL(sizes)), (small, large), mixed)}
=== function f998()
{(MIN((0 % 1.0), (0.0 + -1)) / ((0 - 255) / (0 % 65536)))}
=== function f999()
{(LIST_MIN(LIST_ALL(red)) + ((red, green) - 2))}
