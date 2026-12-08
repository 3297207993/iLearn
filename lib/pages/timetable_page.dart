import 'package:flutter/material.dart';
import 'package:ilearn/models/timetable.dart';
import 'package:ilearn/util/ilearn_api.dart';
import 'video_player_page.dart';

/// 周课表页面。
///
/// 以「节次 × 星期」网格展示当前学期的课程安排，支持左右滑动或按钮切换周次、
/// 回到本周与下拉刷新；点击课程可查看详情，有录播资源时可直接观看回放。
class TimetablePage extends StatefulWidget {
  const TimetablePage({super.key});

  @override
  State<TimetablePage> createState() => _TimetablePageState();
}

class _TimetablePageState extends State<TimetablePage> {
  IlearnApi get _api => IlearnApi.instance;

  static const double _rowHeight = 68;
  static const double _timeColumnWidth = 52;
  static const double _dayHeaderHeight = 48;

  static const List<String> _weekDayNames = [
    '周一',
    '周二',
    '周三',
    '周四',
    '周五',
    '周六',
    '周日',
  ];

  /// 课程块配色，按课程 ID / 名称稳定取色。
  static const List<Color> _coursePalette = [
    Color(0xFF5E35B1),
    Color(0xFF1E88E5),
    Color(0xFF00897B),
    Color(0xFFE53935),
    Color(0xFF8E24AA),
    Color(0xFF3949AB),
    Color(0xFF43A047),
    Color(0xFFF4511E),
    Color(0xFF00ACC1),
    Color(0xFF6D4C41),
  ];

  /// 已加载的各周课表，key 为周次；滑动切换时优先复用，避免重复请求。
  final Map<int, TimetableData> _weekData = {};

  /// 正在请求的周次，用于页内加载态与请求去重。
  final Set<int> _loadingWeeks = {};

  /// 加载失败的周次与提示信息。
  final Map<int, String> _weekErrors = {};

  int? _selectedWeek;

  /// 服务端返回的真实当前周，用于「本周」按钮与当天高亮。
  /// 只有不带周次参数的请求才能拿到这个值，因此首次加载时记录。
  int? _actualCurrentWeek;

  /// 学期总周数，取自接口返回。
  int? _weekCount;

  /// 横向分页控制器，每周一页。
  PageController? _pageController;

  bool _isInitialLoading = true;
  String? _initialError;

