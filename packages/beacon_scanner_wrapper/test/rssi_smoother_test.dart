import 'package:beacon_scanner_wrapper/beacon_scanner_wrapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RssiSmoother', () {
    test('averages readings within the window', () {
      final smoother = RssiSmoother(windowSize: 3);
      expect(smoother.add('a', -60), -60);
      expect(smoother.add('a', -70), -65);
      expect(smoother.add('a', -80), -70);
    });

    test('drops the oldest reading when the window is full', () {
      final smoother = RssiSmoother(windowSize: 3);
      smoother
        ..add('a', -60)
        ..add('a', -70)
        ..add('a', -80);
      // -60 falls out: (-70 + -80 + -90) / 3
      expect(smoother.add('a', -90), -80);
    });

    test('smooths a sudden spike', () {
      final smoother = RssiSmoother(windowSize: 5);
      for (final r in [-70, -70, -70, -70]) {
        smoother.add('a', r);
      }
      // One spike to -40 only moves the average to -64, not -40.
      expect(smoother.add('a', -40), -64);
    });

    test('keeps separate windows per beacon', () {
      final smoother = RssiSmoother(windowSize: 3);
      smoother.add('a', -60);
      expect(smoother.add('b', -90), -90);
      expect(smoother.add('a', -70), -65);
    });

    test('ignores zero readings', () {
      final smoother = RssiSmoother(windowSize: 3);
      expect(smoother.add('a', 0), isNull);
      smoother.add('a', -60);
      expect(smoother.add('a', 0), -60);
    });

    test('reset clears history', () {
      final smoother = RssiSmoother(windowSize: 3)..add('a', -60);
      smoother.reset('a');
      expect(smoother.add('a', -80), -80);
    });
  });
}
