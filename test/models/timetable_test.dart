import 'package:flutter_test/flutter_test.dart';
import 'package:ilearn/models/timetable.dart';

Map<String, dynamic> _courseJson() {
  return {
    'liveRecordName': '数据结构 第3次课',
    'resourceId': 'res-1',
    'week': 1,
    'campusName': '前卫南区',
    'weekTime': 3,
    'currentDate': '2025-09-15',
    'isAllowDownload': '0',
    'section': '1,2',
    'classNames': '数据结构-01班',
    'roomId': 'room-1',
    'livePath': '',
    'termId': 'term-1',
    'schoolId': 'school-1',
    'scheduleTimeStart': '2025-09-15 08:00:00',
    'startTime': 1757894400000,
    'currentWeek': 3,
    'id': 'schedule-1',
    'isNowPlay': false,
    'isAction': '1',
    'courseId': 'course-1',
    'scheduleTimeEnd': '2025-09-15 09:40:00',
    'liveStatus': 3,
    'roomType': '',
    'timeRange': '08:00-09:40',
    'openStatus': 1,
    'teacherName': '张三',
    'classIds': 'class-1',
    'campusCode': '01',
    'isViewSch': true,
    'roomName': 'A101',
    'audioPath': '',
    'optStatus': '',
    'videoPath': '{"1":{}}',
    'buildingName': '王湘浩楼',
    'courseName': '数据结构',
    'teacherId': 'teacher-1',
    'isOpen': '1',
    'currentDay': 1,
    'createTime': '',
    'resourceCount': '2',
    'schImgUrl': '',
    'timeScope': 'am',
    'videoTimes': 3600,
    'endTime': 1757898000000,
    'classType': '',
  };
}

void main() {
  test('TimetableData 解析完整周课表', () {
    final data = TimetableData.fromJson({
      'startDate': '2025-08-25',
      'endDate': '2026-01-11',
      'weekNum': '18',
      'sectionNum': 12,
      'currentWeek': '3',
      'currentDate': '2025-09-15',
      'currentDay': 1,
      'sectionList': [
        {'section': '1', 'id': 's-1', 'timeRange': '08:00-08:45'},
        {'section': '2', 'id': 's-2', 'timeRange': '08:55-09:40'},
      ],
      'timetableWeek': [
        {
          'currentDay': 1,
          'currentDate': '2025-09-15',
          'courseScheduleList': [_courseJson()],
        },
        {
          'currentDay': 2,
          'currentDate': '2025-09-16',
          'courseScheduleList': null,
        },
      ],
    });

    expect(data.startDate, '2025-08-25');
    expect(data.endDate, '2026-01-11');
    expect(data.weekNum, 18);
    expect(data.sectionNum, 12);
    expect(data.currentWeek, 3);
    expect(data.currentDate, '2025-09-15');
    expect(data.currentDay, 1);
    expect(data.sectionList, hasLength(2));
    expect(data.sectionList.first.section, '1');
    expect(data.sectionList.first.id, 's-1');
    expect(data.sectionList.first.timeRange, '08:00-08:45');
    expect(data.timetableWeek, hasLength(2));

    final day = data.timetableWeek.first;
    expect(day.currentDay, 1);
    expect(day.currentDate, '2025-09-15');
    expect(day.courseScheduleList, hasLength(1));

    final course = day.courseScheduleList.first;
    expect(course.liveRecordName, '数据结构 第3次课');
    expect(course.resourceId, 'res-1');
    expect(course.section, '1,2');
    expect(course.classNames, '数据结构-01班');
    expect(course.courseName, '数据结构');
    expect(course.teacherName, '张三');
    expect(course.roomName, 'A101');
    expect(course.buildingName, '王湘浩楼');
    expect(course.timeRange, '08:00-09:40');
    expect(course.liveStatus, 3);
    expect(course.startTime, 1757894400000);
    expect(course.endTime, 1757898000000);
    expect(course.resourceCount, 2);
    expect(course.isAllowDownload, isFalse);
    expect(course.isAction, isTrue);
    expect(course.isOpen, isTrue);
    expect(course.isViewSch, isTrue);
    expect(course.isNowPlay, isFalse);
    expect(course.videoPath, '{"1":{}}');

    expect(data.timetableWeek[1].courseScheduleList, isEmpty);
  });

  test('courseScheduleList 为空或缺失时按空列表处理', () {
    final data = TimetableData.fromJson({
      'timetableWeek': [
        {'currentDay': 1, 'currentDate': '2025-09-15'},
        {
          'currentDay': 2,
          'currentDate': '2025-09-16',
          'courseScheduleList': [],
        },
      ],
    });

    expect(data.timetableWeek, hasLength(2));
    expect(data.timetableWeek[0].courseScheduleList, isEmpty);
    expect(data.timetableWeek[1].courseScheduleList, isEmpty);
  });

  test('字段缺失时使用默认值', () {
    final data = TimetableData.fromJson(const {});
    expect(data.startDate, '');
    expect(data.endDate, '');
    expect(data.weekNum, 0);
    expect(data.currentWeek, 0);
    expect(data.currentDay, 0);
    expect(data.sectionList, isEmpty);
    expect(data.timetableWeek, isEmpty);

    final course = CourseSchedule.fromJson(const {});
    expect(course.liveRecordName, '');
    expect(course.resourceId, '');
    expect(course.section, '');
    expect(course.courseName, '');
    expect(course.liveStatus, 0);
    expect(course.isAllowDownload, isFalse);
    expect(course.isAction, isFalse);
  });
}
