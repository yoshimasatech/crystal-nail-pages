import 'package:flutter/material.dart';
import 'package:nfc_rewriter/screens/home_screen.dart';

void main() {
  runApp(const NfcRewriterApp());
}

class NfcRewriterApp extends StatelessWidget {
  const NfcRewriterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TapLink',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      home: const HomeScreen(),
    );
  }
}
