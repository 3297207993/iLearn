import 'package:ilearn/models/class_list.dart';
import 'package:ilearn/models/live_record.dart';
import 'package:ilearn/models/term.dart';
import 'package:ilearn/models/timetable.dart';
import 'package:ilearn/models/video_class_info.dart';
import 'package:ilearn/models/video_point_info.dart';
import 'package:ilearn/util/ilearn_api.dart';

/// 可注入返回值的 [IlearnApi] 测试替身。
///
/// 页面通过 [IlearnApi.instance] 取 API，测试中先赋值本类实例，
/// 再让各 handler 返回固定的数据或抛出异常。
class FakeIlearnApi extends IlearnApi {
  FakeIlearnApi({
    this.termListHandler,
    this.classListHandler,
    this.timetableWeekHandler,
    this.liveAndRecordListHandler,
    this.videoClassInfoHandler,
    this.videoPointInfoHandler,
  });

  final Future<List<Term>> Function()? termListHandler;
  final Future<ClassListData> Function(int termYear, int term)?
  classListHandler;
  final Future<TimetableData> Function(int? currentWeek)? timetableWeekHandler;
  final Future<List<LiveRecord>> Function(String teachClassId, String termId)?
  liveAndRecordListHandler;
  final Future<VideoClassInfo> Function(String resourceId)?
  videoClassInfoHandler;
  final Future<VideoPointInfo> Function(String resourceId)?
  videoPointInfoHandler;

  /// 记录调用参数，便于断言页面传参是否正确。
  int classListCallCount = 0;
  int? lastTermYear;
  int? lastTerm;
  final List<int?> timetableWeekCalls = [];
  String? lastTeachClassId;
  String? lastTermId;
  String? lastResourceId;
  String? lastPointResourceId;

  @override
  Future<List<Term>> termList() {
    return termListHandler?.call() ?? Future.value(const []);
  }

  @override
  Future<ClassListData> classList(int termYear, int term) {
    classListCallCount++;
    lastTermYear = termYear;
    lastTerm = term;
    return classListHandler?.call(termYear, term) ??
        Future.value(
          const ClassListData(pageConfig: PageConfig(), dataList: []),
        );
  }

  @override
  Future<TimetableData> timetableWeek([int? currentWeek]) {
    timetableWeekCalls.add(currentWeek);
    return timetableWeekHandler?.call(currentWeek) ??
        Future.value(
          const TimetableData(
            startDate: '',
            endDate: '',
            weekNum: 1,
            sectionNum: 0,
            currentWeek: 1,
            currentDate: '',
            currentDay: 1,
            sectionList: [],
            timetableWeek: [],
          ),
        );
  }

  @override
  Future<List<LiveRecord>> liveAndRecordList(
    String teachClassId,
    String termId,
  ) {
    lastTeachClassId = teachClassId;
    lastTermId = termId;
    return liveAndRecordListHandler?.call(teachClassId, termId) ??
        Future.value(const []);
  }

  @override
  Future<VideoClassInfo> videoClassInfo(String resourceId) {
    lastResourceId = resourceId;
    final handler = videoClassInfoHandler;
    if (handler == null) {
      return Future.error(UnimplementedError('videoClassInfo not stubbed'));
    }
    return handler(resourceId);
  }

  @override
  Future<VideoPointInfo> videoPointInfo(String resourceId) {
    lastPointResourceId = resourceId;
    return videoPointInfoHandler?.call(resourceId) ??
        Future.value(const VideoPointInfo(textInfo: []));
  }
}
