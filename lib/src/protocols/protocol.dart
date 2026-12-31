part of '../../yarsoft_scales.dart';

/// Framing and command set for one wire protocol.
abstract class _Protocol {
  int? get start => null;
  bool get latest => false;
  Future<void> prepare(Scales channel) async {}
  int length(List<int> buffer, Measure mode);
  List<int> request(Measure mode);
  Reading decode(List<int> b, Measure mode);
  List<int> tare() => throw UnsupportedError('Тара');
  List<int> zero() => throw UnsupportedError('Нуль');
  List<int> price(int minor) => throw UnsupportedError('Ціна');
}
