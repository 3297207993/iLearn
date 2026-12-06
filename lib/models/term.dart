import 'package:ilearn/models/json_parsing.dart';

/// 学期（`common/termList` 返回的 `data.dataList` 元素）。
class Term {
  /// 学期ID
  final String id;

  /// 学年，如 2025
  final int year;

  /// 学期编号：1 表示第一学期，2 表示第二学期
  final int num;

  /// 学期名称，如“第二学期”
  final String name;

  /// 开始日期
  final String startDate;

  /// 结束日期
  final String endDate;

  /// 是否为当前选中学期
  final bool selected;

  const Term({
    required this.id,
    required this.year,
    required this.num,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.selected,
  });

  factory Term.fromJson(Map<String, dynamic> json) {
    return Term(
      id: asString(json['id']),
      year: asInt(json['year']),
      num: asInt(json['num']),
      name: asString(json['name']),
      startDate: asString(json['startDate']),
      endDate: asString(json['endDate']),
      selected: asBool(json['selected']),
    );
  }
}
