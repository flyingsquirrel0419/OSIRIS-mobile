# OSIRIS for iPhone

iOS 17 이상에서 [OSIRIS 공식 모바일 대시보드](https://osirisai.live/)를 WKWebView로 엽니다. 원본 사이트의 모바일 레이아웃, 지도, 검색, 패널을 그대로 사용하므로 별도 로그인이나 API 키가 필요한 기능과 데이터 제공 범위는 사이트 설정을 따릅니다. 앱에 Next.js 서버를 포함하지 않습니다. 인터넷 연결이 필요하며 공식 사이트가 바뀌면 앱 화면도 바뀝니다. Web Bluetooth, 음성 인식, 파일 내보내기 등은 iOS WebKit에서 동작이 제한될 수 있습니다.

설정 앱의 OSIRIS 항목에서 **지진 지도만 표시**를 켜면 SwiftUI와 MapKit으로 구현한 지진 화면으로 시작합니다. 사이트 연결 오류 화면에서도 이 지도를 열 수 있습니다. 최근 24시간 동안 발생한 규모 2.5 이상 지진을 원본 [지진 API](../src/app/api/earthquakes/route.ts)와 같은 [USGS GeoJSON](https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/2.5_day.geojson)에서 직접 읽습니다.

## 실행

Mac에서 Xcode와 XcodeGen을 설치한 뒤 저장소 루트에서 실행합니다.

```sh
cd ios
xcodegen generate
open Osiris.xcodeproj
```

Osiris 스킴에서 iPhone 시뮬레이터를 선택하고 ⌘R로 실행합니다. 실기기는 Signing & Capabilities에서 본인 개발 팀을 선택합니다. 프로젝트 설정은 project.yml에서 수정하고 다시 생성합니다.

GitHub Actions가 만드는 Osiris-unsigned.ipa는 개발용 서명 전 패키지입니다. 실기기 설치에는 Apple 개발자 서명과 해당 기기에 맞는 프로비저닝이 필요합니다.

## 확인 방법

첫 실행에서 지도 아래 LAYERS를 탭하고 LAYERS & STATS 패널을 확인합니다. 다른 패널과 지도 이동을 확인한 다음 설정에서 지진 전용 모드를 켭니다.

1. USGS 건수와 목록이 표시되면 목록의 첫 지진을 엽니다.
2. 상세 지도의 위치, 규모, 깊이, 시각을 USGS 원문과 비교합니다.
3. 닫기를 누르고 같은 위치의 지도 핀을 눌러 동일한 정보가 보이는지 확인합니다.
4. 오프라인에서 새로고침하면 기존 목록이 유지됩니다. 다시 연결하고 재시도합니다.

Xcode에서 ⌘U를 누르면 세 가지 UI 테스트를 실행합니다. `testDashboard`는 공식 사이트에서 레이어 패널을 엽니다. `testBrowse`는 고정 데이터로 지진의 장소와 깊이를 검사합니다. `testLiveFeed`는 USGS에서 받은 첫 번째 지진을 열고 장소가 목록과 일치하는지 확인한 뒤 목록으로 돌아옵니다. 외부 서비스를 사용하는 테스트에는 인터넷 연결과 최근 지진 기록 한 건 이상이 필요합니다.

앱의 데이터 변환과 네트워크 요청은 ios 폴더에서 별도로 확인할 수 있습니다.

```sh
swiftc App/Quake.swift Checks/Check.swift -o /tmp/osiris-check
/tmp/osiris-check --live
```

네트워크 없이 변환만 검사하려면 --live를 생략합니다.
