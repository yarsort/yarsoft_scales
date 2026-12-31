part of '../../yarsoft_scales.dart';

class _Tcp implements ScaleLink {
  final Socket socket;
  late final StreamIterator<List<int>> input = StreamIterator(socket);
  _Tcp(this.socket);
  @override
  Future<void> write(List<int> bytes) async {
    socket.add(bytes);
    await socket.flush();
  }

  @override
  Future<List<int>> read() async {
    if (!await input.moveNext()) {
      throw const SocketException('З’єднання закрито');
    }
    return input.current;
  }

  @override
  void close() {
    input.cancel();
    socket.destroy();
  }
}
