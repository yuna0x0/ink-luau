// LIST는 상태나 사물의 집합을 담는다
LIST kettle = 차가움, (미지근함), 끓음
LIST things = 컵, 찻잎, 설탕
VAR tray = ()

-> kitchen

=== kitchen ===
주전자: {kettle}. 쟁반 위: {tray:{tray}|없음}.
+ {kettle < 끓음} [주전자를 데운다]
	~ kettle++
	-> kitchen
+ {tray !? 컵} [컵을 집는다]
	~ tray += 컵
	-> kitchen
+ {tray !? 찻잎} [찻잎을 집는다]
	~ tray += 찻잎
	-> kitchen
+ {tray !? 설탕} [설탕을 집는다]
	~ tray += 설탕
	-> kitchen
+ {kettle == 끓음 && tray ? (컵, 찻잎)} [차를 탄다]
	{tray ? 설탕:설탕을 넣어 }차를 탄다.
	-> END
