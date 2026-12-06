import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilearn/models/api_envelope.dart';
import 'package:ilearn/models/video_class_info.dart';
import 'package:ilearn/pages/video_player_page.dart';
import 'package:ilearn/util/ilearn_api.dart';

import '../helpers/fake_ilearn_api.dart';
import '../helpers/test_data.dart';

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

  testWidgets('重试成功后不再停留在旧错误页', (tester) async {
    var calls = 0;
    final retryResult = Completer<VideoClassInfo>();
    final fake = FakeIlearnApi(
      videoClassInfoHandler: (resourceId) async {
        calls++;
        if (calls == 1) {
          throw const IlearnApiException('获取录播课信息失败');
        }
        return retryResult.future;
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
    expect(find.text('加载视频信息失败'), findsOneWidget);

    await tester.tap(find.text('重试'));
    await tester.pump();
    // 重试期间应回到加载态，而不是停在错误页上。
    expect(find.text('加载视频信息失败'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    retryResult.complete(buildVideoClassInfo());
    await tester.pumpAndSettle();

    expect(calls, 2);
    expect(find.text('加载视频信息失败'), findsNothing);
    expect(find.text('暂无视频'), findsOneWidget);
  });
}
