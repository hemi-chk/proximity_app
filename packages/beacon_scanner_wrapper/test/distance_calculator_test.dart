import 'package:beacon_scanner_wrapper/beacon_scanner_wrapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = DistanceCalculator();

  group('DistanceCalculator', () {
    test('returns about 1 m when RSSI equals TX power', () {
      expect(calculator.calculate(rssi: -59, txPower: -59), closeTo(1.01, 0.01));
    });

    test('returns less than 1 m when signal is stronger than reference', () {
      expect(calculator.calculate(rssi: -50, txPower: -59), closeTo(0.19, 0.01));
    });

    test('returns about 3.5 m at -70 dBm with -59 TX power', () {
      expect(calculator.calculate(rssi: -70, txPower: -59), closeTo(3.47, 0.05));
    });

    test('distance grows as the signal weakens', () {
      final near = calculator.calculate(rssi: -65, txPower: -59);
      final far = calculator.calculate(rssi: -80, txPower: -59);
      expect(far, greaterThan(near));
    });

    test('returns -1 for unusable readings', () {
      expect(calculator.calculate(rssi: 0, txPower: -59), -1);
      expect(calculator.calculate(rssi: -60, txPower: 0), -1);
    });
  });
}
