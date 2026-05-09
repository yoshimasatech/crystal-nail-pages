import 'dart:io';

void main() async {
  final deviceId = Platform.environment['DEVICE_ID'] ?? '';
  final outDir = Platform.environment['OUT_DIR'] ?? 'screenshots';
  
  // Take screenshot helper
  Future<void> screenshot(String name) async {
    await Future.delayed(Duration(seconds: 1));
    await Process.run('xcrun', [
      'simctl', 'io', deviceId, 'screenshot', '$outDir/$name.png'
    ]);
    print('Captured: $name');
  }
  
  await screenshot('home');
}
