import 'package:ilearn/models/json_parsing.dart';

/// 录播课详情（`videoclass/videoClassInfo` 返回的 `data`）。
class VideoClassInfo {
  /// 知识点检测状态
  final String detectKnowledgeStatus;

  /// 录播记录ID
  final String liveRecordId;

  /// 是否启用水印
  final bool enableWater;

  /// 教师姓名列表
  final List<String> teacherList;

  /// 班级名称
  final String classNames;

  /// 视频列表（教师机位 / HDMI）
  final List<VideoItem> videoList;

  /// 转写阶段状态
  final String transPhaseStatus;

  /// 公司标识
  final String company;

  /// 课程ID
  final String courseId;

  /// 视频裁剪状态
  final String videoCutStatus;

  /// 排课ID
  final String scheduleId;

  /// 资源封面图URL
  final String resourceCover;

  /// 字幕文件URL
  final String phaseUrl;

  /// 教师姓名
  final String teacherName;

  /// 教师ID
  final String teacherIds;

  /// 资源名称
  final String resourceName;

  /// 是否发布
  final bool isPublish;

  /// 父级ID
  final String parentId;

  /// 教室名称
  final String roomName;

  /// 音频播放地址
  final String audioPath;

  /// 评论状态
  final String commentStatus;

  /// 教学楼名称
  final String buildingName;

  /// 创建者ID
  final String createId;

  /// 课堂类型
  final String classType;

  /// 静音片段列表；接口未给出元素结构，保留原始数据
  final List<dynamic> silenceList;

  /// 资源类型
  final String resourceType;

  const VideoClassInfo({
    required this.detectKnowledgeStatus,
    required this.liveRecordId,
    required this.enableWater,
    required this.teacherList,
    required this.classNames,
    required this.videoList,
    required this.transPhaseStatus,
    required this.company,
    required this.courseId,
    required this.videoCutStatus,
    required this.scheduleId,
    required this.resourceCover,
    required this.phaseUrl,
    required this.teacherName,
    required this.teacherIds,
    required this.resourceName,
    required this.isPublish,
    required this.parentId,
    required this.roomName,
    required this.audioPath,
    required this.commentStatus,
    required this.buildingName,
    required this.createId,
    required this.classType,
    required this.silenceList,
    required this.resourceType,
  });

  factory VideoClassInfo.fromJson(Map<String, dynamic> json) {
    return VideoClassInfo(
      detectKnowledgeStatus: asString(json['detectKnowledgeStatus']),
      liveRecordId: asString(json['liveRecordId']),
      enableWater: asBool(json['enableWater']),
      teacherList: asStringList(json['teacherList']),
      classNames: asString(json['classNames']),
      videoList: parseList(json['videoList'], VideoItem.fromJson),
      transPhaseStatus: asString(json['transPhaseStatus']),
      company: asString(json['company']),
      courseId: asString(json['courseId']),
      videoCutStatus: asString(json['videoCutStatus']),
      scheduleId: asString(json['scheduleId']),
      resourceCover: asString(json['resourceCover']),
      phaseUrl: asString(json['phaseUrl']),
      teacherName: asString(json['teacherName']),
      teacherIds: asString(json['teacherIds']),
      resourceName: asString(json['resourceName']),
      isPublish: asBool(json['isPublish']),
      parentId: asString(json['parentId']),
      roomName: asString(json['roomName']),
      audioPath: asString(json['audioPath']),
      commentStatus: asString(json['commentStatus']),
      buildingName: asString(json['buildingName']),
      createId: asString(json['createId']),
      classType: asString(json['classType']),
      silenceList: asRawList(json['silenceList']),
      resourceType: asString(json['resourceType']),
    );
  }
}

/// 视频文件。
class VideoItem {
  /// 视频ID
  final String id;

  /// 视频编号
  final String videoCode;

  /// 视频名称（教师机位 / HDMI）
  final String videoName;

  /// 视频播放地址
  final String videoPath;

  /// 视频文件大小
  final int videoSize;

  const VideoItem({
    required this.id,
    required this.videoCode,
    required this.videoName,
    required this.videoPath,
    required this.videoSize,
  });

  factory VideoItem.fromJson(Map<String, dynamic> json) {
    return VideoItem(
      id: asString(json['id']),
      videoCode: asString(json['videoCode']),
      videoName: asString(json['videoName']),
      videoPath: asString(json['videoPath']),
      videoSize: asInt(json['videoSize']),
    );
  }
}
