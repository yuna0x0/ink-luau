---
title: 명령줄
description: Lune으로 스토리를 컴파일하고 번역할 텍스트를 모읍니다.
sidebar:
  order: 5
---

**Lune 프로젝트에서**

```sh
pesde add yuna0x0/ink_cli --target lune --dev --alias ink-luau
pesde install
ink-luau compile -o story.json story.ink
ink-luau strings story.json strings.csv
```

저장소에는 [Lune](https://lune-org.github.io/docs)용 명령이 두 개 있습니다. `rokit install`을 실행한 뒤 저장소 폴더에서 실행하세요.

## compile

ink 파일을 JSON으로 컴파일합니다.

```sh
lune run tools/lune/compile ferry.ink
lune run tools/lune/compile -c -o story.json ferry.ink
```

| 옵션 | 의미 |
| --- | --- |
| `-o PATH` | 출력 파일. 기본값은 입력 파일 이름에 `.json`을 붙인 이름 |
| `-c`, `--count-all-visits` | 모든 knot, stitch, 선택지, gather의 방문 횟수를 셈 |

`INCLUDE` 경로는 메인 파일의 폴더를 기준으로 하며, 그 폴더를 벗어날 수 없습니다.

소스 파일은 UTF-8입니다. 줄 끝은 LF와 CRLF 모두 가능하며, 맨 앞의 바이트 순서 표시(BOM)도 허용됩니다. 컴파일러는 `INCLUDE`로 불러오는 파일을 포함하여 바이트 순서 표시가 있는 UTF-16 및 UTF-32 파일도 읽습니다.

## strings

컴파일된 스토리의 텍스트를 Roblox 현지화용 테이블로 모읍니다.

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

스토리를 변경한 뒤에는 다시 실행하세요. 파일에 있는 번역은 유지됩니다. [번역](../../roblox/translations/)을 참고하세요.
