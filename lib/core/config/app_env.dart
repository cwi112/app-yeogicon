/// 외부 서비스 연결 값. 값은 프로젝트 루트의 .env에서 빌드할 때 넣는다. (.env는 Git에 올리지 않음)
/// 실행: fvm flutter run --dart-define-from-file=.env  (Android Studio 실행 설정 Additional run args에도 같은 옵션)
/// 값을 바꾸면 Hot Reload로는 반영되지 않는다. 앱을 다시 실행한다.
///
/// 새 키를 더할 때: .env · .env.example · 아래 상수 · ensureConfigured 목록 · (CI) 환경 변수 그룹을 같이 고친다.
/// ⚠️ 앱 안에 들어가는 값은 결국 공개된다. 서버 비밀 키(secret key, DB 비밀번호 등)는 .env에도 넣지 않는다.
abstract final class AppEnv {
  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// 네이버 지도 Client ID (네이버 클라우드 콘솔 → Maps → Application → 인증 정보)
  static const String naverMapClientId = String.fromEnvironment('NAVER_MAP_CLIENT_ID');

  /// 카카오 로컬(장소 검색) REST API 키 (카카오 디벨로퍼스 → 앱 → 플랫폼 키 → REST API 키)
  static const String kakaoRestApiKey = String.fromEnvironment('KAKAO_REST_API_KEY');

  /// 개발·스크린샷용 예시 기프티콘을 넣을지 (`--dart-define=SAMPLE_DATA=true`). 저장된 게 하나도 없을 때만 넣는다
  static const bool sampleData = bool.fromEnvironment('SAMPLE_DATA');

  static void ensureConfigured() {
    final missing = <String>[if (apiBaseUrl.isEmpty) 'API_BASE_URL'];
    if (missing.isNotEmpty) {
      throw StateError(
        '환경 값이 없습니다: ${missing.join(', ')}\n'
        '.env 파일을 확인하고 --dart-define-from-file=.env 옵션으로 실행하세요. (.env.example 참고)',
      );
    }
  }
}
