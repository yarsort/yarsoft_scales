part of '../main.dart';

extension _Connection on _StationState {
  Future<void> connect() async {
    device = await Scales.connect(
      ScaleDriver(
        p,
        address: p.addressed ? integer(_Field.address) : 1,
        decimals: p.binaryPrice ? integer(_Field.decimals) : 3,
      ),
      tcp ? txt(_Field.host) : txt(_Field.com),
      integer(tcp ? _Field.port : _Field.baud),
      tcp: tcp,
      log: log,
    );
    if (!active) {
      device!.close();
      return;
    }
    message = 'Канал відкрито. Перевірте відповідь ваг';
    log(message);
    config.parent.createSync(recursive: true);
    config.writeAsStringSync(
      jsonEncode({
        'profile': p.name,
        'tcp': tcp,
        'values': _Field.connection.map((f) => fields[f]!.text).toList(),
      }),
    );
  }

  void disconnect() {
    device?.close();
    auto = false;
    weight = null;
    confirm = false;
    message = 'Відключено';
    error = false;
  }
}
