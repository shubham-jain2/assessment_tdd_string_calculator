import 'package:flutter_test/flutter_test.dart';
import 'package:tdd_string_calculator/core/errors/failures.dart';
import 'package:tdd_string_calculator/core/utils/result.dart';

void main() {
  group('Result', () {
    group('Success', () {
      test('should create Success with data', () {
        const result = Success<String>('test data');

        expect(result.data, equals('test data'));
        expect(result.isSuccess, isTrue);
        expect(result.isError, isFalse);
      });

      test('dataOrNull should return data for Success', () {
        const result = Success<int>(42);

        expect(result.dataOrNull, equals(42));
      });

      test('failureOrNull should return null for Success', () {
        const result = Success<int>(42);

        expect(result.failureOrNull, isNull);
      });

      test('fold should call onSuccess for Success', () {
        const result = Success<int>(42);

        final folded = result.fold(
          (failure) => 'error',
          (data) => 'success: $data',
        );

        expect(folded, equals('success: 42'));
      });
    });

    group('Error', () {
      test('should create Error with failure', () {
        const failure = ServerFailure('Server error');
        const result = Error<String>(failure);

        expect(result.failure, equals(failure));
        expect(result.isSuccess, isFalse);
        expect(result.isError, isTrue);
      });

      test('dataOrNull should return null for Error', () {
        const result = Error<int>(ServerFailure('error'));

        expect(result.dataOrNull, isNull);
      });

      test('failureOrNull should return failure for Error', () {
        const failure = ServerFailure('error');
        const result = Error<int>(failure);

        expect(result.failureOrNull, equals(failure));
      });

      test('fold should call onError for Error', () {
        const result = Error<int>(ServerFailure('error'));

        final folded = result.fold(
          (failure) => 'error: ${failure.message}',
          (data) => 'success',
        );

        expect(folded, equals('error: error'));
      });
    });

    group('Type checking', () {
      test('should work with different types', () {
        const intSuccess = Success<int>(42);
        const stringSuccess = Success<String>('hello');
        const listSuccess = Success<List<int>>([1, 2, 3]);

        expect(intSuccess.dataOrNull, equals(42));
        expect(stringSuccess.dataOrNull, equals('hello'));
        expect(listSuccess.dataOrNull, equals([1, 2, 3]));
      });

      test('should handle nullable types', () {
        const nullSuccess = Success<String?>(null);

        expect(nullSuccess.isSuccess, isTrue);
        expect(nullSuccess.dataOrNull, isNull);
      });
    });
  });

  group('Failures', () {
    test('ServerFailure should have correct message', () {
      const failure = ServerFailure('Server is down');
      expect(failure.message, equals('Server is down'));
    });

    test('CacheFailure should have correct message', () {
      const failure = CacheFailure('Cache error');
      expect(failure.message, equals('Cache error'));
    });

    test('NetworkFailure should have correct message', () {
      const failure = NetworkFailure('No connection');
      expect(failure.message, equals('No connection'));
    });

    test('Failures should use default messages', () {
      const serverFailure = ServerFailure();
      const cacheFailure = CacheFailure();
      const networkFailure = NetworkFailure();

      expect(serverFailure.message, equals('Server error occurred'));
      expect(cacheFailure.message, equals('Cache error occurred'));
      expect(networkFailure.message, equals('No internet connection'));
    });

    test('Failures should compare using equatable', () {
      const failure1 = ServerFailure('error');
      const failure2 = ServerFailure('error');
      const failure3 = ServerFailure('different');

      expect(failure1, equals(failure2));
      expect(failure1, isNot(equals(failure3)));
    });
  });
}
