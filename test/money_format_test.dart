import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/ui/money_format.dart';

void main() {
  test('TND formatting always renders three millime digits', () {
    expect(formatTnd(0), '0.000 TND');
    expect(formatTnd(1234567), '1,234.567 TND');
    expect(formatTnd(-25), '-0.025 TND');
  });

  test('TND input parses exactly to integer millimes', () {
    expect(parseTndMillimes('12'), 12000);
    expect(parseTndMillimes('12.3'), 12300);
    expect(parseTndMillimes('12,345'), 12345);
    expect(parseTndMillimes('12.3456'), isNull);
    expect(parseTndMillimes('1.2.3'), isNull);
  });
}
