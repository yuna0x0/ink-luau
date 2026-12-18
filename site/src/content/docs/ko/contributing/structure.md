---
title: 구조
description: 저장소의 어디에 무엇이 있는지 설명합니다.
sidebar:
  order: 2
---

| 폴더 | 내용 |
| --- | --- |
| `modules/ink/src` | 런타임과 `modules/ink/src/compiler`의 컴파일러 |
| `modules/roblox/src` | Roblox 레이어. `modules/roblox/src/core`는 Roblox API를 사용하지 않음 |
| `modules/debugger` | Studio에서 변수 확인 |
| `modules/cli` | 스토리 컴파일 및 번역 내보내기 |
| `starter` | NPC 및 대화 템플릿 |
| `plugin` | Studio 플러그인. `plugin/core`는 Studio API를 사용하지 않음 |
| `example` | 예제 플레이스 |
| `place` | 모든 플레이스가 공유하는 설정 |
| `tests` | 테스트와 스토리 및 예상 결과 |
| `tools` | Lune 명령, C# 참조 프로그램, 기타 스크립트 |
| `site` | 이 사이트 |
| `agent` | 프로젝트의 결정, 조사, 진행 상황 |

## 런타임과 컴파일러

`modules/ink/src/init.luau`는 공개 API를 내보냅니다.

| 모듈 | 용도 |
| --- | --- |
| `Story` | 콘텐츠를 실행하고 공개 메서드를 제공 |
| `StoryState`, `CallStack`, `VariablesState`, `StatePatch` | 플레이어의 진행 상황 |
| `Objects`, `Path`, `Serialisation`, `SimpleJson` | 컴파일된 스토리와 그 JSON |
| `NativeFunctions`, `Numbers`, `SeededRandom` | 연산자, 숫자 타입, .NET과 같은 난수 |
| `InkList`, `ListDefinition`, `ListDefinitions` | 목록 |
| `HostValues` | Luau 값과 ink 값을 서로 변환 |
| `compiler/Parser`, `compiler/Expression`, `compiler/Source` | ink 소스 읽기 |
| `compiler/Weave`, `compiler/Branches`, `compiler/Emitter` | 런타임 객체 생성 |

## 결정

`agent/decisions`에는 API, 숫자 타입, 편집기, Roblox 레이어 같은 큰 결정마다 번호가 붙은 기록이 있습니다. 결정이 바뀌면 새 기록을 추가합니다.
