import 'package:flutter_test/flutter_test.dart';
import 'package:date_resolver/zone3/plan_display_format.dart';

int _sec(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;

void main() {
  group('Phase A preview display formatting (display only)', () {
    test('big number = final position, plain #n (owner 2026-12-15)', () {
      expect(formatFinalNumber(0), '#1');
      expect(formatFinalNumber(9), '#10');
      expect(formatFinalNumber(999), '#1000');
    });

    test('readable date keeps seconds, 12-hour clock, local time', () {
      // Abbreviated months (owner spec 2026-12-14): one line beside the
      // fixed 130dp label column, e.g. `Dec 14, 2026 · 07:40:02 AM`.
      expect(
        formatReadableDate(_sec(DateTime(2026, 12, 14, 7, 40, 3))),
        'Dec 14, 2026 · 07:40:03 AM',
      );
      expect(
        formatReadableDate(_sec(DateTime(2026, 1, 2, 0, 0, 5))),
        'Jan 2, 2026 · 12:00:05 AM',
      );
      expect(
        formatReadableDate(_sec(DateTime(2026, 6, 9, 12, 30, 59))),
        'Jun 9, 2026 · 12:30:59 PM',
      );
      expect(
        formatReadableDate(_sec(DateTime(2026, 6, 9, 23, 59, 59))),
        'Jun 9, 2026 · 11:59:59 PM',
      );
      expect(formatReadableDate(0), 'Unknown');
    });

    test('middle truncation keeps head, tail, and extension', () {
      expect(middleTruncateFilename('a.png'), 'a.png');
      expect(
        middleTruncateFilename('c0c60eba1234567890360937.jpg'),
        'c0c60eba...360937.jpg',
      );
    });

    test('adjustment pill text', () {
      expect(formatAdjustment(1), '+1s');
      expect(formatAdjustment(7), '+7s');
      expect(formatAdjustment(-2), '-2s');
      expect(formatAdjustment(180), '+3m');
      expect(formatAdjustment(125), '+2m 5s');
    });
  });
}
