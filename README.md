# NFC Rewriter

NFCタグのURL・電話番号を書換え／読み取りするFlutterアプリ。

## 機能

- NFCタグの読み取り（既存NDEFレコードの内容表示）
- NFCタグへのURL書き込み（NDEF URI Record / http・https）
- NFCタグへの電話番号書き込み（NDEF URI Record / tel:スキーム）
- 入力バリデーション（URL形式／電話番号形式）
- 書き込み成功・失敗の結果表示

## 動作環境

- iOS 13以上（iPhone 7以降）
- Android 7.0 (API 24) 以上（NFC対応端末）

## セットアップ

```bash
# 依存パッケージのインストール
flutter pub get

# iOS実機で実行（NFCはシミュレータ非対応）
flutter run -d <iOS端末ID>

# Android実機で実行
flutter run -d <Android端末ID>
```

## iOS NFC設定（重要）

NFC機能を利用するには以下の設定がすべて必要です。プロジェクト内のファイルは設定済みですが、Xcode上での操作も必要です。

### 1. Info.plist（設定済み）

以下の2項目が `ios/Runner/Info.plist` に設定されています:

- **`NFCReaderUsageDescription`** — NFCの利用目的（App Store審査で必須）
  - `「NFCタグの読み取り・書込みを行うために使用します」`
- **`com.apple.developer.nfc.readersession.formats`** — 対応フォーマット
  - `NDEF`

### 2. Entitlements（設定済み）

`ios/Runner/Runner.entitlements` に NFC NDEF 読み取り権限が設定済みです。
Xcode pbxproj の Debug / Release / Profile すべてに `CODE_SIGN_ENTITLEMENTS` が紐づけ済みです。

### 3. Podfile（設定済み）

`platform :ios, '13.0'` に設定済みです（iOS 13以上が必須）。

### 4. Xcode Capabilities の有効化（手動操作が必要）

Xcodeでの設定が必要です:

1. `ios/Runner.xcworkspace` をXcodeで開く
2. 左ペインで **Runner** プロジェクトを選択
3. **TARGETS** > **Runner** を選択
4. **Signing & Capabilities** タブを開く
5. 左上の **+ Capability** をクリック
6. 検索窓に `NFC` と入力し、**Near Field Communication Tag Reading** を追加
7. Apple Developer アカウントの **Certificates, Identifiers & Profiles** で、使用する App ID の **NFC Tag Reading** がONであることを確認

> **注意:** Capabilityを追加すると Xcode が entitlements ファイルを上書きする場合があります。
> 追加後に `Runner.entitlements` の内容が `NDEF` を含んでいることを確認してください。

### 5. 設定ファイル一覧

| ファイル | 設定内容 | 状態 |
|---|---|---|
| `ios/Runner/Info.plist` | NFCReaderUsageDescription + formats | 設定済み |
| `ios/Runner/Runner.entitlements` | NFC NDEF 読み取り権限 | 設定済み |
| `ios/Runner.xcodeproj/project.pbxproj` | CODE_SIGN_ENTITLEMENTS (Debug/Release/Profile) | 設定済み |
| `ios/Podfile` | platform :ios, '13.0' | 設定済み |
| Xcode Capabilities | Near Field Communication Tag Reading | **要手動設定** |

## Android NFC設定（重要）

### 1. AndroidManifest.xml（設定済み）

`android/app/src/main/AndroidManifest.xml` に以下が設定されています:

- **`<uses-permission android:name="android.permission.NFC" />`** — NFC権限
- **`<uses-feature android:name="android.hardware.nfc" android:required="true" />`** — NFC必須宣言
- **`NDEF_DISCOVERED` Intent Filter** — http / https / tel スキームのNDEFタグ検出
- **`TECH_DISCOVERED` Intent Filter** — NDEF以外のタグへのフォールバック
- **`nfc_tech_filter.xml`** — `Ndef` / `NdefFormatable` テクノロジーフィルター

### 2. build.gradle.kts（設定済み）

| 項目 | 値 |
|---|---|
| `compileSdk` | 35 |
| `targetSdk` | 35 |
| `minSdk` | 24 (Android 7.0) |

### 3. 設定ファイル一覧

| ファイル | 設定内容 | 状態 |
|---|---|---|
| `android/app/src/main/AndroidManifest.xml` | NFC権限 + Intent Filter | 設定済み |
| `android/app/build.gradle.kts` | compileSdk=35, targetSdk=35, minSdk=24 | 設定済み |
| `android/app/src/main/res/xml/nfc_tech_filter.xml` | Ndef / NdefFormatable フィルター | 設定済み |

## Android APKビルド・配布手順

### デバッグAPKのビルド

```bash
flutter build apk --debug
# 出力先: build/app/outputs/flutter-apk/app-debug.apk
```

### リリースAPKのビルド

#### 1. 署名用 keystore の作成（初回のみ）

社内配布のため自己署名で問題ありません。

```bash
keytool -genkey -v \
  -keystore android/app/nfc-rewriter-release.jks \
  -keyalg RSA -keysize 2048 \
  -validity 10000 \
  -alias nfc-rewriter \
  -storepass <パスワード> \
  -keypass <パスワード> \
  -dname "CN=NFC Rewriter, OU=Dev, O=Company, L=Tokyo, ST=Tokyo, C=JP"
```

#### 2. key.properties の作成

