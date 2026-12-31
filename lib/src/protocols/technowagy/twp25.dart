part of '../../../yarsoft_scales.dart';

/// TWP-25. The reply echoes both station address and measurement type.
class _Twp extends _Protocol {
  final String id;
  _Twp(this.id);
  @override
  int length(List<int> buffer, Measure mode) => buffer.indexOf(10) + 1;
  @override
  List<int> request(Measure mode) => 'G$id${'WBT'[mode.index]}\r\n'.codeUnits;
  @override
  Reading decode(List<int> b, Measure mode) {
    final s = String.fromCharCodes(b);
    if (!s.endsWith('\r\n')) throw bad;
    if (!s.startsWith('R$id${'WBT'[mode.index]}')) throw bad;
    return Reading(_number(s.substring(4)), null);
  }
}
