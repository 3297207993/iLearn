import 'package:flutter_test/flutter_test.dart';
import 'package:ilearn/models/live_record.dart';

void main() {
  group('LiveRecord.fromJson', () {
    test('解析全部字段并兼容数字/字符串混淆', () {
      final record = LiveRecord.fromJson({
        'id': 7001,
        'resourceId': 'resource-1',
        'liveRecordName': '数据结构 第1次课',
        'buildingName': '王湘浩楼',
        'currentWeek': '1',
        'currentDay': '3',
        'currentDate': '2025-09-03',
        'roomName': 'A101',
        'roomId': 'room-1',
        'isAllowDownload': '1',
        'isNowPlay': 0,
        'teacherName': '张三',
        'courseId': 'course-1',
        'courseName': '数据结构',
        'classIds': 'class-1',
        'classNames': '数据结构-01班',
        'section': '1-2',
        'timeRange': '08:00-09:40',
        'isOpen': 'true',
        'isAction': 'false',
        'liveStatus': '3',
        'schImgUrl': 'https://example.com/sch.png',
        'videoTimes': '3725',
        'videoSubTime': '10',
        'classType': '1',
        'videoPath': 'https://example.com/video.mp4',
        'videoClassMap': [
          {'videoClassId': 'vc-1', 'videoName': '教师机位'},
          {'videoClassId': 'vc-2', 'videoName': 'HDMI'},
        ],
        'resourceFileType': 'mp4',
        'livePath': 'https://example.com/live',
        'roomType': '0',
        'scheduleTimeStart': '2025-09-03 08:00:00',
        'scheduleTimeEnd': '2025-09-03 09:40:00',
      });

      expect(record.id, '7001');
      expect(record.resourceId, 'resource-1');
      expect(record.liveRecordName, '数据结构 第1次课');
      expect(record.buildingName, '王湘浩楼');
      expect(record.currentWeek, 1);
      expect(record.currentDay, 3);
      expect(record.currentDate, '2025-09-03');
      expect(record.roomName, 'A101');
      expect(record.roomId, 'room-1');
      expect(record.isAllowDownload, isTrue);
      expect(record.isNowPlay, isFalse);
      expect(record.teacherName, '张三');
      expect(record.courseId, 'course-1');
      expect(record.courseName, '数据结构');
      expect(record.classIds, 'class-1');
      expect(record.classNames, '数据结构-01班');
      expect(record.section, '1-2');
      expect(record.timeRange, '08:00-09:40');
      expect(record.isOpen, isTrue);
      expect(record.isAction, isFalse);
      expect(record.liveStatus, '3');
      expect(record.schImgUrl, 'https://example.com/sch.png');
      expect(record.videoTimes, 3725);
      expect(record.videoSubTime, 10);
      expect(record.classType, '1');
      expect(record.videoPath, 'https://example.com/video.mp4');
      expect(record.videoClassMap, hasLength(2));
      expect(record.videoClassMap[0].videoClassId, 'vc-1');
      expect(record.videoClassMap[0].videoName, '教师机位');
      expect(record.videoClassMap[1].videoClassId, 'vc-2');
      expect(record.videoClassMap[1].videoName, 'HDMI');
      expect(record.resourceFileType, 'mp4');
      expect(record.livePath, 'https://example.com/live');
      expect(record.roomType, '0');
      expect(record.scheduleTimeStart, '2025-09-03 08:00:00');
      expect(record.scheduleTimeEnd, '2025-09-03 09:40:00');
    });

    test('缺失字段使用安全默认值', () {
      final record = LiveRecord.fromJson(const {});

      expect(record.id, '');
      expect(record.currentWeek, 0);
      expect(record.isAllowDownload, isFalse);
      expect(record.videoTimes, 0);
      expect(record.videoClassMap, isEmpty);
    });

    test('videoClassMap 非列表时返回空列表', () {
      final record = LiveRecord.fromJson({'videoClassMap': 'bad'});

      expect(record.videoClassMap, isEmpty);
    });

    test('videoClassMap 中的非对象元素被过滤', () {
      final record = LiveRecord.fromJson({
        'videoClassMap': [null, {'videoClassId': 'vc-1', 'videoName': 'HDMI'}],
      });

      expect(record.videoClassMap, hasLength(1));
      expect(record.videoClassMap.single.videoName, 'HDMI');
    });
  });

  group('直播状态', () {
    test('liveStatus 为 1 表示未开始', () {
      final record = LiveRecord.fromJson({'liveStatus': '1'});

      expect(record.isNotStarted, isTrue);
      expect(record.isLive, isFalse);
      expect(record.isFinished, isFalse);
    });

    test('liveStatus 为 2 表示直播中', () {
      final record = LiveRecord.fromJson({'liveStatus': '2'});

      expect(record.isNotStarted, isFalse);
      expect(record.isLive, isTrue);
      expect(record.isFinished, isFalse);
    });

    test('liveStatus 为 3 表示已结束（可回看）', () {
      final record = LiveRecord.fromJson({'liveStatus': '3'});

      expect(record.isNotStarted, isFalse);
      expect(record.isLive, isFalse);
      expect(record.isFinished, isTrue);
    });

    test('未知或缺失状态均不命中', () {
      final unknown = LiveRecord.fromJson({'liveStatus': '0'});
      final missing = LiveRecord.fromJson(const {});

      for (final record in [unknown, missing]) {
        expect(record.isNotStarted, isFalse);
        expect(record.isLive, isFalse);
        expect(record.isFinished, isFalse);
      }
    });
  });
}
