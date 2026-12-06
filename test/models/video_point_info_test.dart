import 'package:flutter_test/flutter_test.dart';
import 'package:ilearn/models/video_point_info.dart';

void main() {
  group('VideoTextInfo.fromJson', () {
    test('解析全部字段并兼容数字/字符串混淆', () {
      final item = VideoTextInfo.fromJson({
        'id': 'seg-1',
        'videoClassId': 12,
        'isPhase': '1',
        'isEndPhase': 0,
        'etext': 'hello',
        'absoluStartTime': '00:02:12',
        'absoluEndTime': '00:02:16',
        'startTime': '132470',
        'endTime': 136890,
        'text': '噢，噢嗯嗯嗯，',
        'isPptPhase': '0',
        'createTime': '2025-09-01 08:00:00',
        'resourceId': 'resource-1',
        'speaker': '张三',
        'english': 'oh, oh',
        'languageCode': 'zh-CN',
        'audioPath': 'https://example.com/audio.mp3',
        'type': '1',
        'lang': 'zh',
        'schoolId': 'school-1',
        'file': 'file-1',
      });

      expect(item.id, 'seg-1');
      expect(item.videoClassId, '12');
      expect(item.isPhase, 1);
      expect(item.isEndPhase, 0);
      expect(item.etext, 'hello');
      expect(item.absoluStartTime, '00:02:12');
      expect(item.absoluEndTime, '00:02:16');
      expect(item.startTime, 132470);
      expect(item.endTime, 136890);
      expect(item.text, '噢，噢嗯嗯嗯，');
      expect(item.isPptPhase, 0);
      expect(item.createTime, '2025-09-01 08:00:00');
      expect(item.resourceId, 'resource-1');
      expect(item.speaker, '张三');
      expect(item.english, 'oh, oh');
      expect(item.languageCode, 'zh-CN');
      expect(item.audioPath, 'https://example.com/audio.mp3');
      expect(item.type, '1');
      expect(item.lang, 'zh');
      expect(item.schoolId, 'school-1');
      expect(item.file, 'file-1');
    });

    test('缺失字段使用安全默认值', () {
      final item = VideoTextInfo.fromJson(const {});

      expect(item.id, '');
      expect(item.videoClassId, '');
      expect(item.isPhase, 0);
      expect(item.isEndPhase, 0);
      expect(item.startTime, 0);
      expect(item.endTime, 0);
      expect(item.text, '');
      expect(item.hasText, isFalse);
    });

    test('hasText 忽略纯空白文本', () {
      expect(VideoTextInfo.fromJson({'text': '  '}).hasText, isFalse);
      expect(VideoTextInfo.fromJson({'text': '字幕'}).hasText, isTrue);
    });
  });

  group('VideoPointInfo', () {
    test('textInfo 按开始时间升序排列', () {
      final info = VideoPointInfo.fromJson({
        'textInfo': [
          {'id': 'c', 'startTime': 3000, 'endTime': 4000, 'text': '第三句'},
          {'id': 'a', 'startTime': 0, 'endTime': 1000, 'text': '第一句'},
          {'id': 'b', 'startTime': 1000, 'endTime': 2000, 'text': '第二句'},
        ],
      });

      expect(info.textInfo.map((e) => e.id), ['a', 'b', 'c']);
    });

    test('textAt 命中区间边界与空隙', () {
      final info = VideoPointInfo.fromJson({
        'textInfo': [
          {'id': 'a', 'startTime': 0, 'endTime': 1000, 'text': '第一句'},
          {'id': 'b', 'startTime': 2000, 'endTime': 3000, 'text': '第二句'},
        ],
      });

      expect(info.textAt(Duration.zero)?.id, 'a');
      expect(info.textAt(const Duration(milliseconds: 999))?.id, 'a');
      expect(info.textAt(const Duration(milliseconds: 1000)), isNull);
      expect(info.textAt(const Duration(milliseconds: 1500)), isNull);
      expect(info.textAt(const Duration(milliseconds: 2000))?.id, 'b');
      expect(info.textAt(const Duration(milliseconds: 3000)), isNull);
    });

    test('textAt 在大量分段中正确二分查找', () {
      final info = VideoPointInfo.fromJson({
        'textInfo': [
          for (var i = 0; i < 1000; i++)
            {
              'id': 'seg-$i',
              'startTime': i * 1000,
              'endTime': i * 1000 + 800,
              'text': '第 $i 句',
            },
        ],
      });

      expect(info.textAt(const Duration(milliseconds: 0))?.id, 'seg-0');
      expect(info.textAt(const Duration(milliseconds: 499500))?.id, 'seg-499');
      expect(info.textAt(const Duration(milliseconds: 999000))?.id, 'seg-999');
      expect(info.textAt(const Duration(milliseconds: 999900)), isNull);
    });

    test('缺失或非列表 textInfo 返回空列表', () {
      expect(VideoPointInfo.fromJson(const {}).textInfo, isEmpty);
      expect(VideoPointInfo.fromJson({'textInfo': 'bad'}).textInfo, isEmpty);
    });

    test('textInfo 中的非对象元素被过滤', () {
      final info = VideoPointInfo.fromJson({
        'textInfo': [
          null,
          1,
          'bad',
          {'id': 'a', 'startTime': 0, 'endTime': 1000, 'text': '字幕'},
        ],
      });

      expect(info.textInfo, hasLength(1));
      expect(info.textInfo.single.id, 'a');
    });
  });
}
