import 'package:flutter_test/flutter_test.dart';
import 'package:ilearn/models/class_list.dart';

void main() {
  group('Course.fromJson', () {
    test('解析全部字段并兼容数字/字符串混淆', () {
      final course = Course.fromJson({
        'id': 9001,
        'name': '数据结构(课堂)',
        'courseId': 'course-1',
        'courseName': '数据结构',
        'cover': 'https://example.com/cover.png',
        'teacherId': 'teacher-1',
        'teacherName': '张三',
        'status': '1',
        'statusName': '进行中',
        'termYear': '2025',
        'term': '2',
        'code': 'CS101',
        'weekTime': '周一 1-2节',
        'studentCount': '35',
        'codePath': 'cs/101',
        'teaImg': 'https://example.com/tea.png',
        'classId': 'class-1',
        'classroomId': 'room-1',
        'className': '数据结构-01班',
        'teacherUsername': 'zhangsan',
        'schoolId': 'school-1',
        'studentId': 'student-1',
        'type': '2',
        'typeName': '公开课',
        'termId': 'term-1',
        'mirrorTeachClassId': 'mirror-1',
        'schoolName': '吉林大学',
        'isAreaCourse': 1,
        'openCourseId': 'open-1',
        'openType': '3',
        'areaSchoolNames': '吉林大学,某学院',
      });

      expect(course.id, '9001');
      expect(course.name, '数据结构(课堂)');
      expect(course.courseId, 'course-1');
      expect(course.courseName, '数据结构');
      expect(course.cover, 'https://example.com/cover.png');
      expect(course.teacherId, 'teacher-1');
      expect(course.teacherName, '张三');
      expect(course.status, '1');
      expect(course.statusName, '进行中');
      expect(course.termYear, 2025);
      expect(course.term, 2);
      expect(course.code, 'CS101');
      expect(course.weekTime, '周一 1-2节');
      expect(course.studentCount, 35);
      expect(course.codePath, 'cs/101');
      expect(course.teaImg, 'https://example.com/tea.png');
      expect(course.classId, 'class-1');
      expect(course.classroomId, 'room-1');
      expect(course.className, '数据结构-01班');
      expect(course.teacherUsername, 'zhangsan');
      expect(course.schoolId, 'school-1');
      expect(course.studentId, 'student-1');
      expect(course.type, '2');
      expect(course.typeName, '公开课');
      expect(course.termId, 'term-1');
      expect(course.mirrorTeachClassId, 'mirror-1');
      expect(course.schoolName, '吉林大学');
      expect(course.isAreaCourse, isTrue);
      expect(course.openCourseId, 'open-1');
      expect(course.openType, '3');
      expect(course.areaSchoolNames, '吉林大学,某学院');
    });

    test('缺失字段使用安全默认值', () {
      final course = Course.fromJson(const {});

      expect(course.id, '');
      expect(course.name, '');
      expect(course.termYear, 0);
      expect(course.studentCount, 0);
      expect(course.isAreaCourse, isFalse);
    });

    test('isAreaCourse 为 false 字符串时解析为 false', () {
      final course = Course.fromJson({'isAreaCourse': 'false'});

      expect(course.isAreaCourse, isFalse);
    });
  });

  group('PageConfig.fromJson', () {
    test('解析分页字段并兼容数字字符串', () {
      final page = PageConfig.fromJson({
        'totalPage': '3',
        'pageSize': 20,
        'page': '1',
        'totalCount': '55',
      });

      expect(page.totalPage, 3);
      expect(page.pageSize, 20);
      expect(page.page, 1);
      expect(page.totalCount, 55);
    });

    test('缺失字段默认为 0', () {
      final page = PageConfig.fromJson(const {});

      expect(page.totalPage, 0);
      expect(page.pageSize, 0);
      expect(page.page, 0);
      expect(page.totalCount, 0);
    });
  });

  group('ClassListData.fromJson', () {
    test('解析分页信息与课程列表', () {
      final data = ClassListData.fromJson({
        'pageConfig': {
          'totalPage': 1,
          'pageSize': 20,
          'page': 1,
          'totalCount': 1,
        },
        'dataList': [
          {'id': 'teach-1', 'courseName': '数据结构'},
        ],
      });

      expect(data.pageConfig.totalCount, 1);
      expect(data.dataList, hasLength(1));
      expect(data.dataList.single.id, 'teach-1');
      expect(data.dataList.single.courseName, '数据结构');
    });

    test('pageConfig 缺失或类型异常时使用默认分页信息', () {
      final missing = ClassListData.fromJson({'dataList': []});
      final invalid = ClassListData.fromJson({'pageConfig': 'bad'});

      expect(missing.pageConfig.totalCount, 0);
      expect(invalid.pageConfig.totalCount, 0);
      expect(invalid.pageConfig.page, 0);
    });

    test('dataList 非列表时返回空列表', () {
      final data = ClassListData.fromJson({'dataList': 'bad'});

      expect(data.dataList, isEmpty);
    });

    test('dataList 中的非对象元素被过滤', () {
      final data = ClassListData.fromJson({
        'dataList': [null, 1, 'x', {'id': 'teach-1'}],
      });

      expect(data.dataList, hasLength(1));
      expect(data.dataList.single.id, 'teach-1');
    });

    test('空对象返回空数据', () {
      final data = ClassListData.fromJson(const {});

      expect(data.pageConfig.totalCount, 0);
      expect(data.dataList, isEmpty);
    });
  });
}
