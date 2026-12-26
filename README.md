<img src="assets/icon/app_icon.png" width="88" align="right" alt="여기콘 아이콘"/>

# 여기콘

기프티콘을 모아 두고, 근처에서 쓸 수 있는 매장을 찾아 주는 앱입니다. TestFlight로 테스트하며 개발하고 있습니다.

| 내 기프티콘 | 바코드 | 주변 매장 |
|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="220" alt="기프티콘 목록 화면"/> | <img src="docs/screenshots/barcode.png" width="220" alt="바코드 화면"/> | <img src="docs/screenshots/nearby.png" width="220" alt="주변 매장 화면"/> |

화면 속 기프티콘과 바코드는 예시입니다.

## 주요 기능

- 이미지에서 교환처 · 상품명 · 유효기간 · 바코드를 읽어 등록
- 만료 시점별로 묶어 보기, 같은 바코드 중복 등록 막기
- 바코드 화면에서 밝기 자동 조절
- 반경 1km 안에서 쓸 수 있는 매장을 지도에 표시
- 만료 전에 알림(기본 3일 전과 당일), 받은 알림 모아 보기
- 예정: 주변 매장 알림, 공유하기로 등록

## 사용 기술

| 영역 | 기술 |
|---|---|
| 앱 | Flutter, GetX, [getx-starter-kit](https://github.com/cwi112/getx-starter-kit) |
| 데이터 | Drift(SQLite) |
| 이미지 인식 | Google ML Kit(Android), Apple Vision(iOS) |
| 알림 | flutter_local_notifications (서버 없이 휴대폰에 예약) |
| 지도 · 매장 검색 | 네이버 지도, 카카오 로컬 API |
| 배포 | Codemagic → TestFlight |

## 해결한 문제

- **잘못 읽은 바코드**: 다시 그린 바코드를 한 번 더 읽어 원본과 다르면 원본 이미지를 보여 줍니다.
- **이름만 비슷한 매장**: 매장 이름에 브랜드가 들어간 결과만 남깁니다.
- **아이폰에서 앱을 끌 때 충돌**: 충돌 기록으로 지도 패키지의 원인을 찾아 고쳤습니다.

## 실행

```bash
cp .env.example .env    # 네이버 지도 · 카카오 키를 채웁니다
fvm flutter pub get
fvm flutter run --dart-define-from-file=.env
```

## 더 보기

[설계 기록](docs/DESIGN_NOTES.md) · [배포 방법](docs/DEPLOY.md) · [업데이트 소식](docs/RELEASE_NOTES.md)
