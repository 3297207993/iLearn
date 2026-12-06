import 'dart:convert';

import 'package:ilearn/constants/app_constants.dart';

/// 从 HTML 中找到形如 `<input id/name="attrValue" ... value="...">` 的输入框并返回其 value。
String? extractInputValue(String html, String attrName, String attrValue) {
  final tagReg = RegExp(r'<input\b[^>]*>', caseSensitive: false);
  final attrReg = RegExp(
    '\\b$attrName\\s*=\\s*["\']${RegExp.escape(attrValue)}["\']',
    caseSensitive: false,
  );
  final valueReg = RegExp(
    '\\bvalue\\s*=\\s*["\']([^"\']*)["\']',
    caseSensitive: false,
  );
  for (final match in tagReg.allMatches(html)) {
    final tag = match.group(0);
    if (tag == null) continue;
    if (!attrReg.hasMatch(tag)) continue;
    final valueMatch = valueReg.firstMatch(tag);
    if (valueMatch != null) return valueMatch.group(1);
  }
  return null;
}

/// 解析形如 `callback({...})` 的 JSONP 响应文本。
Map<String, dynamic> parseJsonp(String text) {
  final start = text.indexOf('(');
  final end = text.lastIndexOf(')');
  if (start < 0 || end < 0 || end <= start) {
    throw FormatException('Invalid JSONP response: $text');
  }
  final body = text.substring(start + 1, end);
  final decoded = jsonDecode(body);
  return decoded is Map<String, dynamic> ? decoded : {};
}

/// 判断 URL 是否为携带 CAS ticket 的教务统一身份认证跳板页。
///
/// 只匹配「域名 + 精确路径」，避免误拦截该域名下的其他加载 / 子框架导航。
bool isSsoRelayUrl(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null) return false;
  return uri.host == AppConstants.jwcIdentityRelayHost &&
      uri.path.startsWith(AppConstants.jwcIdentityRelayPath);
}
