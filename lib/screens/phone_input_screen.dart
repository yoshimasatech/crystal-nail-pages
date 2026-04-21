import 'package:flutter/material.dart';
import 'package:nfc_rewriter/utils/validators.dart';
import 'package:nfc_rewriter/screens/nfc_scan_screen.dart';

class PhoneInputScreen extends StatefulWidget {
  const PhoneInputScreen({super.key});

  @override
  State<PhoneInputScreen> createState() => _PhoneInputScreenState();
}

class _PhoneInputScreenState extends State<PhoneInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final cleaned = cleanPhoneNumber(_phoneController.text.trim());
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NfcScanScreen(
            mode: NfcScanMode.writePhone,
            payload: cleaned,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('電話番号書き込み')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '書き込む電話番号を入力してください',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: '電話番号',
                  hintText: '090-1234-5678',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: validatePhoneNumber,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.nfc),
                label: const Text('NFCタグに書き込む'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
