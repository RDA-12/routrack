import 'package:flutter_test/flutter_test.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/core/core.dart';

import '../../helper.dart';

void main() {
  Future<void> pumpWidget(
    WidgetTester tester, {
    String? title,
    AppException? exception,
  }) {
    return tester.pumpWidgetForTest(
      (context) => AppExceptionBox(
        title: title,
        exception: exception ?? AppException.test(),
      ),
    );
  }

  group('getUserMessage', () {
    test('returns correct String for UnexpectedException', () {
      final exception = UnexpectedException(exception: Exception());

      expect(
        exception.getUserMessage(),
        'There is unexpected failure happened. '
        'We will take a look into that shortly. '
        'Please, try again later',
      );
    });
    test('returns correct String for NotFoundException', () {
      for (final entity in Entity.values) {
        final expected = 'Data for $entity is not found';

        final actual = NotFoundException(
          entity: entity,
          id: 'id',
        ).getUserMessage();

        expect(actual, expected);
      }
    });

    test('returns correct String for InvalidRequestException', () {
      const exception = InvalidRequestException(message: 'reason');

      expect(
        exception.getUserMessage(),
        'This request is invalid and cannot be processed',
      );
    });
  });

  group('AppExceptionBox', () {
    group('Render', () {
      testWidgets('shows title when provided', (tester) async {
        await pumpWidget(tester, title: 'title');

        final finder = find.text('title');

        expect(finder, findsOneWidget);
      });

      testWidgets('shows correct message based on exception', (tester) async {
        await pumpWidget(
          tester,
          exception: UnexpectedException(exception: Exception()),
        );

        final finder = find.text(
          'There is unexpected failure happened. '
          'We will take a look into that shortly. '
          'Please, try again later',
        );

        expect(finder, findsOneWidget);
      });
    });
  });
}
