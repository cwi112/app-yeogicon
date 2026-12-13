import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 패키지가 아닌 자원(글꼴·이미지·아이콘)의 라이선스 전문을 오픈소스 라이선스 화면에 등록한다.
/// 새 자원을 넣으면 assets/licenses/에 전문을 두고 아래 목록에 한 줄 더한다.
void registerAssetLicenses() {
  const licenses = <(String, String)>[
    ('Pretendard', 'assets/licenses/OFL-Pretendard.txt'),
    // 주변 매장 탭의 구멍 뚫린 핀 아이콘 (lucide_icons_flutter 글꼴에 들어 있는 원본 아이콘 라이선스)
    ('Lucide', 'assets/licenses/ISC-Lucide.txt'),
  ];
  LicenseRegistry.addLicense(() async* {
    for (final (name, path) in licenses) {
      yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString(path));
    }
  });
}
