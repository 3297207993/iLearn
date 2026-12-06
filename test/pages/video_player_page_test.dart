import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilearn/models/api_envelope.dart';
import 'package:ilearn/pages/video_player_page.dart';
import 'package:ilearn/util/ilearn_api.dart';

import '../helpers/fake_ilearn_api.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: child);

  testWidgets('加载视频信息失败时显示错误并可重试', (tester) async {
    var calls = 0;
    final fake = FakeIlearnApi(
      videoClassInfoHandler: (resourceId) async {
        calls++;
        throw const IlearnApiException('获取录播课信息失败');
      },
    );
    IlearnApi.instance = fake;

    await tester.pumpWidget(
      wrap(
        const VideoPlayerPage(
          resourceId: 'resource-1',
          resourceName: '数据结构 第1次课',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(fake.lastResourceId, 'resource-1');
    expect(calls, 1);
    expect(find.text('加载视频信息失败'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);

    await tester.tap(find.text('重试'));
    await tester.pumpAndSettle();

    expect(calls, 2);
    expect(find.text('加载视频信息失败'), findsOneWidget);
  });
}
