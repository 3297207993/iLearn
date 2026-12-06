import 'package:flutter_test/flutter_test.dart';
import 'package:ilearn/models/json_parsing.dart';

void main() {
  group('asString', () {
    test('null 转为空字符串', () {
      expect(asString(null), '');
    });

    test('字符串原样返回', () {
      expect(asString('abc'), 'abc');
    });

    test('数字和布尔转为字符串', () {
      expect(asString(42), '42');
      expect(asString(1.5), '1.5');
      expect(asString(true), 'true');
    });
  });

  group('asInt', () {
    test('int 原样返回', () {
      expect(asInt(42), 42);
      expect(asInt(-7), -7);
    });

    test('double 截断为整数', () {
      expect(asInt(3.9), 3);
      expect(asInt(-3.9), -3);
    });

    test('数字字符串（允许前后空白）', () {
      expect(asInt('42'), 42);
      expect(asInt(' -7 '), -7);
    });

    test('无法解析时返回 0', () {
      expect(asInt('42.5'), 0);
      expect(asInt('abc'), 0);
      expect(asInt(null), 0);
      expect(asInt(true), 0);
      expect(asInt(''), 0);
    });
  });

  group('asBool', () {
    test('bool 原样返回', () {
      expect(asBool(true), isTrue);
      expect(asBool(false), isFalse);
    });

    test('数字 0 为 false，非 0 为 true', () {
      expect(asBool(0), isFalse);
      expect(asBool(1), isTrue);
      expect(asBool(2), isTrue);
      expect(asBool(-1), isTrue);
    });

    test('字符串 0/1 与 true/false（不区分大小写）', () {
      expect(asBool('0'), isFalse);
      expect(asBool('1'), isTrue);
      expect(asBool('true'), isTrue);
      expect(asBool('TRUE'), isTrue);
      expect(asBool(' false '), isFalse);
    });

    test('其他值与 null 视为 false', () {
      expect(asBool(null), isFalse);
      expect(asBool('yes'), isFalse);
      expect(asBool(''), isFalse);
    });
  });

  group('asStringList', () {
    test('列表逐项转字符串并过滤空字符串', () {
      expect(
        asStringList([1, 'a', null, '', false]),
        ['1', 'a', 'false'],
      );
    });

    test('单个值包装为单元素列表', () {
      expect(asStringList('张三'), ['张三']);
      expect(asStringList(42), ['42']);
    });

    test('null 与空白字符串返回空列表', () {
      expect(asStringList(null), isEmpty);
      expect(asStringList('   '), isEmpty);
    });

    test('空列表返回空列表', () {
      expect(asStringList(<dynamic>[]), isEmpty);
    });
  });

  group('asRawList', () {
    test('列表返回副本', () {
      final source = [1, {'a': 2}];
      final result = asRawList(source);
      expect(result, source);
      result.add(3);
      expect(source, hasLength(2));
    });

    test('非列表返回空列表', () {
      expect(asRawList(null), isEmpty);
      expect(asRawList('abc'), isEmpty);
      expect(asRawList({'a': 1}), isEmpty);
    });
  });

  group('parseList', () {
    List<String> parseNames(dynamic value) {
      return parseList(value, (json) => asString(json['name']));
    }

    test('解析对象数组', () {
      expect(
        parseNames([
          {'name': '张三'},
          {'name': 42},
        ]),
        ['张三', '42'],
      );
    });

    test('过滤非 Map 元素', () {
      expect(
        parseNames([
          null,
          1,
          'x',
          {'name': '李四'},
        ]),
        ['李四'],
      );
    });

    test('非列表输入返回空列表', () {
      expect(parseNames(null), isEmpty);
      expect(parseNames('abc'), isEmpty);
      expect(parseNames({'name': '张三'}), isEmpty);
    });

    test('空列表返回空列表', () {
      expect(parseNames(<dynamic>[]), isEmpty);
    });
  });
}
