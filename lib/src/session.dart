part of '../yarsoft_scales.dart';

/// One channel per scale. Await each operation before submitting the next.
class Scales {
  final ScaleDriver driver;
  final ScaleLink link;
  final void Function(String)? log;
  final Duration timeout;
  Scales(
    this.driver,
    this.link, {
    this.log,
    this.timeout = const Duration(seconds: 3),
  });

  /// Open a serial port at the given baud rate, or a TCP host and port
  /// when [tcp] is true. Match the framing required by the selected profile.
  static Future<Scales> connect(
    ScaleDriver driver,
    String endpoint,
    int speedOrPort, {
    void Function(String)? log,
    bool tcp = false,
  }) async {
    if (!tcp &&
        driver.profile.fixedBaud != null &&
        driver.profile.fixedBaud != speedOrPort) {
      throw ArgumentError('Потрібна швидкість ${driver.profile.fixedBaud} бод');
    }
    final ScaleLink link = tcp
        ? _Tcp(
            await Socket.connect(
              endpoint,
              speedOrPort,
              timeout: const Duration(seconds: 3),
            ),
          )
        : _Serial(
            await SerialPort.open(
              endpoint.toUpperCase(),
              speedOrPort,
              driver.profile.framing,
            ),
          );
    return Scales(driver, link, log: log);
  }

  bool _busy = false, _closed = false;

  /// Whether this session is open. This does not probe the device.
  bool get connected => !_closed;

  /// Stop accepting operations and release the link after any active call.
  void close() {
    _closed = true;
    if (!_busy) _release();
  }

  bool _released = false;
  void _release() {
    if (!_released) {
      _released = true;
      link.close();
    }
  }

  Future<T> _run<T>(Future<T> Function() action) async {
    if (_closed || _busy) throw StateError('Канал закритий або зайнятий');
    _busy = true;
    try {
      return await action();
    } on UnsupportedError {
      rethrow;
    } catch (_) {
      close();
      rethrow;
    } finally {
      _busy = false;
      if (_closed) _release();
    }
  }

  void _trace(String direction, List<int> b) => log?.call(
    '$direction ${b.take(256).map((x) => x.toRadixString(16).padLeft(2, '0')).join(' ').toUpperCase()}',
  );
  Future<void> _send(List<int> b) async {
    if (b.isEmpty) return;
    _trace('TX', b);
    await link.write(b).timeout(timeout);
  }

  final _pending = <int>[];
  Future<List<int>> _receive(
    int Function(List<int>) length, {
    int? start,
    bool latest = false,
  }) async {
    final clock = Stopwatch()..start();
    final b = _pending;
    while (clock.elapsed < timeout && !_closed) {
      if (start != null && b.isNotEmpty) {
        final i = b.indexOf(start);
        if (i < 0) {
          b.clear();
        } else if (i > 0) {
          b.removeRange(0, i);
        }
      }
      if (b.length > 65536) throw const FormatException('Надто великий пакет');
      final n = length(b);
      if (n > 0 && b.length >= n) {
        final offset = latest ? (b.length ~/ n - 1) * n : 0;
        final packet = b.sublist(offset, offset + n);
        b.removeRange(0, offset + n);
        return packet;
      }
      final part = link is _Serial
          ? await link.read()
          : await link.read().timeout(timeout - clock.elapsed);
      if (part.isEmpty) continue;
      _trace('RX', part);
      b.addAll(part);
    }
    throw TimeoutException('Ваги не відповідають');
  }

  /// Read one frame. Check [Reading.stable] before accepting the weight.
  /// After a timeout, open a new session before retrying.
  Future<Reading> read([Measure mode = Measure.net]) => _run(() => _read(mode));
  Future<Reading> _read(Measure mode, {List<int>? request}) async {
    final protocol = driver._protocol;
    final cmd = request ?? driver.request(mode);
    await protocol.prepare(this);
    await _send(cmd);
    final b = await _receive(
      (buffer) => protocol.length(buffer, mode),
      start: protocol.start,
      latest: protocol.latest,
    );
    if (protocol is _Dialog06 && b.first == 0x15) {
      final status = await protocol.status(this);
      if (status == '20' || status == '30') return const Reading(0, false);
      throw FormatException('CAS Dialog 06 · $status');
    }
    return driver.decode(b, mode);
  }

  Future<void> tare() => _run(() => _send(driver.tare()));
  Future<void> zero() => _run(() => _send(driver.zero()));

  /// Set a unit price in minor units. Combined protocols also return a frame.
  Future<void> setPrice(int minor) => _run(() async {
    final result = await _writePrice(minor);
    if (result != null && result.price != minor) {
      throw const FormatException('Ціна не збігається');
    }
  });

  /// Keep price and measurement in the same transaction, including Shtrih-5/6.
  /// Check the returned price against [minor] before using the weight.
  Future<Reading> readWithPrice(int minor) => _run(() async {
    final result = await _writePrice(minor);
    return result ?? await _read(Measure.net);
  });

  Future<Reading?> _writePrice(int minor) async {
    final cmd = driver.price(minor);
    if (driver.profile.priceInRequest) return _read(Measure.net, request: cmd);
    await _send(cmd);
    final protocol = driver._protocol;
    if (protocol is _Dialog06) await protocol.acknowledge(this);
    return null;
  }

  /// Poll active protocols and consume unsolicited frames without polling.
  Stream<Reading> watch({
    Duration interval = const Duration(milliseconds: 300),
  }) async* {
    while (connected) {
      yield await read();
      if (!driver.profile.passive) await Future<void>.delayed(interval);
    }
  }
}
