import 'package:flutter_test/flutter_test.dart';
import 'package:ilearn/models/video_class_info.dart';
import 'package:ilearn/widgets/double_video_player.dart';
import 'package:media_kit/media_kit.dart';

/// 用假的 [PlatformPlayer] 驱动 [Player]，让测试不依赖 libmpv 与实际解码。
class _FakePlatformPlayer extends PlatformPlayer {
  _FakePlatformPlayer() : super(configuration: const PlayerConfiguration());

  int playCount = 0;
  int pauseCount = 0;
  final List<Duration> seeks = [];
  final List<double> rates = [];

  bool _playing = false;
  bool _buffering = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  double _rate = 1.0;

  @override
  Future<void> open(Playable playable, {bool play = true}) async {
    _duration = const Duration(minutes: 10);
    _sync();
    durationController.add(_duration);
  }

  @override
  Future<void> play() async {
    playCount++;
    _playing = true;
    _sync();
    playingController.add(true);
  }

  @override
  Future<void> pause() async {
    pauseCount++;
    _playing = false;
    _sync();
    playingController.add(false);
  }

  @override
  Future<void> seek(Duration position) async {
    seeks.add(position);
    _position = position;
    _sync();
    positionController.add(position);
  }

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> setAudioTrack(AudioTrack track) async {}

  @override
  Future<void> setRate(double rate) async {
    rates.add(rate);
    _rate = rate;
    _sync();
    rateController.add(rate);
  }

  /// 模拟进入/结束缓冲：mpv 会通过 paused-for-cache 自行暂停，但 pause 属性不变。
  void setBuffering(bool value) {
    _buffering = value;
    _sync();
    bufferingController.add(value);
  }

  void complete() {
    _playing = false;
    _sync();
    completedController.add(true);
  }

  void _sync() {
    state = PlayerState(
      playing: _playing,
      buffering: _buffering,
      position: _position,
      duration: _duration,
      rate: _rate,
    );
  }
}

void main() {
  late _FakePlatformPlayer fake1;
  late _FakePlatformPlayer fake2;
  late DoubleVideoController controller;

  const videoList = [
    VideoItem(
      id: '1',
      videoCode: 'code-1',
      videoName: '教师机位',
      videoPath: 'file:///a.mp4',
      videoSize: 1,
    ),
    VideoItem(
      id: '2',
      videoCode: 'code-2',
      videoName: 'HDMI',
      videoPath: 'file:///b.mp4',
      videoSize: 1,
    ),
  ];

  setUp(() {
    fake1 = _FakePlatformPlayer();
    fake2 = _FakePlatformPlayer();
    controller = DoubleVideoController.withPlayers(
      videoList: videoList,
      player1: Player(platformPlayer: fake1),
      player2: Player(platformPlayer: fake2),
    );
  });

  tearDown(() => controller.dispose());

  test('缓冲同步暂停另一路时仍保持播放意图', () async {
    await controller.initialize();
    controller.play();
    await pumpEventQueue();
    expect(controller.state.value.isPlaying, isTrue);

    // 下游缓冲 → 控制器主动 pause 上游，上游的 playing 变 false。
    fake2.setBuffering(true);
    await pumpEventQueue();

    expect(fake1.state.playing, isFalse);
    expect(controller.state.value.isPlaying, isTrue);

    // 缓冲结束后两路一起恢复。
    fake2.setBuffering(false);
    await pumpEventQueue();

    expect(fake1.state.playing, isTrue);
    expect(fake2.state.playing, isTrue);
  });

  test('缓冲期间 togglePlayPause 执行暂停而不是重新播放', () async {
    await controller.initialize();
    controller.play();
    await pumpEventQueue();

    fake2.setBuffering(true);
    await pumpEventQueue();
    final playCountBefore = fake1.playCount;

    controller.togglePlayPause();
    await pumpEventQueue();

    expect(controller.state.value.isPlaying, isFalse);
    expect(fake1.playCount, playCountBefore);
    expect(fake1.state.playing, isFalse);
    expect(fake2.state.playing, isFalse);

    // 缓冲结束后保持暂停，不会被 _handleBuffering 重新拉起来。
    fake2.setBuffering(false);
    await pumpEventQueue();
    expect(fake1.state.playing, isFalse);
  });

  test('播放结束后回到未播放状态', () async {
    await controller.initialize();
    controller.play();
    await pumpEventQueue();
    expect(controller.state.value.isPlaying, isTrue);

    fake1.complete();
    await pumpEventQueue();

    expect(controller.state.value.isPlaying, isFalse);
    expect(fake1.state.playing, isFalse);
    expect(fake2.state.playing, isFalse);

    controller.togglePlayPause();
    await pumpEventQueue();
    expect(controller.state.value.isPlaying, isTrue);
  });

  test('设置倍速会同时应用到两路播放器并反映到状态', () async {
    await controller.initialize();

    controller.setRate(1.5);
    await pumpEventQueue();

    expect(fake1.rates, [1.5]);
    expect(fake2.rates, [1.5]);
    expect(controller.state.value.rate, 1.5);

    // 倍速不会因为 seek 等普通状态更新而丢失。
    controller.seekTo(const Duration(seconds: 5));
    expect(controller.state.value.rate, 1.5);

    // 非法倍速被忽略，不会传给播放器。
    controller.setRate(0);
    expect(controller.state.value.rate, 1.5);
    expect(fake1.rates, [1.5]);
    expect(fake2.rates, [1.5]);
  });
}
