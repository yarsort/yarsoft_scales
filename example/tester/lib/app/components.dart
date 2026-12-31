part of '../main.dart';

extension _Components on _StationState {
  Widget action(
    String label,
    IconData icon,
    VoidCallback? call, {
    bool primary = false,
  }) => SizedBox(
    height: 38,
    child: OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: primary ? Colors.white : ink,
        backgroundColor: primary && call != null ? blue : Colors.white,
        side: BorderSide(color: primary && call != null ? blue : line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: call,
      icon: Icon(icon, size: 17),
      label: Text(label),
    ),
  );
  Widget input(
    _Field index,
    String label, {
    double? width,
    bool locked = false,
  }) => SizedBox(
    width: width,
    height: 43,
    child: TextField(
      enabled: !locked,
      controller: fields[index],
      decoration: InputDecoration(labelText: label),
    ),
  );
  Widget group(
    String title,
    IconData icon,
    List<Widget> children, {
    Widget? trailing,
  }) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, color: blue, size: 19),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    ),
  );
  Widget wrap(List<Widget> children) =>
      Wrap(spacing: 8, runSpacing: 10, children: children);
}
