import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/storage/token_storage.dart';
import '../../tsurus_live/controllers/tsurus_live_controller.dart';
import '../models/dota_role_def.dart';
import '../models/login_response.dart';
import '../models/twitch_link_status_dto.dart';

/// Controller responsável pela sincronização e atualização do perfil do usuário autenticado
/// (funções do Dota 2 e canal da Twitch), isolando chamadas diretas de rede da camada `presentation/`.
class UserProfileController {
  UserProfileController._();

  /// Busca `/api/v1/auth/me` e atualiza o perfil em memória de forma segura.
  static Future<LoginResponse?> syncCurrentProfile() async {
    if (!await TokenStorage.hasToken()) return null;
    final data = await ApiClient.get(ApiEndpoints.authMe, requiresAuth: true);
    return TokenStorage.updateSessionProfile(data, allowPrivilegeFields: true);
  }

  /// Atualiza as funções do Dota 2 do usuário autenticado e sincroniza a sessão em memória.
  static Future<LoginResponse> updateRoles({
    required List<int> roleIds,
    required int preferredRoleId,
  }) async {
    final sortedIds = List<int>.from(roleIds)..sort();
    final body = <String, dynamic>{
      'roles': sortedIds,
      'preferredRole': preferredRoleId,
    };

    final response = await ApiClient.put(
      ApiEndpoints.authUpdateRoles,
      body: body,
      requiresAuth: true,
    );

    final returnedRoles = response['roles'] as List<dynamic>?;
    final roleNames = returnedRoles != null
        ? returnedRoles.map((e) => e.toString()).toList()
        : DotaRoleDef.availableRoles
            .where((d) => sortedIds.contains(d.id))
            .map((d) => d.name)
            .toList();

    final returnedPref = response['preferredRole']?.toString();
    final prefName = returnedPref ??
        DotaRoleDef.availableRoles
            .firstWhere(
              (d) => d.id == preferredRoleId,
              orElse: () => DotaRoleDef.availableRoles.first,
            )
            .name;

    return TokenStorage.updateSessionProfile({
      'roles': roleNames,
      'preferredRole': prefName,
    });
  }

  /// Vincula ou atualiza o canal da Twitch do usuário autenticado.
  static Future<TwitchLinkStatusDto> updateTwitchChannel({
    required String channel,
    required bool showInTsurusLive,
  }) async {
    final response = await ApiClient.put(
      ApiEndpoints.authTwitch,
      body: {
        'channel': channel,
        'showInTsurusLive': showInTsurusLive,
      },
      requiresAuth: true,
    );
    final status = TwitchLinkStatusDto.fromJson(response);
    await TokenStorage.updateSessionProfile(status.toProfilePatchJson());
    await TsurusLiveController.syncLiveIndicator();
    return status;
  }

  /// Desvincula o canal da Twitch do usuário autenticado.
  static Future<TwitchLinkStatusDto> unlinkTwitchChannel() async {
    final response = await ApiClient.delete(
      ApiEndpoints.authTwitch,
      requiresAuth: true,
    );
    final status = TwitchLinkStatusDto.fromJson(response);
    await TokenStorage.updateSessionProfile(status.toProfilePatchJson());
    await TsurusLiveController.syncLiveIndicator();
    return status;
  }
}
