import 'package:flutter_test/flutter_test.dart';
import 'package:ilearn/models/term.dart';

void main() {
  group('Term.fromJson', () {
    test('解析完整学期数据并兼容数字/字符串混淆', () {
      final term = Term.fromJson({
        'id': 1001,
        'year': '2025',
        'num': '2',
        'name': '第二学期',
        'startDate': '2025-08-25',
        'endDate': '2026-01-11',
        'selected': '1',
      });

      expect(term.id, '1001');
      expect(term.year, 2025);
      expect(term.num, 2);
      expect(term.name, '第二学期');
      expect(term.startDate, '2025-08-25');
      expect(term.endDate, '2026-01-11');
      expect(term.selected, isTrue);
    });

    test('selected 为 0 时解析为 false', () {
      final term = Term.fromJson({'selected': 0});

      expect(term.selected, isFalse);
    });

    test('缺失字段使用安全默认值', () {
      final term = Term.fromJson(const {});

      expect(term.id, '');
      expect(term.year, 0);
      expect(term.num, 0);
      expect(term.name, '');
      expect(term.startDate, '');
      expect(term.endDate, '');
      expect(term.selected, isFalse);
    });
  });
}
