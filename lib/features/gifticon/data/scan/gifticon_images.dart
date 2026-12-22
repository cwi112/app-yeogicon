import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// 기프티콘 원본 이미지 보관함. 고른 이미지를 앱 폴더에 복사해 두어, 갤러리에서 지워도 남는다.
///
/// 저장소에는 파일 이름만 적는다. 아이폰은 앱을 업데이트하면 앱 폴더의 전체 경로가 바뀌기 때문
class GifticonImages {
  GifticonImages(this._folder);

  final Directory _folder;

  /// 앱 폴더 안의 보관함을 연다. 없으면 만든다
  static Future<GifticonImages> open() async {
    final base = await getApplicationSupportDirectory();
    final folder = Directory('${base.path}/gifticon_images');
    await folder.create(recursive: true);
    return GifticonImages(folder);
  }

  File file(String name) => File('${_folder.path}/$name');

  /// 이미지를 복사해 넣고 파일 이름을 돌려준다. 바코드가 흐려지지 않게 줄이거나 다시 압축하지 않는다
  Future<String> add(String sourcePath) async {
    final dot = sourcePath.lastIndexOf('.');
    final extension = dot > sourcePath.lastIndexOf(RegExp(r'[/\\]')) ? sourcePath.substring(dot).toLowerCase() : '';
    final name = '${const Uuid().v4()}$extension';
    await File(sourcePath).copy(file(name).path);
    return name;
  }

  Future<void> remove(String name) async {
    final f = file(name);
    if (await f.exists()) await f.delete();
  }

  /// 등록하다 만 이미지 정리: [used]에 없는 파일을 지운다. 앱이 켜질 때 한 번
  Future<void> removeUnused(Set<String> used) async {
    await for (final f in _folder.list()) {
      if (f is File && !used.contains(f.uri.pathSegments.last)) await f.delete();
    }
  }
}
