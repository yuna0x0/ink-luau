---
title: Rojo와 다른 편집기
description: ink 파일을 디스크에 두고 다른 편집기에서 편집한 뒤 Rojo로 플레이스에 빌드합니다.
sidebar:
  order: 6
---
편집기의 프로젝트는 `ServerStorage > InkStories`에 있는 폴더입니다. [Rojo](https://rojo.space) 프로젝트는 같은 폴더를 파일에서 빌드할 수 있으므로 스토리를 다른 편집기에서 작성할 수 있습니다.

## 파일

```text
default.project.json
main.ink.json
story/main.ink
story/chapter.ink
```

한 스토리의 ink 파일은 한 폴더에 두세요. `INCLUDE chapter.ink`는 파일을 이름으로 찾습니다.

파일은 UTF-8로 저장하세요. 줄 끝은 LF와 CRLF 모두 가능하며, 맨 앞의 바이트 순서 표시(BOM)도 허용됩니다. Rojo는 다른 인코딩의 텍스트 파일을 거부합니다.

## 프로젝트 파일

```json
{
	"name": "story",
	"syncRules": [
		{ "pattern": "*.ink", "use": "text", "suffix": "" },
		{ "pattern": "*.ink.json", "use": "text", "suffix": ".ink.json" }
	],
	"tree": {
		"$className": "DataModel",
		"ServerStorage": {
			"InkStories": {
				"$className": "Folder",
				"$attributes": { "InkStoriesRoot": true },
				"Story": {
					"$className": "Folder",
					"$attributes": { "InkProject": true, "InkProjectVersion": 1, "InkMain": "main.ink" },
					"Sources": { "$path": "story" },
					"Compiled": { "$path": "main.ink.json" }
				}
			}
		}
	}
}
```

- `"suffix": ""`는 각 파일의 이름에 `.ink`를 유지합니다. 이 값이 없으면 Rojo가 개체 이름을 `main`과 `chapter`로 지정하고, 편집기가 프로젝트를 열 수 없습니다.
- `InkMain`은 메인 파일의 이름입니다.
- `Compiled`는 게임이 실행하는 스토리입니다. 이 항목이 없으면 플레이스에는 ink 파일만 들어갑니다. 편집기에서 프로젝트를 열고 **프로젝트를 플레이스에 저장**을 선택하면 스토리가 빌드됩니다.

## 빌드

```sh
ink-luau compile -o main.ink.json story/main.ink
rojo build -o game.rbxl
```

첫 번째 명령은 [명령줄](../../guides/command-line/)에서 설명합니다. 파일을 변경한 뒤에는 두 명령을 다시 실행하세요.

Studio의 편집기에서 저장한 스토리는 플레이스를 변경하며 파일은 변경하지 않습니다.

## 실시간 동기화

```sh
rojo serve
```

Studio에서 Rojo 플러그인을 연결합니다. 파일에 저장한 변경 사항은 플레이스에 반영되고, 편집기에서 열려 있는 프로젝트도 이를 따라갑니다. 편집기에서 저장하지 않은 텍스트는 그대로 남습니다. 같은 파일이 편집기와 디스크 양쪽에서 변경되면 편집기는 텍스트를 로컬 초안으로 보관합니다.

프로젝트가 열려 있는 동안에는 이런 변경 후에 편집기가 새 빌드를 `Compiled`에 기록합니다. Studio는 이를 한 단계로 실행 취소할 수 있습니다. 빌드는 저장된 파일로 만들어집니다. 편집기의 저장하지 않은 텍스트는 포함되지 않습니다. 컴파일되지 않는 파일은 저장된 빌드를 그대로 둡니다. 이 동작을 끄려면 편집기 설정에서 **외부 변경 후 다시 빌드**를 선택 해제하세요.

**저장됨. 게임은 이전 빌드 사용** 상태는 `Compiled`가 ink 파일보다 오래되었다는 뜻입니다. 컴파일 명령을 다시 실행하세요. 프로젝트 파일에 `Compiled` 항목이 없으면 **프로젝트를 플레이스에 저장**을 선택하세요.

Rojo는 연결할 때 편집기가 저장한 내용을 파일 내용으로 덮어씁니다. 유지하려는 변경은 파일에서 하세요. 프로젝트 파일에 `Compiled` 항목이 있으면 이것도 포함됩니다.
