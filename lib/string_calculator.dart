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
    return parts.map(int.parse).reduce((a, b) => a + b);
  }
}
