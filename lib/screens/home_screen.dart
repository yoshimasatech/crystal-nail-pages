import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nfc_rewriter/widgets/mode_card.dart';
import 'package:nfc_rewriter/screens/nfc_scan_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NFC Rewriter')),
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
              onTap: () => context.push('/url-input'),
            ),
            const SizedBox(height: 12),
            ModeCard(
              icon: Icons.phone,
              title: '電話番号書き込み',
              subtitle: 'NFCタグに電話番号を書き込みます',
              onTap: () => context.push('/phone-input'),
            ),
            const SizedBox(height: 12),
            ModeCard(
              icon: Icons.nfc,
              title: '読み取り',
              subtitle: 'NFCタグの内容を読み取ります',
              onTap: () => context.push('/nfc-scan', extra: {
                'mode': NfcScanMode.read,
                'payload': null,
              }),
            ),
          ],
        ),
      ),
    );
  }
}
