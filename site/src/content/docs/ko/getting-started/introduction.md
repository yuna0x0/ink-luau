---
title: 소개
description: ink와 ink-luau가 무엇인지, 프로젝트에 무엇이 필요한지 설명합니다.
sidebar:
  order: 1
---

[ink](https://www.inklestudios.com/ink/)는 선택지가 있는 스토리를 쓰기 위한 inkle의 스크립트 언어입니다. 스토리는 하나의 텍스트 파일이며, 분기와 변수, 로직도 이 파일에 들어 있습니다.

```ink
The last ferry of the day waits at the pier.
* [Go aboard] You step onto the deck.
* [Wait] The ferry leaves without you.
- -> END
```

ink-luau는 커뮤니티에서 ink 컴파일러와 런타임을 Luau로 이식한 것입니다. 게임은 스토리에서 다음 줄과 현재 선택지를 받아 어떻게 표시할지 결정합니다.

## 무엇을 사용할까

| 목적 | 사용할 것 |
| --- | --- |
| Luau 프로그램에서 스토리 플레이 | [ink 모듈](../../guides/play/) |
| Roblox Studio에서 스토리 작성 | [Studio 플러그인](../../roblox/studio-plugin/) |
| Roblox 게임에서 대화 실행 | [InkRoblox](../../roblox/games/)(ink 모듈 포함) |
| TypeScript로 게임 작성 | [npm 패키지](../../roblox/roblox-ts/) |
| 명령줄에서 스토리 컴파일 | [Lune 명령](../../guides/command-line/) |

## 호환성

- 이 이식판은 ink 1.2.1에 커밋 하나([`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b))를 더한 버전을 따릅니다.
- inklecate나 Inky로 컴파일한 스토리는 형식 버전이 18에서 21 사이이면 불러올 수 있습니다.
- 저장 데이터는 공식 런타임의 형식 버전 10을 사용합니다.
- ink 모듈은 Luau 표준 라이브러리만 사용합니다. Roblox Studio, Lune, Luau 명령줄에서 테스트합니다.

## 다음 단계

- 라이브러리를 [설치](../installation/)한 다음 [첫 스토리를 만들어 보세요](../first-story/).
- ink가 처음이라면 [ink 둘러보기](../tour/)를 읽거나 [플레이그라운드](../../playground/)를 열어 보세요.