  @override
  void initState() {
    super.initState();
    _loadInitialWeek();
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  int get _totalWeeks {
    final count = _weekCount;
    return count != null && count > 0 ? count : 1;
  }

  int get _serverCurrentWeek => _actualCurrentWeek ?? _selectedWeek ?? 1;

  int _pageIndexOf(int week) => (week - 1).clamp(0, _totalWeeks - 1).toInt();

  /// 首次加载：不带周次参数，由服务端返回当前周。
  Future<void> _loadInitialWeek() async {
    setState(() {
      _isInitialLoading = true;
      _initialError = null;
    });
    try {
      final data = await _api.timetableWeek();
      if (!mounted) return;
      final week = data.currentWeek > 0 ? data.currentWeek : 1;
      setState(() {
        _isInitialLoading = false;
        _weekCount = data.weekNum > 0 ? data.weekNum : week;
        _actualCurrentWeek = week;
        _selectedWeek = week;
        _weekData[week] = data;
        _pageController ??= PageController(initialPage: _pageIndexOf(week));
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isInitialLoading = false;
        _initialError = '加载课表失败';
      });
    }
  }

  /// 请求并缓存指定周次的课表。
  Future<void> _loadWeek(int week) async {
    if (_loadingWeeks.contains(week)) return;
    setState(() {
      _loadingWeeks.add(week);
      _weekErrors.remove(week);
    });
    try {
      final data = await _api.timetableWeek(week);
      if (!mounted) return;
      setState(() {
        _loadingWeeks.remove(week);
        if (data.weekNum > 0) _weekCount = data.weekNum;
        _weekData[week] = data;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingWeeks.remove(week);
        _weekErrors[week] = '加载课表失败';
      });
    }
  }

  /// 确保某周数据已经加载或正在加载。
  void _ensureWeekLoaded(int week) {
    if (week < 1 || week > _totalWeeks) return;
    if (_weekData.containsKey(week) || _loadingWeeks.contains(week)) return;
    _loadWeek(week);
  }

  /// 切到指定周次：已缓存的周直接展示，未缓存的周按需请求。
  void _goToWeek(int week) {
    final controller = _pageController;
    if (controller == null) return;
    final target = week.clamp(1, _totalWeeks).toInt();
    if (_selectedWeek != target) {
      setState(() => _selectedWeek = target);
    }
    _ensureWeekLoaded(target);
    if (!controller.hasClients) return;
    final targetPage = _pageIndexOf(target);
    final currentPage = controller.page?.round();
    if (currentPage == targetPage) return;
    // 跨多周时直接跳页，避免动画扫过中间各周触发多余请求。
    if (currentPage != null && (currentPage - targetPage).abs() > 1) {
      controller.jumpToPage(targetPage);
      return;
    }
    controller.animateToPage(
      targetPage,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  void _onPageChanged(int index) {
    final week = index + 1;
    if (_selectedWeek != week) {
      setState(() => _selectedWeek = week);
    }
    _ensureWeekLoaded(week);
  }

  /// 回到本周：跳到已知的当前周，并重新向服务端确认当前周次。
  void _backToCurrentWeek() {
    _goToWeek(_serverCurrentWeek);
    _refreshCurrentWeek();
  }

  /// 不带周次参数重新请求，用于「本周」按钮与发现跨周后的当前周变化。
  Future<void> _refreshCurrentWeek() async {
    final knownWeek = _serverCurrentWeek;
    setState(() {
      _loadingWeeks.add(knownWeek);
      _weekErrors.remove(knownWeek);
    });
    try {
      final data = await _api.timetableWeek();
      if (!mounted) return;
      final week = data.currentWeek > 0 ? data.currentWeek : knownWeek;
      setState(() {
        _loadingWeeks.remove(knownWeek);
        if (data.weekNum > 0) _weekCount = data.weekNum;
        _actualCurrentWeek = week;
        _weekData[week] = data;
        _selectedWeek = week;
      });
      _goToWeek(week);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingWeeks.remove(knownWeek);
        _weekErrors[knownWeek] = '加载课表失败';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitialLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_initialError != null && _weekData.isEmpty) {
      return _buildInitialError();
    }
    final controller = _pageController;
    if (controller == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final selected = (_selectedWeek ?? _serverCurrentWeek)
        .clamp(1, _totalWeeks)
        .toInt();
    return Column(
      children: [
        _buildWeekHeader(selected),
        if (_loadingWeeks.contains(selected))
          const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: PageView.builder(
            controller: controller,
            itemCount: _totalWeeks,
            onPageChanged: _onPageChanged,
            itemBuilder: (context, index) => _buildWeekPage(index + 1),
          ),
        ),
      ],
    );
  }

  Widget _buildInitialError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(_initialError!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _loadInitialWeek, child: const Text('重试')),
        ],
      ),
    );
  }

  /// 单周页面：已加载的周直接展示网格，未加载的周显示加载 / 错误态。
  Widget _buildWeekPage(int week) {
    final data = _weekData[week];
    if (data != null) return _buildGrid(data, week);
    final error = _weekErrors[week];
    if (error == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(error, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _loadWeek(week),
            child: const Text('重试'),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekHeader(int selected) {
    final isCurrentWeek = selected == _serverCurrentWeek;
    final data = _weekData[selected];
    final dateRange = data == null ? '' : _weekDateRange(data);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 2, 12, 2),
      child: Row(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: '上一周',
            onPressed: selected > 1 ? () => _goToWeek(selected - 1) : null,
            icon: const Icon(Icons.chevron_left),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: selected,
              borderRadius: BorderRadius.circular(12),
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              items: [
                for (var week = 1; week <= _totalWeeks; week++)
                  DropdownMenuItem(value: week, child: Text('第$week周')),
              ],
              onChanged: (week) {
                if (week != null && week != selected) {
                  _goToWeek(week);
                }
              },
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: '下一周',
            onPressed: selected < _totalWeeks
                ? () => _goToWeek(selected + 1)
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
          if (!isCurrentWeek)
            TextButton(onPressed: _backToCurrentWeek, child: const Text('本周')),
          const Spacer(),
          if (dateRange.isNotEmpty)
            Flexible(
              child: Text(
                dateRange,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ),
        ],
      ),
    );
  }

  String _weekDateRange(TimetableData data) {
    final days = [...data.timetableWeek]
      ..sort((a, b) => a.currentDay.compareTo(b.currentDay));
    final dates = days
        .map((day) => day.currentDate.trim())
        .where((date) => date.isNotEmpty)
        .toList();
    if (dates.isEmpty) return '';
    return '${_shortDate(dates.first)} ~ ${_shortDate(dates.last)}';
  }

  String _shortDate(String value) {
    final text = value.trim();
    if (text.length >= 10 && text[4] == '-') {
      return text.substring(5, 10);
    }
    return text;
  }

  Widget _buildGrid(TimetableData data, int week) {
    final sectionList = data.sectionList.isNotEmpty
        ? data.sectionList
        : List<SectionTime>.generate(
            _fallbackRowCount(data),
            (index) =>
                SectionTime(section: '${index + 1}', id: '', timeRange: ''),
          );
    final indexByNumber = <int, int>{};
    for (var i = 0; i < sectionList.length; i++) {
      final number = int.tryParse(sectionList[i].section.trim());
      if (number != null) indexByNumber[number] = i;
    }
    final dayMap = <int, TimetableDay>{
      for (final day in data.timetableWeek) day.currentDay: day,
    };
    final isCurrentWeek = week == _serverCurrentWeek;
    final today = data.currentDay;
    final theme = Theme.of(context);

    return Column(
      children: [
        _buildDayHeaders(data, dayMap, week),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _loadWeek(week),
            child: SingleChildScrollView(
              // 每个周次独立记住纵向滚动位置，滑回来时不用重新找节次。
              key: PageStorageKey<int>(week),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: _timeColumnWidth,
                    child: Column(
                      children: [
                        for (final section in sectionList)
                          _buildSectionCell(section, theme),
                      ],
                    ),
                  ),
                  for (var dayNumber = 1; dayNumber <= 7; dayNumber++)
                    Expanded(
                      child: _buildDayColumn(
                        day: dayMap[dayNumber],
                        sectionList: sectionList,
                        indexByNumber: indexByNumber,
                        theme: theme,
                        isToday: isCurrentWeek && dayNumber == today,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDayHeaders(
    TimetableData data,
    Map<int, TimetableDay> dayMap,
    int week,
  ) {
    final theme = Theme.of(context);
    final isCurrentWeek = week == _serverCurrentWeek;
    return Row(
      children: [
        const SizedBox(width: _timeColumnWidth, height: _dayHeaderHeight),
        for (var dayNumber = 1; dayNumber <= 7; dayNumber++)
          Expanded(
            child: _buildDayHeaderCell(
              dayNumber: dayNumber,
              date: dayMap[dayNumber]?.currentDate ?? '',
              isToday: isCurrentWeek && dayNumber == data.currentDay,
              theme: theme,
            ),
          ),
      ],
    );
  }

  Widget _buildDayHeaderCell({
    required int dayNumber,
    required String date,
    required bool isToday,
    required ThemeData theme,
  }) {
    return Container(
      height: _dayHeaderHeight,
      decoration: BoxDecoration(
        color: isToday
            ? theme.colorScheme.primary.withValues(alpha: 0.08)
            : null,
        border: Border(
          bottom: BorderSide(color: theme.dividerColor, width: 0.5),
          right: BorderSide(color: theme.dividerColor, width: 0.5),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _weekDayNames[dayNumber - 1],
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isToday ? theme.colorScheme.primary : null,
            ),
          ),
          if (date.isNotEmpty)
            Text(
              _shortDate(date),
              style: TextStyle(fontSize: 9, color: Colors.grey[600]),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionCell(SectionTime section, ThemeData theme) {
    final parts = section.timeRange.split('-');
    return Container(
      height: _rowHeight,
      padding: const EdgeInsets.only(top: 6),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.dividerColor, width: 0.5),
          right: BorderSide(color: theme.dividerColor, width: 0.5),
        ),
      ),
      child: Column(
        children: [
          Text(
            section.section,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          if (parts.length == 2) ...[
            Text(
              parts[0],
              style: TextStyle(fontSize: 8, color: Colors.grey[600]),
            ),
            Text(
              parts[1],
              style: TextStyle(fontSize: 8, color: Colors.grey[600]),
            ),
          ] else if (section.timeRange.isNotEmpty)
            Text(
              section.timeRange,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 8, color: Colors.grey[600]),
            ),
        ],
      ),
    );
  }

  Widget _buildDayColumn({
    required TimetableDay? day,
    required List<SectionTime> sectionList,
    required Map<int, int> indexByNumber,
    required ThemeData theme,
    required bool isToday,
  }) {
    final courses = day?.courseScheduleList ?? const <CourseSchedule>[];
    return Stack(
      children: [
        Column(
          children: [
            for (var i = 0; i < sectionList.length; i++)
              Container(
                height: _rowHeight,
                decoration: BoxDecoration(
                  color: isToday
                      ? theme.colorScheme.primary.withValues(alpha: 0.03)
                      : null,
                  border: Border(
                    bottom: BorderSide(color: theme.dividerColor, width: 0.5),
                    right: BorderSide(color: theme.dividerColor, width: 0.5),
                  ),
                ),
              ),
          ],
        ),
        for (final course in courses)
          _buildCourseBlock(
            course,
            _resolveSpan(course.section, sectionList, indexByNumber),
            theme,
          ),
      ],
    );
  }

  Widget _buildCourseBlock(
    CourseSchedule course,
    _SectionSpan span,
    ThemeData theme,
  ) {
    final color = _courseColor(course);
    final title = course.courseName.isNotEmpty
        ? course.courseName
        : course.classNames;
    final room = course.roomName.isNotEmpty
        ? course.roomName
        : course.buildingName;
    // 玻璃主体整体偏亮，文字用加深的同色系保证对比度。
    final titleColor = Color.alphaBlend(
      Colors.black.withValues(alpha: 0.32),
      color,
    );
    final borderRadius = BorderRadius.circular(7);
    // 外圈描边占 0.9 的逻辑像素，内层圆角相应收一点。
    final innerRadius = BorderRadius.circular(6.2);
    final showRoom = span.span >= 2 && room.isNotEmpty;
    // 标题和地点共用一段文本，行数直接按块高换算（上下内边距各 3，
    // 行高按较大的标题行 10 × 1.2 = 12 估），这样整块高度都能用来放字，
    // 不会因为某一段的行数上限提前出现省略号。
    final maxLines = ((span.span * _rowHeight - 3 - 6) / 12)
        .floor()
        .clamp(1, 50)
        .toInt();
    return Positioned(
      top: span.start * _rowHeight + 1.5,
      left: 1.5,
      right: 1.5,
      height: span.span * _rowHeight - 3,
      child: Container(
        // 同色系柔光 + 细黑影，让玻璃块从网格上浮起来。
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.32),
              blurRadius: 10,
              spreadRadius: -2,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        // 玻璃边缘：一层渐变白描边，左上受光最亮、向右下渐暗。
        child: Container(
          padding: const EdgeInsets.all(0.9),
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.85),
                Colors.white.withValues(alpha: 0.3),
                color.withValues(alpha: 0.18),
              ],
              stops: const [0.0, 0.55, 1.0],
            ),
          ),
          child: ClipRRect(
            borderRadius: innerRadius,
            child: Material(
              type: MaterialType.transparency,
              child: Ink(
                // 玻璃主体：左上透白（受光面），向右下逐渐饱和、微沉
                // （厚玻璃的深色边缘），并保留一点透光让网格若隐若现。
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.4),
                      color.withValues(alpha: 0.66),
                      color.withValues(alpha: 0.82),
                      Color.alphaBlend(
                        Colors.black.withValues(alpha: 0.1),
                        color,
                      ).withValues(alpha: 0.92),
                    ],
                    stops: const [0.0, 0.32, 0.62, 1.0],
                  ),
                ),
                child: InkWell(
                  onTap: () => _showCourseDetail(course),
                  child: Stack(
                    children: [
                      // 斜向的白色反光带，玻璃质感最明显的一层。
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white.withValues(alpha: 0.45),
                                Colors.white.withValues(alpha: 0.08),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.3, 0.58],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        // 左右内边距压到最小，让每天只有几十像素宽的
                        // 课程块也能多放字。
                        padding: const EdgeInsets.fromLTRB(4, 3, 3, 3),
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: title),
                              if (showRoom)
                                TextSpan(
                                  text: '\n$room',
                                  style: TextStyle(
                                    fontSize: 8,
                                    height: 1.2,
                                    letterSpacing: 0,
                                    fontWeight: FontWeight.normal,
                                    color: Colors.grey[700],
                                  ),
                                ),
                            ],
                          ),
                          maxLines: maxLines,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                            // 默认字距 0.25 会让每行差一点放不下 3 个汉字，这里收紧。
                            letterSpacing: 0,
                            color: titleColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _courseColor(CourseSchedule course) {
    final key = course.courseId.isNotEmpty
        ? course.courseId
        : course.courseName;
    return _coursePalette[(key.hashCode & 0x7fffffff) % _coursePalette.length];
  }

  /// 把课程的节次（如 "3,4"）换算为网格中的起始行与跨行数。
  _SectionSpan _resolveSpan(
    String section,
    List<SectionTime> sectionList,
    Map<int, int> indexByNumber,
  ) {
    final numbers = _sectionNumbers(section);
    final indexes = <int>[];
    for (final number in numbers) {
      final index = indexByNumber[number];
      if (index != null) indexes.add(index);
    }
    if (indexes.isNotEmpty) {
      indexes.sort();
      return _SectionSpan(indexes.first, indexes.last - indexes.first + 1);
    }
    // 节次表缺失或节次号对不上时，按节次序号直接估算。
    final firstNumber = numbers.isNotEmpty ? numbers.first : 1;
    final start = (firstNumber - 1).clamp(0, sectionList.length - 1).toInt();
    final span = (numbers.isEmpty ? 1 : numbers.length)
        .clamp(1, sectionList.length - start)
        .toInt();
    return _SectionSpan(start, span);
  }

  List<int> _sectionNumbers(String section) {
    return RegExp(
      r'\d+',
    ).allMatches(section).map((match) => int.parse(match.group(0)!)).toList();
  }

  /// 接口未返回节次表时，根据课程占用的最大节次估算行数。
  int _fallbackRowCount(TimetableData data) {
    var maxSection = 12;
    for (final day in data.timetableWeek) {
      for (final course in day.courseScheduleList) {
        for (final number in _sectionNumbers(course.section)) {
          if (number > maxSection) maxSection = number;
        }
      }
    }
    return maxSection;
  }

  void _showCourseDetail(CourseSchedule course) {
    final navigator = Navigator.of(context);
    final title = course.courseName.isNotEmpty
        ? course.courseName
        : course.classNames;
    final place = '${course.buildingName} ${course.roomName}'.trim();
    final timeText = course.timeRange.isNotEmpty
        ? (course.section.isNotEmpty
              ? '${course.timeRange}（第${course.section}节）'
              : course.timeRange)
        : (course.section.isNotEmpty ? '第${course.section}节' : '');
    final hasReplay = course.resourceId.isNotEmpty;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleLarge),
                if (course.classNames.isNotEmpty &&
                    course.classNames != title) ...[
                  const SizedBox(height: 4),
                  Text(
                    course.classNames,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
                const SizedBox(height: 16),
                _buildDetailRow(Icons.person_outline, '教师', course.teacherName),
                _buildDetailRow(Icons.access_time, '时间', timeText),
                _buildDetailRow(Icons.place_outlined, '地点', place),
                _buildDetailRow(
                  Icons.calendar_today_outlined,
                  '日期',
                  course.currentDate,
                ),
                if (course.campusName.isNotEmpty)
                  _buildDetailRow(
                    Icons.location_city_outlined,
                    '校区',
                    course.campusName,
                  ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: hasReplay
                        ? () {
                            Navigator.of(sheetContext).pop();
                            navigator.push(
                              MaterialPageRoute<void>(
                                builder: (_) => VideoPlayerPage(
                                  resourceId: course.resourceId,
                                  resourceName: course.liveRecordName.isNotEmpty
                                      ? course.liveRecordName
                                      : title,
                                ),
                              ),
                            );
                          }
                        : null,
                    icon: const Icon(Icons.play_circle_outline),
                    label: Text(hasReplay ? '观看回放' : '暂无回放'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          SizedBox(
            width: 36,
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionSpan {
  final int start;
  final int span;

  const _SectionSpan(this.start, this.span);
}
