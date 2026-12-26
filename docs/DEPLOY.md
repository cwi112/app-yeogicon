# 배포 파이프라인

> 마음북(`app-maeum-book/docs/DEPLOY.md`)과 같은 방식이다. 스토어 제출(App Store 심사 · Google Play)은 출시 준비 때 마음북의 `STORE_RELEASE.md` · `submit-store.ps1`을 가져온다.
>
> 현재 상태: iOS(Codemagic → TestFlight). Android 배포는 아직 없음.

```
main에 변경 병합
        │
.\scripts\release.ps1 1.0.0
        │
pubspec 버전 올림 → PR → 병합 → 태그 v1.0.0 push
        │
        ▼
Codemagic (codemagic.yaml): 테스트 → IPA → TestFlight 업로드
        │ 5~30분 처리
        ▼
iPhone TestFlight 앱에서 설치 · 업데이트
```

| 단계 | 언제 | 어디서 | 설정 파일 |
|---|---|---|---|
| iOS 테스트 배포 | `v*` 태그 push (수동 실행도 가능) | Codemagic `ios-testflight` | `codemagic.yaml` |
| iOS 심사 제출 | `store-v*` · `store-ios-v*` 태그 push | Codemagic `ios-appstore` | `codemagic.yaml` |

## 새 버전 배포하기

**배포 전에 할 일 (매번, 배포하기로 정한 뒤에)**
1. `docs/RELEASE_NOTES.md` 맨 위에 새 버전 소식을 추가한다. (사용자용 · 이모지 섹션 ✨ 새로워졌어요 / 🛠 고쳤어요)
2. 저장소 맨 위 `release_notes.json`의 `ko` · `en-US` 문구를 같은 내용으로 짧게 바꾼다.
   - Codemagic이 이 파일을 자동으로 읽어 TestFlight **테스트할 내용(What to Test)** 에 넣는다. (App Store 심사 제출 때는 **이번 버전의 새로운 기능**에도)
   - **이모지와 `<` `>`는 쓰지 않는다.** Apple이 409 오류로 거부해서 문구 등록만 실패한다. 구분은 `[새로워졌어요]`처럼 대괄호로, 목록은 `•`로. 4000자 이하.
