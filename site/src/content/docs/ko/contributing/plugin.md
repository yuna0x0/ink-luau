---
title: Studio 플러그인
description: 플러그인과 플러그인의 번역을 개발하는 방법을 설명합니다.
sidebar:
  order: 4
---

## 빌드

```sh
rojo build plugin.project.json -o InkStudio.rbxm
```

파일을 Studio의 로컬 Plugins 폴더에 복사하세요. 강조 표시, 제안, 미리 보기처럼 Studio API를 사용하지 않는 부분은 `plugin/core`에 있으며, 테스트는 `tests/authoring.luau`에 있습니다. 나머지는 Studio에서 밝은 테마와 어두운 테마, 그리고 가장 작은 창 크기로 직접 확인하세요.

## 번역

각 언어는 `plugin/core/languages`에 있는 파일 하나이며, 키는 `en.luau`와 같습니다.

- 번역을 수정하려면 해당 언어의 파일을 변경하세요.
- 언어를 추가하려면 `en.luau`를 복사해 로캘 이름을 붙이고 `plugin/core/Language.luau`의 `Language.all`에 추가하세요.
- 텍스트의 `{name}`은 그대로 두세요. 이 부분은 값으로 바뀝니다.
- knot, divert 같은 ink 용어는 영어로 둡니다.

테스트는 모든 언어에 모든 키와 값이 있는지 확인합니다. 번역은 AI로 작성했으며 원어민의 검토를 받지 않았습니다. 수정 제안을 환영합니다.
