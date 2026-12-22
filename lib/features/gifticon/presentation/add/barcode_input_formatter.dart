import 'package:flutter/services.dart';

/// 바코드 번호 칸: 숫자·영문만 남기고(띄어쓰기·하이픈은 지움) 4자리씩 띄어 보여 준다.
class BarcodeInputFormatter extends TextInputFormatter {
  /// 직접 입력으로 받을 가장 긴 번호
  static const maxLength = 40;

  static final _notAllowed = RegExp('[^0-9A-Za-z]');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var code = newValue.text.replaceAll(_notAllowed, '');
    if (code.length > maxLength) code = code.substring(0, maxLength);

    // 커서 앞에 있던 글자 수를 세어, 띄어쓰기를 다시 넣은 뒤에도 같은 글자 뒤에 둔다
    final end = newValue.selection.end;
    final before = end < 0 ? code.length : newValue.text.substring(0, end).replaceAll(_notAllowed, '').length;
    final cursor = before > code.length ? code.length : before;

    return TextEditingValue(
      text: format(code),
      selection: TextSelection.collapsed(offset: cursor + (cursor == 0 ? 0 : (cursor - 1) ~/ 4)),
    );
  }

  /// 칸에 남는 글자만 (숫자·영문). 칸의 번호와 저장된 번호가 같은지 볼 때 쓴다
  static String clean(String code) {
    final s = code.replaceAll(_notAllowed, '');
    return s.length > maxLength ? s.substring(0, maxLength) : s;
  }

  static String format(String code) => code.replaceAllMapped(RegExp('.{4}(?=.)'), (m) => '${m[0]} ');
}
