import 'package:ilearn/models/json_parsing.dart';

/// 直播/录播列表项（`liveAndRecord/getLiveAndRecordInfoList` 的
/// `data.dataList` 元素）。
class LiveRecord {
  /// 录播记录ID
  final String id;

  /// 资源ID
  final String resourceId;

  /// 录播名称
  final String liveRecordName;

  /// 教学楼名称
  final String buildingName;

  /// 当前周次
  final int currentWeek;

  /// 当前星期（1-7）
  final int currentDay;

  /// 当前日期
  final String currentDate;

  /// 教室名称
  final String roomName;

  /// 教室ID
  final String roomId;

  /// 是否允许下载
  final bool isAllowDownload;

  /// 是否正在播放
  final bool isNowPlay;

  /// 教师姓名
  final String teacherName;

  /// 课程ID
  final String courseId;

  /// 课程名称
  final String courseName;

  /// 班级ID
  final String classIds;

  /// 班级名称
  final String classNames;

  /// 节次
  final String section;

  /// 时间范围
  final String timeRange;

  /// 是否开放
  final bool isOpen;

  /// 是否进行中
  final bool isAction;

  /// 直播状态（1=未开始，2=直播中，3=已结束）
  final String liveStatus;

  /// 课程封面URL
  final String schImgUrl;

  /// 视频时长（秒）
  final int videoTimes;

  /// 视频子时长
  final int videoSubTime;

  /// 课堂类型
  final String classType;

  /// 视频路径
  final String videoPath;

  /// 视频分类列表（教师机位 / HDMI）
  final List<LiveVideoClass> videoClassMap;

  /// 资源文件类型
  final String resourceFileType;

  /// 直播路径
  final String livePath;

  /// 教室类型
  final String roomType;

  /// 计划开始时间
  final String scheduleTimeStart;

  /// 计划结束时间
  final String scheduleTimeEnd;

  const LiveRecord({
    required this.id,
    required this.resourceId,
    required this.liveRecordName,
    required this.buildingName,
    required this.currentWeek,
    required this.currentDay,
    required this.currentDate,
    required this.roomName,
    required this.roomId,
    required this.isAllowDownload,
    required this.isNowPlay,
    required this.teacherName,
    required this.courseId,
    required this.courseName,
    required this.classIds,
    required this.classNames,
    required this.section,
    required this.timeRange,
    required this.isOpen,
    required this.isAction,
    required this.liveStatus,
    required this.schImgUrl,
    required this.videoTimes,
    required this.videoSubTime,
    required this.classType,
    required this.videoPath,
    required this.videoClassMap,
    required this.resourceFileType,
    required this.livePath,
    required this.roomType,
    required this.scheduleTimeStart,
    required this.scheduleTimeEnd,
  });

  /// 是否未开始
  bool get isNotStarted => liveStatus == '1';

  /// 是否直播中
  bool get isLive => liveStatus == '2';

  /// 是否已结束（可回看）
  bool get isFinished => liveStatus == '3';

  factory LiveRecord.fromJson(Map<String, dynamic> json) {
    return LiveRecord(
      id: asString(json['id']),
      resourceId: asString(json['resourceId']),
      liveRecordName: asString(json['liveRecordName']),
      buildingName: asString(json['buildingName']),
      currentWeek: asInt(json['currentWeek']),
      currentDay: asInt(json['currentDay']),
      currentDate: asString(json['currentDate']),
      roomName: asString(json['roomName']),
      roomId: asString(json['roomId']),
      isAllowDownload: asBool(json['isAllowDownload']),
      isNowPlay: asBool(json['isNowPlay']),
      teacherName: asString(json['teacherName']),
      courseId: asString(json['courseId']),
      courseName: asString(json['courseName']),
      classIds: asString(json['classIds']),
      classNames: asString(json['classNames']),
      section: asString(json['section']),
      timeRange: asString(json['timeRange']),
      isOpen: asBool(json['isOpen']),
      isAction: asBool(json['isAction']),
      liveStatus: asString(json['liveStatus']),
      schImgUrl: asString(json['schImgUrl']),
      videoTimes: asInt(json['videoTimes']),
      videoSubTime: asInt(json['videoSubTime']),
      classType: asString(json['classType']),
      videoPath: asString(json['videoPath']),
      videoClassMap: parseList(json['videoClassMap'], LiveVideoClass.fromJson),
      resourceFileType: asString(json['resourceFileType']),
      livePath: asString(json['livePath']),
      roomType: asString(json['roomType']),
      scheduleTimeStart: asString(json['scheduleTimeStart']),
      scheduleTimeEnd: asString(json['scheduleTimeEnd']),
    );
  }
}

/// 视频分类（教师机位 / HDMI）。
class LiveVideoClass {
  /// 视频分类ID
  final String videoClassId;

  /// 视频分类名称
  final String videoName;

  const LiveVideoClass({required this.videoClassId, required this.videoName});

  factory LiveVideoClass.fromJson(Map<String, dynamic> json) {
    return LiveVideoClass(
      videoClassId: asString(json['videoClassId']),
      videoName: asString(json['videoName']),
    );
  }
}
