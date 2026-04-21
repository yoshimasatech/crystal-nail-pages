import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:nfc_manager/nfc_manager.dart';

/// NFC読み書き処理を提供するサービスクラス
class NfcService {
  static const _suppressChannel =
      MethodChannel('com.example.nfc_rewriter/nfc_suppress');

  /// Android: システムのNFCハンドリングを抑制するReaderModeを再有効化
  static Future<void> _reEnableSuppression() async {
    if (Platform.isAndroid) {
      try {
        await _suppressChannel.invokeMethod('enableSuppression');
      } catch (e) {
        debugPrint('NFC suppression re-enable error: $e');
      }
    }
  }
  /// NFC機能が利用可能かチェック
  static Future<bool> isAvailable() async {
    try {
      final result = await NfcManager.instance.isAvailable();
      debugPrint('NFC isAvailable: $result (platform: ${Platform.operatingSystem})');
      return result;
    } catch (e) {
      debugPrint('NFC isAvailable error: $e');
      if (Platform.isIOS) return true;
      return false;
    }
  }

  /// iOS用のpollingOptionsを返す（NFCTagReaderSessionを使用）
  /// NDEF未フォーマットのタグも検出するために必要
  static Set<NfcPollingOption>? _pollingOptions() {
    if (Platform.isIOS) {
      return {NfcPollingOption.iso14443, NfcPollingOption.iso15693};
    }
    return null;
  }

  /// NFCタグにURLを書き込む
  static Future<void> writeUrl({
    required String url,
    required void Function(String message) onSuccess,
    required void Function(String error) onError,
  }) async {
    final ndefMessage = NdefMessage([_createUriRecord(url)]);
    await _writeNdef(
      ndefMessage: ndefMessage,
      successMessage: 'URLの書き込みが完了しました',
      onSuccess: onSuccess,
      onError: onError,
    );
  }

  /// NFCタグに電話番号を書き込む（tel:スキーム）
  static Future<void> writePhoneNumber({
    required String phoneNumber,
    required void Function(String message) onSuccess,
    required void Function(String error) onError,
  }) async {
    final telUri = 'tel:$phoneNumber';
    final ndefMessage = NdefMessage([_createUriRecord(telUri)]);
    await _writeNdef(
      ndefMessage: ndefMessage,
      successMessage: '電話番号の書き込みが完了しました',
      onSuccess: onSuccess,
      onError: onError,
    );
  }

  /// NDEF書き込み共通処理（NDEF未フォーマットタグも対応）
  static Future<void> _writeNdef({
    required NdefMessage ndefMessage,
    required String successMessage,
    required void Function(String message) onSuccess,
    required void Function(String error) onError,
  }) async {
    try {
      debugPrint('NFC write: starting session...');
      final pollingOpts = _pollingOptions();
      NfcManager.instance.startSession(
        alertMessage: 'NFCタグにiPhoneをかざしてください',
        pollingOptions: pollingOpts,
        onDiscovered: (NfcTag tag) async {
          try {
            debugPrint('NFC write: tag discovered! keys=${tag.data.keys}');

            // まずNDEF対応済みタグを試す
            final ndef = Ndef.from(tag);
            if (ndef != null) {
              debugPrint('NFC write: NDEF tag found, isWritable=${ndef.isWritable}, maxSize=${ndef.maxSize}');
              if (!ndef.isWritable) {
                onError('このタグは書き込みに対応していません（読み取り専用）');
                await NfcManager.instance.stopSession(errorMessage: '書き込み不可');
                await _reEnableSuppression();
                return;
              }
              if (ndef.maxSize < ndefMessage.byteLength) {
                onError('データがタグの容量を超えています');
                await NfcManager.instance.stopSession(errorMessage: '容量不足');
                await _reEnableSuppression();
                return;
              }
              await ndef.write(ndefMessage);
              onSuccess(successMessage);
              await NfcManager.instance.stopSession(alertMessage: '書き込み完了');
                await _reEnableSuppression();
              return;
            }

            debugPrint('NFC write: tag has no NDEF support. data=${tag.data}');
            onError('このタグはNDEFに対応していません。タグの種類を確認してください');
            await NfcManager.instance.stopSession(errorMessage: 'NDEF非対応');
              await _reEnableSuppression();
          } catch (e) {
            debugPrint('NFC write error: $e');
            onError('書き込みエラー: $e');
            await NfcManager.instance.stopSession(errorMessage: 'エラーが発生しました');
              await _reEnableSuppression();
          }
        },
        onError: (error) async {
          debugPrint('NFC session error: $error');
          onError('NFCエラー: $error');
        },
      );
    } catch (e) {
      debugPrint('NFC session start error: $e');
      onError('NFCセッション開始エラー: $e');
    }
  }

