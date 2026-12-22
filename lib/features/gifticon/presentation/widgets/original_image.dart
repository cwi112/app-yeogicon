import 'dart:io';
import 'dart:math' as math;

import 'package:get/get.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/shared/widgets/app_field_group.dart';
import 'package:yeogicon/shared/widgets/app_top_bar.dart';
import 'package:yeogicon/shared/widgets/privacy_cover.dart';

/// 원본 이미지 위에 얹는 번호 상자
class ImageMark {
  const ImageMark({required this.number, required this.box, this.needsCheck = false});

  final int number;

  /// 이미지 안의 자리 (0~1)
  final Rect box;

  /// 한 번 더 봐 달라는 칸 (노란색)
  final bool needsCheck;
}

/// 기프티콘 원본 이미지. 평소에는 전체를 보여 주고, [focus]를 주면 그 자리를 확대한다.
class OriginalImage extends StatefulWidget {
  const OriginalImage({super.key, required this.file, this.marks = const [], this.focus, this.tight = false});

  final File file;
  final List<ImageMark> marks;

  /// 확대할 자리 (0~1). 없으면 이미지 전체
  final Rect? focus;

  /// 여백 없이 [focus]만 꽉 차게 (바코드를 잘라 보여 줄 때)
  final bool tight;

  @override
  State<OriginalImage> createState() => _OriginalImageState();
}

class _OriginalImageState extends State<OriginalImage> {
  late ImageProvider _provider;
  ImageStream? _stream;
  late final _listener = ImageStreamListener((info, _) {
    final ratio = info.image.height / info.image.width;
    info.dispose();
    if (mounted) setState(() => _ratio = ratio);
  }, onError: (_, _) => mounted ? setState(() => _failed = true) : null);

  /// 세로 ÷ 가로. 이미지를 열기 전에는 null
  double? _ratio;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _open();
  }

  @override
  void didUpdateWidget(OriginalImage old) {
    super.didUpdateWidget(old);
    if (old.file.path != widget.file.path) _open();
  }

  void _open() {
    // 아주 큰 사진도 메모리를 많이 쓰지 않게 줄여서 연다
    _provider = ResizeImage(FileImage(widget.file), width: 2160);
    final stream = _provider.resolve(createLocalImageConfiguration(context));
    if (stream.key == _stream?.key) return;
    _ratio = null;
    _failed = false;
    _stream?.removeListener(_listener);
    _stream = stream..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  /// 화면에 보일 부분. 이미지 가로를 1로 본 좌표
  Rect _window(double ratio, double aspect) {
    final full = math.max(1.0, ratio * aspect);
    final focus = widget.focus;
    if (focus == null) return Rect.fromCenter(center: Offset(0.5, ratio / 2), width: full, height: full / aspect);
    final height = focus.height * ratio;
    final width = widget.tight
        ? math.max(focus.width * 1.14, height * 1.1 * aspect)
        : math.max(math.max(focus.width * 1.25, height * 2.2 * aspect), 0.3).clamp(0.0, full);
    return Rect.fromCenter(
      center: Offset(focus.center.dx, focus.center.dy * ratio),
      width: width,
      height: width / aspect,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return const Center(child: Icon(Icons.broken_image_outlined, size: 32, color: AppColors.muted));
    }
    final ratio = _ratio;
    if (ratio == null) return const SizedBox.expand();
    return LayoutBuilder(
      builder: (context, box) => TweenAnimationBuilder<Rect?>(
        tween: RectTween(end: _window(ratio, box.maxWidth / box.maxHeight)),
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        builder: (context, window, _) {
          final w = window!;
          final scale = box.maxWidth / w.width;
          return ClipRect(
            child: Stack(
              children: [
                Positioned(
                  left: -w.left * scale,
                  top: -w.top * scale,
                  width: scale,
                  height: ratio * scale,
                  child: Image(image: _provider, fit: BoxFit.fill, gaplessPlayback: true),
                ),
                for (final m in widget.marks) _mark(m, w, scale, ratio),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _mark(ImageMark mark, Rect window, double scale, double ratio) {
    const pad = 3.0;
    final color = mark.needsCheck ? AppColors.soon : AppColors.brand;
    final b = mark.box;
    final on = widget.focus == b;
    return Positioned(
      left: (b.left - window.left) * scale - pad,
      top: (b.top * ratio - window.top) * scale - pad,
      width: b.width * scale + pad * 2,
      height: b.height * ratio * scale + pad * 2,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color.withValues(alpha: on ? 0.06 : 0.12),
                border: Border.all(color: color, width: on ? 2 : 1.5),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Positioned(left: -9, top: -9, child: NumberBadge(mark.number, color: color)),
        ],
      ),
    );
  }
}

/// 원본을 화면 가득 크게 보기. 두 손가락으로 확대할 수 있다
class OriginalImageViewer extends StatelessWidget {
  const OriginalImageViewer({super.key, required this.file});

  final File file;

  static Future<void> show(File file) async =>
      Get.to<void>(() => OriginalImageViewer(file: file), transition: Transition.fadeIn, fullscreenDialog: true);

  @override
  Widget build(BuildContext context) => PrivacyCover(
    child: Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppTopBar.close(onClose: Get.back),
      body: SafeArea(
        top: false,
        child: InteractiveViewer(
          maxScale: 6,
          child: SizedBox.expand(child: OriginalImage(file: file)),
        ),
      ),
    ),
  );
}
