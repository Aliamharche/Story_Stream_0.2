import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:story_stream/data/voice_api_client.dart';

void main() {
  test('posts documented TTS request and decodes returned audio', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/v1/voice/text-to-speech');
      expect(request.method, 'POST');
      expect(jsonDecode(request.body), {
        'text': 'A story begins.',
        'voice': 'nova',
        'model': 'tts-1-hd',
        'speed': 1.0,
      });
      return http.Response(
        jsonEncode({
          'status': 'success',
          'audio_base64': base64Encode([1, 2]),
        }),
        200,
      );
    });
    final api = VoiceApiClient(
      configuration: const VoiceApiConfiguration(
        baseUrl: 'https://voice.example',
      ),
      client: client,
    );
    expect(await api.synthesize(text: ' A story begins. '), [1, 2]);
  });

  test(
    'refuses missing configuration and invalid inputs without a request',
    () async {
      final api = VoiceApiClient(
        configuration: const VoiceApiConfiguration(baseUrl: ''),
        client: MockClient((_) async => http.Response('', 200)),
      );
      await expectLater(
        api.synthesize(text: 'hello'),
        throwsA(isA<VoiceApiException>()),
      );
      await expectLater(
        VoiceApiClient(
          configuration: const VoiceApiConfiguration(
            baseUrl: 'https://voice.example',
          ),
          client: MockClient((_) async => http.Response('', 200)),
        ).synthesize(text: List.filled(4097, 'x').join()),
        throwsA(isA<VoiceApiException>()),
      );
    },
  );
}
