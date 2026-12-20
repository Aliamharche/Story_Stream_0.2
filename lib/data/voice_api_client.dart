import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class VoiceApiConfiguration {
  const VoiceApiConfiguration({required this.baseUrl});

  factory VoiceApiConfiguration.fromEnvironment() {
    return const VoiceApiConfiguration(
      baseUrl: String.fromEnvironment('VOICE_API_BASE_URL'),
    );
  }

  final String baseUrl;

  Uri? get baseUri {
    final value = baseUrl.trim();
    if (value.isEmpty) return null;
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !uri.hasScheme ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        !{'http', 'https'}.contains(uri.scheme.toLowerCase()) ||
        uri.userInfo.isNotEmpty) {
      return null;
    }
    return uri;
  }
}

class VoiceApiException implements Exception {
  const VoiceApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class VoiceApiClient {
  VoiceApiClient({
    required this.configuration,
    http.Client? client,
    this.timeout = const Duration(seconds: 45),
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null;

  final VoiceApiConfiguration configuration;
  final http.Client _client;
  final bool _ownsClient;
  final Duration timeout;

  Future<Uint8List> synthesize({
    required String text,
    String voice = 'nova',
    String model = 'tts-1-hd',
    double speed = 1,
  }) async {
    final baseUri = configuration.baseUri;
    if (baseUri == null) {
      throw const VoiceApiException(
        'Voice API is not configured. Set VOICE_API_BASE_URL to the Python service URL.',
      );
    }
    final input = text.trim();
    if (input.isEmpty || input.length > 4096) {
      throw const VoiceApiException(
        'Narration text must be between 1 and 4096 characters.',
      );
    }

    final endpoint = baseUri.resolve('/api/v1/voice/text-to-speech');
    late final http.Response response;
    try {
      response = await _client
          .post(
            endpoint,
            headers: const {'content-type': 'application/json'},
            body: jsonEncode({
              'text': input,
              'voice': voice,
              'model': model,
              'speed': speed,
            }),
          )
          .timeout(timeout);
    } on http.ClientException {
      throw const VoiceApiException(
        'Could not reach the voice service. Check the URL and network connection.',
      );
    } on Exception catch (error) {
      if (error is VoiceApiException) rethrow;
      throw const VoiceApiException(
        'The voice request timed out or could not be completed.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw VoiceApiException(
        'Voice service returned HTTP ${response.statusCode}.',
      );
    }

    try {
      final body = jsonDecode(response.body);
      if (body is! Map<String, dynamic> || body['status'] != 'success') {
        throw const FormatException('Unexpected voice response.');
      }
      final audio = body['audio_base64'];
      if (audio is! String || audio.isEmpty) {
        throw const FormatException('Voice response has no audio.');
      }
      return base64Decode(audio);
    } on FormatException {
      throw const VoiceApiException(
        'Voice service returned an invalid audio response.',
      );
    }
  }

  void close() {
    if (_ownsClient) _client.close();
  }
}
