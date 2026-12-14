class ApiConfiguration {
  const ApiConfiguration({required this.baseUrl});

  factory ApiConfiguration.fromEnvironment() {
    return const ApiConfiguration(
      baseUrl: String.fromEnvironment('API_BASE_URL'),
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

  bool get hasValidBaseUrl => baseUri != null;

  String get readinessMessage {
    if (baseUrl.trim().isEmpty) {
      return 'No API URL is configured. This app is showing local preview content.';
    }
    if (!hasValidBaseUrl) {
      return 'The configured API URL is invalid. No network request was made.';
    }
    return 'API URL is configured, but StoryStream has not published an endpoint contract yet.';
  }
}
