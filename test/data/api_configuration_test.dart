import 'package:flutter_test/flutter_test.dart';
import 'package:story_stream/data/api_configuration.dart';

void main() {
  group('ApiConfiguration', () {
    test('reports when no backend URL is configured', () {
      const config = ApiConfiguration(baseUrl: '');

      expect(config.baseUri, isNull);
      expect(config.readinessMessage, contains('local preview content'));
    });

    test(
      'accepts a safe absolute HTTP API base URL but notes missing contract',
      () {
        const config = ApiConfiguration(baseUrl: 'https://api.example.test/v1');

        expect(config.hasValidBaseUrl, isTrue);
        expect(config.readinessMessage, contains('endpoint contract'));
      },
    );

    test('rejects credentials embedded in a URL', () {
      const config = ApiConfiguration(
        baseUrl: 'https://user:password@api.example.test',
      );

      expect(config.hasValidBaseUrl, isFalse);
      expect(config.readinessMessage, contains('invalid'));
    });

    test('rejects unsupported schemes', () {
      const config = ApiConfiguration(baseUrl: 'file:///tmp/api');

      expect(config.hasValidBaseUrl, isFalse);
    });
  });
}
