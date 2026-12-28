import 'package:flutter/material.dart';
import 'package:smart_br/screens/app_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmartBRApp());
}

class SmartBRApp extends StatelessWidget {
  const SmartBRApp({super.key});

  @override
  Widget build(BuildContext context) {
    const pink = Color(0xFFD96AA5);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart-BR',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: pink,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF8FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFFF8FB),
          foregroundColor: Color(0xFF44263A),
          centerTitle: true,
        ),
      ),
      home: const AppShell(),
    );
  }
}