3. 기획과 화면 설명 문서를 같은 버전으로 고친다. (GitHub에 올리지 않는 문서: `workspace\_shared\projects\app-yeogicon\qa\`)
   - `app-yeogicon_화면기획서`(PPTX · PDF): 바뀐 화면의 캡처와 UI Description, 기능 목록, 화면 흐름, 남은 일, 바뀐 내용 표. `_원본\full.py`를 고치고 `_원본\build.ps1`을 실행한 뒤 모든 쪽을 눈으로 확인한다.
   - `README.md`의 주요 기능과 `docs/DESIGN_NOTES.md`도 바뀐 것이 있으면 고친다.

main에 원하는 변경이 모두 들어간 상태에서:

```powershell
.\scripts\release.ps1 1.0.0
```

- 버전 규칙: `주.부.수` — 버그 수정은 마지막 자리(1.0.**1**), 기능 추가는 가운데(1.**1**.0), 큰 개편은 앞자리(**2**.0.0)
- 빌드 번호(`pubspec.yaml`의 `+` 뒤 숫자)는 스크립트가 매번 1씩 올린다. 손으로 고치지 않는다.
- 스크립트가 Codemagic 빌드가 끝날 때까지 지켜보고 성공 · 실패를 알려 준다. 성공 후 5~30분 뒤 TestFlight 앱에 새 빌드가 뜬다.
- 처음 실행하면 Codemagic 토큰(모든 앱 공용, 이미 저장돼 있으면 안 물음)과 이 앱의 Codemagic 앱 ID를 물어보고 이 PC에 저장한다.
  - 앱 ID: Codemagic에서 yeogicon 앱을 연 주소 `https://codemagic.io/app/<앱 ID>/...`
  - 저장 위치: 사용자 환경 변수 `CODEMAGIC_TOKEN`, `CODEMAGIC_APP_ID_YEOGICON` (마음북은 `CODEMAGIC_APP_ID`)

### 실패했을 때

- **Codemagic 토큰 · 앱 ID가 맞지 않다고 멈춤**: 저장된 값을 지웠으니 다시 실행해서 새로 붙여 넣는다. (아무것도 바꾸기 전에 멈춘다)
- **빌드가 실패했다고 나옴**: 출력된 링크에서 로그를 보고 고친 뒤 **새 버전**으로 다시 배포한다. 같은 태그를 지우고 다시 쓰지 않는다.
  (같은 버전으로 다시 빌드하려면 Codemagic 화면 → Start new build → **Build tag**)

| 메시지 | 원인 · 해결 |
|---|---|
| `No matching profiles found for bundle identifier` | 아래 iOS 4~6번 중 빠진 것 |
| `The bundle version must be higher than the previously uploaded version` | 빌드 번호 중복. `codemagic.yaml`의 `APP_STORE_APPLE_ID`를 넣는다 |
| `post-processing failed` | `submit_to_testflight: true`인데 TestFlight 테스트 정보가 비어 있음 |
| 태그를 push했는데 빌드가 안 시작됨 | 아래 iOS 8번 (웹훅) |

## 처음 한 번만 하는 설정

### 앱 연결 값 (.env)

서버 주소 같은 값은 코드에 적지 않고 프로젝트 루트의 `.env`에서 넣는다. `.env`는 Git에 올라가지 않는다.

- **로컬**: `.env.example`을 복사해 `.env`를 만든다. 실행은 `fvm flutter run --dart-define-from-file=.env` (Android Studio는 Additional run args에)
- **Codemagic**: 아직 서버가 없어 빌드 때 빈 `.env`를 만든다. 서버가 생기면 마음북처럼 앱 → Environment variables → 그룹 `app_env`에 값을 넣고 `scripts/ci/write_env.sh`를 쓰도록 바꾼다.

### iOS (Codemagic)

팀 공용(1~2의 API 키, 4의 배포 인증서)은 마음북 때 이미 만들었다. 이 앱 몫만 하면 된다.

1. Apple Developer: Identifiers에 번들 ID `com.yeogicon.app` 등록 (Description `yeogicon`)
2. App Store Connect: 신규 앱 생성 — 이름 `여기콘`, 기본 언어 한국어, 번들 ID `com.yeogicon.app`, SKU `yeogicon`
   - 만든 뒤 **앱 정보 → 일반 정보 → Apple ID**(숫자)를 `codemagic.yaml`의 `APP_STORE_APPLE_ID`에 넣는다
3. API 키: 팀 키 `codemagic` → Codemagic Developer Portal 이름 **`maeum_book_asc`** (팀 공용, 새로 만들지 않음)
4. 배포 인증서: 팀 공용 Apple Distribution (Codemagic → Code signing identities → iOS certificates에 있음)
5. 프로비저닝 프로파일: Apple Developer → Profiles → + → Distribution **App Store Connect** →
   App ID `com.yeogicon.app` → 4번 인증서 → 이름 `yeogicon_appstore` → Generate
6. Codemagic → Code signing identities → **iOS provisioning profiles** → Fetch profiles →
   `yeogicon_appstore` 선택, reference name `yeogicon_appstore`로 저장
7. Codemagic → Add application → GitHub `cwi112/app-yeogicon` → Flutter App → codemagic.yaml 사용
8. 웹훅: Codemagic → 앱 → 설정 → **Webhooks** → **Update webhook**.
   이게 없으면 태그를 push해도 빌드가 자동으로 시작되지 않는다.
   (확인: `gh api repos/cwi112/app-yeogicon/hooks --jq '.[].config.url'` → `api.codemagic.io/hooks/...`)
9. App Store Connect → 이 앱 → TestFlight → 내부 테스트 그룹을 만들고 본인을 테스터로 추가

`codemagic.yaml`의 `ios_signing`은 6번에서 가져온 프로파일을 번들 ID · 배포 종류로 찾아 쓴다.
인증서는 1년마다 만료되므로, 만료되면 팀 공용 인증서를 새로 만들고 앱마다 5~6번을 다시 한다. (마음북 DEPLOY.md 참고)

### 외부 테스터에게 배포하려면

지금은 `submit_to_testflight: false`라서 **내부 테스터(9번 그룹)만** 새 빌드를 받는다. 외부 테스터가 필요해지면:

1. App Store Connect → TestFlight → **테스트 정보**에서 피드백 이메일, 심사 담당자 이름 · 전화번호 · 이메일 입력
2. `codemagic.yaml`의 `ios-testflight` → `submit_to_testflight`를 `true`로 바꿔 main에 병합

## 참고

- 수출 규정(암호화) 질문은 `Info.plist`의 `ITSAppUsesNonExemptEncryption = false`로 미리 답해 두었다
- App Store 출시에는 개인정보 처리방침 URL, 스크린샷(iPad 지원 설정이라 iPad 포함)이 필요하다. TestFlight에는 필요 없다
