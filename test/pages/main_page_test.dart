import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilearn/models/class_list.dart';
import 'package:ilearn/pages/main_page.dart';
import 'package:ilearn/util/ilearn_api.dart';

import '../helpers/fake_ilearn_api.dart';
import '../helpers/test_data.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: child);

  /// 底部导航默认停在「课表」，需要先切换到「课程回放」。
  Future<void> openCourseReplay(WidgetTester tester) async {
    await tester.tap(find.text('课程回放'));
    await tester.pumpAndSettle();
  }

  /// 课表课程块把标题和地点合在一段富文本里，按纯文本内容查找。
  Finder courseBlockText(String text) => find.byWidgetPredicate(
    (widget) => widget is RichText && widget.text.toPlainText().contains(text),
  );

  testWidgets('底部导航默认展示课表并可切换到课程回放', (tester) async {
    final fake = FakeIlearnApi(
      termListHandler: () async => [buildTerm(id: 'term-1', selected: true)],
      classListHandler: (year, term) async => ClassListData(
        pageConfig: const PageConfig(),
        dataList: [buildCourse(courseName: '数据结构')],
      ),
      timetableWeekHandler: (_) async => buildTimetableData(
        currentWeek: 3,
        timetableWeek: [
          buildTimetableDay(
            currentDay: 1,
            currentDate: '2025-09-15',
            courseScheduleList: [
              buildCourseSchedule(courseName: '高等数学', section: '1,2'),
            ],
          ),
        ],
      ),
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(const MainPage()));
    await tester.pumpAndSettle();

    expect(find.text('学在吉大'), findsOneWidget);
    expect(find.text('课表'), findsOneWidget);
    expect(find.text('课程回放'), findsOneWidget);
    expect(find.text('第3周'), findsOneWidget);
    expect(courseBlockText('高等数学'), findsOneWidget);
    // 未选中的 Tab 处于 offstage，不应被找到。
    expect(find.text('数据结构'), findsNothing);

    await openCourseReplay(tester);
    expect(find.text('数据结构'), findsOneWidget);
    expect(find.text('第3周'), findsNothing);

    await tester.tap(find.text('课表'));
    await tester.pumpAndSettle();
    expect(courseBlockText('高等数学'), findsOneWidget);
    expect(find.text('数据结构'), findsNothing);
  });

  testWidgets('加载并展示默认选中学期的课程', (tester) async {
    final fake = FakeIlearnApi(
      termListHandler: () async => [
        buildTerm(
          id: 'term-2',
          year: 2025,
          num: 2,
          name: '第二学期',
          selected: true,
        ),
        buildTerm(id: 'term-1', year: 2025, num: 1, name: '第一学期'),
      ],
      classListHandler: (year, term) async => ClassListData(
        pageConfig: const PageConfig(totalCount: 1),
        dataList: [
          buildCourse(
            courseName: '数据结构',
            teacherName: '张三',
            statusName: '进行中',
            typeName: '公开课',
          ),
        ],
      ),
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(const MainPage()));
    await tester.pumpAndSettle();
    await openCourseReplay(tester);

    expect(find.text('学在吉大'), findsOneWidget);
    expect(find.text('2025 第二学期'), findsOneWidget);
    expect(fake.lastTermYear, 2025);
    expect(fake.lastTerm, 2);
    expect(find.text('数据结构'), findsOneWidget);
    expect(find.text('张三'), findsOneWidget);
    expect(find.text('进行中'), findsOneWidget);
    expect(find.text('公开课'), findsOneWidget);
  });

  testWidgets('切换学期后按新学期重新加载课程', (tester) async {
    final calls = <String>[];
    final fake = FakeIlearnApi(
      termListHandler: () async => [
        buildTerm(
          id: 'term-2',
          year: 2025,
          num: 2,
          name: '第二学期',
          selected: true,
        ),
        buildTerm(id: 'term-1', year: 2024, num: 1, name: '第一学期'),
      ],
      classListHandler: (year, term) async {
        calls.add('$year-$term');
        return ClassListData(
          pageConfig: const PageConfig(),
          dataList: [buildCourse(courseName: term == 2 ? '秋季课程' : '春季课程')],
        );
      },
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(const MainPage()));
    await tester.pumpAndSettle();
    await openCourseReplay(tester);
    expect(find.text('秋季课程'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2024 第一学期').last);
    await tester.pumpAndSettle();

    expect(calls, ['2025-2', '2024-1']);
    expect(find.text('春季课程'), findsOneWidget);
    expect(find.text('秋季课程'), findsNothing);
  });

  testWidgets('学期加载失败时显示错误', (tester) async {
    final fake = FakeIlearnApi(
      termListHandler: () async => throw Exception('boom'),
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(const MainPage()));
    await tester.pumpAndSettle();
    await openCourseReplay(tester);

    expect(find.text('加载学期列表失败'), findsOneWidget);
  });

  testWidgets('学期列表为空时按加载失败处理', (tester) async {
    final fake = FakeIlearnApi(termListHandler: () async => []);
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(const MainPage()));
    await tester.pumpAndSettle();
    await openCourseReplay(tester);

    expect(find.text('加载学期列表失败'), findsOneWidget);
  });

  testWidgets('课程加载失败时显示错误并可重试', (tester) async {
    var shouldFail = true;
    final fake = FakeIlearnApi(
      termListHandler: () async => [buildTerm(id: 'term-1', selected: true)],
      classListHandler: (year, term) async {
        if (shouldFail) throw Exception('boom');
        return ClassListData(
          pageConfig: const PageConfig(),
          dataList: [buildCourse(courseName: '数据结构')],
        );
      },
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(const MainPage()));
    await tester.pumpAndSettle();
    await openCourseReplay(tester);
    expect(find.text('加载课程列表失败'), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('重试'));
    await tester.pumpAndSettle();

    expect(find.text('数据结构'), findsOneWidget);
    expect(find.text('加载课程列表失败'), findsNothing);
  });

  testWidgets('课程列表为空时显示提示', (tester) async {
    final fake = FakeIlearnApi(
      termListHandler: () async => [buildTerm(id: 'term-1', selected: true)],
      classListHandler: (year, term) async =>
          const ClassListData(pageConfig: PageConfig(), dataList: []),
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(const MainPage()));
    await tester.pumpAndSettle();
    await openCourseReplay(tester);

    expect(find.text('该学期暂无课程'), findsOneWidget);
  });
}
