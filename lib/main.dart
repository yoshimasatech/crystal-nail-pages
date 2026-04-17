import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nfc_rewriter/screens/home_screen.dart';
import 'package:nfc_rewriter/screens/url_input_screen.dart';
import 'package:nfc_rewriter/screens/phone_input_screen.dart';
import 'package:nfc_rewriter/screens/nfc_scan_screen.dart';
import 'package:nfc_rewriter/screens/result_screen.dart';

void main() {
  runApp(const NfcRewriterApp());
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/url-input',
      builder: (context, state) => const UrlInputScreen(),
    ),
    GoRoute(
      path: '/phone-input',
      builder: (context, state) => const PhoneInputScreen(),
    ),
    GoRoute(
      path: '/nfc-scan',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return NfcScanScreen(
          mode: extra['mode'] as NfcScanMode,
          payload: extra['payload'] as String?,
        );
      },
    ),
    GoRoute(
      path: '/result',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return ResultScreen(
          success: extra['success'] as bool,
          message: extra['message'] as String,
          details: extra['details'] as String?,
        );
      },
    ),
  ],
);

class NfcRewriterApp extends StatelessWidget {
  const NfcRewriterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'NFC Rewriter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      routerConfig: _router,
    );
  }
}
