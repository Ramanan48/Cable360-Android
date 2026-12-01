import 'package:flutter/material.dart';
import 'screens/calculator_screen.dart';

void main() => runApp(const Cable360App());

class Cable360App extends StatelessWidget {
  const Cable360App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Cable360',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorSchemeSeed: const Color(0xFF0759A4),
      scaffoldBackgroundColor: const Color(0xFFF2F6FA)),
    darkTheme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorSchemeSeed: const Color(0xFF4AA9F8)),
    themeMode: ThemeMode.system,
    home: const CalculatorScreen(),
  );
}
