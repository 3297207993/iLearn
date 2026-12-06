import 'package:ilearn/models/json_parsing.dart';

/// `classroom/myClassroom` 返回的 `data`。
class ClassListData {
  /// 分页信息
  final PageConfig pageConfig;

  /// 课堂列表
  final List<Course> dataList;

  const ClassListData({required this.pageConfig, required this.dataList});

  factory ClassListData.fromJson(Map<String, dynamic> json) {
    final pageConfig = json['pageConfig'];
    return ClassListData(
      pageConfig: pageConfig is Map
          ? PageConfig.fromJson(Map<String, dynamic>.from(pageConfig))
          : const PageConfig(),
      dataList: parseList(json['dataList'], Course.fromJson),
    );
  }
}

/// 分页信息。
class PageConfig {
  /// 总页数
  final int totalPage;

  /// 每页条数
  final int pageSize;

  /// 当前页码
  final int page;

  /// 总条数
  final int totalCount;

  const PageConfig({
    this.totalPage = 0,
    this.pageSize = 0,
    this.page = 0,
    this.totalCount = 0,
  });

  factory PageConfig.fromJson(Map<String, dynamic> json) {
    return PageConfig(
      totalPage: asInt(json['totalPage']),
      pageSize: asInt(json['pageSize']),
      page: asInt(json['page']),
      totalCount: asInt(json['totalCount']),
    );
  }
}

/// 一门课程（接口中的“课堂”）。[id] 即课堂ID（teachClassId）。
class Course {
  /// 课堂ID
  final String id;

  /// 课堂名称
  final String name;

  /// 课程ID
  final String courseId;

  /// 课程名称
  final String courseName;

  /// 封面图URL
  final String cover;

  /// 教师ID
  final String teacherId;

  /// 教师姓名
  final String teacherName;

  /// 状态码
  final String status;

  /// 状态名称（进行中/已结束）
  final String statusName;

  /// 学年
  final int termYear;

  /// 学期
  final int term;

  /// 课程代码
  final String code;

  /// 上课时间
  final String weekTime;

  /// 学生人数
  final int studentCount;

  /// 代码路径
  final String codePath;

  /// 教师头像
  final String teaImg;

  /// 班级ID
  final String classId;

  /// 教室ID
  final String classroomId;

  /// 班级名称
  final String className;

  /// 教师用户名
  final String teacherUsername;

  /// 学校ID
  final String schoolId;

  /// 学生ID
  final String studentId;

  /// 类型码
  final String type;

  /// 类型名称（公开课等）
  final String typeName;

  /// 学期ID
  final String termId;

  /// 镜像教学班ID
  final String mirrorTeachClassId;

  /// 学校名称
  final String schoolName;

  /// 是否区域课程
  final bool isAreaCourse;

  /// 开放课程ID
  final String openCourseId;

  /// 开放类型
  final String openType;

  /// 区域学校名称
  final String areaSchoolNames;

  const Course({
    required this.id,
    required this.name,
    required this.courseId,
    required this.courseName,
    required this.cover,
    required this.teacherId,
    required this.teacherName,
    required this.status,
    required this.statusName,
    required this.termYear,
    required this.term,
    required this.code,
    required this.weekTime,
    required this.studentCount,
    required this.codePath,
    required this.teaImg,
    required this.classId,
    required this.classroomId,
    required this.className,
    required this.teacherUsername,
    required this.schoolId,
    required this.studentId,
    required this.type,
    required this.typeName,
    required this.termId,
    required this.mirrorTeachClassId,
    required this.schoolName,
    required this.isAreaCourse,
    required this.openCourseId,
    required this.openType,
    required this.areaSchoolNames,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: asString(json['id']),
      name: asString(json['name']),
      courseId: asString(json['courseId']),
      courseName: asString(json['courseName']),
      cover: asString(json['cover']),
      teacherId: asString(json['teacherId']),
      teacherName: asString(json['teacherName']),
      status: asString(json['status']),
      statusName: asString(json['statusName']),
      termYear: asInt(json['termYear']),
      term: asInt(json['term']),
      code: asString(json['code']),
      weekTime: asString(json['weekTime']),
      studentCount: asInt(json['studentCount']),
      codePath: asString(json['codePath']),
      teaImg: asString(json['teaImg']),
      classId: asString(json['classId']),
      classroomId: asString(json['classroomId']),
      className: asString(json['className']),
      teacherUsername: asString(json['teacherUsername']),
      schoolId: asString(json['schoolId']),
      studentId: asString(json['studentId']),
      type: asString(json['type']),
      typeName: asString(json['typeName']),
      termId: asString(json['termId']),
      mirrorTeachClassId: asString(json['mirrorTeachClassId']),
      schoolName: asString(json['schoolName']),
      isAreaCourse: asBool(json['isAreaCourse']),
      openCourseId: asString(json['openCourseId']),
      openType: asString(json['openType']),
      areaSchoolNames: asString(json['areaSchoolNames']),
    );
  }
}
