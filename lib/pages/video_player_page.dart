import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ilearn/models/video_class_info.dart';
import 'package:ilearn/models/video_point_info.dart';
import 'package:ilearn/util/app_log.dart';
import 'package:ilearn/util/ilearn_api.dart';
import 'package:ilearn/widgets/double_video_player.dart';

class VideoPlayerPage extends StatefulWidget {
  final String resourceId;
  final String resourceName;

  const VideoPlayerPage({
    super.key,
    required this.resourceId,
    this.resourceName = '',
  });

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  List<VideoItem> _videoList = [];
  bool _isLoading = true;
  String? _error;

  /// 字幕时间轴；加载失败或接口无字幕时为 null。
  VideoPointInfo? _pointInfo;
  bool _showSubtitles = true;

  DoubleVideoController? _controller;

  /// 视频视图：0 = 并排双屏，1 = 只看左侧视频（视频1），2 = 只看右侧视频（视频2）。
  int _viewMode = 0;
  bool _showControls = true;
  bool _isSeeking = false;
  Duration _dragPosition = Duration.zero;

  Timer? _controlsTimer;

  /// 用于检测 isPlaying 的跳变（起播/暂停），避免每帧重排定时器。
  bool _wasPlaying = false;

  /// 可选的播放倍速。
  static const List<double> _speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _loadVideoInfo();
  }

  Future<void> _loadVideoInfo() async {
    // 重试时必须先回到加载态并清掉旧错误，否则会一直停在错误页上。
    if (!_isLoading || _error != null) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }
    try {
      final info = await IlearnApi.instance.videoClassInfo(widget.resourceId);
      final videoList = info.videoList;

      if (!mounted) return;
      setState(() {
        _videoList = videoList;
        _isLoading = false;
      });

      if (videoList.isNotEmpty) {
        _initController();
      }
      // 字幕不阻塞视频起播，失败时静默降级为无字幕。
      unawaited(_loadSubtitles());
    } catch (e) {
      log.w('加载视频信息失败：$e');
      if (mounted) {
        setState(() {
          _error = '加载视频信息失败';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadSubtitles() async {
    try {
      final pointInfo = await IlearnApi.instance.videoPointInfo(
        widget.resourceId,
      );
      if (!mounted) return;
      setState(() => _pointInfo = pointInfo);
      log.i('字幕加载完成：${pointInfo.textInfo.length} 条');
    } catch (e) {
      log.w('字幕加载失败：$e');
    }
  }

  void _initController() {
    final controller = DoubleVideoController(videoList: _videoList);
    controller.state.addListener(_onStateChanged);
    _controller = controller;
    _resetControlsTimer();
    unawaited(_initializeController(controller));
  }

  Future<void> _initializeController(DoubleVideoController controller) async {
    try {
      await controller.initialize();
    } catch (e) {
      log.w('双视频初始化失败：$e');
      if (!mounted) return;
      controller.state.removeListener(_onStateChanged);
      controller.dispose();
      if (identical(_controller, controller)) _controller = null;
      setState(() => _error = '视频加载失败');
    }
  }

  void _onStateChanged() {
    if (!mounted) return;
    // 播放状态翻转时要重排控制栏定时器：起播后 3 秒自动隐藏，暂停时保持可见。
    final playing = _controller?.state.value.isPlaying ?? false;
    if (playing != _wasPlaying) {
      _wasPlaying = playing;
      if (!playing) _showControls = true;
      _resetControlsTimer();
    }
    setState(() {});
  }

  void _resetControlsTimer() {
    _controlsTimer?.cancel();
    final isPlaying = _controller?.state.value.isPlaying ?? false;
    if (isPlaying) {
      _controlsTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) setState(() => _showControls = false);
      });
    }
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _resetControlsTimer();
  }

  /// 倍速文本：0.5x、0.75x、1.0x、1.25x、1.5x、2.0x。
  String _formatRate(double rate) {
    var text = rate.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');
    if (text.endsWith('.')) text += '0';
    return '${text}x';
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:'
          '${m.toString().padLeft(2, '0')}:'
          '${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _controlsTimer?.cancel();
    _controller?.state.removeListener(_onStateChanged);
    _controller?.dispose();
    // 播放页是唯一允许横屏的页面，返回时恢复竖屏。
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  List<String> get _labels => _videoList.map((e) => e.videoName).toList();

  bool get _hasSubtitles => _pointInfo?.textInfo.isNotEmpty ?? false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: Colors.black, body: _buildBody());
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _loadVideoInfo, child: const Text('重试')),
          ],
        ),
      );
    }
    if (_videoList.isEmpty) {
      return const Center(
        child: Text('暂无视频', style: TextStyle(color: Colors.white)),
      );
    }
    if (_controller == null) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    final controller = _controller!;
    final state = controller.state.value;
    final position = _isSeeking ? _dragPosition : state.position;
    final cue = _showSubtitles ? _pointInfo?.textAt(position) : null;

    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: _toggleControls,
          behavior: HitTestBehavior.opaque,
          child: DoubleVideoPlayer(
            controller: controller,
            viewMode: _viewMode,
            labels: _labels,
          ),
        ),
        if (!state.isPlaying && !state.buffering)
          Center(
            child: IconButton(
              icon: const Icon(
                Icons.play_circle_fill,
                color: Colors.white70,
                size: 64,
              ),
              onPressed: controller.togglePlayPause,
            ),
          ),
        if (state.buffering)
          const Center(child: CircularProgressIndicator(color: Colors.white)),
        if (cue != null && cue.hasText) _buildSubtitle(cue),
        if (_showControls) ...[
          _buildTopBar(controller),
          _buildBottomControls(controller, state),
        ],
      ],
    );
  }

  /// 字幕显示在画面底部；控制栏出现时上移，避免与进度条/按钮重叠。
  Widget _buildSubtitle(VideoTextInfo cue) {
    final safeBottom = MediaQuery.of(context).padding.bottom;
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      left: 32,
      right: 32,
      bottom: (_showControls ? 132.0 : 24.0) + safeBottom,
      child: IgnorePointer(
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              cue.text,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                height: 1.35,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(DoubleVideoController controller) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.transparent, Colors.black54],
          ),
        ),
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 8,
          left: 8,
          right: 8,
          bottom: 16,
        ),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: Text(
                widget.resourceName,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 视频视图入口：只占一个按钮的宽度，点击后展开 双屏 / 左视频 / 右视频。
  Widget _buildViewModeButton() {
    return PopupMenuButton<int>(
      tooltip: '视频视图',
      initialValue: _viewMode,
      color: const Color(0xF0252525),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      // 菜单展开期间不自动隐藏控制栏，否则按钮会连同菜单锚点一起消失。
      onOpened: () => _controlsTimer?.cancel(),
      onCanceled: _resetControlsTimer,
      onSelected: (value) {
        setState(() => _viewMode = value);
        _resetControlsTimer();
      },
      itemBuilder: (context) => [
        _buildViewModeMenuItem(0, '双屏'),
        _buildViewModeMenuItem(1, '左视频'),
        _buildViewModeMenuItem(2, '右视频'),
      ],
      child: Container(
        padding: const EdgeInsets.only(left: 10, right: 2, top: 6, bottom: 6),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.white38),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ViewModeIcon(_viewMode),
            const Icon(Icons.arrow_drop_down, color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<int> _buildViewModeMenuItem(int value, String label) {
    return PopupMenuItem<int>(
      value: value,
      height: 44,
      child: Row(
        children: [
          _ViewModeIcon(value),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          const Spacer(),
          if (_viewMode == value)
            const Icon(Icons.check, size: 16, color: Colors.white),
        ],
      ),
    );
  }

  /// 倍速入口：按钮显示当前倍速，点开后从常用倍速中选择。
  Widget _buildRateButton(
    DoubleVideoController controller,
    DoubleVideoState state,
  ) {
    return PopupMenuButton<double>(
      tooltip: '播放速度',
      initialValue: state.rate,
      color: const Color(0xF0252525),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      // 菜单展开期间不自动隐藏控制栏，否则按钮会连同菜单锚点一起消失。
      onOpened: () => _controlsTimer?.cancel(),
      onCanceled: _resetControlsTimer,
      onSelected: (value) {
        controller.setRate(value);
        _resetControlsTimer();
      },
      itemBuilder: (context) => _speeds
          .map(
            (rate) => PopupMenuItem<double>(
              value: rate,
              height: 44,
              child: Row(
                children: [
                  Text(
                    _formatRate(rate),
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  const Spacer(),
                  if (state.rate == rate)
                    const Icon(Icons.check, size: 16, color: Colors.white),
                ],
              ),
            ),
          )
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.white38),
        ),
        child: Text(
          _formatRate(state.rate),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls(
    DoubleVideoController controller,
    DoubleVideoState state,
  ) {
    final position = _isSeeking ? _dragPosition : state.position;

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black54],
          ),
        ),
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).padding.bottom + 8,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  _formatDuration(position),
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderThemeData(
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 6,
                      ),
                      trackHeight: 2,
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 12,
                      ),
                    ),
                    child: Slider(
                      value: state.duration.inMilliseconds > 0
                          ? (position.inMilliseconds /
                                    state.duration.inMilliseconds)
                                .clamp(0.0, 1.0)
                          : 0,
                      onChanged: (value) {
                        setState(() {
                          _isSeeking = true;
                          _dragPosition = Duration(
                            milliseconds:
                                (state.duration.inMilliseconds * value).round(),
                          );
                        });
                      },
                      onChangeEnd: (value) {
                        controller.seekTo(
                          Duration(
                            milliseconds:
                                (state.duration.inMilliseconds * value).round(),
                          ),
                        );
                        setState(() {
                          _isSeeking = false;
                          _dragPosition = Duration.zero;
                        });
                        _resetControlsTimer();
                      },
                    ),
                  ),
                ),
                Text(
                  _formatDuration(state.duration),
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
            Row(
              children: [
                // 两侧等宽的 Expanded 保证中间的播放按钮组始终居中。
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _hasSubtitles
                        ? IconButton(
                            icon: Icon(
                              _showSubtitles
                                  ? Icons.subtitles
                                  : Icons.subtitles_off,
                              color: Colors.white,
                              size: 26,
                            ),
                            onPressed: () {
                              setState(() => _showSubtitles = !_showSubtitles);
                              _resetControlsTimer();
                            },
                            tooltip: _showSubtitles ? '关闭字幕' : '开启字幕',
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.replay_10,
                    color: Colors.white,
                    size: 28,
                  ),
                  onPressed: () =>
                      controller.seekRelative(const Duration(seconds: -10)),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(
                    state.isPlaying
                        ? Icons.pause_circle_filled
                        : Icons.play_circle_filled,
                    color: Colors.white,
                    size: 44,
                  ),
                  onPressed: controller.togglePlayPause,
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(
                    Icons.forward_10,
                    color: Colors.white,
                    size: 28,
                  ),
                  onPressed: () =>
                      controller.seekRelative(const Duration(seconds: 10)),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildRateButton(controller, state),
                        if (_videoList.length > 1) ...[
                          const SizedBox(width: 8),
                          _buildViewModeButton(),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 用两个小窗格表示视频视图：双屏是两个实心格，单看某一侧时该侧实心、
/// 另一侧只剩描边。
class _ViewModeIcon extends StatelessWidget {
  final int mode;

  const _ViewModeIcon(this.mode);

  @override
  Widget build(BuildContext context) {
    Widget pane({required bool active}) {
      return Container(
        width: 8,
        height: 13,
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          border: Border.all(color: active ? Colors.white : Colors.white38),
          borderRadius: BorderRadius.circular(2),
        ),
      );
    }

    return SizedBox(
      width: 20,
      height: 13,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          pane(active: mode != 2),
          pane(active: mode != 1),
        ],
      ),
    );
  }
}
