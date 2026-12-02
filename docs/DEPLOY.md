# iOS 배포 (Codemagic → TestFlight)

Mac 없이 Codemagic이 iOS 앱을 빌드해 App Store Connect에 올리고, iPhone의 TestFlight 앱으로 받는다.
설정은 저장소 맨 위 `codemagic.yaml`.

```
v1.0.0 태그 push ──▶ Codemagic: 테스트 → IPA 빌드(서명) → App Store Connect 업로드
                                                         │ 5~30분 처리
                                                         ▼
                                            iPhone TestFlight 앱에서 설치
```

| 항목 | 값 | 범위 |
|---|---|---|
| App Store Connect API 키 (Codemagic 이름) | `maeum_book_asc` | 팀 전체 (한 번만) |
| 배포 인증서 | Apple Distribution | 팀 전체 (1년마다 갱신) |
| 번들 ID | `com.yeogicon.app` (업로드 후에는 바꿀 수 없음) | 이 앱 |
| 프로비저닝 프로파일 | `yeogicon_appstore` → Codemagic 참조 이름 `yeogicon_appstore` | 이 앱 |

세 사이트를 오간다.

| 사이트 | 주소 | 하는 일 |
|---|---|---|
| Apple Developer | developer.apple.com/account → Certificates, Identifiers & Profiles | 인증서 · 번들 ID · 프로파일 |
| App Store Connect | appstoreconnect.apple.com | API 키 · 앱 등록 · TestFlight |
| Codemagic | codemagic.io | 빌드 · 서명 파일 보관 |

---

## A. 팀 전체 — 한 번만 (이미 했으면 건너뜀)

### A-1. Apple Developer Program 가입
developer.apple.com → Account → 가입 (유료, 1년 단위). 가입돼 있어야 아래 메뉴가 모두 열린다.

### A-2. App Store Connect API 키 만들기
Codemagic이 내 대신 Apple에 접속(인증서 · 프로파일 조회, 업로드)할 때 쓰는 열쇠.

