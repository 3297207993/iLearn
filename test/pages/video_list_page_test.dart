import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilearn/models/live_record.dart';
import 'package:ilearn/pages/video_list_page.dart';
import 'package:ilearn/util/ilearn_api.dart';

import '../helpers/fake_ilearn_api.dart';
import '../helpers/test_data.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: child);

  Widget buildPage({String courseName = '数据结构'}) {
    return VideoListPage(
      teachClassId: 'teach-1',
      termId: 'term-1',
      courseName: courseName,
    );
  }

  testWidgets('加载并展示录播记录与状态', (tester) async {
    final fake = FakeIlearnApi(
      liveAndRecordListHandler: (teachClassId, termId) async => [
        buildLiveRecord(
          liveRecordName: '可回看课程',
          liveStatus: '3',
          currentDay: 3,
          currentDate: '2025-09-03',
          videoTimes: 3725,
        ),
        buildLiveRecord(
          liveRecordName: '直播中课程',
          liveStatus: '2',
          resourceId: 'resource-2',
          videoTimes: 0,
        ),
        buildLiveRecord(
          liveRecordName: '未开始课程',
          liveStatus: '1',
          resourceId: 'resource-3',
          videoTimes: 0,
        ),
      ],
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(buildPage()));
    await tester.pumpAndSettle();

    expect(fake.lastTeachClassId, 'teach-1');
    expect(fake.lastTermId, 'term-1');
    expect(find.text('数据结构'), findsOneWidget);

    expect(find.text('可回看课程'), findsOneWidget);
    expect(find.text('直播中课程'), findsOneWidget);
    expect(find.text('未开始课程'), findsOneWidget);

    expect(find.text('可回看'), findsOneWidget);
    expect(find.text('直播中'), findsNWidgets(2)); // 状态标签 + 按钮文案
    expect(find.text('暂未开始'), findsOneWidget);

    expect(find.text('2025-09-03 周三'), findsOneWidget);
    expect(find.text('08:00-09:40'), findsNWidgets(3));
    expect(find.text('第1-2节'), findsNWidgets(3));
    expect(find.text('01:02:05'), findsOneWidget);
    expect(find.text('王湘浩楼 A101'), findsNWidgets(3));
    expect(find.text('教师机位'), findsNWidgets(3));
  });

  testWidgets('只有已结束的录播可以点击观看', (tester) async {
    final fake = FakeIlearnApi(
      liveAndRecordListHandler: (teachClassId, termId) async => [
        buildLiveRecord(liveRecordName: '可回看课程', liveStatus: '3'),
        buildLiveRecord(
          liveRecordName: '直播中课程',
          liveStatus: '2',
          resourceId: 'resource-2',
        ),
        buildLiveRecord(
          liveRecordName: '未开始课程',
          liveStatus: '1',
          resourceId: 'resource-3',
        ),
      ],
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(buildPage()));
    await tester.pumpAndSettle();

    final watchButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, '观看录播'),
    );
    final liveButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, '直播中'),
    );
    final notStartedButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, '暂未开始'),
    );

    expect(watchButton.onPressed, isNotNull);
    expect(liveButton.onPressed, isNull);
    expect(notStartedButton.onPressed, isNull);
  });

  testWidgets('资源ID为空时点击观看提示错误', (tester) async {
    final fake = FakeIlearnApi(
      liveAndRecordListHandler: (teachClassId, termId) async => [
        buildLiveRecord(
          liveRecordName: '可回看课程',
          liveStatus: '3',
          resourceId: '',
        ),
      ],
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(buildPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('观看录播'));
    await tester.pumpAndSettle();

    expect(find.text('无法获取资源信息'), findsOneWidget);
  });

  testWidgets('视频列表为空时显示提示', (tester) async {
    final fake = FakeIlearnApi(
      liveAndRecordListHandler: (teachClassId, termId) async => const [],
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(buildPage()));
    await tester.pumpAndSettle();

    expect(find.text('暂无录播视频'), findsOneWidget);
  });

  testWidgets('加载失败时显示错误并可重试', (tester) async {
    var shouldFail = true;
    final fake = FakeIlearnApi(
      liveAndRecordListHandler: (teachClassId, termId) async {
        if (shouldFail) throw Exception('boom');
        return <LiveRecord>[
          buildLiveRecord(liveRecordName: '可回看课程'),
        ];
      },
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(wrap(buildPage()));
    await tester.pumpAndSettle();
    expect(find.text('加载视频列表失败'), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('重试'));
    await tester.pumpAndSettle();

    expect(find.text('可回看课程'), findsOneWidget);
    expect(find.text('加载视频列表失败'), findsNothing);
  });
}
