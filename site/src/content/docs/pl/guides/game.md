---
title: Łączenie historii z grą
description: Wywołuj grę z historii oraz odczytuj i zmieniaj historię z gry.
sidebar:
  order: 3
---

| Cel | Użyj |
| --- | --- |
| Wywołać grę z historii | [Funkcje zewnętrzne](#external-functions) |
| Określić sposób prezentacji linii | [Tagi](#tags) |
| Współdzielić wartości | [Zmienne](#variables) |
| Zapytać o coś historię | [Funkcje historii](#functions-of-the-story) |

## Funkcje zewnętrzne

Zadeklaruj funkcję w historii. Funkcja ink o tej samej nazwie jest jej funkcją zastępczą tam, gdzie nie ma gry, na przykład w podglądzie:

```ink
EXTERNAL give(item)

* [Take the key]
	~ give("Key")
	You take the key.
- -> END

=== function give(item)
~ return
```

Powiąż funkcję Luau przed pierwszym `Continue`:

```luau
story:BindExternalFunction("give", function(item)
	table.insert(backpack, item)
end)
```

Funkcja otrzymuje argumenty bezpośrednio i może zwrócić liczbę, tekst, wartość logiczną lub listę. Nie powinna wstrzymywać wykonania (yield), ponieważ historia jest w trakcie kroku.

### Funkcje bez skutków

Historia wyprzedza nieco linię, którą pokazuje, aby sprawdzić, czy następny tekst należy do tej samej linii. Domyślnie funkcja zewnętrzna nie jest wywoływana z wyprzedzeniem. Przekaż `true` jako ostatni argument, jeśli funkcja tylko zwraca wartość. Może ona wtedy zostać wywołana wcześniej i więcej niż raz:

```luau
story:BindExternalFunction("coins", function()
	return player.coins
end, true)
```

We wszystkim, co zmienia grę, używaj ustawienia domyślnego.

### Funkcje zastępcze

Ustaw `story.allowExternalFunctionFallbacks = true`, aby używać funkcji ink wszędzie tam, gdzie nic nie powiązano. W przeciwnym razie pierwsze `Continue` zgłasza błąd dla brakującej funkcji.

## Tagi

`currentTags` zawiera tagi bieżącej linii, `choice.tags` tagi wyboru, a `globalTags` tagi z początku historii. Tag to tekst bez ustalonej formy. Często jest to nazwa z wartością:

```ink
The door opens. # sound: door # speaker: Narrator
```

```luau
for _, tag in story.currentTags do
	local key, value = string.match(tag, "^(%w+): (.*)$")
	if key == "sound" then
		playSound(value)
	end
end
```

Tagi mogą zawierać wartości z historii, na przykład `# mood: {mood}`.

## Zmienne

```luau
story.variablesState.health = 10
print(story.variablesState.health)

story:ObserveVariable("health", function(name, value)
	updateHealthBar(value)
end)
```

Ustawiać i obserwować można tylko zmienne, które historia deklaruje za pomocą `VAR` lub `LIST`. Obserwator jest wywoływany raz po `Continue`, z ostatnią wartością.

## Funkcje historii

```luau
local result, text = story:EvaluateFunction("price", "sword")
```

To wywołuje `=== function price(item)` z historii. Druga wartość to tekst wypisany przez funkcję.

## Bezpieczeństwo

- Historia może wywoływać tylko funkcje powiązane przez grę. Runtime nie wykonuje kodu z historii ani z zapisu i nie wyszukuje zmiennych globalnych po nazwie.
- Sprawdzaj argumenty funkcji o trwałych skutkach, tak jak inne dane wejściowe.
- W grze wieloosobowej uruchamiaj historię na serwerze. Zobacz [Gry Roblox](../../roblox/games/).
