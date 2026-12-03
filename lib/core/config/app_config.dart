/// Configuración pública de compilación; no colocar secretos aquí.
abstract final class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://factura.ia3x.com/apix',
  );
  static const captainEnrollment = String.fromEnvironment('CAPTAIN_ENROLLMENT');
}
