import 'package:ilearn/models/json_parsing.dart';

/// 周课表（`homepage/timetable/week` 返回的 `data`）。
class TimetableData {
  /// 学期开始日期
  final String startDate;

  /// 学期结束日期
  final String endDate;

  /// 学期总周数
  final int weekNum;

  /// 节次数（当前接口返回 0）
  final int sectionNum;

  /// 当前周次
  final int currentWeek;

  /// 当前日期
  final String currentDate;

  /// 当前星期（1-7）
  final int currentDay;

  /// 节次时间表
  final List<SectionTime> sectionList;

  /// 一周中每天的课程安排
  final List<TimetableDay> timetableWeek;

  const TimetableData({
    required this.startDate,
    required this.endDate,
    required this.weekNum,
    required this.sectionNum,
    required this.currentWeek,
    required this.currentDate,
    required this.currentDay,
    required this.sectionList,
    required this.timetableWeek,
  });

  factory TimetableData.fromJson(Map<String, dynamic> json) {
    return TimetableData(
      startDate: asString(json['startDate']),
      endDate: asString(json['endDate']),
      weekNum: asInt(json['weekNum']),
      sectionNum: asInt(json['sectionNum']),
      currentWeek: asInt(json['currentWeek']),
      currentDate: asString(json['currentDate']),
      currentDay: asInt(json['currentDay']),
      sectionList: parseList(json['sectionList'], SectionTime.fromJson),
      timetableWeek: parseList(json['timetableWeek'], TimetableDay.fromJson),
    );
  }
}

/// 节次时间（`sectionList` 元素）。
class SectionTime {
  /// 节次序号，如 "1"
  final String section;

  /// 节次ID
  final String id;

  /// 上课时间范围，如 "08:00-08:45"
  final String timeRange;

  const SectionTime({
    required this.section,
    required this.id,
    required this.timeRange,
  });

  factory SectionTime.fromJson(Map<String, dynamic> json) {
    return SectionTime(
      section: asString(json['section']),
      id: asString(json['id']),
      timeRange: asString(json['timeRange']),
    );
  }
}

/// 某一天的课程安排（`timetableWeek` 元素）。
class TimetableDay {
  /// 星期（1-7）
  final int currentDay;

  /// 日期
  final String currentDate;

  /// 当天的课程安排，无课时为空列表（接口返回 null）
  final List<CourseSchedule> courseScheduleList;

  const TimetableDay({
    required this.currentDay,
    required this.currentDate,
    required this.courseScheduleList,
  });

  factory TimetableDay.fromJson(Map<String, dynamic> json) {
    return TimetableDay(
      currentDay: asInt(json['currentDay']),
      currentDate: asString(json['currentDate']),
      courseScheduleList: parseList(
        json['courseScheduleList'],
        CourseSchedule.fromJson,
      ),
    );
  }
}

/// 一条课程安排（`timetableWeek[].courseScheduleList` 元素）。
///
/// 无论课程是否有录播都会返回；没有录播时 [resourceId]、[liveRecordName]、
/// [videoPath] 等字段缺失或为空。
class CourseSchedule {
  /// 录播名称（无录播时为空）
  final String liveRecordName;

  /// 资源ID（无录播时为空）
  final String resourceId;

  /// 星期（接口值与 [currentDay] 相同）
  final int week;

  /// 校区名称
  final String campusName;

  /// 当前周次（接口值与 [currentWeek] 相同）
  final int weekTime;

  /// 课程日期
  final String currentDate;

  /// 是否允许下载
  final bool isAllowDownload;

  /// 节次，如 "3,4"
  final String section;

  /// 班级/课程名称
  final String classNames;

  /// 教室ID
  final String roomId;

  /// 直播路径
  final String livePath;

  /// 学期ID
  final String termId;

  /// 学校ID
  final String schoolId;

  /// 计划开始时间
  final String scheduleTimeStart;

  /// 开始时间
  final int startTime;

  /// 当前周次
  final int currentWeek;

  /// 课程安排ID
  final String id;

  /// 是否正在播放
  final bool isNowPlay;

  /// 是否进行中
  final bool isAction;

  /// 课程ID
  final String courseId;

  /// 计划结束时间
  final String scheduleTimeEnd;

  /// 直播/录播状态（实测 3=有录播资源，4=无录播资源）
  final int liveStatus;

  /// 教室类型
  final String roomType;

  /// 时间范围，如 "10:00-11:40"
  final String timeRange;

