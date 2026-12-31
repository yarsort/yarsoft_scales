import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

/// Synchronous Win32 calls run off the UI isolate. The handle is process-wide.
final class SerialPort {
  final int _handle;
  SerialPort._(this._handle);

  static Future<SerialPort> open(String name, int baud, String framing) async {
    if (!RegExp(r'^COM[1-9][0-9]{0,4}$').hasMatch(name)) {
      throw ArgumentError.value(name, 'name', 'Expected COM1, COM2, ...');
    }
    if (!Platform.isWindows) throw UnsupportedError('Windows only');
    return SerialPort._(await Isolate.run(() => _open(name, baud, framing)));
  }

  static int _open(String name, int baud, String framing) => using((arena) {
    final path = (r'\\.\' + name).toNativeUtf16(allocator: arena);
    final h = CreateFile(
      path,
      GENERIC_READ | GENERIC_WRITE,
      0,
      nullptr,
      OPEN_EXISTING,
      0,
      0,
    );
    if (h == INVALID_HANDLE_VALUE) throw OSError('CreateFile', GetLastError());
    try {
      final dcb = arena<DCB>();
      dcb.ref.DCBlength = sizeOf<DCB>();
      if (GetCommState(h, dcb) == 0) {
        throw OSError('GetCommState', GetLastError());
      }

      /// Binary mode, DTR and RTS enabled, no software/hardware flow control.
      dcb.ref
        ..BaudRate = baud
        ..bitfield = (framing == '8N1' ? 1 : 3) | (1 << 4) | (1 << 12)
        ..ByteSize = framing == '7O1' ? 7 : 8
        ..Parity = switch (framing) {
          '7O1' => ODDPARITY,
          '8E1' => EVENPARITY,
          _ => NOPARITY,
        }
        ..StopBits = ONESTOPBIT;
      if (SetCommState(h, dcb) == 0) {
        throw OSError('SetCommState', GetLastError());
      }
      final limits = arena<COMMTIMEOUTS>();
      limits.ref
        ..ReadIntervalTimeout = 10
        ..ReadTotalTimeoutConstant = 100
        ..WriteTotalTimeoutConstant = 1000;
      if (SetCommTimeouts(h, limits) == 0) {
        throw OSError('SetCommTimeouts', GetLastError());
      }
      return h;
    } catch (_) {
      CloseHandle(h);
      rethrow;
    }
  });

  Future<void> write(List<int> request) =>
      Isolate.run(() => _write(_handle, request));

  static void _write(int h, List<int> request) => using((arena) {
    final count = arena<Uint32>();
    final out = arena<Uint8>(request.length);
    out.asTypedList(request.length).setAll(0, request);
    if (WriteFile(h, out, request.length, count, nullptr) == 0) {
      throw OSError('WriteFile', GetLastError());
    }
    if (count.value != request.length) {
      throw const OSError('Incomplete write');
    }
  });

  /// A bounded read lets the same handle send a control message between reads.
  Future<List<int>> read() => Isolate.run(() => _read(_handle));

  static List<int> _read(int h) => using((arena) {
    final count = arena<Uint32>();
    final buffer = arena<Uint8>(4096);
    if (ReadFile(h, buffer, 4096, count, nullptr) == 0) {
      throw OSError('ReadFile', GetLastError());
    }
    return List<int>.of(buffer.asTypedList(count.value));
  });

  void close() => CloseHandle(_handle);
}
