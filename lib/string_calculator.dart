class NegativeNumberException implements Exception {
  final String message;

  NegativeNumberException(this.message);

  @override
  String toString() => 'NegativeNumberException: $message';
}

class StringCalculator {
  int add(String numbers) {
    if (numbers.isEmpty) {
      return 0;
    }

    String delimiter = ',';
    String numbersStr = numbers;

    if (numbers.startsWith('//')) {
      final newlineIndex = numbers.indexOf('\n');
      delimiter = numbers.substring(2, newlineIndex);
      numbersStr = numbers.substring(newlineIndex + 1);
    }

    final normalized = numbersStr.replaceAll('\n', delimiter);
    final parts = normalized.split(delimiter);

    final nums = parts.map((part) => int.tryParse(part) ?? 0).toList();
    final negatives = nums.where((n) => n < 0).toList();

    if (negatives.isNotEmpty) {
      throw NegativeNumberException(
          'negative numbers not allowed ${negatives.join(', ')}');
    }

    switch (delimiter) {
      case "*":
        return nums.reduce((a, b) => a * b);
      default:
        return nums.reduce((a, b) => a + b);
    }
  }
}
