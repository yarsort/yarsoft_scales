part of '../../yarsoft_scales.dart';

/// A bidirectional byte stream. A read may contain partial or multiple frames.
abstract interface class ScaleLink {
  Future<void> write(List<int> bytes);
  Future<List<int>> read();
  void close();
}
