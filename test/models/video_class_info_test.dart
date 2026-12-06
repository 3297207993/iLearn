import 'package:flutter_test/flutter_test.dart';
import 'package:ilearn/models/video_class_info.dart';

void main() {
  group('VideoClassInfo.fromJson', () {
    test('解析全部字段并兼容数字/字符串混淆', () {
      final info = VideoClassInfo.fromJson({
        'detectKnowledgeStatus': '1',
        'liveRecordId': 7001,
        'enableWater': '1',
        'teacherList': ['张三', '李四'],
        'classNames': '数据结构-01班',
        'videoList': [
          {
            'id': 1,
            'videoCode': 'v1',
            'videoName': '教师机位',
            'videoPath': 'https://example.com/teacher.mp4',
            'videoSize': '2048',
          },
          {
            'id': '2',
            'videoCode': 'v2',
            'videoName': 'HDMI',
            'videoPath': 'https://example.com/hdmi.mp4',
            'videoSize': 4096,
          },
        ],
        'transPhaseStatus': '2',
        'company': 'jlu',
        'courseId': 'course-1',
        'videoCutStatus': '1',
        'scheduleId': 'schedule-1',
        'resourceCover': 'https://example.com/cover.png',
        'phaseUrl': 'https://example.com/subtitle.vtt',
        'teacherName': '张三',
        'teacherIds': 'teacher-1,teacher-2',
        'resourceName': '数据结构 第1次课',
        'isPublish': 'true',
        'parentId': 'parent-1',
        'roomName': 'A101',
        'audioPath': 'https://example.com/audio.mp3',
        'commentStatus': '1',
        'buildingName': '王湘浩楼',
        'createId': 'create-1',
        'classType': '1',
        'silenceList': [
          {'start': 1, 'end': 2},
        ],
        'resourceType': '1',
      });

      expect(info.detectKnowledgeStatus, '1');
      expect(info.liveRecordId, '7001');
      expect(info.enableWater, isTrue);
      expect(info.teacherList, ['张三', '李四']);
      expect(info.classNames, '数据结构-01班');
      expect(info.videoList, hasLength(2));
      expect(info.videoList[0].id, '1');
      expect(info.videoList[0].videoName, '教师机位');
      expect(info.videoList[0].videoSize, 2048);
      expect(info.videoList[1].id, '2');
      expect(info.videoList[1].videoName, 'HDMI');
      expect(info.videoList[1].videoSize, 4096);
      expect(info.transPhaseStatus, '2');
      expect(info.company, 'jlu');
      expect(info.courseId, 'course-1');
      expect(info.videoCutStatus, '1');
      expect(info.scheduleId, 'schedule-1');
      expect(info.resourceCover, 'https://example.com/cover.png');
      expect(info.phaseUrl, 'https://example.com/subtitle.vtt');
      expect(info.teacherName, '张三');
      expect(info.teacherIds, 'teacher-1,teacher-2');
      expect(info.resourceName, '数据结构 第1次课');
      expect(info.isPublish, isTrue);
      expect(info.parentId, 'parent-1');
      expect(info.roomName, 'A101');
      expect(info.audioPath, 'https://example.com/audio.mp3');
      expect(info.commentStatus, '1');
      expect(info.buildingName, '王湘浩楼');
      expect(info.createId, 'create-1');
      expect(info.classType, '1');
      expect(info.silenceList, hasLength(1));
      expect(info.silenceList.single, {'start': 1, 'end': 2});
      expect(info.resourceType, '1');
    });

    test('teacherList 兼容单个字符串', () {
      final info = VideoClassInfo.fromJson({'teacherList': '张三'});

      expect(info.teacherList, ['张三']);
    });

    test('缺失字段使用安全默认值', () {
      final info = VideoClassInfo.fromJson(const {});

      expect(info.detectKnowledgeStatus, '');
      expect(info.liveRecordId, '');
      expect(info.enableWater, isFalse);
      expect(info.teacherList, isEmpty);
      expect(info.videoList, isEmpty);
      expect(info.isPublish, isFalse);
      expect(info.silenceList, isEmpty);
    });

    test('videoList 非列表时返回空列表', () {
      final info = VideoClassInfo.fromJson({'videoList': 'bad'});

      expect(info.videoList, isEmpty);
    });

    test('videoList 中的非对象元素被过滤', () {
      final info = VideoClassInfo.fromJson({
        'videoList': [null, 1, {'id': 'v1', 'videoName': 'HDMI'}],
      });

      expect(info.videoList, hasLength(1));
      expect(info.videoList.single.videoName, 'HDMI');
    });

    test('silenceList 非列表时返回空列表', () {
      final info = VideoClassInfo.fromJson({'silenceList': 'bad'});

      expect(info.silenceList, isEmpty);
    });
  });

  group('VideoItem.fromJson', () {
    test('解析全部字段', () {
      final item = VideoItem.fromJson({
        'id': 1,
        'videoCode': 'v1',
        'videoName': '教师机位',
        'videoPath': 'https://example.com/teacher.mp4',
        'videoSize': '2048',
      });

      expect(item.id, '1');
      expect(item.videoCode, 'v1');
      expect(item.videoName, '教师机位');
      expect(item.videoPath, 'https://example.com/teacher.mp4');
      expect(item.videoSize, 2048);
    });

    test('缺失字段使用安全默认值', () {
      final item = VideoItem.fromJson(const {});

      expect(item.id, '');
      expect(item.videoCode, '');
      expect(item.videoName, '');
      expect(item.videoPath, '');
      expect(item.videoSize, 0);
    });
  });
}
