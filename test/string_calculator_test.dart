import 'package:flutter_test/flutter_test.dart';
import 'package:tdd_string_calculator/string_calculator.dart';

void main() {
  group('StringCalculator - Feature 1: Empty String', () {
    test('returns 0 for empty string', () {
      final calculator = StringCalculator();
      expect(calculator.evaluate(''), 0);
    });
  });

  group('StringCalculator - Feature 2: Single Number', () {
    test('returns the number for single number input', () {
      final calculator = StringCalculator();
      expect(calculator.evaluate('1'), 1);
    });
  });

  group('StringCalculator - Feature 3: Two Numbers', () {
    test('returns sum of two comma-separated numbers', () {
      final calculator = StringCalculator();
      expect(calculator.evaluate('1,5'), 6);
    });
  });

  group('StringCalculator - Feature 4: Any Amount of Numbers', () {
    test('handles any amount of comma-separated numbers', () {
      final calculator = StringCalculator();
      expect(calculator.evaluate('1,2,3,4,5'), 15);
      expect(calculator.evaluate('10,20,30'), 60);
    });
  });

  group('StringCalculator - Feature 5: New Lines Between Numbers', () {
    test('handles new lines between numbers', () {
      final calculator = StringCalculator();
      expect(calculator.evaluate('1\n2,3'), 6);
      expect(calculator.evaluate('1\n2\n3'), 6);
    });
  });

  group('StringCalculator - Feature 6: Custom Delimiters', () {
    test('supports custom delimiter format', () {
      final calculator = StringCalculator();
      expect(calculator.evaluate('//;\n1;2'), 3);
      expect(calculator.evaluate('//|\n1|2|3'), 6);
      expect(calculator.evaluate('//-\n1-2-3'), 6);
    });
  });

  // Iit should take a custom delimiter and if its a star (*) it should multiply instead of addition
  // The method should recognise the * delimiter
  test("Support * delimiter", () {
    final calculator = StringCalculator();
    expect(calculator.evaluate("//*\n1*2"), 2);
  });

  group('StringCalculator - Feature 7: Negative Number Exception', () {
    test('throws exception for single negative number', () {
      final calculator = StringCalculator();
      expect(
        () => calculator.evaluate('-1'),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('negative numbers not allowed -1'),
        )),
      );
    });
  });

  group('StringCalculator - Feature 8: Multiple Negative Numbers', () {
    test('shows all negative numbers in exception message', () {
      final calculator = StringCalculator();
      expect(
        () => calculator.evaluate('-1,2,-3'),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('negative numbers not allowed -1, -3'),
        )),
      );
      expect(
        () => calculator.evaluate('1,-2,-3,-4'),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('negative numbers not allowed -2, -3, -4'),
        )),
      );
    });
  });

  group('StringCalculator - Ignore invalid number characters in the string',
      () {
    test('Only return sum of number characters', () {
      final calculator = StringCalculator();
      expect(calculator.evaluate('2,6,z'), 8);
    });
    test('Only return sum of number characters', () {
      final calculator = StringCalculator();
      expect(calculator.evaluate('2,' ',z'), 2);
    });
  });


}
