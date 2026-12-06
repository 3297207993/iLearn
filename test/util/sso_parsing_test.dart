import 'package:flutter_test/flutter_test.dart';
import 'package:ilearn/util/sso_parsing.dart';

void main() {
  group('extractInputValue', () {
    const html = '''
<html>
  <body>
    <form>
      <input type="hidden" id="username" value="20230001" />
      <input type="hidden" name="password" value="cGFzc3dvcmQ=" />
      <input type="hidden" id="lt" value="LT-1" />
    </form>
  </body>
</html>
''';

    test('按 id 提取用户名', () {
      expect(extractInputValue(html, 'id', 'username'), '20230001');
    });

    test('按 name 提取密码', () {
      expect(extractInputValue(html, 'name', 'password'), 'cGFzc3dvcmQ=');
    });

    test('没有匹配的输入框返回 null', () {
      expect(extractInputValue(html, 'id', 'not-exist'), isNull);
    });

    test('属性名与标签不区分大小写', () {
      const upper = '<INPUT ID="username" VALUE="bob">';

      expect(extractInputValue(upper, 'id', 'username'), 'bob');
    });

    test('支持单引号', () {
      const singleQuoted = "<input id='username' value='bob'>";

      expect(extractInputValue(singleQuoted, 'id', 'username'), 'bob');
    });

    test('value 属性可以出现在匹配属性之前', () {
      const reordered = '<input value="bob" id="username">';

      expect(extractInputValue(reordered, 'id', 'username'), 'bob');
    });

    test('匹配的输入框没有 value 时返回 null', () {
      const noValue = '<input id="username">';

      expect(extractInputValue(noValue, 'id', 'username'), isNull);
    });

    test('标签跨行时仍可解析', () {
      const multiline = '''
<input
  type="hidden"
  id="username"
  value="bob"
>
''';

      expect(extractInputValue(multiline, 'id', 'username'), 'bob');
    });

    test('属性值中的正则特殊字符按字面匹配', () {
      const special = '<input data-x="a.b(c)" value="ok">';

      expect(extractInputValue(special, 'data-x', 'a.b(c)'), 'ok');
    });

    test('跳过不匹配的输入框', () {
      const multiple = '''
<input id="username" value="first" />
<input id="other" value="second" />
''';

      expect(extractInputValue(multiple, 'id', 'other'), 'second');
    });
  });

  group('parseJsonp', () {
    test('解析回调中的对象', () {
      final result = parseJsonp(
        'jsonpcallback({"lt":"LT-1","execution":"e1"})',
      );

      expect(result, {'lt': 'LT-1', 'execution': 'e1'});
    });

    test('允许回调前后有空白与分号', () {
      final result = parseJsonp(
        '  logincallback({"ticket":"ST-1"});\n',
      );

      expect(result, {'ticket': 'ST-1'});
    });

    test('字符串内的右括号不影响解析', () {
      final result = parseJsonp('callback({"msg":"x)y"})');

      expect(result, {'msg': 'x)y'});
    });

    test('返回数组时得到空 Map', () {
      final result = parseJsonp('callback([1,2,3])');

      expect(result, isEmpty);
    });

    test('缺少括号时抛 FormatException', () {
      expect(() => parseJsonp('not-jsonp'), throwsFormatException);
      expect(() => parseJsonp('callback({"a":1}'), throwsFormatException);
    });

    test('回调内不是合法 JSON 时抛 FormatException', () {
      expect(() => parseJsonp('callback()'), throwsFormatException);
      expect(() => parseJsonp('callback({bad})'), throwsFormatException);
    });
  });

  group('isSsoRelayUrl', () {
    test('匹配携带 ticket 的跳板页', () {
      expect(
        isSsoRelayUrl(
          'https://jwcidentity.jlu.edu.cn/iplat-pass-jlu/thirdLogin/jlu/login'
          '?ticket=ST-123',
        ),
        isTrue,
      );
    });

    test('无查询参数时仍匹配', () {
      expect(
        isSsoRelayUrl(
          'https://jwcidentity.jlu.edu.cn/iplat-pass-jlu/thirdLogin/jlu/login',
        ),
        isTrue,
      );
    });

    test('其他域名不匹配', () {
      expect(
        isSsoRelayUrl(
          'https://example.com/iplat-pass-jlu/thirdLogin/jlu/login',
        ),
        isFalse,
      );
    });

    test('同域名下的其他路径不匹配', () {
      expect(
        isSsoRelayUrl(
          'https://jwcidentity.jlu.edu.cn/iplat-pass-jlu/other',
        ),
        isFalse,
      );
    });

    test('无法解析的地址不匹配', () {
      expect(isSsoRelayUrl('not a url'), isFalse);
    });
  });
}
