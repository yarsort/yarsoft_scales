import 'dart:async';

import 'package:yarsoft_scales/yarsoft_scales.dart';

class Fake implements ScaleLink {
  final List<List<int>> chunks;
  final sent = <List<int>>[];
  Fake(this.chunks);
  @override
  void close() {}
  @override
  Future<List<int>> read() async =>
      chunks.isEmpty ? Completer<List<int>>().future : chunks.removeAt(0);
  @override
  Future<void> write(List<int> bytes) async {
    sent.add(bytes);
  }
}
