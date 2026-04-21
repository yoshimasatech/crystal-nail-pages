import 'package:flutter/material.dart';
import 'package:nfc_rewriter/widgets/mode_card.dart';
import 'package:nfc_rewriter/screens/url_input_screen.dart';
import 'package:nfc_rewriter/screens/phone_input_screen.dart';
import 'package:nfc_rewriter/screens/nfc_scan_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TapLink')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'モードを選択してください',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            ModeCard(
              icon: Icons.link,
              title: 'URL書き込み',
              subtitle: 'NFCタグにURLを書き込みます',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UrlInputScreen()),
              ),
            ),
            const SizedBox(height: 12),
            ModeCard(
              icon: Icons.phone,
              title: '電話番号書き込み',
              subtitle: 'NFCタグに電話番号を書き込みます',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PhoneInputScreen()),
              ),
            ),
            const SizedBox(height: 12),
            ModeCard(
              icon: Icons.nfc,
              title: '読み取り',
              subtitle: 'NFCタグの内容を読み取ります',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NfcScanScreen(
                    mode: NfcScanMode.read,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
