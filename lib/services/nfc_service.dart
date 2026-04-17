import 'dart:typed_data';
import 'package:nfc_manager/nfc_manager.dart';

/// NFC読み書き処理を提供するサービスクラス
class NfcService {
  /// NFC機能が利用可能かチェック
  static Future<bool> isAvailable() async {
    return NfcManager.instance.isAvailable();
  }

  /// NFCタグにURLを書き込む
  ///
  /// [url] http:// or https:// で始まるURL文字列
  /// 書き込み完了後にセッションを自動停止する
  static Future<void> writeUrl({
    required String url,
    required void Function(String message) onSuccess,
    required void Function(String error) onError,
  }) async {
    try {
      NfcManager.instance.startSession(
        alertMessage: 'NFCタグにiPhoneをかざしてください',
        onDiscovered: (NfcTag tag) async {
          try {
            final ndef = Ndef.from(tag);
            if (ndef == null || !ndef.isWritable) {
              onError('このタグは書き込みに対応していません');
              await NfcManager.instance.stopSession(errorMessage: '書き込み不可');
              return;
            }

            final record = _createUriRecord(url);
            final message = NdefMessage([record]);

            if (ndef.maxSize < message.byteLength) {
              onError('データがタグの容量を超えています');
              await NfcManager.instance.stopSession(errorMessage: '容量不足');
              return;
            }

            await ndef.write(message);
            onSuccess('URLの書き込みが完了しました');
            await NfcManager.instance.stopSession(alertMessage: '書き込み完了');
          } catch (e) {
            onError('書き込みエラー: $e');
            await NfcManager.instance.stopSession(errorMessage: 'エラーが発生しました');
          }
        },
        onError: (error) async {
          onError('NFCエラー: $error');
        },
      );
    } catch (e) {
      onError('NFCセッション開始エラー: $e');
    }
  }

  /// NFCタグに電話番号を書き込む（tel:スキーム）
  ///
  /// [phoneNumber] +を含む国際形式またはローカル形式の電話番号
  static Future<void> writePhoneNumber({
    required String phoneNumber,
    required void Function(String message) onSuccess,
    required void Function(String error) onError,
  }) async {
    try {
      NfcManager.instance.startSession(
        alertMessage: 'NFCタグにiPhoneをかざしてください',
        onDiscovered: (NfcTag tag) async {
          try {
            final ndef = Ndef.from(tag);
            if (ndef == null || !ndef.isWritable) {
              onError('このタグは書き込みに対応していません');
              await NfcManager.instance.stopSession(errorMessage: '書き込み不可');
              return;
            }

            final telUri = 'tel:$phoneNumber';
            final record = _createUriRecord(telUri);
            final message = NdefMessage([record]);

            if (ndef.maxSize < message.byteLength) {
              onError('データがタグの容量を超えています');
              await NfcManager.instance.stopSession(errorMessage: '容量不足');
              return;
            }

            await ndef.write(message);
            onSuccess('電話番号の書き込みが完了しました');
            await NfcManager.instance.stopSession(alertMessage: '書き込み完了');
          } catch (e) {
            onError('書き込みエラー: $e');
            await NfcManager.instance.stopSession(errorMessage: 'エラーが発生しました');
          }
        },
        onError: (error) async {
          onError('NFCエラー: $error');
        },
      );
    } catch (e) {
      onError('NFCセッション開始エラー: $e');
    }
  }

  /// NFCタグからNDEFレコードを読み取る
  static Future<void> read({
    required void Function(List<Map<String, String>> records) onSuccess,
    required void Function(String error) onError,
  }) async {
    try {
      NfcManager.instance.startSession(
        alertMessage: 'NFCタグにiPhoneをかざしてください',
        onDiscovered: (NfcTag tag) async {
          try {
            final ndef = Ndef.from(tag);
            if (ndef == null) {
              onError('NDEFに対応していないタグです');
              await NfcManager.instance.stopSession(errorMessage: 'NDEF非対応');
              return;
            }

            final cachedMessage = ndef.cachedMessage;
            if (cachedMessage == null || cachedMessage.records.isEmpty) {
              onError('タグにデータが記録されていません');
              await NfcManager.instance.stopSession(alertMessage: 'データなし');
              return;
            }

            final records = <Map<String, String>>[];
            for (final record in cachedMessage.records) {
              records.add(_parseNdefRecord(record));
            }

            onSuccess(records);
            await NfcManager.instance.stopSession(alertMessage: '読み取り完了');
          } catch (e) {
            onError('読み取りエラー: $e');
            await NfcManager.instance.stopSession(errorMessage: 'エラーが発生しました');
          }
        },
        onError: (error) async {
          onError('NFCエラー: $error');
        },
      );
    } catch (e) {
      onError('NFCセッション開始エラー: $e');
    }
  }

  /// NFCセッションを停止する
  static Future<void> stopSession() async {
    try {
      await NfcManager.instance.stopSession();
    } catch (_) {
      // セッションが開始されていない場合は無視
    }
  }

  /// NDEF URI Recordを作成する
  static NdefRecord _createUriRecord(String uri) {
    // NDEF URI Record: TNF=0x01(Well-Known), Type="U"
    // URI Identifier Code: 各プレフィックスに対応する1バイトのコード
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
      // 不明なスキーム: コード0x00でフルURIを格納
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

  /// NDEFレコードをパースしてtypeとvalueのMapを返す
  static Map<String, String> _parseNdefRecord(NdefRecord record) {
    if (record.typeNameFormat == NdefTypeNameFormat.nfcWellknown) {
      // URI Record (type = 'U' = 0x55)
      if (record.type.length == 1 && record.type[0] == 0x55) {
        return _parseUriRecord(record);
      }
      // Text Record (type = 'T' = 0x54)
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
