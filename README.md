<img src="assets/icon/app_icon.png" width="96" align="right"/>

# 여기콘

받아 두고 잊어버리는 기프티콘을 모아 두고, 근처에서 쓸 수 있는 매장을 찾아 주는 앱입니다.

기프티콘은 사진첩에 섞여 있다가 유효기간이 지난 뒤에야 발견할 때가 많았습니다. 유효기간 순으로 모아 보고, 지금 있는 곳 근처에서 바로 쓸 수 있으면 좋겠다고 생각해 만들고 있습니다.

![Flutter](https://img.shields.io/badge/Flutter-stable-02569B?logo=flutter&logoColor=white)
![GetX](https://img.shields.io/badge/GetX-4.7-8A2BE2)

## 화면

| 내 기프티콘 | 바코드 | 주변 매장 |
|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="220"/> | <img src="docs/screenshots/barcode.png" width="220"/> | <img src="docs/screenshots/nearby.png" width="220"/> |

화면 속 기프티콘과 바코드는 예시입니다. 지금은 TestFlight로 배포해 테스트하며 개발하고 있습니다.

## 기능

- [x] 기프티콘 목록: 이번 주 · 이번 달처럼 만료 시점별로 묶어 보기, 사용 가능 · 사용함 · 만료 구분
- [x] 이미지로 등록: 갤러리에서 고른 이미지에서 교환처, 상품명, 유효기간, 바코드를 읽어 채우고 원본과 비교
- [x] 직접 입력, 수정, 삭제, 같은 바코드 중복 등록 막기
- [x] 바코드 화면: 화면 밝기 자동 조절, 바코드와 원본 바꿔 보기, 최근 앱 화면에서 바코드 가리기
- [x] 주변 매장 지도: 가진 기프티콘을 쓸 수 있는 매장을 반경 1km에서 찾아 지도와 목록으로 표시
- [ ] 만료 예정 알림
- [ ] 주변 매장 알림
- [ ] 다른 앱에서 공유하기로 등록

## 사용 기술

| 영역 | 사용 기술 |
|---|---|
| 프레임워크 | Flutter, Dart |
| 상태관리 · 화면 이동 | GetX, 직접 만든 [getx-starter-kit](https://github.com/cwi112/getx-starter-kit) |
| 기기 DB | Drift (SQLite) |
| 이미지 인식 | Android는 Google ML Kit, iOS는 Apple Vision (플랫폼 채널로 연결) |
| 지도 · 매장 검색 | 네이버 지도, 카카오 로컬 API, geolocator |
| 배포 | Codemagic (iOS → TestFlight) |

## 만들면서 고민한 것

**바코드가 매장에서 정말 찍힐까**
이미지에서 읽은 번호로 바코드를 다시 그리면 깔끔하지만, 한 글자라도 잘못 읽으면 매장에서 쓸 수 없습니다. 그래서 다시 그린 바코드를 앱이 한 번 더 읽어 원본과 비교하고, 다르면 원본 이미지의 바코드를 보여 줍니다([barcode_drawing.dart](lib/features/gifticon/data/scan/barcode_drawing.dart)).

**이미지는 밖으로 보내지 않기**
기프티콘 이미지는 그대로 돈처럼 쓰일 수 있습니다. 서버로 보내지 않고 휴대폰 안에서만 읽고 저장합니다. 한글 읽기는 iOS 16 이상에서 됩니다.

**이름만 비슷한 매장 걸러 내기**
키워드로 매장을 찾으면 이름이 비슷한 다른 가게까지 나옵니다. 매장 이름에 브랜드가 들어간 결과만 남기고, BBQ와 비비큐처럼 표기가 다른 이름은 같은 브랜드로 처리했습니다.

**아이폰에서 앱을 끌 때 생기던 충돌**
오래 백그라운드에 둔 앱을 끄면 충돌이 났습니다. 충돌 기록과 배포 파일을 대조해 보니 지도 패키지가 위치 아이콘 이미지를 다시 불러오다 멈추고 있었습니다. 위치 추적 방식이 바뀔 때 기본 이미지를 다시 넣지 않도록 고쳤습니다.

## 구조

기능별 폴더로 나누고, 각 기능 안에서 데이터(`data`)와 화면(`presentation`)을 분리했습니다. 화면은 View와 ViewModel로 나눈 MVVM 구조입니다.

```
lib/
├─ app/                 # 앱 시작, 화면 경로, 하단 탭
├─ core/                # 테마, 기기 DB, 설정 값, 라이선스
├─ shared/              # 여러 화면이 같이 쓰는 위젯, 안내 창
└─ features/
   ├─ gifticon/         # 목록, 등록, 바코드 화면, 이미지 인식
   ├─ nearby/           # 주변 매장 지도와 검색
   └─ settings/         # 설정
```

## 실행 방법

```bash
git clone https://github.com/cwi112/app-yeogicon.git
cd app-yeogicon

cp .env.example .env    # 네이버 지도 · 카카오 키를 채웁니다
fvm flutter pub get
fvm flutter run --dart-define-from-file=.env
```

예시 기프티콘을 넣어 보려면 실행할 때 `--dart-define=SAMPLE_DATA=true`를 더합니다. 테스트는 `fvm flutter test`로 돌립니다.

## 배포

`.\scripts\release.ps1 1.0.0`처럼 버전을 지정하면 버전을 올리고 태그를 붙입니다. 태그가 올라가면 Codemagic이 테스트와 빌드를 거쳐 TestFlight에 올립니다. 자세한 흐름은 [docs/DEPLOY.md](docs/DEPLOY.md)에 정리했습니다.

API 키, 서명 키, `.env` 파일은 저장소에 올리지 않습니다.