1. App Store Connect → **사용자 및 액세스** → **통합** 탭 → **App Store Connect API** → 팀 키 → **+**
2. 이름 `Codemagic`, 액세스 **App Manager** → 생성
3. 목록에서 **API 키 다운로드** → `AuthKey_XXXXXXXXXX.p8`
   - ⚠️ **한 번만** 받을 수 있다. `C:\Users\dnjsd\keys\apple-asc\`에 두고 USB · 클라우드에 백업
4. 같은 화면의 **Issuer ID**(긴 문자열)와 키의 **Key ID**(10자리)를 적어 둔다

### A-3. Codemagic에 API 키 등록
1. codemagic.io → GitHub 계정으로 가입 · 로그인
2. 왼쪽 아래 Personal Account(또는 Team) → **Settings** → **Integrations** → **Developer Portal** → Connect
3. API key name **`maeum_book_asc`** (`codemagic.yaml`의 `app_store_connect:` 값과 같아야 함), Issuer ID, Key ID 입력, `.p8` 파일 올리기 → Save

### A-4. 배포 인증서 (Certificates) 등록
앱을 "이 팀이 만든 것"이라고 서명하는 인증서. 팀에 하나면 모든 앱이 같이 쓴다. 1년마다 만료.

**먼저 확인**: Apple Developer → **Certificates**에 Type `Distribution`(Apple Distribution), 만료일이 남은 것이 있고
Codemagic → **Code signing identities → iOS certificates**에도 같은 것이 있으면 → 할 일 없음, A-5로.

없으면 아래 둘 중 하나. (Apple 사이트의 기본 안내는 Mac 키체인을 쓰라고 하지만 Mac이 없으므로)

**방법 1 — Codemagic이 만들어 등록 (추천)**
1. Codemagic → Code signing identities → **iOS certificates** → **Generate certificate**
2. App Store Connect API key `maeum_book_asc`, Certificate type **Apple Distribution**, Reference name `apple_distribution_2026`
3. **Generate** → Codemagic이 개인 키 + 인증서를 만들어 **Apple Developer Certificates에 자동 등록**하고 자기 쪽에도 저장
4. 만든 인증서의 **Download** → `.p12` 파일과 비밀번호를 받아 백업
   (파일은 `C:\Users\dnjsd\keys\apple-distribution\`, 비밀번호는 비밀번호 관리자. 파일 · 채팅 · Git에 적지 않음)
5. Apple Developer → Certificates 목록에 새 인증서가 보이는지 확인

**방법 2 — Apple Developer 사이트에서 직접 등록 (Windows, Git Bash의 openssl 사용)**
1. 키 폴더에서 개인 키와 인증서 요청 파일(CSR)을 만든다
   ```bash
   cd /c/Users/dnjsd/keys/apple-distribution
   openssl genrsa -out dist.key 2048
   # MSYS_NO_PATHCONV=1: Git Bash가 "/emailAddress=..."를 파일 경로로 바꿔 버리는 것을 막는다
   MSYS_NO_PATHCONV=1 openssl req -new -key dist.key -out dist.csr -subj "/emailAddress=<Apple 계정 이메일>/CN=<이름>/C=KR"
   ```
2. Apple Developer → **Certificates** → **+** → **Apple Distribution** → Continue → `dist.csr` 올리기 → Continue → **Download** (`distribution.cer`)
3. 받은 인증서와 개인 키를 합쳐 `.p12`로 만든다 (비밀번호를 물으면 새로 정해 비밀번호 관리자에 저장)
   ```bash
   openssl x509 -in distribution.cer -inform DER -out dist.pem -outform PEM
   openssl pkcs12 -export -legacy -inkey dist.key -in dist.pem -out dist.p12
   ```
4. Codemagic → Code signing identities → iOS certificates → **Upload certificate** → `dist.p12` + 비밀번호, Reference name `apple_distribution_2026`
5. `dist.key`는 인증서의 짝이라 잃으면 다시 만들어야 한다 → 폴더째 백업

**주의**
- 팀당 배포 인증서 수에 한도가 있다(보통 2~3개). 한도면 Certificates에서 **안 쓰는 것**을 Revoke 후 다시
- 인증서를 새로 만들거나 Revoke하면 그 인증서로 만든 프로파일은 무효 → 앱마다 B-2 · B-5를 다시 (maeum_book 포함)
- 이미 App Store에 나간 앱은 인증서가 만료 · 취소돼도 그대로 동작. 새 빌드를 올릴 때만 유효한 인증서가 필요

---

## B. 이 앱 — 한 번만

### B-1. 번들 ID 등록 (Identifiers)
Apple Developer → **Identifiers** → **+** → **App IDs** → Continue → **App** → Continue
→ Description `yeogicon`, Bundle ID **Explicit** `com.yeogicon.app` → Capabilities는 체크 없이 → Continue → **Register**

### B-2. 프로비저닝 프로파일 (Profiles)
"이 인증서로 서명한, 이 번들 ID 앱을 App Store에 올려도 된다"는 허가서.

Apple Developer → **Profiles** → **+** → Distribution의 **App Store Connect** → Continue
→ App ID `com.yeogicon.app` → Continue → A-4의 **Apple Distribution** 인증서 선택 → Continue
→ Provisioning Profile Name `yeogicon_appstore` → **Generate** (파일은 받지 않아도 됨, B-5에서 Codemagic이 가져감)

### B-3. App Store Connect에 앱 만들기
App Store Connect → **앱** → **+** → **신규 앱**
- 플랫폼 iOS, 이름 `여기콘` (App Store 전체에서 겹치면 안 됨)
- 기본 언어 한국어, 번들 ID `com.yeogicon.app` (B-1을 해야 목록에 나옴), SKU `yeogicon`, 사용자 액세스 전체 액세스 → 생성
- 만든 뒤 **앱 정보 → 일반 정보 → Apple ID**(숫자)를 `codemagic.yaml`의 `APP_STORE_APPLE_ID`에 넣는다

### B-4. Codemagic에 앱 추가
Codemagic → **Apps** → **Add application** → GitHub → 저장소 `cwi112/app-yeogicon` → 프로젝트 종류 **Flutter App**
→ 설정 방식은 **codemagic.yaml** 사용

### B-5. 프로파일 가져오기
Codemagic → Personal Account(또는 Team) → **Code signing identities** → **iOS provisioning profiles**
→ **Fetch profiles** → `yeogicon_appstore` 체크 → Reference name `yeogicon_appstore` → Save
- 목록에 인증서 연결이 정상(초록)이어야 한다. 경고가 뜨면 A-4 인증서가 Codemagic에 없거나 다른 인증서로 프로파일을 만든 것

### B-6. 웹훅 확인
태그 push 소식이 Codemagic에 가야 빌드가 자동으로 시작된다. B-4를 하면 보통 자동으로 생긴다.
```powershell
gh api repos/cwi112/app-yeogicon/hooks --jq '.[].config.url'
```
`api.codemagic.io/hooks/...`가 없으면 Codemagic → 앱 설정 → **Webhooks** → Update webhook

### B-7. 내부 테스터
App Store Connect → 이 앱 → **TestFlight** → 내부 테스트 **+** → 그룹 이름(예: `나`) → 본인 추가.
앱마다 따로 해야 한다. iPhone에는 App Store에서 **TestFlight** 앱을 설치해 같은 Apple 계정으로 로그인해 둔다.

---

## C. 배포하기 (매번)

1. `pubspec.yaml`의 `version` 앞부분을 올린다 (예: `1.0.0+1` → `1.0.1+2`). 첫 배포는 그대로.
   빌드 번호(`+` 뒤)는 Codemagic이 "이미 올라간 번호 + 1"과 비교해 자동으로 맞춘다
2. 커밋 · push 후 태그를 붙여 push

   ```powershell
   git tag v1.0.0
   ```
   ```powershell
   git push origin v1.0.0
   ```
3. Codemagic에서 빌드 진행 확인 (약 10~20분). 성공 후 5~30분 지나면 iPhone **TestFlight** 앱에 새 빌드가 뜬다

태그 없이 해 보려면 Codemagic → 앱 → **Start new build** → 워크플로 `iOS TestFlight`, 브랜치 `main`.

## 실패했을 때

| 메시지 | 원인 · 해결 |
|---|---|
| `No matching profiles found for bundle identifier` | A-4 · B-2 · B-5 중 빠진 것. 프로파일을 만들고 Codemagic에 가져온다 |
| `No valid code signing certificates` / 인증서 관련 | A-4 인증서가 Codemagic에 없거나 만료 → A-4 다시, 이어서 B-2 · B-5 |
| `The bundle version must be higher than the previously uploaded version` | 빌드 번호 중복. `APP_STORE_APPLE_ID`를 넣거나 pubspec의 `+` 뒤 숫자를 올린다 |
| `post-processing failed` | `submit_to_testflight: true`인데 TestFlight 테스트 정보가 비어 있음 |
| 태그를 push했는데 빌드가 안 시작됨 | B-6 (웹훅). 이미 push한 태그는 Start new build → Build tag로 수동 실행 |

## 참고

- 외부 테스터(다른 사람)에게 주려면 TestFlight → 테스트 정보(피드백 이메일, 심사 담당자 연락처)를 채우고 `codemagic.yaml`의 `submit_to_testflight`를 `true`로 (첫 심사 하루 안팎)
- 이 앱은 iPad도 지원하는 설정이라, **App Store 출시**할 때는 iPad 스크린샷도 필요하다. TestFlight에는 필요 없다
- App Store 출시에는 개인정보 처리방침 URL이 필요하다. (처리방침 내용은 출시 전에 정한다)
- 수출 규정(암호화) 질문은 `Info.plist`의 `ITSAppUsesNonExemptEncryption = false`로 미리 답해 두었다
