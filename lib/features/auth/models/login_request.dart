/// DTO de requisição de login.
/// Aceita 'identifier' (e-mail ou nickname de até 254 caracteres) e 'password' (mínimo 6 caracteres).
class LoginRequest {
  final String identifier;
  final String password;

  const LoginRequest({
    required this.identifier,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'identifier': identifier.trim(),
      'password': password,
    };
  }
}
