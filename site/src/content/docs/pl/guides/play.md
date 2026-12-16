---
title: Odtwarzanie historii
description: Odczytuj linie i wybory, zapisuj postęp i zachowaj płynność gry.
sidebar:
  order: 2
---

```luau
local story = ink.Story.new(json)

while story.canContinue do
	local line = story:Continue()
	print(line, story.currentTags)
end
for _, choice in story.currentChoices do
	print(choice.index, choice.text, choice.tags)
end
story:ChooseChoiceIndex(1)
```

Nazwy są takie jak w runtimie C#, więc obowiązuje także dokument [Running your ink](https://github.com/inkle/ink/blob/master/Documentation/RunningYourInk.md) firmy inkle.

## Różnice względem C#

- Indeks pierwszego wyboru to 1. Zapisy zachowują numery z C#, więc działają w obu wersjach.
- Zdarzenia, takie jak `onError`, są polami, które przechowują jedną funkcję.
- Liczba całkowita z Luau staje się liczbą typu integer w ink. Zobacz [Liczby i listy](../values/).
- `EvaluateFunction` zwraca wynik i wypisany tekst.

## Obsługa błędów

Ustaw `onError`, aby otrzymywać błędy i ostrzeżenia historii. Bez tego `Continue` zgłasza dla nich błąd Luau.

```luau
story.onError = function(message, errorType)
	warn(errorType, message)
end
```

Po `"Error"` bieżący flow historii się zatrzymuje. Po `"Warning"` działa dalej.

## Rozpoczynanie od knotu

`ChoosePathString` przechodzi do knotu lub stitcha. Kolejne argumenty są przekazywane do jego parametrów:

```luau
story:ChoosePathString("shop.counter")
story:ChoosePathString("greet", true, "Mira")
```

## Zapisywanie i wczytywanie

`story.state` to postęp gracza:

```luau
local saved = story.state:ToJson()

local story = ink.Story.new(json)
story.state:LoadJson(saved)
```

Zapis zawiera zmienne, liczby odwiedzin, flow i bieżące wybory, ale nie samą historię. Nieprawidłowy zapis powoduje zgłoszenie błędu i nie zmienia stanu.

:::caution
Wczytuj tylko zapisy, które pochodzą z Twojego własnego magazynu danych. Zapis może ustawić każdą zmienną historii.
:::

## Ograniczanie czasu

Historia może zawierać długie obliczenia albo nieskończoną pętlę. `ContinueAsync` zatrzymuje się po podanej liczbie milisekund i przy następnym wywołaniu kontynuuje tę samą linię:

```luau
-- Raz na klatkę
if story.canContinue then
	story:ContinueAsync(4)
	if story.asyncContinueComplete then
		print(story.currentText)
	end
end
```

`canContinue` ma wartość true, dopóki linia nie jest kompletna.

## Flow

Flow to odrębna pozycja w tej samej historii. Wszystkie flow współdzielą jej zmienne. Mogą to być na przykład dwie rozmowy prowadzone jednocześnie:

```luau
story:SwitchFlow("radio")
story:ChoosePathString("radio_news")
print(story:Continue())
story:SwitchToDefaultFlow()
```
