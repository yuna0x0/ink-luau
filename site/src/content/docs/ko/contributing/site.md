---
title: 이 사이트
description: 문서와 플레이그라운드를 개발하는 방법을 설명합니다.
sidebar:
  order: 5
---

이 사이트는 [Astro](https://astro.build)와 [Starlight](https://starlight.astro.build)로 만들었습니다. Node 22.12 이상과 [pnpm](https://pnpm.io)이 필요합니다.

```sh
cd site
pnpm install
pnpm dev
```

| 명령 | 용도 |
| --- | --- |
| `pnpm dev` | 컴퓨터에서 사이트를 실행하고 페이지의 변경 사항을 반영 |
| `pnpm build` | 사이트를 `site/dist`에 생성 |
| `pnpm test` | 플레이그라운드의 엔진을 실행하고, 번역과 빌드된 사이트의 링크를 검사 |
| `pnpm run deploy` | 사이트를 빌드하고 테스트한 뒤 게시. 관리자용이며 먼저 `pnpm wrangler login` 필요 |

## 페이지

- 가이드는 `site/src/content/docs`에 있습니다.
- `reference`의 페이지는 `tools/reference.mjs`가 `modules/ink/src`, `modules/roblox/src`, `modules/ink/index.d.ts`의 타입과 주석으로 생성합니다. 페이지가 아니라 원본의 주석을 변경하세요. 페이지를 다시 생성하려면 `pnpm prepare-files`를 실행하세요.
- 다른 페이지로 연결할 때는 `../../guides/play/` 같은 상대 주소를 사용하세요.

## 번역

사이트는 Roblox Studio와 같은 언어를 지원합니다. API 레퍼런스는 영어로만 제공됩니다.

- 페이지는 `site/src/content/docs/ja`처럼 언어별 폴더에 있습니다. 번역이 없는 페이지는 영어로 표시됩니다.
- 헤더, 푸터, 플레이그라운드의 텍스트는 `site/src/content/i18n`에 있습니다.
- 플레이그라운드의 스토리는 `site/src/playground/examples`에 있습니다.
- knot, divert 같은 ink 용어는 영어로 둡니다. 코드는 주석을 제외하고 모든 언어에서 같습니다.
- 영어 페이지를 변경하면 번역도 변경하세요. `node tools/translations.mjs ja`는 한 언어의 제목, 코드, 링크, 목록을 영어 페이지와 비교합니다.

번역은 AI로 작성했으며 원어민의 검토를 받지 않았습니다. 수정 제안을 환영합니다.

## 플레이그라운드

`tools/engine.mjs`는 `modules/ink/src`의 모듈과 Luau 공식 웹 빌드를 하나의 스크립트로 합칩니다. 웹 빌드는 한 번만 다운로드하며 체크섬으로 검증합니다. 브라우저의 워커가 이 스크립트로 스토리를 컴파일하고 플레이하며, 변경할 때마다 같은 선택지를 다시 고릅니다.
