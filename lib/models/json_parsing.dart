/// iLearn 接口的宽松 JSON 解析工具。
///
/// 后端同一字段可能以数字、字符串、布尔或 null 下发（如 `selected: "1"`、
/// `enableWater: true`），这里统一归一化，避免模型构造因类型波动而抛异常。
library;

/// 转字符串；null 转为空字符串。
String asString(dynamic value) => value?.toString() ?? '';

/// 转整数；兼容 int / double / 数字字符串，无法解析时返回 0。
int asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(asString(value).trim()) ?? 0;
}

/// 转布尔；兼容 bool / 0、1 / "0"、"1" / "true"、"false"。
bool asBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  final text = asString(value).trim().toLowerCase();
  return text == '1' || text == 'true';
}

/// 转字符串列表；兼容 List 与单个值。
List<String> asStringList(dynamic value) {
  if (value is List) {
    return value.map(asString).where((item) => item.isNotEmpty).toList();
  }
  final text = asString(value).trim();
  return text.isEmpty ? const [] : [text];
}

/// 原样转列表；用于元素结构未在接口文档中给出的数组字段。
List<dynamic> asRawList(dynamic value) {
  return value is List ? List<dynamic>.from(value) : const [];
}

/// 解析 `dataList` 之类的对象数组。
List<T> parseList<T>(
  dynamic value,
  T Function(Map<String, dynamic> json) fromJson,
) {
  if (value is! List) return const [];
  return value
      .whereType<Map>()
      .map((item) => fromJson(Map<String, dynamic>.from(item)))
      .toList();
}
