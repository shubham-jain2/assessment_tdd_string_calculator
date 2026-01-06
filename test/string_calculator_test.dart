import 'package:flutter_test/flutter_test.dart';
import 'package:tdd_string_calculator/string_calculator.dart';

void main() {
  group('StringCalculator - Feature 1: Empty String', () {
    test('returns 0 for empty string', () {
      final calculator = StringCalculator();
      expect(calculator.add(''), 0);
    });
  });

  group('StringCalculator - Feature 2: Single Number', () {
    test('returns the number for single number input', () {
      final calculator = StringCalculator();
      expect(calculator.add('1'), 1);
    });
  });
}