  /// NFCタグからNDEFレコードを読み取る
  static Future<void> read({
    required void Function(List<Map<String, String>> records) onSuccess,
    required void Function(String error) onError,
  }) async {
    try {
      debugPrint('NFC read: starting session...');
      final pollingOpts = _pollingOptions();
      NfcManager.instance.startSession(
        alertMessage: 'NFCタグにiPhoneをかざしてください',
        pollingOptions: pollingOpts,
        onDiscovered: (NfcTag tag) async {
          try {
            debugPrint('NFC read: tag discovered! keys=${tag.data.keys}');

            final ndef = Ndef.from(tag);
            if (ndef == null) {
              onError('NDEFデータがありません。先に書き込みを行ってください');
              await NfcManager.instance.stopSession(errorMessage: 'NDEF非対応');
              await _reEnableSuppression();
              return;
            }

            final cachedMessage = ndef.cachedMessage;
            if (cachedMessage == null || cachedMessage.records.isEmpty) {
              onError('タグにデータが記録されていません');
              await NfcManager.instance.stopSession(alertMessage: 'データなし');
              await _reEnableSuppression();
              return;
            }

            final records = <Map<String, String>>[];
            for (final record in cachedMessage.records) {
              records.add(_parseNdefRecord(record));
            }

            onSuccess(records);
            await NfcManager.instance.stopSession(alertMessage: '読み取り完了');
              await _reEnableSuppression();
          } catch (e) {
            debugPrint('NFC read error: $e');
            onError('読み取りエラー: $e');
            await NfcManager.instance.stopSession(errorMessage: 'エラーが発生しました');
              await _reEnableSuppression();
          }
        },
        onError: (error) async {
          debugPrint('NFC session error: $error');
          onError('NFCエラー: $error');
        },
      );
    } catch (e) {
      debugPrint('NFC session start error: $e');
      onError('NFCセッション開始エラー: $e');
    }
  }

  /// NFCセッションを停止する
  static Future<void> stopSession() async {
    try {
      await NfcManager.instance.stopSession();
    } catch (_) {}
    await _reEnableSuppression();
  }

  /// NDEF URI Recordを作成する
  static NdefRecord _createUriRecord(String uri) {
    int identifierCode;
    String uriBody;

    if (uri.startsWith('http://www.')) {
      identifierCode = 0x01;
      uriBody = uri.substring(11);
    } else if (uri.startsWith('https://www.')) {
      identifierCode = 0x02;
      uriBody = uri.substring(12);
    } else if (uri.startsWith('http://')) {
      identifierCode = 0x03;
      uriBody = uri.substring(7);
    } else if (uri.startsWith('https://')) {
      identifierCode = 0x04;
      uriBody = uri.substring(8);
    } else if (uri.startsWith('tel:')) {
      identifierCode = 0x05;
      uriBody = uri.substring(4);
    } else {
      identifierCode = 0x00;
      uriBody = uri;
    }

    final payload = Uint8List.fromList([
      identifierCode,
      ...uriBody.codeUnits,
    ]);

    return NdefRecord(
      typeNameFormat: NdefTypeNameFormat.nfcWellknown,
      type: Uint8List.fromList([0x55]), // 'U'
      identifier: Uint8List(0),
      payload: payload,
    );
  }

  static Map<String, String> _parseNdefRecord(NdefRecord record) {
    if (record.typeNameFormat == NdefTypeNameFormat.nfcWellknown) {
      if (record.type.length == 1 && record.type[0] == 0x55) {
        return _parseUriRecord(record);
      }
      if (record.type.length == 1 && record.type[0] == 0x54) {
        return _parseTextRecord(record);
      }
    }
    return {
      'type': 'Unknown',
      'value': String.fromCharCodes(record.payload),
    };
  }

  static Map<String, String> _parseUriRecord(NdefRecord record) {
    const uriPrefixes = {
      0x00: '',
      0x01: 'http://www.',
      0x02: 'https://www.',
      0x03: 'http://',
      0x04: 'https://',
      0x05: 'tel:',
      0x06: 'mailto:',
    };

    if (record.payload.isEmpty) {
      return {'type': 'URI', 'value': ''};
    }

    final code = record.payload[0];
    final prefix = uriPrefixes[code] ?? '';
    final body = String.fromCharCodes(record.payload.sublist(1));
    final fullUri = '$prefix$body';

    if (fullUri.startsWith('tel:')) {
      return {'type': '電話番号', 'value': fullUri};
    }
    return {'type': 'URL', 'value': fullUri};
  }

  static Map<String, String> _parseTextRecord(NdefRecord record) {
    if (record.payload.isEmpty) {
      return {'type': 'Text', 'value': ''};
    }
    final langCodeLength = record.payload[0] & 0x3F;
    final text = String.fromCharCodes(
      record.payload.sublist(1 + langCodeLength),
    );
    return {'type': 'Text', 'value': text};
  }
}
