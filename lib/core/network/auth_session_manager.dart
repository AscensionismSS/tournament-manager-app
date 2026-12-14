import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../features/auth/models/login_response.dart';
import '../storage/token_storage.dart';
import 'api_endpoints.dart';
import 'signalr_service.dart';
import 'tournament_events_service.dart';

/// Gerenciador centralizado de ciclo de vida de sessão JWT + Refresh Token.
///
/// Garante **Single-Flight Lock** (`Completer`) para que múltiplas requisições
/// concorrentes que recebam `401` ou detectem expiração iminente disparem
/// **no máximo 1** chamada a `POST /api/v1/auth/refresh`, evitando que a
/// detecção de reuso do backend revogue as sessões do usuário.
class AuthSessionManager {
  AuthSessionManager._();

  static final AuthSessionManager instance = AuthSessionManager._();

  static const Duration _refreshTimeout = Duration(seconds: 15);
  static const Duration _logoutTimeout = Duration(seconds: 5);

  http.Client _client = http.Client();
  Completer<String?>? _inFlightRefresh;
  String? _lastUnauthorizedDetail;

  /// Última mensagem de erro retornada pelo endpoint `/auth/refresh` (ex: sessão revogada).
  String? get lastUnauthorizedDetail => _lastUnauthorizedDetail;

  @visibleForTesting
  void setHttpClientForTest(http.Client client) {
    _client = client;
  }

  @visibleForTesting
  void resetForTest() {
    _client = http.Client();
    _inFlightRefresh = null;
    _lastUnauthorizedDetail = null;
  }

  /// Verifica se há uma sessão válida (Access Token ativo ou Refresh Token renovável).
  Future<bool> hasValidSession() async {
    final token = await ensureValidAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// Retorna um Access Token válido para uso imediato.
  /// Se o token atual estiver expirado ou a menos de 90s de expirar,
  /// tenta renová-lo via `/api/v1/auth/refresh` usando single-flight lock.
  Future<String?> ensureValidAccessToken({bool forceRefresh = false}) async {
    final currentToken = await TokenStorage.getToken();

    if (!forceRefresh &&
        currentToken != null &&
        currentToken.isNotEmpty &&
        !await TokenStorage.isAccessTokenExpiringSoon()) {
      return currentToken;
    }

    final refreshToken = await TokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      if (currentToken != null &&
          currentToken.isNotEmpty &&
          !await TokenStorage.isAccessTokenExpiringSoon(
            buffer: Duration.zero,
          )) {
        return currentToken;
      }
      return null;
    }

    return refreshSession(
      failedAccessToken: forceRefresh ? currentToken : null,
    );
  }

  /// Executa a rotação do Refresh Token com lock Single-Flight (`Completer`).
  ///
  /// Se [failedAccessToken] for informado e outra requisição concorrente já tiver
  /// rotacionado o token para um valor diferente e válido, retorna o novo token
  /// imediatamente sem disparar outra chamada `/auth/refresh`.
  Future<String?> refreshSession({String? failedAccessToken}) async {
    final existing = _inFlightRefresh;
    if (existing != null) {
      return existing.future;
    }

    final completer = Completer<String?>();
    _inFlightRefresh = completer;

    try {
      final result = await _performRefresh(failedAccessToken: failedAccessToken);
      if (!completer.isCompleted) {
        completer.complete(result);
      }
      return result;
    } catch (_) {
      if (!completer.isCompleted) {
        completer.complete(null);
      }
      return null;
    } finally {
      if (identical(_inFlightRefresh, completer)) {
        _inFlightRefresh = null;
      }
    }
  }

  Future<String?> _performRefresh({String? failedAccessToken}) async {
    _lastUnauthorizedDetail = null;

    // Se outra requisição acabou de concluir a rotação antes de entrarmos no lock,
    // reaproveita o novo token sem reutilizar o refreshToken antigo.
    if (failedAccessToken != null && failedAccessToken.isNotEmpty) {
      final latestToken = await TokenStorage.getToken();
      if (latestToken != null &&
          latestToken.isNotEmpty &&
          latestToken != failedAccessToken &&
          !await TokenStorage.isAccessTokenExpiringSoon(
            buffer: const Duration(seconds: 30),
          )) {
        return latestToken;
      }
    }

    final refreshToken = await TokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      return null;
    }

    try {
      final response = await _client
          .post(
            Uri.parse(ApiEndpoints.authRefresh),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'refreshToken': refreshToken}),
          )
          .timeout(_refreshTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = response.body.isNotEmpty
            ? jsonDecode(response.body)
            : <String, dynamic>{};
        if (decoded is Map<String, dynamic>) {
          final session = LoginResponse.fromJson(decoded);
          if (session.token.isNotEmpty) {
            await TokenStorage.saveSession(session);
            return session.token;
          }
        }
        return null;
      }

      if (response.statusCode == 401 || response.statusCode == 403) {
        _lastUnauthorizedDetail = _extractDetail(response.body);
        await clearLocalSession();
        return null;
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  /// Encerra a sessão no servidor (`POST /api/v1/auth/logout` ou `/auth/logout-all`)
  /// e limpa imediatamente streams SSE, SignalR e storage local.
  Future<void> logout({bool allDevices = false}) async {
    final token = await TokenStorage.getToken();
    final refreshToken = await TokenStorage.getRefreshToken();

    if (token != null && token.isNotEmpty) {
      try {
        final url = allDevices
            ? ApiEndpoints.authLogoutAll
            : ApiEndpoints.authLogout;
        final body = (!allDevices &&
                refreshToken != null &&
                refreshToken.isNotEmpty)
            ? jsonEncode({'refreshToken': refreshToken})
            : null;

        await _client
            .post(
              Uri.parse(url),
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
                'Authorization': 'Bearer $token',
              },
              body: body,
            )
            .timeout(_logoutTimeout);
      } catch (_) {
        // Best-effort: mesmo se a rede falhar, o logout local deve prosseguir.
      }
    }

    await clearLocalSession();
  }

  /// Encerra streams em tempo real e limpa todas as credenciais locais.
  Future<void> clearLocalSession() async {
    TournamentEventsService.instance.stopGlobalStream();
    TournamentEventsService.instance.clearAll();
    await SignalRService.instance.stop();
    await TokenStorage.clear();
  }

  String? _extractDetail(String rawBody) {
    if (rawBody.isEmpty) return null;
    try {
      final decoded = jsonDecode(rawBody);
      if (decoded is Map<String, dynamic>) {
        final detail =
            decoded['detail'] ?? decoded['message'] ?? decoded['error'];
        if (detail is String && detail.trim().isNotEmpty) {
          return detail.trim();
        }
      }
    } catch (_) {}
    return null;
  }
}
