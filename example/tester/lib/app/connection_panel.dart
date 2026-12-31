part of '../main.dart';

extension _ConnectionPanel on _StationState {
  Widget settings() {
    final locked = online || busy;
    return group('Підключення', Icons.cable_outlined, [
      DropdownButtonFormField<Profile>(
        key: ValueKey(p),
        initialValue: p,
        isExpanded: true,
        dropdownColor: Colors.white,
        style: const TextStyle(fontSize: 14, color: ink),
        decoration: const InputDecoration(labelText: 'Модель і протокол'),
        items: [
          for (final v in Profile.values)
            DropdownMenuItem(
              value: v,
              child: Text(v.title, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: locked
            ? null
            : (v) => refresh(() {
                p = v!;
                if (p.fixedBaud != null) {
                  fields[_Field.baud]!.text = p.fixedBaud.toString();
                }
                tcp = labels;
                confirm = false;
                weight = null;
                error = false;
                message = 'Перевірте параметри підключення';
              }),
      ),
      const SizedBox(height: 14),
      wrap([
        for (final flag in [false, true])
          action(
            flag ? 'TCP/IP' : 'COM / USB',
            flag ? Icons.lan_outlined : Icons.usb,
            locked || labels && !flag ? null : () => refresh(() => tcp = flag),
            primary: tcp == flag,
          ),
      ]),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: input(
              tcp ? _Field.host : _Field.com,
              tcp ? 'IP або хост' : 'Порт',
              locked: locked,
            ),
          ),
          const SizedBox(width: 10),
          input(
            tcp ? _Field.port : _Field.baud,
            tcp ? 'TCP-порт' : 'Бод',
            width: 108,
            locked: locked || (!tcp && p.fixedBaud != null),
          ),
        ],
      ),
      if (p.addressed || p.binaryPrice) ...[
        const SizedBox(height: 14),
        p.addressed
            ? input(_Field.address, 'Адреса ваг (0–99)', locked: locked)
            : input(_Field.decimals, 'Знаків після коми (0–3)', locked: locked),
      ],
      const SizedBox(height: 12),
      Text(
        labels
            ? 'CL5000 · TCP · Windows-1251'
            : p == Profile.casDialog
            ? 'CAS ECR 12 · 9600 · 7O1 · кг'
            : p.passive
            ? 'Очікування передачі від ваг · 8N1'
            : p.binaryPrice
            ? '8E1 · перевірте розрядність індикатора'
            : '8N1 · запит від комп’ютера',
        style: const TextStyle(color: muted),
      ),
      const SizedBox(height: 16),
      action(
        online ? 'Відключити' : 'Підключити',
        Icons.power_settings_new,
        busy ? null : () => online ? refresh(disconnect) : run(connect),
        primary: !online,
      ),
    ]);
  }
}
