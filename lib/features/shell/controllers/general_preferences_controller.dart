import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/storage/token_storage.dart';

/// Controller para leitura e atualização de preferências gerais do administrador
/// (`preferredLandingPage`), isolando chamadas HTTP da camada `presentation/`.
class GeneralPreferencesController {
  GeneralPreferencesController._();

  static Future<String?> fetchPreferredLandingPage() async {
    final response = await ApiClient.get(
      ApiEndpoints.adminPreferences,
      requiresAuth: true,
    );

    final rawData = response['data'] is Map<String, dynamic>
        ? response['data'] as Map<String, dynamic>
        : response;

    final landing = rawData['preferredLandingPage']?.toString() ??
        rawData['PreferredLandingPage']?.toString();

    if (landing == null || landing.trim().isEmpty) return null;
    return (landing.toLowerCase() == 'admin') ? 'Admin' : 'Player';
  }

  static Future<void> savePreferredLandingPage(String mode) async {
    await ApiClient.put(
      ApiEndpoints.adminPreferences,
      body: {'preferredLandingPage': mode},
      requiresAuth: true,
    );

    await TokenStorage.updateSessionProfile({
      'preferredLandingPage': mode,
    });
  }
}
