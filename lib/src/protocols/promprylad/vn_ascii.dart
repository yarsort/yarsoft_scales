part of '../../../yarsoft_scales.dart';

/// ВН, протокол 4. Одне стабільне зважування завершується CR LF.
class _VnAscii extends _Protocol {
  @override
  int length(List<int> buffer, Measure mode) => buffer.indexOf(10) + 1;
  @override
  List<int> request(Measure mode) => [];
  @override
  Reading decode(List<int> b, Measure mode) {
    if (b.length != 9 || b[7] != 13 || b[8] != 10) throw bad;
    return Reading(_number(String.fromCharCodes(b, 0, 7)), true);
  }
}
