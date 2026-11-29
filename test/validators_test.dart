import 'package:flutter_test/flutter_test.dart';
import 'package:konsulta_ko/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('rejects empty', () => expect(Validators.email(''), isNotNull));
    test(
      'rejects missing @',
      () => expect(Validators.email('juan.ph'), isNotNull),
    );
    test(
      'accepts a normal email',
      () => expect(Validators.email('juan@konsultako.ph'), isNull),
    );
  });

  group('Validators.phone', () {
    test('rejects empty', () => expect(Validators.phone(''), isNotNull));
    test(
      'rejects 10 digits',
      () => expect(Validators.phone('0917123456'), isNotNull),
    );
    test(
      'rejects not starting with 09',
      () => expect(Validators.phone('08171234567'), isNotNull),
    );
    test(
      'accepts 09XXXXXXXXX',
      () => expect(Validators.phone('09171234567'), isNull),
    );
  });

  group('Validators.age', () {
    test('rejects letters', () => expect(Validators.age('abc'), isNotNull));
    test('rejects above 120', () => expect(Validators.age('130'), isNotNull));
    test('accepts 34', () => expect(Validators.age('34'), isNull));
  });

  group('Validators.reason', () {
    test(
      'rejects short text',
      () => expect(Validators.reason('fever'), isNotNull),
    );
    test('accepts a full sentence', () {
      expect(Validators.reason('Fever and cough for three days'), isNull);
    });
  });

  group('Validators.newPassword', () {
    test(
      'rejects short',
      () => expect(Validators.newPassword('abc1'), isNotNull),
    );
    test(
      'rejects letters only',
      () => expect(Validators.newPassword('abcdefgh'), isNotNull),
    );
    test('accepts letters and numbers', () {
      expect(Validators.newPassword('Konsulta123'), isNull);
    });
  });

  group('Validators.fullName', () {
    test(
      'rejects numbers',
      () => expect(Validators.fullName('Juan 123'), isNotNull),
    );
    test(
      'accepts ñ and dots',
      () => expect(Validators.fullName('Ma. Niña Dela Cruz'), isNull),
    );
  });
}
