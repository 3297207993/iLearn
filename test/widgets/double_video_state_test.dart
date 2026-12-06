import 'package:flutter_test/flutter_test.dart';
import 'package:ilearn/widgets/double_video_player.dart';

void main() {
  group('DoubleVideoState', () {
    test('默认值', () {
      const state = DoubleVideoState();

      expect(state.isPlaying, isFalse);
      expect(state.isSeeking, isFalse);
      expect(state.buffering, isFalse);
      expect(state.position, Duration.zero);
      expect(state.duration, Duration.zero);
      expect(state.rate, 1.0);
    });

    test('copyWith 只覆盖指定字段', () {
      const original = DoubleVideoState(
        isPlaying: true,
        position: Duration(seconds: 10),
        duration: Duration(minutes: 5),
        rate: 1.5,
      );

      final updated = original.copyWith(
        position: const Duration(seconds: 30),
        buffering: true,
      );

      expect(updated.isPlaying, isTrue);
      expect(updated.position, const Duration(seconds: 30));
      expect(updated.duration, const Duration(minutes: 5));
      expect(updated.buffering, isTrue);
      expect(updated.isSeeking, isFalse);
      expect(updated.rate, 1.5);
    });

    test('copyWith 不传参数时保持不变', () {
      const original = DoubleVideoState(
        isPlaying: true,
        isSeeking: true,
        buffering: true,
        position: Duration(seconds: 5),
        duration: Duration(seconds: 60),
      );

      final copy = original.copyWith();

      expect(copy.isPlaying, isTrue);
      expect(copy.isSeeking, isTrue);
      expect(copy.buffering, isTrue);
      expect(copy.position, const Duration(seconds: 5));
      expect(copy.duration, const Duration(seconds: 60));
    });
  });
}
