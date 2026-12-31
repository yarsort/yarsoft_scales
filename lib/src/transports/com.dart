part of '../../yarsoft_scales.dart';

class _Serial implements ScaleLink {
  final SerialPort port;
  _Serial(this.port);
  @override
  Future<void> write(List<int> bytes) => port.write(bytes);
  @override
  Future<List<int>> read() => port.read();
  @override
  void close() => port.close();
}
