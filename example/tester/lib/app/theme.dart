part of '../main.dart';

const blue = Color(0xff2563eb),
    ink = Color(0xff172239),
    line = Color(0xffe1e6ee),
    muted = Color(0xff64748b),
    green = Color(0xff07835d);

class ScalesApp extends StatelessWidget {
  const ScalesApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'YarSoft Scales',
    theme: ThemeData(
      useMaterial3: false,
      fontFamily: 'Segoe UI',
      primaryColor: blue,
      scaffoldBackgroundColor: const Color(0xfff5f7fb),
      colorScheme: const ColorScheme.light(primary: blue, onSurface: ink),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 13,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: line),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    home: const Station(),
  );
}
