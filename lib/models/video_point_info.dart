import 'package:ilearn/models/json_parsing.dart';

/// 录播课字幕/讲稿时间轴（`videoclass/videoPointInfo` 返回的 `data`）。
class VideoPointInfo {
  /// 字幕/讲稿分段，按 [VideoTextInfo.startTime] 升序排列。
  final List<VideoTextInfo> textInfo;

  const VideoPointInfo({required this.textInfo});

  factory VideoPointInfo.fromJson(Map<String, dynamic> json) {
    // 排序后再用二分查找定位当前字幕；toList 同时避免对 const 列表排序。
    final items = parseList(json['textInfo'], VideoTextInfo.fromJson).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    return VideoPointInfo(textInfo: items);
  }

  /// 返回 [position] 时刻正在显示的字幕；该时刻没有字幕时返回 null。
  ///
  /// 依赖 [textInfo] 已按开始时间升序排列（[fromJson] 会保证这一点）。
  VideoTextInfo? textAt(Duration position) {
    final ms = position.inMilliseconds;
    var low = 0;
    var high = textInfo.length - 1;
    while (low <= high) {
      final mid = low + ((high - low) >> 1);
      final item = textInfo[mid];
      if (ms < item.startTime) {
        high = mid - 1;
      } else if (ms >= item.endTime) {
        low = mid + 1;
      } else {
        return item;
      }
    }
    return null;
  }
}

/// 一条字幕/讲稿分段。时间字段单位为毫秒。
class VideoTextInfo {
  /// 分段ID
  final String id;

  /// 视频分类ID（教师机位 / HDMI，可能为空）
  final String videoClassId;

  /// 是否为句子起点（1=是）
  final int isPhase;

  /// 是否为句子终点（1=是）
  final int isEndPhase;

  /// 扩展文本
  final String etext;

  /// 绝对开始时间
  final String absoluStartTime;

  /// 绝对结束时间
  final String absoluEndTime;

  /// 开始时间（毫秒）
  final int startTime;

  /// 结束时间（毫秒）
  final int endTime;

  /// 字幕文本
  final String text;

  /// 是否为 PPT 阶段文本（1=是）
  final int isPptPhase;

  /// 创建时间
  final String createTime;

  /// 资源ID
  final String resourceId;

  /// 说话人
  final String speaker;

  /// 英文文本
  final String english;

  /// 语言代码
  final String languageCode;

  /// 音频路径
  final String audioPath;

  /// 类型
  final String type;

  /// 语言
  final String lang;

  /// 学校ID
  final String schoolId;

  /// 文件
  final String file;

  const VideoTextInfo({
    required this.id,
    required this.videoClassId,
    required this.isPhase,
    required this.isEndPhase,
    required this.etext,
    required this.absoluStartTime,
    required this.absoluEndTime,
    required this.startTime,
    required this.endTime,
    required this.text,
    required this.isPptPhase,
    required this.createTime,
    required this.resourceId,
    required this.speaker,
    required this.english,
    required this.languageCode,
    required this.audioPath,
    required this.type,
    required this.lang,
    required this.schoolId,
    required this.file,
  });

  /// 是否含有可展示的文本。
  bool get hasText => text.trim().isNotEmpty;

  factory VideoTextInfo.fromJson(Map<String, dynamic> json) {
    return VideoTextInfo(
      id: asString(json['id']),
      videoClassId: asString(json['videoClassId']),
      isPhase: asInt(json['isPhase']),
      isEndPhase: asInt(json['isEndPhase']),
      etext: asString(json['etext']),
      absoluStartTime: asString(json['absoluStartTime']),
      absoluEndTime: asString(json['absoluEndTime']),
      startTime: asInt(json['startTime']),
      endTime: asInt(json['endTime']),
      text: asString(json['text']),
      isPptPhase: asInt(json['isPptPhase']),
      createTime: asString(json['createTime']),
      resourceId: asString(json['resourceId']),
      speaker: asString(json['speaker']),
      english: asString(json['english']),
      languageCode: asString(json['languageCode']),
      audioPath: asString(json['audioPath']),
      type: asString(json['type']),
      lang: asString(json['lang']),
      schoolId: asString(json['schoolId']),
      file: asString(json['file']),
    );
  }
}
