import 'package:flutter_test/flutter_test.dart';
import 'package:ilearn/models/api_envelope.dart';

void main() {
  group('unwrapApiData 成功场景', () {
    test('code 为 1000 时返回 data', () {
      final data = unwrapApiData({
        'code': '1000',
        'status': '1',
        'message': '查询成功',
        'data': {'dataList': [], 'pageConfig': {}},
      });

      expect(data, {'dataList': <dynamic>[], 'pageConfig': <String, dynamic>{}});
    });

    test('code 为数字 1000 时同样成功', () {
      final data = unwrapApiData({
        'code': 1000,
        'data': {'id': '1'},
      });

      expect(data, {'id': '1'});
    });

    test('status 为 1 且没有 success 字段时成功', () {
      final data = unwrapApiData({
        'status': '1',
        'data': {'id': '1'},
      });

      expect(data, {'id': '1'});
    });

    test('status 为 1 且 success 为 true 时成功', () {
      final data = unwrapApiData({
        'status': '1',
        'success': true,
        'data': {'id': '1'},
      });

      expect(data, {'id': '1'});
    });

    test('status 为 1 且 success 为字符串 "true" 时成功', () {
      final data = unwrapApiData({
        'status': '1',
        'success': 'true',
        'data': {'id': '1'},
      });

      expect(data, {'id': '1'});
    });

    test('code 为 1000 时忽略 status 与 success', () {
      final data = unwrapApiData({
        'code': '1000',
        'status': '0',
        'success': false,
        'data': {'id': '1'},
      });

      expect(data, {'id': '1'});
    });
  });

  group('unwrapApiData 失败场景', () {
    test('status 为 1 但 success 为 false 时抛错', () {
      expect(
        () => unwrapApiData({
          'status': '1',
          'success': false,
          'message': '操作失败',
          'data': {'id': '1'},
        }),
        throwsA(
          isA<IlearnApiException>()
              .having((e) => e.message, 'message', '操作失败')
              .having((e) => e.code, 'code', isNull),
        ),
      );
    });

    test('业务失败时抛出服务端信息与错误码', () {
      expect(
        () => unwrapApiData({
          'code': '2000',
          'status': '0',
          'message': '登录已过期',
        }),
        throwsA(
          isA<IlearnApiException>()
              .having((e) => e.message, 'message', '登录已过期')
              .having((e) => e.code, 'code', '2000'),
        ),
      );
    });

    test('业务失败且 message 为空时使用默认文案', () {
      expect(
        () => unwrapApiData({'code': '2000'}),
        throwsA(
          isA<IlearnApiException>().having(
            (e) => e.message,
            'message',
            '请求失败',
          ),
        ),
      );
    });

    test('成功响应缺少 data 字段时抛错', () {
      expect(
        () => unwrapApiData({'code': '1000', 'message': '查询成功'}),
        throwsA(
          isA<IlearnApiException>()
              .having((e) => e.message, 'message', '查询成功')
              .having((e) => e.code, 'code', '1000'),
        ),
      );
    });

    test('data 不是对象时抛错', () {
      expect(
        () => unwrapApiData({'code': '1000', 'data': [1, 2]}),
        throwsA(
          isA<IlearnApiException>().having(
            (e) => e.message,
            'message',
            '响应缺少 data 字段',
          ),
        ),
      );
    });

    test('空信封按失败处理', () {
      expect(
        () => unwrapApiData(const {}),
        throwsA(
          isA<IlearnApiException>()
              .having((e) => e.message, 'message', '请求失败')
              .having((e) => e.code, 'code', isNull),
        ),
      );
    });
  });

  group('IlearnApiException', () {
    test('toString 返回服务端信息', () {
      const error = IlearnApiException('登录已过期', code: '2000');

      expect(error.toString(), '登录已过期');
    });
  });
}
