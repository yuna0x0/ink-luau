---
title: 설정과 테스트
description: 도구를 준비하고, 테스트를 실행하고, 변경 사항을 확인합니다.
sidebar:
  order: 1
---

```sh
git clone https://github.com/yuna0x0/ink-luau
cd ink-luau
rokit install
```

[Rokit](https://github.com/rojo-rbx/rokit)은 `rokit.toml`에 적힌 버전의 도구를 설치합니다.

## 테스트 실행하기

같은 테스트를 세 가지 환경에서 실행합니다.

```sh
lune run tests/run
luau tests/run.luau
rojo build test.project.json -o test.rbxl
```

Roblox Studio에서 `test.rbxl`을 열고 Run을 누른 다음 Output 창을 확인하세요.

| 테스트 | 실행 방법 |
| --- | --- |
| 서버, 클라이언트, 저장 데이터 | `tests/multiplayer`를 플레이스로, `tests/multiplayer/plugin.project.json`을 로컬 플러그인으로 빌드한 다음 Studio에서 플레이스 열기 |
| Wally, pesde, npm | `python3 tools/check-packages.py` (Python 3.11+) |
| roblox-ts | `pnpm install --frozen-lockfile`과 `pnpm test:roblox-ts`를 실행한 다음 Studio에서 `build/ink-roblox-ts.rbxl` 실행 |
| 커버리지 | `lune run tools/lune/coverage` |

## 변경 사항 확인하기

```sh
stylua --check modules tests tools/lune plugin example starter site/src
selene modules/ink/src tests tools/lune modules/cli/src plugin/core modules/roblox/src/core
luau-lsp analyze --platform standard --ignore "tests/roblox*.luau" --ignore "tests/multiplayer/**" --ignore "tests/registry/**" modules/ink/src tests plugin/core modules/roblox/src/core
```

CI는 이 검사와 Lune 및 Luau 테스트, 모든 모델과 플레이스의 빌드를 실행합니다. Roblox Studio는 실행하지 않으므로 Studio에서 확인한 내용을 풀 리퀘스트에 적어 주세요.

## GitHub 릴리스 파일

`v0.2.0` 이후의 라이브러리 통합 릴리스를 게시하기 전에 다음 파일 6개를 모두 확인하세요.

- `ink.rbxm`, `InkRoblox.rbxm`, `InkDebugger.rbxm`
- `LICENSE`, `THIRD-PARTY-NOTICES.md`, `SHA256SUMS`

InkStudio는 별도로 배포합니다. CLI는 pesde에서, Ferry 예제는 `main`에서 받을 수 있습니다.

## 규칙

- `modules/ink/src`는 Luau 표준 라이브러리만 사용합니다.
- 동작은 공식 컴파일러와 런타임을 따릅니다. inkle의 문서와 다르면 프로그램의 동작을 기준으로 합니다.
- 공개 API를 변경하면 `modules/*/index.d.ts`도 변경하세요. API 레퍼런스는 주석으로 만들어지므로 모든 공개 멤버에 주석이 필요합니다.
- 다른 프로젝트의 코드를 복사하거나 이식하기 전에 `agent/rules/sources.md`를 읽으세요.
