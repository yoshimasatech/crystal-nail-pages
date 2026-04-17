/// URL形式のバリデーション
String? validateUrl(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'URLを入力してください';
  }
  final trimmed = value.trim();
  // http:// または https:// で始まる必要がある
  if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
    return 'http:// または https:// で始まるURLを入力してください';
  }
  final uri = Uri.tryParse(trimmed);
  if (uri == null || !uri.hasAuthority) {
    return '正しいURL形式で入力してください';
  }
  return null;
}

/// 電話番号形式のバリデーション
String? validatePhoneNumber(String? value) {
  if (value == null || value.trim().isEmpty) {
    return '電話番号を入力してください';
  }
  final trimmed = value.trim();
  // 数字、ハイフン、プラス記号、括弧、スペースを許容
  final phoneRegex = RegExp(r'^\+?[\d\s\-()]{7,20}$');
  if (!phoneRegex.hasMatch(trimmed)) {
    return '正しい電話番号形式で入力してください';
  }
  return null;
}

/// 電話番号をtel: URI用にクリーンアップ（ハイフン・スペース・括弧を除去）
String cleanPhoneNumber(String phone) {
  return phone.replaceAll(RegExp(r'[\s\-()]'), '');
}
