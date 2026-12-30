import 'package:flutter_test/flutter_test.dart';
import 'package:photography_business_frontend/core/utils/effective_date.dart';

void main() {
  group('inEffectOn', () {
    final prices = [DateTime(2026, 6, 1), DateTime(2026, 1, 1)];
    DateTime? on(DateTime day) => inEffectOn(prices, day, (d) => d);

    test('between two prices, the older one is in effect', () {
      expect(on(DateTime(2026, 3, 15)), DateTime(2026, 1, 1));
    });

    test('a price is in effect on its effective date itself', () {
      expect(on(DateTime(2026, 6, 1)), DateTime(2026, 6, 1));
    });

    test('the time of day of the effective date is ignored', () {
      expect(inEffectOn([DateTime(2026, 1, 1), DateTime(2026, 6, 1, 15)], DateTime(2026, 6, 1), (d) => d),
          DateTime(2026, 6, 1, 15));
    });

    test('before the first price, the first one is used', () {
      expect(on(DateTime(2025, 12, 31)), DateTime(2026, 1, 1));
    });

    test('no prices, nothing in effect', () {
      expect(inEffectOn(<DateTime>[], DateTime(2026), (d) => d), isNull);
    });
  });

  group('parisToday', () {
    test('winter time is UTC+1', () {
      expect(parisToday(DateTime.utc(2026, 1, 10, 23, 30)), DateTime(2026, 1, 11));
      expect(parisToday(DateTime.utc(2026, 1, 10, 22, 30)), DateTime(2026, 1, 10));
    });

    test('summer time is UTC+2, from the last Sunday of March to that of October', () {
      expect(parisToday(DateTime.utc(2026, 7, 10, 22, 30)), DateTime(2026, 7, 11));
      // 29 March 2026, 01:00 UTC is the switch.
      expect(parisToday(DateTime.utc(2026, 3, 29, 22, 30)), DateTime(2026, 3, 30));
      expect(parisToday(DateTime.utc(2026, 3, 28, 22, 30)), DateTime(2026, 3, 28));
      // 25 October 2026 is back on winter time by the evening.
      expect(parisToday(DateTime.utc(2026, 10, 25, 22, 30)), DateTime(2026, 10, 25));
    });
  });

  test('isoDay writes the date alone', () {
    expect(isoDay(DateTime(2026, 3, 5, 23, 59)), '2026-03-05');
  });
}
