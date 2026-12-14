import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:tournament_creator_front/core/network/api_client.dart';
import 'package:tournament_creator_front/core/network/api_endpoints.dart';
import 'package:tournament_creator_front/core/network/auth_session_manager.dart';
import 'package:tournament_creator_front/core/storage/token_storage.dart';
import 'package:tournament_creator_front/features/auth/models/login_response.dart';

class _FakeHttpClient extends http.BaseClient {
  final Future<http.Response> Function(http.Request request, int callCount)
      onRequest;
  int callCount = 0;
  final List<http.Request> capturedRequests = [];

  _FakeHttpClient(this.onRequest);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    callCount++;
    final req = request as http.Request;
    capturedRequests.add(req);
    final res = await onRequest(req, callCount);
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(res.body)),
      res.statusCode,
      headers: res.headers,
      request: req,
    );
  }
}

LoginResponse _buildSession({
  required String token,
  required DateTime expiresAtUtc,
  String? refreshToken = 'rt-1',
  DateTime? refreshTokenExpiresAtUtc,
}) {
  return LoginResponse(
    userId: 'user-1',
    email: 'player@tsurus.gg',
    displayName: 'TsuruPlayer',
    role: 'Player',
    token: token,
    expiresAtUtc: expiresAtUtc,
    refreshToken: refreshToken,
    refreshTokenExpiresAtUtc: refreshTokenExpiresAtUtc ??
        DateTime.now().toUtc().add(const Duration(days: 30)),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    AuthSessionManager.instance.resetForTest();
    ApiClient.resetHttpClientForTest();
    TokenStorage.seedSessionForTest(null);
  });

  group('SYNC-20261208-06 — DTOs & Endpoints', () {
    test('LoginResponse parses, copies and serializes refreshToken fields', () {
      final json = {
        'token': 'jwt-access-1',
        'expiresAtUtc': '2026-12-08T12:15:00Z',
        'refreshToken': 'opaque-refresh-1',
        'refreshTokenExpiresAtUtc': '2027-01-07T12:00:00Z',
        'user': {
          'userId': 'u-123',
          'email': 'a@b.com',
          'displayName': 'PlayerOne',
          'role': 'Player',
          'roles': ['Carry'],
        },
      };

      final dto = LoginResponse.fromJson(json);
      expect(dto.token, 'jwt-access-1');
      expect(dto.refreshToken, 'opaque-refresh-1');
      expect(dto.refreshTokenExpiresAtUtc, isNotNull);
      expect(dto.refreshTokenExpiresAtUtc!.isUtc, isTrue);

      final copied = dto.copyWith(refreshToken: 'opaque-refresh-2');
      expect(copied.refreshToken, 'opaque-refresh-2');
      expect(copied.toJson()['refreshToken'], 'opaque-refresh-2');
    });

    test('ApiEndpoints exposes authRefresh, authLogout and authLogoutAll', () {
      expect(ApiEndpoints.authRefresh, endsWith('/auth/refresh'));
      expect(ApiEndpoints.authLogout, endsWith('/auth/logout'));
      expect(ApiEndpoints.authLogoutAll, endsWith('/auth/logout-all'));
    });
  });

  group('SYNC-20261208-06 — AuthSessionManager Single-Flight & Logout', () {
    test('ensureValidAccessToken returns active token without network call',
        () async {
      TokenStorage.seedSessionForTest(
        _buildSession(
          token: 'jwt-valid',
          expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 10)),
        ),
      );

      final client = _FakeHttpClient((_, __) async {
        fail('Should not call /auth/refresh when access token is still valid');
      });
      AuthSessionManager.instance.setHttpClientForTest(client);

      final token = await AuthSessionManager.instance.ensureValidAccessToken();
      expect(token, 'jwt-valid');
      expect(client.callCount, 0);
    });

    test(
        'concurrent refreshSession calls execute only 1 POST /auth/refresh (single-flight)',
        () async {
      TokenStorage.seedSessionForTest(
        _buildSession(
          token: 'jwt-old',
          expiresAtUtc:
              DateTime.now().toUtc().subtract(const Duration(minutes: 1)),
          refreshToken: 'rt-initial',
        ),
      );

      final gate = Completer<void>();
      final client = _FakeHttpClient((req, count) async {
        expect(req.url.toString(), ApiEndpoints.authRefresh);
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        expect(body['refreshToken'], 'rt-initial');
        await gate.future;

        return http.Response(
          jsonEncode({
            'token': 'jwt-rotated',
            'expiresAtUtc': DateTime.now()
                .toUtc()
                .add(const Duration(minutes: 15))
                .toIso8601String(),
            'refreshToken': 'rt-rotated',
            'refreshTokenExpiresAtUtc': DateTime.now()
                .toUtc()
                .add(const Duration(days: 30))
                .toIso8601String(),
            'user': {
              'userId': 'user-1',
              'email': 'player@tsurus.gg',
              'displayName': 'TsuruPlayer',
              'role': 'Player',
            },
          }),
          200,
        );
      });
      AuthSessionManager.instance.setHttpClientForTest(client);

      final futures = List.generate(
        5,
        (_) => AuthSessionManager.instance.refreshSession(
          failedAccessToken: 'jwt-old',
        ),
      );

      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(client.callCount, 1);
      gate.complete();

      final results = await Future.wait(futures);
      expect(results, everyElement('jwt-rotated'));
      expect(client.callCount, 1);
      expect(await TokenStorage.getToken(), 'jwt-rotated');
      expect(await TokenStorage.getRefreshToken(), 'rt-rotated');
    });

    test(
        'staggered refreshSession with stale failedAccessToken reuses already rotated token',
        () async {
      TokenStorage.seedSessionForTest(
        _buildSession(
          token: 'jwt-already-rotated',
          expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 14)),
          refreshToken: 'rt-2',
        ),
      );

      final client = _FakeHttpClient((_, __) async {
        fail('Should not fire a duplicate /auth/refresh for an already rotated token');
      });
      AuthSessionManager.instance.setHttpClientForTest(client);

      final token = await AuthSessionManager.instance.refreshSession(
        failedAccessToken: 'jwt-old',
      );
      expect(token, 'jwt-already-rotated');
      expect(client.callCount, 0);
    });

    test('refreshSession clears local session when /auth/refresh returns 401',
        () async {
      TokenStorage.seedSessionForTest(
        _buildSession(
          token: 'jwt-old',
          expiresAtUtc:
              DateTime.now().toUtc().subtract(const Duration(minutes: 1)),
          refreshToken: 'rt-revoked',
        ),
      );

      final client = _FakeHttpClient((_, __) async {
        return http.Response(
          jsonEncode({'detail': 'Refresh token inválido ou expirado.'}),
          401,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      });
      AuthSessionManager.instance.setHttpClientForTest(client);

      final token = await AuthSessionManager.instance.refreshSession();
      expect(token, isNull);
      expect(await TokenStorage.getToken(), isNull);
      expect(await TokenStorage.getRefreshToken(), isNull);
      expect(
        AuthSessionManager.instance.lastUnauthorizedDetail,
        'Refresh token inválido ou expirado.',
      );
    });

    test('logout sends refreshToken to /auth/logout and clears local session',
        () async {
      TokenStorage.seedSessionForTest(
        _buildSession(
          token: 'jwt-active',
          expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 10)),
          refreshToken: 'rt-active',
        ),
      );

      final client = _FakeHttpClient((req, _) async {
        expect(req.url.toString(), ApiEndpoints.authLogout);
        expect(req.headers['Authorization'], 'Bearer jwt-active');
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        expect(body['refreshToken'], 'rt-active');
        return http.Response(
          jsonEncode({'message': 'Sessão encerrada.', 'revokedAllSessions': false}),
          200,
        );
      });
      AuthSessionManager.instance.setHttpClientForTest(client);

      await AuthSessionManager.instance.logout();
      expect(client.callCount, 1);
      expect(await TokenStorage.getToken(), isNull);
      expect(await TokenStorage.getRefreshToken(), isNull);
    });

    test(
        'logout(allDevices: true) calls /auth/logout-all and clears session even on network error',
        () async {
      TokenStorage.seedSessionForTest(
        _buildSession(
          token: 'jwt-active',
          expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 10)),
          refreshToken: 'rt-active',
        ),
      );

      final client = _FakeHttpClient((req, _) async {
        expect(req.url.toString(), ApiEndpoints.authLogoutAll);
        throw http.ClientException('offline');
      });
      AuthSessionManager.instance.setHttpClientForTest(client);

      await AuthSessionManager.instance.logout(allDevices: true);
      expect(client.callCount, 1);
      expect(await TokenStorage.getToken(), isNull);
      expect(await TokenStorage.getRefreshToken(), isNull);
    });
  });

  group('SYNC-20261208-06 — ApiClient 401 Interceptor', () {
    test('retries authenticated GET once after single-flight refresh on 401',
        () async {
      TokenStorage.seedSessionForTest(
        _buildSession(
          token: 'jwt-1',
          expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 10)),
          refreshToken: 'rt-1',
        ),
      );

      final refreshClient = _FakeHttpClient((req, _) async {
        expect(req.url.toString(), ApiEndpoints.authRefresh);
        return http.Response(
          jsonEncode({
            'token': 'jwt-2',
            'expiresAtUtc': DateTime.now()
                .toUtc()
                .add(const Duration(minutes: 15))
                .toIso8601String(),
            'refreshToken': 'rt-2',
            'refreshTokenExpiresAtUtc': DateTime.now()
                .toUtc()
                .add(const Duration(days: 30))
                .toIso8601String(),
            'user': {
              'userId': 'user-1',
              'email': 'player@tsurus.gg',
              'displayName': 'TsuruPlayer',
              'role': 'Player',
            },
          }),
          200,
        );
      });
      AuthSessionManager.instance.setHttpClientForTest(refreshClient);

      final apiClient = _FakeHttpClient((req, count) async {
        if (count == 1) {
          expect(req.headers['Authorization'], 'Bearer jwt-1');
          return http.Response(
            jsonEncode({'detail': 'Token expirado.'}),
            401,
          );
        }
        expect(req.headers['Authorization'], 'Bearer jwt-2');
        return http.Response(jsonEncode({'ok': true}), 200);
      });
      ApiClient.setHttpClientForTest(apiClient);

      final result = await ApiClient.get(ApiEndpoints.authMe);
      expect(result['ok'], isTrue);
      expect(apiClient.callCount, 2);
      expect(refreshClient.callCount, 1);
    });
  });
}
