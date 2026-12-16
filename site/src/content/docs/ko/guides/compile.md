---
title: 스토리 컴파일하기
description: ink 소스를 컴파일하고, 오류를 처리하고, 다른 파일을 포함합니다.
sidebar:
  order: 1
---

```luau
local compiler = ink.Compiler.new(source, { sourceFilename = "ferry.ink" })
local story = assert(compiler:Compile())
local json = story:ToJson()
```

`Compile`은 바로 플레이할 수 있는 [`Story`](../../reference/story/)를 반환합니다. `ToJson`은 컴파일된 스토리를 공식 컴파일러의 형식으로 반환하므로 다른 ink 런타임에서도 불러올 수 있습니다.

모든 옵션은 [API 레퍼런스](../../reference/compiler/#compileroptions)에 있습니다.

## 오류와 경고

핸들러가 없으면 소스의 오류는 Luau 오류로 발생합니다. `errorHandler`를 전달하면 메시지가 핸들러로 전달되고, 오류가 있으면 `Compile`은 `nil`을 반환합니다.

```luau
local compiler = ink.Compiler.new(source, {
	sourceFilename = "ferry.ink",
	errorHandler = function(message, severity)
		print(message) -- ERROR: 'ferry.ink' line 4: ...
	end,
})
```

심각도는 `"Error"`, `"Warning"`이며, `TODO:` 줄은 `"Author"`입니다. 컴파일러는 첫 번째 오류에서 멈춥니다.

## 다른 파일 포함하기

라이브러리는 파일을 직접 읽지 않습니다. `INCLUDE`를 사용하려면 메서드가 두 개 있는 `fileHandler`를 전달하세요.

```luau
local files = {
	["main.ink"] = "INCLUDE shop.ink\n-> shop",
	["shop.ink"] = "=== shop ===\nThe shop is closed.\n-> END",
}

local compiler = ink.Compiler.new(files["main.ink"], {
	sourceFilename = "main.ink",
	fileHandler = {
		-- INCLUDE 뒤의 이름을 경로나 키로 바꿉니다
		ResolveInkFilename = function(_, name)
			return name
		end,
		LoadInkFileContents = function(_, key)
			return files[key]
		end,
	},
})
```

[`compile` 명령](../command-line/#compile)과 [Studio 플러그인](../../roblox/studio-plugin/)은 이 작업을 대신 처리합니다.

## 모든 방문 횟수 세기

컴파일된 스토리는 스토리에서 방문 횟수를 사용하는 knot과 stitch의 방문만 셉니다. 게임에서 [`VisitCountAtPathString`](../../reference/story-state/#visitcountatpathstring)으로 횟수를 읽는다면 `countAllVisits = true`로 설정하세요.
