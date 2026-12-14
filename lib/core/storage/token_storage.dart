import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../features/auth/models/login_response.dart';
import '../navigation/app_mode.dart';

/// Serviço de armazenamento seguro de credenciais, tokens JWT e sessão do usuário.
/// Utiliza hardware-backed encryption (Keystore/EncryptedSharedPreferences no Android,
/// Keychain no iOS, DPAPI no Windows e WebCrypto/IndexedDB na Web) com hidratação O(1) em RAM.
class TokenStorage {
  TokenStorage._();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    wOptions: WindowsOptions(),
    webOptions: WebOptions(
      dbName: 'tsurus_plus_auth_vault',
      publicKey: 'tsurus_auth_key',
    ),
  );

  static const String _keyToken = 'auth_jwt_token';
  static const String _keyRefreshToken = 'auth_refresh_token';
  static const String _keyUserProfile = 'auth_user_profile';

  /// Cache em memória do token JWT ativo e do refresh token para acesso síncrono e zero race condition
  static String? _inMemoryToken;
  static String? _inMemoryRefreshToken;
  static bool _isTokenHydrated = false;
  static bool _isRefreshTokenHydrated = false;
  static bool _isProfileHydrated = false;
  static Future<LoginResponse?>? _pendingProfileHydration;
  static Future<String?>? _pendingTokenHydration;
  static Future<String?>? _pendingRefreshTokenHydration;

  /// Notificador reativo do perfil atual em memória para sincronização instantânea de UI
  static final ValueNotifier<LoginResponse?> profileNotifier = ValueNotifier<LoginResponse?>(null);

  /// Salva a sessão completa de autenticação (Tokens isolados do JSON de perfil por segurança)
  static Future<void> saveSession(LoginResponse response) async {
    _inMemoryToken = response.token;
    _inMemoryRefreshToken =
        (response.refreshToken != null && response.refreshToken!.isNotEmpty)
            ? response.refreshToken
            : null;
    _isTokenHydrated = true;
    _isRefreshTokenHydrated = true;
    _isProfileHydrated = true;
    final sanitizedProfile = response.copyWith(token: '', refreshToken: '');
    profileNotifier.value = sanitizedProfile;

    try {
      if (response.token.isNotEmpty) {
        await _storage.write(key: _keyToken, value: response.token);
      }

      if (_inMemoryRefreshToken != null) {
        await _storage.write(
          key: _keyRefreshToken,
          value: _inMemoryRefreshToken!,
        );
      } else {
        await _storage.delete(key: _keyRefreshToken);
      }

      final profileJson = sanitizedProfile.toJson()
        ..remove('token')
        ..remove('refreshToken');

      await _storage.write(
        key: _keyUserProfile,
        value: jsonEncode(profileJson),
      );
    } catch (_) {}
  }

  /// Seed em memória exclusivamente para testes unitários sem canal nativo de FlutterSecureStorage.
  @visibleForTesting
  static void seedSessionForTest(LoginResponse? response) {
    if (response == null) {
      _inMemoryToken = null;
      _inMemoryRefreshToken = null;
      _isTokenHydrated = true;
      _isRefreshTokenHydrated = true;
      _isProfileHydrated = true;
      profileNotifier.value = null;
      return;
    }
    _inMemoryToken = response.token;
    _inMemoryRefreshToken =
        (response.refreshToken != null && response.refreshToken!.isNotEmpty)
            ? response.refreshToken
            : null;
    _isTokenHydrated = true;
    _isRefreshTokenHydrated = true;
    _isProfileHydrated = true;
    profileNotifier.value = response.copyWith(token: '', refreshToken: '');
  }

  /// Atualiza os dados do perfil preservando o token JWT ativo e bloqueando sobrescrita de credenciais
  static Future<LoginResponse> updateSessionProfile(
    Map<String, dynamic> userDtoJson, {
    bool allowPrivilegeFields = false,
  }) async {
    final currentProfile = await getUserProfile();

    // Se vier envelopado em 'data'
    final rawData = userDtoJson['data'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(userDtoJson['data'] as Map<String, dynamic>)
        : Map<String, dynamic>.from(userDtoJson);

    // Impede que eventos externos sobrescrevam tokens de sessão ou escalem privilégios na UI
    rawData.remove('token');
    rawData.remove('refreshToken');
    rawData.remove('RefreshToken');
    rawData.remove('refreshTokenExpiresAtUtc');
    rawData.remove('RefreshTokenExpiresAtUtc');
    if (!allowPrivilegeFields) {
      rawData.remove('role');
      rawData.remove('Role');
      rawData.remove('isRootOwner');
      rawData.remove('IsRootOwner');
    } else if (rawData.containsKey('IsRootOwner') && !rawData.containsKey('isRootOwner')) {
      rawData['isRootOwner'] = rawData['IsRootOwner'];
    }

    // Se o evento indicar explicitamente Steam desvinculada (ex: SteamUnlockedEventDto),
    // zera os campos legados da Steam/Dota para não preservar o steamId anterior no merge.
    final bool isExplicitSteamUnlock =
        rawData['isSteamLinked'] == false || rawData['IsSteamLinked'] == false;
    if (isExplicitSteamUnlock) {
      rawData['steamId'] = null;
      rawData['isSteamLinked'] = false;
      rawData['isSteamLocked'] = false;
      rawData['dotaRankTier'] = null;
      rawData['dotaLeaderboardRank'] = null;
      rawData['dotaPersonaName'] = null;
      rawData['dotaAvatarUrl'] = null;
    }

    // Se o evento/resposta indicar explicitamente Twitch desvinculada,
    // zera os campos anteriores para não preservar o canal antigo no merge.
    final bool isExplicitTwitchUnlink =
        rawData['isTwitchLinked'] == false || rawData['IsTwitchLinked'] == false;
    if (isExplicitTwitchUnlink) {
      rawData['twitchLogin'] = null;
      rawData['twitchChannelUrl'] = null;
      rawData['isTwitchLinked'] = false;
      rawData['showInTsurusLive'] = true;
    }

    final updated = LoginResponse.fromJson({
      ...currentProfile?.toJson() ?? {},
      ...rawData,
      'token': '',
      'refreshToken': '',
    });

    final profileJson = updated.toJson()
      ..remove('token')
      ..remove('refreshToken');

    await _storage.write(
      key: _keyUserProfile,
      value: jsonEncode(profileJson),
    );
    _isProfileHydrated = true;
    profileNotifier.value = updated;
    return updated;
  }

  /// Limpa explicitamente o vínculo Steam/Dota do perfil em sessão (ex: ReceiveSteamUnlocked)
  static Future<LoginResponse?> clearSteamLink() async {
    final currentProfile = await getUserProfile();
    if (currentProfile == null) return null;

    return updateSessionProfile({
      'isSteamLinked': false,
      'isSteamLocked': false,
    });
  }

  /// Verifica se o perfil carregado possui data de expiração vencida localmente
  static bool _isExpired(LoginResponse? profile) {
    final expiresAt = profile?.expiresAtUtc;
    if (expiresAt == null) return false;
    return DateTime.now().toUtc().isAfter(expiresAt.toUtc());
  }

  /// Verifica se o Refresh Token carregado possui data de expiração vencida localmente
  static bool _isRefreshExpired(LoginResponse? profile) {
    final expiresAt = profile?.refreshTokenExpiresAtUtc;
    if (expiresAt == null) return false;
    return DateTime.now().toUtc().isAfter(expiresAt.toUtc());
  }

  /// Indica se o Access Token atual já expirou ou está prestes a expirar dentro da janela [buffer].
  static Future<bool> isAccessTokenExpiringSoon({
    Duration buffer = const Duration(seconds: 90),
  }) async {
    final profile = await getUserProfile();
    final expiresAt = profile?.expiresAtUtc;
    if (expiresAt == null) return false;
    return DateTime.now().toUtc().isAfter(expiresAt.toUtc().subtract(buffer));
  }

  /// Recupera o token JWT de acesso armazenado (com cache O(1) em RAM).
  /// Se o Access Token estiver expirado e não houver Refresh Token válido, limpa a sessão.
  static Future<String?> getToken() async {
    final profile = await getUserProfile();
    if (_isExpired(profile)) {
      final refreshToken = await getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        await clear();
        return null;
      }
    }

    if (_inMemoryToken != null && _inMemoryToken!.isNotEmpty) {
      return _inMemoryToken;
    }
    if (_isTokenHydrated) {
      return null;
    }

    return _pendingTokenHydration ??= _hydrateTokenFromStorage();
  }

  /// Recupera o Refresh Token opaco armazenado (retorna null se expirado localmente).
  static Future<String?> getRefreshToken() async {
    final profile = await getUserProfile();
    if (_isRefreshExpired(profile)) {
      return null;
    }

    if (_inMemoryRefreshToken != null && _inMemoryRefreshToken!.isNotEmpty) {
      return _inMemoryRefreshToken;
    }
    if (_isRefreshTokenHydrated) {
      return null;
    }

    return _pendingRefreshTokenHydration ??= _hydrateRefreshTokenFromStorage();
  }

  static Future<String?> _hydrateRefreshTokenFromStorage() async {
    try {
      final refreshToken = await _storage.read(key: _keyRefreshToken);
      if (refreshToken != null && refreshToken.isNotEmpty) {
        _inMemoryRefreshToken = refreshToken;
      }
      _isRefreshTokenHydrated = true;
      return _inMemoryRefreshToken;
    } catch (_) {
      return _inMemoryRefreshToken;
    } finally {
      _pendingRefreshTokenHydration = null;
    }
  }

  static Future<String?> _hydrateTokenFromStorage() async {
    try {
      final token = await _storage.read(key: _keyToken);
      if (token != null && token.isNotEmpty) {
        _inMemoryToken = token;
      }
      _isTokenHydrated = true;
      return _inMemoryToken;
    } catch (_) {
      return _inMemoryToken;
    } finally {
      _pendingTokenHydration = null;
    }
  }

  /// Recupera o perfil do usuário logado (Role, Nome, Dota Rank, Steam)
  static Future<LoginResponse?> getUserProfile() async {
    if (profileNotifier.value != null) {
      return profileNotifier.value;
    }
    if (_isProfileHydrated) {
      return null;
    }

    return _pendingProfileHydration ??= _hydrateProfileFromStorage();
  }

  static Future<LoginResponse?> _hydrateProfileFromStorage() async {
    try {
      final raw = await _storage.read(key: _keyUserProfile);
      _isProfileHydrated = true;
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final profile = LoginResponse.fromJson(decoded);
        profileNotifier.value = profile;
        return profile;
      }
    } catch (_) {
    } finally {
      _pendingProfileHydration = null;
    }
    return null;
  }

  /// Recupera a Role do usuário autenticado ("SuperAdmin", "TournamentAdmin", "User")
  static Future<String> getUserRole() async {
    final profile = await getUserProfile();
    return profile?.role ?? 'User';
  }

  /// Remove todos os tokens, dados de sessão e caches de navegação (Logout seguro)
  static Future<void> clear() async {
    _inMemoryToken = null;
    _inMemoryRefreshToken = null;
    _isTokenHydrated = true;
    _isRefreshTokenHydrated = true;
    _isProfileHydrated = true;
    profileNotifier.value = null;
    AppModeState.reset();
    try {
      await _storage.delete(key: _keyToken);
      await _storage.delete(key: _keyRefreshToken);
      await _storage.delete(key: _keyUserProfile);
    } catch (_) {}
  }

  /// Verifica se há um token persistido, íntegro e dentro do prazo de validade
  static Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
