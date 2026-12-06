import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ilearn/models/video_class_info.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

/// 双视频播放的运行时状态。
class DoubleVideoState {
  /// 用户的播放意图（不是某一路 player 当下的解码状态）：
  /// 缓冲同步暂停、从属路被暂停时仍保持为 true。
  final bool isPlaying;
  final bool isSeeking;
  final bool buffering;
  final Duration position;
  final Duration duration;

  /// 当前播放倍速，1.0 为原速。
  final double rate;

  const DoubleVideoState({
    this.isPlaying = false,
    this.isSeeking = false,
    this.buffering = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.rate = 1.0,
  });

  DoubleVideoState copyWith({
    bool? isPlaying,
    bool? isSeeking,
    bool? buffering,
    Duration? position,
    Duration? duration,
    double? rate,
  }) {
    return DoubleVideoState(
      isPlaying: isPlaying ?? this.isPlaying,
      isSeeking: isSeeking ?? this.isSeeking,
      buffering: buffering ?? this.buffering,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      rate: rate ?? this.rate,
    );
  }
}

/// 双视频播放器的核心逻辑：两个 [Player] 的加载、主从同步、缓冲等待、
/// 播放/暂停/跳转。状态通过 [state] 暴露，方法可直接调用。
class DoubleVideoController {
  DoubleVideoController({required List<VideoItem> videoList})
      : this._(
          videoList: videoList,
          player1: Player(),
          player2: Player(),
        );

  /// 测试用构造：注入自定义 [Player]（通常是挂载假 [PlatformPlayer] 的实例），
  /// 不创建依赖渲染管线的 [VideoController]。
  @visibleForTesting
  DoubleVideoController.withPlayers({
    required List<VideoItem> videoList,
    required Player player1,
    required Player player2,
  }) : this._(
          videoList: videoList,
          player1: player1,
          player2: player2,
          attachVideoOutput: false,
        );

  DoubleVideoController._({
    required this.videoList,
    required Player player1,
    required Player player2,
    bool attachVideoOutput = true,
  })  : _player1 = player1,
        _player2 = player2 {
    if (attachVideoOutput) {
      controller1 = VideoController(_player1);
      controller2 = VideoController(_player2);
    }
    // 第二路只用于画面（HDMI/PPT），同时从音量和音轨层面静音：
    // setVolume(0) 仍会创建并持续驱动一个 Android AudioTrack，
    // 之后在 initialize() 中还会用 setAudioTrack(no) 彻底禁用其音频。
    _player2.setVolume(0);
    state = ValueNotifier(_readState());
  }

  final List<VideoItem> videoList;
  final Player _player1;
  final Player _player2;
  late final VideoController controller1;
  late final VideoController controller2;

  late final ValueNotifier<DoubleVideoState> state;

  bool _wantPlay = false;

  /// 期望的播放倍速。PlayerState.rate 要等 setRate 异步生效后才更新，
  /// 这里保存意图值，保证 UI 点击后立即反映。
  double _rate = 1.0;

  Timer? _syncTimer;
  final List<StreamSubscription<dynamic>> _subs = [];

  String _cleanUrl(String url) => url.trim().replaceAll('`', '');

  /// 打开两个视频并建立监听。在 widget 挂载后调用（一般 initState）。
  Future<void> initialize() async {
    if (videoList.isNotEmpty) {
      await _player1.open(Media(_cleanUrl(videoList[0].videoPath)),
          play: false);
    }
    if (videoList.length > 1) {
      await _player2.open(Media(_cleanUrl(videoList[1].videoPath)),
          play: false);
      // 彻底禁用第二路音频：不再解码，也不会创建 AudioTrack，
      // 可减少一路音频输出的 stop/start 与资源占用。
      await _player2.setAudioTrack(AudioTrack.no());
    }

    _setupListeners();
    _startSyncTimer();
  }

  void _setupListeners() {
    _subs.add(_player1.stream.playing.listen((_) => _publishState()));
    _subs.add(_player1.stream.duration.listen((_) => _publishState()));
    _subs.add(_player1.stream.position.listen((_) => _publishState()));
    _subs.add(_player1.stream.buffering.listen((_) => _handleBuffering()));
    _subs.add(_player2.stream.buffering.listen((_) => _handleBuffering()));
    _subs.add(_player1.stream.completed.listen(_handleCompleted));
  }

  DoubleVideoState _readState() {
    final p1 = _player1.state;
    return DoubleVideoState(
      // 用播放意图而不是 p1.playing：缓冲同步会主动 pause 掉未缓冲的那一路，
      // 直接用 p1.playing 会让 UI 图标翻转，并让 togglePlayPause 判断反转。
      isPlaying: _wantPlay,
      position: p1.position,
      duration: p1.duration,
      buffering: p1.buffering || _player2.state.buffering,
      rate: _rate,
    );
  }

  void _publishState() {
    state.value = _readState();
  }

