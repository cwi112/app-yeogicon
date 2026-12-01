import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 패키지가 아닌 자원(글꼴·이미지·아이콘)의 라이선스 전문을 오픈소스 라이선스 화면에 등록한다.
/// 새 자원을 넣으면 assets/licenses/에 전문을 두고 아래 목록에 한 줄 더한다.
void registerAssetLicenses() {
  const licenses = <(String, String)>[
    ('Noto Sans KR', 'assets/licenses/OFL-NotoSansKR.txt'),
  ];
  LicenseRegistry.addLicense(() async* {
    for (final (name, path) in licenses) {
      yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString(path));
    }
  });
}
