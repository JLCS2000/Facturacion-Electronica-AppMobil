/// Datos del usuario que muestra el perfil.
///
/// Los nombres del JSON (`foto_url`, `usuario`) están pendientes de confirmar
/// contra Swagger y una respuesta real; por eso el análisis es tolerante y
/// nunca inventa una foto cuando el servidor no la informa.
class UserProfile {
  const UserProfile({
    this.name,
    this.surname,
    this.email,
    this.enrollment,
    this.photoUrl,
  });

  final String? name;
  final String? surname;
  final String? email;
  final String? enrollment;
  final String? photoUrl;

  String get displayName {
    final full = [name, surname].whereType<String>().join(' ').trim();
    return full.isEmpty ? (email ?? 'Usuario') : full;
  }

  String get initials {
    final letters = [name, surname]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .map((part) => part.substring(0, 1).toUpperCase())
        .join();
    if (letters.isNotEmpty) return letters;
    final mail = email?.trim() ?? '';
    return mail.isEmpty ? '?' : mail.substring(0, 1).toUpperCase();
  }

  UserProfile copyWith({String? photoUrl}) => UserProfile(
    name: name,
    surname: surname,
    email: email,
    enrollment: enrollment,
    photoUrl: photoUrl ?? this.photoUrl,
  );

  /// Interpreta la respuesta de la API; devuelve `null` si no hay datos útiles.
  static UserProfile? fromResponse(Map<String, dynamic> json) {
    final nested = json['usuario'];
    final source = nested is Map<String, dynamic> ? nested : json;
    String? text(List<String> keys) {
      for (final key in keys) {
        final value = source[key];
        if (value is String && value.trim().isNotEmpty) return value.trim();
      }
      return null;
    }

    final profile = UserProfile(
      name: text(['nombre']),
      surname: text(['apellido']),
      email: text(['correo']),
      enrollment: text(['matricula']),
      photoUrl: text(['foto_url', 'fotoUrl', 'foto']),
    );
    final hasData =
        profile.name != null ||
        profile.email != null ||
        profile.photoUrl != null;
    return hasData ? profile : null;
  }
}
