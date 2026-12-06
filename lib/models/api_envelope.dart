import 'package:ilearn/models/json_parsing.dart';

/// 校验接口信封并取出 `data`；业务失败时抛出 [IlearnApiException]。
///
/// iLearn 各接口的成功标识不完全一致：课程、学期等接口用 `code == "1000"`，
/// 录播详情接口用 `status == "1"`，部分接口还会附带 `success` 布尔值。
/// 这里统一按以下规则判定成功：
/// - `code == "1000"`，或
/// - `status == "1"` 且（没有 `success` 字段，或 `success` 为真）。
Map<String, dynamic> unwrapApiData(Map<String, dynamic> body) {
  final code = asString(body['code']);
  final status = asString(body['status']);
  final hasSuccess = body.containsKey('success');
  final success = asBool(body['success']);
  final ok = code == '1000' ||
      (status == '1' && (!hasSuccess || success));
  final message = asString(body['message']);
  if (!ok) {
    throw IlearnApiException(
      message.isEmpty ? '请求失败' : message,
      code: code.isEmpty ? null : code,
    );
  }
  final data = body['data'];
  if (data is! Map) {
    throw IlearnApiException(
      message.isEmpty ? '响应缺少 data 字段' : message,
      code: code.isEmpty ? null : code,
    );
  }
  return Map<String, dynamic>.from(data);
}

/// 接口业务错误（HTTP 200 但 `code/status` 表示失败）。
class IlearnApiException implements Exception {
  /// 服务端返回的错误信息
  final String message;

  /// 服务端错误码（若有）
  final String? code;

  const IlearnApiException(this.message, {this.code});

  @override
  String toString() => message;
}
