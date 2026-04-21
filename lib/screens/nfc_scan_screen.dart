import 'dart:io';
import 'package:flutter/material.dart';
import 'package:nfc_rewriter/services/nfc_service.dart';
import 'package:nfc_rewriter/screens/result_screen.dart';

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

  void _goToResult({
    required bool success,
    required String message,
    String? details,
  }) {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          success: success,
          message: message,
          details: details,
        ),
      ),
    );
  }

  Future<void> _startNfc() async {
    if (!Platform.isIOS) {
      try {
        final available = await NfcService.isAvailable();
        if (!available) {
          _goToResult(
            success: false,
            message: 'NFC非対応',
            details: 'このデバイスはNFCに対応していないか、NFCが無効になっています。\n\n'
                '対処法:\n'
                '・端末の設定でNFCを有効にしてください',
          );
          return;
        }
      } catch (e) {
        debugPrint('NFC availability check error: $e');
      }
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
            final details = records
                .map((r) => '${r['type']}: ${r['value']}')
                .join('\n');
            _goToResult(
              success: true,
              message: '読み取り完了',
              details: details,
            );
          },
          onError: _onError,
        );
    }
  }

  void _onSuccess(String message) {
    _goToResult(
      success: true,
      message: message,
      details: widget.payload,
    );
  }

  void _onError(String error) {
    _goToResult(
      success: false,
      message: '処理に失敗しました',
      details: error,
    );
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
                  Navigator.pop(context);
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
