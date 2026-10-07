/// Environment configuration with --dart-define overrides and safe fallback defaults.
class Env {
  Env._();

  /// Base domain for the backend services
  static const String domain = String.fromEnvironment(
    'DOMAIN',
    defaultValue: 'https://projectchat.abraca-dabra.com',
  );

  /// Active Base URL for the REST API
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://projectchat.abraca-dabra.com/api/v1',
  );

  /// Pusher App Key for real-time messaging
  static const String pusherKey = String.fromEnvironment(
    'PUSHER_KEY',
    defaultValue: '22e9a6a1304b812f5a5d',
  );

  /// Pusher Cluster
  static const String pusherCluster = String.fromEnvironment(
    'PUSHER_CLUSTER',
    defaultValue: 'ap2',
  );
}
