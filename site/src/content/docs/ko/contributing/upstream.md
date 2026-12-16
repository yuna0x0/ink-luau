---
title: 공식 ink와 비교하기
description: 이식판을 inkle의 컴파일러 및 런타임과 비교해 테스트하는 방법을 설명합니다.
sidebar:
  order: 3
---

`tests/stories`의 스토리는 공식 C# 프로그램으로 컴파일하고 플레이한 것입니다. 테스트는 이 이식판의 컴파일된 JSON, 텍스트, 태그, 선택지, 오류, 저장 데이터를 공식 프로그램의 출력과 비교합니다.

## 스토리 추가하기

1. `tests/stories/cases`에 폴더를 추가하고 다른 폴더처럼 `story.ink`를 넣습니다.
2. [ink](https://github.com/inkle/ink)의 복사본을 이 저장소 옆에 두고 `agent/knowledge/upstream.md`에 적힌 커밋으로 맞춥니다.
3. .NET 8 SDK 이상으로 예상 결과를 다시 생성합니다.

   ```sh
   cd tools/reference
   dotnet build -c Release
   dotnet bin/Release/net8.0/ink-reference.dll tests ../../tests
   ```

4. 테스트를 실행합니다.

## 새 버전의 ink 따라가기

`agent/knowledge/upstream.md`에 이식한 커밋과 절차가 적혀 있습니다. 요약하면, 그 커밋 이후 `ink-engine-runtime`과 `compiler`의 변경 사항을 읽고 이식한 다음, 새 동작에 대한 스토리를 추가하고 결과를 다시 생성합니다.
