part of '../main.dart';

class Station extends StatefulWidget {
  const Station({super.key});
  @override
  State<Station> createState() => _StationState();
}

class _StationState extends State<Station> {
  final fields = {
    for (final field in _Field.values)
      field: TextEditingController(text: field.initial),
  };
  final logs = <String>[], items = <Plu>[];
  Profile p = Profile.vta;
  Scales? device;
  bool tcp = false, busy = false, auto = false, error = false, confirm = false;
  String message = 'Виберіть протокол і підключіть ваги', caption = 'Маса';
  Reading? weight;
  bool get online => device?.connected == true;
  bool get labels => p == Profile.cl;
  String txt(_Field field) => fields[field]!.text.trim();
  int integer(_Field field) => int.parse(txt(field));
  File get config => File(
    '${Platform.environment['LOCALAPPDATA']}\\YarSoft\\Scales\\settings.json',
  );
  @override
  void initState() {
    super.initState();
    try {
      if (config.existsSync()) {
        final data = jsonDecode(config.readAsStringSync());
        p = Profile.values.byName(data['profile']);
        tcp = data['tcp'];
        for (int i = 0; i < _Field.connection.length; i++) {
          fields[_Field.connection[i]]!.text = data['values'][i];
        }
      }
    } catch (_) {
      message = 'Перевірте параметри підключення';
    }
  }

  @override
  void dispose() {
    device?.close();
    for (final c in fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  void log(String text) {
    if (!mounted) return;
    setState(() {
      logs.insert(0, '${DateTime.now().toString().substring(11, 23)}   $text');
      if (logs.length > 150) logs.removeLast();
    });
  }

  Future<void> run(Future<void> Function() action) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = false;
      confirm = false;
      message = 'Виконання команди…';
    });
    try {
      await action();
    } catch (e) {
      weight = null;
      error = true;
      auto = false;
      message = e.toString();
      log(message);
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  bool get active => mounted;
  void refresh(VoidCallback change) {
    if (mounted) setState(change);
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return Scaffold(
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
            child: Row(
              children: [
                const Icon(Icons.scale_outlined, size: 27, color: blue),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'YarSoft Scales',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ),
                if (busy)
                  const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                const SizedBox(width: 10),
                Icon(Icons.circle, color: online ? green : muted, size: 11),
                const SizedBox(width: 7),
                Text(online ? 'Канал відкрито' : 'Відключено'),
              ],
            ),
          ),
          Container(height: 1, color: line),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  message,
                  style: TextStyle(
                    color: error ? Colors.red.shade800 : ink,
                    fontSize: 15,
                  ),
                ),
                gap,
                if (MediaQuery.sizeOf(context).width >= 900)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 360, child: settings()),
                      const SizedBox(width: 16),
                      Expanded(child: labels ? catalog() : panel()),
                    ],
                  )
                else ...[
                  settings(),
                  gap,
                  labels ? catalog() : panel(),
                ],
                gap,
                group(
                  'Журнал обміну',
                  Icons.receipt_long_outlined,
                  [
                    SizedBox(
                      height: 175,
                      child: SingleChildScrollView(
                        child: SelectableText(
                          logs.isEmpty
                              ? 'Тут з’являться команди TX і відповіді RX'
                              : logs.join('\n'),
                          style: const TextStyle(
                            fontFamily: 'Consolas',
                            fontSize: 13,
                            height: 1.55,
                            color: muted,
                          ),
                        ),
                      ),
                    ),
                  ],
                  trailing: Row(
                    children: [
                      IconButton(
                        tooltip: 'Копіювати',
                        onPressed: () => Clipboard.setData(
                          ClipboardData(text: logs.join('\n')),
                        ),
                        icon: const Icon(Icons.copy, size: 17),
                      ),
                      IconButton(
                        tooltip: 'Очистити',
                        onPressed: () => setState(logs.clear),
                        icon: const Icon(Icons.delete_outline, size: 19),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
