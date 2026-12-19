import 'package:flutter_test/flutter_test.dart';
import 'package:ramu_mobile/features/menu/table_qr_parser.dart';

void main() {
  group('extractTableQrToken', () {
    test('returns trimmed raw token', () {
      expect(extractTableQrToken('  jkt-scbd-t01  '), 'jkt-scbd-t01');
    });

    test('returns null for null, empty, or whitespace values', () {
      expect(extractTableQrToken(null), isNull);
      expect(extractTableQrToken(''), isNull);
      expect(extractTableQrToken('   \n\t  '), isNull);
    });

    test('extracts token from query parameters', () {
      expect(
        extractTableQrToken('https://ramu.cafe/qr?token=jkt-scbd-t01'),
        'jkt-scbd-t01',
      );
      expect(
        extractTableQrToken('https://ramu.cafe/order?qrToken=jkt-scbd-t02'),
        'jkt-scbd-t02',
      );
      expect(
        extractTableQrToken('https://ramu.cafe/order?qr=jkt-scbd-t03'),
        'jkt-scbd-t03',
      );
      expect(
        extractTableQrToken('https://ramu.cafe/order?tableQr=jkt-scbd-t04'),
        'jkt-scbd-t04',
      );
    });

    test('extracts token from path URL and deep link', () {
      expect(
        extractTableQrToken('https://ramu.cafe/table/jkt-scbd-t01/'),
        'jkt-scbd-t01',
      );
      expect(
        extractTableQrToken('ramu://table/jkt-scbd-t02'),
        'jkt-scbd-t02',
      );
      expect(
        extractTableQrToken(
          'https://api.ramu.cafe/api/v1/public/tables/qr/jkt-scbd-t03',
        ),
        'jkt-scbd-t03',
      );
    });
  });
}