  void _handleBuffering() {
    // 状态来源直接用下游 player.state，避免手动累积布尔标志。
    final b1 = _player1.state.buffering;
    final b2 = _player2.state.buffering;
    _publishState();
    if (b1 || b2) {
      // 正在缓冲的那路 mpv 已通过 paused-for-cache 自行暂停，不要去 pause 它，
      // 只暂停未缓冲的另一路，让两者同步等待；之后缓冲结束一起恢复。
      if (!b1) _player1.pause();
      if (!b2) _player2.pause();
    } else if (_wantPlay) {
      _player1.play();
      _player2.play();
    }
  }

  /// 播放到结尾时复位播放意图，否则 [DoubleVideoState.isPlaying] 会一直为 true。
  void _handleCompleted(bool completed) {
    if (!completed) return;
    _wantPlay = false;
    _player1.pause();
    _player2.pause();
    _publishState();
  }

  void _startSyncTimer() {
    bool syncSeekInFlight = false;
    _syncTimer = Timer.periodic(const Duration(milliseconds: 1000), (_) async {
      if (!state.value.isPlaying) return;

      // 任一路正在缓冲时 seek 没有意义：seek 会清空 demuxer 缓存并重置音频输出，
      // 导致下游重新缓冲，下一次 tick 又触发 seek，形成 seek 风暴
      // （表现为 logcat 里反复出现 AudioTrack stop/start）。
      if (_player1.state.buffering || _player2.state.buffering) return;
      if (syncSeekInFlight) return;

      final pos1 = _player1.state.position;
      final pos2 = _player2.state.position;
      if ((pos1 - pos2).abs() <= const Duration(milliseconds: 1500)) return;

      syncSeekInFlight = true;
      try {
        await _player2.seek(pos1);
      } finally {
        syncSeekInFlight = false;
      }
    });
  }

  void play() {
    _wantPlay = true;
    _player1.play();
    _player2.play();
    // 不能只依赖 playing 流：缓冲同步已经 pause 过某一路时，
    // 再次 pause/play 不会产生新的流事件，状态就会停在旧值上。
    _publishState();
  }

  void pause() {
    _wantPlay = false;
    _player1.pause();
    _player2.pause();
    _publishState();
  }

  void togglePlayPause() {
    if (_wantPlay) {
      pause();
    } else {
      play();
    }
  }

  void seekTo(Duration position) {
    _player1.seek(position);
    _player2.seek(position);
    state.value = state.value.copyWith(position: position);
  }

  void seekRelative(Duration offset) {
    final total = state.value.duration.inMilliseconds;
    final clamped = (state.value.position.inMilliseconds + offset.inMilliseconds)
        .clamp(0, total);
    seekTo(Duration(milliseconds: clamped));
  }

  /// 设置播放倍速（两路同步）。非法倍速直接忽略，避免 0 或负数传给播放器。
  void setRate(double rate) {
    if (rate <= 0 || rate == _rate) return;
    _rate = rate;
    _player1.setRate(rate);
    _player2.setRate(rate);
    _publishState();
  }

  void dispose() {
    _syncTimer?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    state.dispose();
    _player1.dispose();
    _player2.dispose();
  }
}

/// 只负责渲染两个视频画面的基础组件（类比 media_kit 的 [Video]）。
/// 不含控制栏、顶部栏、加载指示等 UI；布局和交互由外部提供。
class DoubleVideoPlayer extends StatelessWidget {
  final DoubleVideoController controller;

  /// 0 = 并排双屏；1 = 只看视频1；2 = 只看视频2。
  final int viewMode;
  final List<String> labels;

  const DoubleVideoPlayer({
    super.key,
    required this.controller,
    this.viewMode = 0,
    this.labels = const [],
  });

  List<String> get _effectiveLabels {
    if (labels.length >= controller.videoList.length) return labels;
    final result = List<String>.from(labels);
    while (result.length < controller.videoList.length) {
      result.add('');
    }
    return result;
  }

  Widget _render(VideoController videoController, String label) {
    return Stack(
      children: [
        Positioned.fill(
          child: Video(controller: videoController, controls: NoVideoControls),
        ),
        if (label.isNotEmpty)
          Positioned(
            top: 4,
            left: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                label,
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = controller.videoList;
    final effectiveLabels = _effectiveLabels;

    if (list.length == 1) {
      return Center(
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: _render(controller.controller1, effectiveLabels[0]),
        ),
      );
    }

    final label1 = effectiveLabels[0];
    final label2 = effectiveLabels[1];

    switch (viewMode) {
      case 1:
        return Center(
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: _render(controller.controller1, label1),
          ),
        );
      case 2:
        return Center(
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: _render(controller.controller2, label2),
          ),
        );
      default:
        return Row(
          children: [
            Expanded(child: _render(controller.controller1, label1)),
            Container(width: 1, color: Colors.white24),
            Expanded(child: _render(controller.controller2, label2)),
          ],
        );
    }
  }
}