  /// 开放状态
  final int openStatus;

  /// 教师姓名
  final String teacherName;

  /// 班级ID
  final String classIds;

  /// 校区代码
  final String campusCode;

  /// 是否可查看课表
  final bool isViewSch;

  /// 教室名称
  final String roomName;

  /// 音频路径
  final String audioPath;

  /// 操作状态
  final String optStatus;

  /// 视频路径（JSON 字符串，内含多个机位的信息）
  final String videoPath;

  /// 教学楼名称
  final String buildingName;

  /// 课程名称
  final String courseName;

  /// 教师ID
  final String teacherId;

  /// 是否开放
  final bool isOpen;

  /// 星期（1-7）
  final int currentDay;

  /// 创建时间
  final String createTime;

  /// 资源数量
  final int resourceCount;

  /// 课程封面URL
  final String schImgUrl;

  /// 时间段（am / pm）
  final String timeScope;

  /// 视频时长（秒）
  final int videoTimes;

  /// 结束时间
  final int endTime;

  /// 课堂类型
  final String classType;

  const CourseSchedule({
    required this.liveRecordName,
    required this.resourceId,
    required this.week,
    required this.campusName,
    required this.weekTime,
    required this.currentDate,
    required this.isAllowDownload,
    required this.section,
    required this.classNames,
    required this.roomId,
    required this.livePath,
    required this.termId,
    required this.schoolId,
    required this.scheduleTimeStart,
    required this.startTime,
    required this.currentWeek,
    required this.id,
    required this.isNowPlay,
    required this.isAction,
    required this.courseId,
    required this.scheduleTimeEnd,
    required this.liveStatus,
    required this.roomType,
    required this.timeRange,
    required this.openStatus,
    required this.teacherName,
    required this.classIds,
    required this.campusCode,
    required this.isViewSch,
    required this.roomName,
    required this.audioPath,
    required this.optStatus,
    required this.videoPath,
    required this.buildingName,
    required this.courseName,
    required this.teacherId,
    required this.isOpen,
    required this.currentDay,
    required this.createTime,
    required this.resourceCount,
    required this.schImgUrl,
    required this.timeScope,
    required this.videoTimes,
    required this.endTime,
    required this.classType,
  });

  factory CourseSchedule.fromJson(Map<String, dynamic> json) {
    return CourseSchedule(
      liveRecordName: asString(json['liveRecordName']),
      resourceId: asString(json['resourceId']),
      week: asInt(json['week']),
      campusName: asString(json['campusName']),
      weekTime: asInt(json['weekTime']),
      currentDate: asString(json['currentDate']),
      isAllowDownload: asBool(json['isAllowDownload']),
      section: asString(json['section']),
      classNames: asString(json['classNames']),
      roomId: asString(json['roomId']),
      livePath: asString(json['livePath']),
      termId: asString(json['termId']),
      schoolId: asString(json['schoolId']),
      scheduleTimeStart: asString(json['scheduleTimeStart']),
      startTime: asInt(json['startTime']),
      currentWeek: asInt(json['currentWeek']),
      id: asString(json['id']),
      isNowPlay: asBool(json['isNowPlay']),
      isAction: asBool(json['isAction']),
      courseId: asString(json['courseId']),
      scheduleTimeEnd: asString(json['scheduleTimeEnd']),
      liveStatus: asInt(json['liveStatus']),
      roomType: asString(json['roomType']),
      timeRange: asString(json['timeRange']),
      openStatus: asInt(json['openStatus']),
      teacherName: asString(json['teacherName']),
      classIds: asString(json['classIds']),
      campusCode: asString(json['campusCode']),
      isViewSch: asBool(json['isViewSch']),
      roomName: asString(json['roomName']),
      audioPath: asString(json['audioPath']),
      optStatus: asString(json['optStatus']),
      videoPath: asString(json['videoPath']),
      buildingName: asString(json['buildingName']),
      courseName: asString(json['courseName']),
      teacherId: asString(json['teacherId']),
      isOpen: asBool(json['isOpen']),
      currentDay: asInt(json['currentDay']),
      createTime: asString(json['createTime']),
      resourceCount: asInt(json['resourceCount']),
      schImgUrl: asString(json['schImgUrl']),
      timeScope: asString(json['timeScope']),
      videoTimes: asInt(json['videoTimes']),
      endTime: asInt(json['endTime']),
      classType: asString(json['classType']),
    );
  }
}
