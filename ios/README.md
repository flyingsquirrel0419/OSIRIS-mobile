# OSIRIS for iPhone

iOS 17 이상에서 최근 24시간 동안 발생한 규모 2.5 이상 지진을 탐색합니다. 원본 [지진 API](../src/app/api/earthquakes/route.ts)와 같은 [USGS GeoJSON](https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/2.5_day.geojson)을 직접 읽습니다. 서버 설정이나 API 키는 필요 없습니다.

## 실행

Mac에서 Xcode와 XcodeGen을 설치한 뒤 저장소 루트에서 실행합니다.

```sh
cd ios
xcodegen generate
open Osiris.xcodeproj
```

Osiris 스킴에서 iPhone 시뮬레이터를 선택하고 ⌘R로 실행합니다. 실기기는 Signing & Capabilities에서 본인 개발 팀을 선택합니다. 프로젝트 설정은 project.yml에서 수정하고 다시 생성합니다.

## 확인 방법

1. 첫 화면에 USGS 건수와 목록이 표시되면 목록의 첫 지진을 엽니다.
2. 상세 지도의 위치, 규모, 깊이, 시각을 USGS 원문과 비교합니다.
3. 닫기를 누르고 같은 위치의 지도 핀을 눌러 동일한 정보가 보이는지 확인합니다.
4. 오프라인에서 새로고침하면 기존 목록이 유지됩니다. 다시 연결하고 재시도합니다.

Xcode에서 ⌘U를 누르면 두 가지 UI 테스트를 실행합니다. `testBrowse`는 고정 데이터로 지진의 장소와 깊이를 검사합니다. `testLiveFeed`는 USGS에서 받은 첫 번째 지진을 열고 장소가 목록과 일치하는지 확인한 뒤 목록으로 돌아옵니다. 이 테스트에는 인터넷 연결과 최근 지진 기록 한 건 이상이 필요합니다.

앱의 데이터 변환과 네트워크 요청은 ios 폴더에서 별도로 확인할 수 있습니다.

```sh
swiftc App/Quake.swift Checks/Check.swift -o /tmp/osiris-check
/tmp/osiris-check --live
```

네트워크 없이 변환만 검사하려면 --live를 생략합니다.
