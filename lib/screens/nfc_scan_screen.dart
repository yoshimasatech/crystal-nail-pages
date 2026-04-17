import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nfc_rewriter/services/nfc_service.dart';

enum NfcScanMode { writeUrl, writePhone, read }

class NfcScanScreen extends StatefulWidget {
  final NfcScanMode mode;
  final String? payload;

  const NfcScanScreen({
    super.key,
    required this.mode,
    this.payload,
  });

  @override
  State<NfcScanScreen> createState() => _NfcScanScreenState();
}

class _NfcScanScreenState extends State<NfcScanScreen> {
  bool _isScanning = false;
  String _statusText = '';

  @override
  void initState() {
    super.initState();
    _startNfc();
  }

  @override
  void dispose() {
    NfcService.stopSession();
    super.dispose();
  }

  Future<void> _startNfc() async {
    final available = await NfcService.isAvailable();
    if (!available) {
      if (mounted) {
        context.pushReplacement('/result', extra: {
          'success': false,
          'message': 'NFC非対応',
          'details': 'このデバイスはNFCに対応していないか、NFCが無効になっています。',
        });
      }
      return;
    }

    setState(() {
      _isScanning = true;
      _statusText = _getModeText();
    });

    switch (widget.mode) {
      case NfcScanMode.writeUrl:
        await NfcService.writeUrl(
          url: widget.payload!,
          onSuccess: _onSuccess,
          onError: _onError,
        );
      case NfcScanMode.writePhone:
        await NfcService.writePhoneNumber(
          phoneNumber: widget.payload!,
          onSuccess: _onSuccess,
          onError: _onError,
        );
      case NfcScanMode.read:
        await NfcService.read(
          onSuccess: (records) {
            if (!mounted) return;
            final details = records
                .map((r) => '${r['type']}: ${r['value']}')
                .join('\n');
            context.pushReplacement('/result', extra: {
              'success': true,
              'message': '読み取り完了',
              'details': details,
            });
          },
          onError: _onError,
        );
    }
  }

  void _onSuccess(String message) {
    if (!mounted) return;
    context.pushReplacement('/result', extra: {
      'success': true,
      'message': message,
      'details': widget.payload,
    });
  }

  void _onError(String error) {
    if (!mounted) return;
    context.pushReplacement('/result', extra: {
      'success': false,
      'message': '処理に失敗しました',
      'details': error,
    });
  }

  String _getModeText() {
    switch (widget.mode) {
      case NfcScanMode.writeUrl:
        return 'URLを書き込みます\nNFCタグをかざしてください';
      case NfcScanMode.writePhone:
        return '電話番号を書き込みます\nNFCタグをかざしてください';
      case NfcScanMode.read:
        return 'NFCタグを読み取ります\nタグをかざしてください';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('NFCスキャン')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isScanning) ...[
                Icon(
                  Icons.nfc,
                  size: 100,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 32),
                const CircularProgressIndicator(),
                const SizedBox(height: 24),
              ],
              Text(
                _statusText,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              if (widget.payload != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.payload!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 32),
              OutlinedButton(
                onPressed: () {
                  NfcService.stopSession();
                  context.pop();
                },
                child: const Text('キャンセル'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
