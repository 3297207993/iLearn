import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilearn/models/timetable.dart';
import 'package:ilearn/pages/timetable_page.dart';
import 'package:ilearn/util/ilearn_api.dart';

import '../helpers/fake_ilearn_api.dart';
import '../helpers/test_data.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  /// 课程块把标题和地点合在一段富文本里，按纯文本内容查找。
  Finder courseText(String text) => find.byWidgetPredicate(
    (widget) => widget is RichText && widget.text.toPlainText().contains(text),
  );

  TimetableData buildWeek({
    int? requestedWeek,
    List<CourseSchedule> mondayCourses = const [],
  }) {
    final week = requestedWeek ?? 3;
    return buildTimetableData(
      currentWeek: week,
      timetableWeek: [
        buildTimetableDay(
          currentDay: 1,
          currentDate: '2025-09-15',
          courseScheduleList: mondayCourses,
        ),
        for (var i = 0; i < 6; i++)
          buildTimetableDay(
            currentDay: i + 2,
            currentDate: '2025-09-${16 + i}',
          ),
      ],
    );
  }

  testWidgets('展示周次、日期与课程块', (tester) async {
    final fake = FakeIlearnApi(
      timetableWeekHandler: (_) async => buildWeek(
        mondayCourses: [
          buildCourseSchedule(
            section: '1,2',
            courseName: '数据结构',
            roomName: 'A101',
          ),
        ],
      ),
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(const TimetablePage()));
    await tester.pumpAndSettle();

    expect(fake.timetableWeekCalls, [null]);
    expect(find.text('第3周'), findsOneWidget);
    expect(find.text('09-15 ~ 09-21'), findsOneWidget);
    expect(find.text('周一'), findsOneWidget);
    expect(find.text('周日'), findsOneWidget);
    expect(courseText('数据结构'), findsOneWidget);
    expect(courseText('A101'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
  });

  testWidgets('长课程名和地点在课程块内完整显示，不被行数上限截断', (tester) async {
    // 常见手机宽度（360dp），列宽决定了每行能放几个字。
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    const courseName = '软件工程课程设计';
    const roomName = '计算机软件实验室（三）301';
    final fake = FakeIlearnApi(
      timetableWeekHandler: (_) async => buildWeek(
        mondayCourses: [
          buildCourseSchedule(
            section: '5,6,7,8',
            courseName: courseName,
            roomName: roomName,
          ),
        ],
      ),
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(const TimetablePage()));
    await tester.pumpAndSettle();

    final paragraph = tester.renderObject<RenderParagraph>(
      courseText(courseName),
    );
    // 标题和地点都要显示完：地点在 8 号字下要占 4 行，必须能放得下。
    expect(paragraph.text.toPlainText(), contains(roomName));
    expect(paragraph.didExceedMaxLines, isFalse);
    // 每行至少放得下 3 个汉字（标题字号 10）。
    expect(paragraph.size.width, greaterThanOrEqualTo(30));
    // 四节高（68 × 4 - 3）的课程块里，文字要能用掉 7 行左右。
    expect(paragraph.size.height, greaterThan(7 * 9.6));
  });

  testWidgets('切换周次与回到本周会重新请求接口', (tester) async {
    final fake = FakeIlearnApi(
      timetableWeekHandler: (week) async => buildWeek(requestedWeek: week),
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(const TimetablePage()));
    await tester.pumpAndSettle();
    expect(fake.timetableWeekCalls, [null]);
    expect(find.text('第3周'), findsOneWidget);
    expect(find.text('本周'), findsNothing);

    await tester.tap(find.byTooltip('下一周'));
    await tester.pumpAndSettle();
    expect(fake.timetableWeekCalls, [null, 4]);
    expect(find.text('第4周'), findsOneWidget);
    expect(find.text('本周'), findsOneWidget);

    await tester.tap(find.text('本周'));
    await tester.pumpAndSettle();
    expect(fake.timetableWeekCalls, [null, 4, null]);
    expect(find.text('第3周'), findsOneWidget);
    expect(find.text('本周'), findsNothing);
  });

  testWidgets('左右滑动切换上周 / 下周', (tester) async {
    final fake = FakeIlearnApi(
      timetableWeekHandler: (week) async => buildWeek(requestedWeek: week),
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(const TimetablePage()));
    await tester.pumpAndSettle();
    expect(fake.timetableWeekCalls, [null]);
    expect(find.text('第3周'), findsOneWidget);

    // 向左滑动 → 下一周
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(fake.timetableWeekCalls, [null, 4]);
    expect(find.text('第4周'), findsOneWidget);

    // 向右滑动 → 上一周，已缓存的周不再重复请求
    await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(fake.timetableWeekCalls, [null, 4]);
    expect(find.text('第3周'), findsOneWidget);
  });

  testWidgets('点击课程弹出详情并可观看回放', (tester) async {
    final fake = FakeIlearnApi(
      timetableWeekHandler: (_) async => buildWeek(
        mondayCourses: [
          buildCourseSchedule(
            resourceId: 'res-9',
            liveRecordName: '数据结构 第3次课',
            section: '1,2',
            teacherName: '张三',
            buildingName: '王湘浩楼',
            roomName: 'A101',
            timeRange: '08:00-09:40',
          ),
        ],
      ),
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(const TimetablePage()));
    await tester.pumpAndSettle();

    await tester.tap(courseText('数据结构'));
    await tester.pumpAndSettle();

    expect(find.text('张三'), findsOneWidget);
    expect(find.text('08:00-09:40（第1,2节）'), findsOneWidget);
    expect(find.text('王湘浩楼 A101'), findsOneWidget);
    expect(find.text('前卫南区'), findsOneWidget);

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, '观看回放'),
    );
    expect(button.onPressed, isNotNull);
  });

  testWidgets('没有录播资源时观看按钮禁用', (tester) async {
    final fake = FakeIlearnApi(
      timetableWeekHandler: (_) async => buildWeek(
        mondayCourses: [buildCourseSchedule(resourceId: '', liveStatus: 4)],
      ),
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(const TimetablePage()));
    await tester.pumpAndSettle();

    await tester.tap(courseText('数据结构'));
    await tester.pumpAndSettle();

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, '暂无回放'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('加载失败时显示错误并可重试', (tester) async {
    var shouldFail = true;
    final fake = FakeIlearnApi(
      timetableWeekHandler: (_) async {
        if (shouldFail) throw Exception('boom');
        return buildWeek();
      },
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(const TimetablePage()));
    await tester.pumpAndSettle();
    expect(find.text('加载课表失败'), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('重试'));
    await tester.pumpAndSettle();

    expect(find.text('第3周'), findsOneWidget);
    expect(find.text('加载课表失败'), findsNothing);
  });
}