`android/key.properties` を作成（**Gitにコミットしないこと**）:

```properties
storePassword=<パスワード>
keyPassword=<パスワード>
keyAlias=nfc-rewriter
storeFile=nfc-rewriter-release.jks
```

#### 3. build.gradle.kts に署名設定を追加

`android/app/build.gradle.kts` の `android { }` ブロック内に以下を追加:

```kotlin
// signingConfigs の定義（defaultConfig の前に追加）
val keystorePropertiesFile = rootProject.file("app/key.properties")
val keystoreProperties = java.util.Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(keystorePropertiesFile.inputStream())
}

signingConfigs {
    create("release") {
        keyAlias = keystoreProperties["keyAlias"] as String?
        keyPassword = keystoreProperties["keyPassword"] as String?
        storeFile = keystoreProperties["storeFile"]?.let { file(it) }
        storePassword = keystoreProperties["storePassword"] as String?
    }
}
```

`buildTypes > release` の `signingConfig` を変更:

```kotlin
buildTypes {
    release {
        signingConfig = signingConfigs.getByName("release")
    }
}
```

#### 4. リリースビルドの実行

```bash
flutter build apk --release
# 出力先: build/app/outputs/flutter-apk/app-release.apk
```

### APKの社内配布・インストール

Android端末で「提供元不明のアプリ」のインストールを許可する必要があります:

1. **Android 8.0以上の場合（推奨手順）:**
   - APKファイルを端末に転送（Slack / Google Drive / USB等）
   - ファイルマネージャーやブラウザでAPKをタップ
   - 「この提供元のアプリを許可」のダイアログが表示される → **許可** をタップ
   - インストールが開始される

2. **Android 7.0の場合:**
   - 「設定」→「セキュリティ」→「提供元不明のアプリ」を **ON**
   - APKをタップしてインストール
   - インストール後、セキュリティ上 **OFFに戻すことを推奨**

> **注意:** Google Play Protect が「有害なアプリ」と警告する場合があります。
> 社内配布であれば「インストールする」を選択して問題ありません。

## NFCテスト方法

### 前提条件（実機必須）

**NFCはiOSシミュレータ・Androidエミュレータでは動作しません。必ず実機を使用してください。**

- **iOS**: iPhone 7以降の実機 + Apple Developer Program（有料）への加入
- **Android**: NFC搭載の実機 + 端末の「設定」からNFCをON
- **NFCタグ**: 書き込み可能なNDEFタグ（NTAG213, NTAG215, NTAG216 など）

### 動作確認手順

```bash
# 1. 依存パッケージの取得
flutter pub get

# 2. iOS Podのインストール
cd ios && pod install && cd ..

# 3. 接続中のデバイスを確認
flutter devices

# 4. 実機で実行
flutter run -d <端末ID>
```

### テストシナリオ

1. **読み取りテスト**
   - ホーム画面で「読み取り」を選択
   - NFCタグを端末の背面上部にかざす
   - タグに記録されている内容（URL / 電話番号 / テキスト）が結果画面に表示される

2. **URL書き込みテスト**
   - ホーム画面で「URL書き込み」を選択
   - URLを入力（例: `https://example.com`）
   - 「NFCタグに書き込む」をタップ
   - NFCタグを端末にかざす
   - 「URLの書き込みが完了しました」と表示されれば成功
   - 読み取りモードで書き込まれた内容を確認

3. **電話番号書き込みテスト**
   - ホーム画面で「電話番号書き込み」を選択
   - 電話番号を入力（例: `090-1234-5678`）
   - 「NFCタグに書き込む」をタップ
   - NFCタグを端末にかざす
   - 「電話番号の書き込みが完了しました」と表示されれば成功

### トラブルシューティング

| 症状 | 原因 | 対処 |
|---|---|---|
| 「NFC非対応」と表示される | NFCが無効 or 非対応端末 | iOS: iPhone 7以降か確認 / Android: 設定でNFCをON |
| 「このタグは書き込みに対応していません」 | タグが読み取り専用 | 書き込み可能なNDEFタグ（NTAG213等）を使用 |
| 「データがタグの容量を超えています」 | URLが長すぎる | より容量の大きいタグ（NTAG215/216）を使用 |
| iOSでビルドエラー | Capability未設定 | 上記「Xcode Capabilities の有効化」を実施 |
| Podエラー | Podが未インストール | `cd ios && pod install` を実行 |
| AndroidでNFCが反応しない | 端末のNFC設定がOFF | 「設定」→「接続済みのデバイス」→「NFC」をON |
| APKインストール時にブロックされる | 提供元不明アプリが未許可 | 上記「APKの社内配布・インストール」を参照 |
| Android実機でビルドエラー | minSdkVersion不一致 | Android 7.0 (API 24) 以上の端末が必要 |

## プロジェクト構成

```
lib/
├── main.dart           # エントリポイント・ルーティング
├── screens/
│   ├── home_screen.dart       # ホーム画面（モード選択）
│   ├── url_input_screen.dart  # URL入力画面
│   ├── phone_input_screen.dart # 電話番号入力画面
│   ├── nfc_scan_screen.dart   # NFCスキャン画面
│   └── result_screen.dart     # 結果画面
├── services/
│   └── nfc_service.dart       # NFC読み書きサービス
├── widgets/
│   └── mode_card.dart         # モード選択カード
└── utils/
    └── validators.dart        # バリデーション
```
