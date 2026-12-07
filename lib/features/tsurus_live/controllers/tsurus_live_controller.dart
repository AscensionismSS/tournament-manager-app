import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/storage/token_storage.dart';
import '../models/tsurus_live_dto.dart';

/// Sub-abas da tela Tsurus Live.
enum TsurusLiveTab {
  liveNow,
  streamers,
}

/// Controller da feature `tsurus_live` (SRP).
/// Gerencia a busca em `/api/v1/live`, alternância entre sub-abas `Live Now` e
/// `Streamers`, filtro textual e indicador reativo para o menu lateral.
class TsurusLiveController extends ChangeNotifier {
  static const int refreshCooldownSeconds = 30;

  /// Notificador global da quantidade de streamers da comunidade ao vivo (badge na Sidebar).
  static final ValueNotifier<int> liveCountNotifier = ValueNotifier<int>(0);

  /// Sincroniza silenciosamente o contador de lives no menu lateral.
  static Future<void> syncLiveIndicator() async {
    try {
      if (!await TokenStorage.hasToken()) return;
      final response = await ApiClient.get(
        ApiEndpoints.tsurusLiveOverview,
        requiresAuth: true,
      );
      final overview = TsurusLiveOverviewDto.fromJson(response);
      liveCountNotifier.value = overview.liveCount;
    } catch (_) {}
  }

  final TextEditingController searchController = TextEditingController();

  TsurusLiveOverviewDto? _overview;
  TsurusLiveTab _activeTab = TsurusLiveTab.liveNow;
  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _errorMessage;
  String _searchQuery = '';
  int _cooldownRemaining = 0;
  Timer? _cooldownTimer;
  bool _isDisposed = false;

  TsurusLiveOverviewDto? get overview => _overview;
  TsurusLiveTab get activeTab => _activeTab;
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  int get cooldownRemaining => _cooldownRemaining;

  bool get isOnCooldown => _cooldownRemaining > 0;
  bool get canRefresh => !_isLoading && !_isRefreshing && !isOnCooldown;
  bool get hasActiveSearch => _searchQuery.trim().isNotEmpty;

  String get refreshButtonLabel =>
      isOnCooldown ? 'Aguarde ${_cooldownRemaining}s' : 'Atualizar';

  int get liveCount => _overview?.liveCount ?? 0;
  int get totalStreamers => _overview?.totalStreamers ?? 0;
  bool get isLiveStatusConfigured => _overview?.isLiveStatusConfigured ?? true;

  bool get showNotConfiguredNotice =>
      _activeTab == TsurusLiveTab.liveNow &&
      _overview != null &&
      !_overview!.isLiveStatusConfigured &&
      _overview!.liveNow.isEmpty;

  /// Lista de streamers filtrada pela sub-aba ativa e pelo termo de busca.
  List<TsurusStreamerDto> get visibleStreamers {
    final source = _activeTab == TsurusLiveTab.liveNow
        ? (_overview?.liveNow ?? const <TsurusStreamerDto>[])
        : (_overview?.streamers ?? const <TsurusStreamerDto>[]);

    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return source;

    return source.where((streamer) {
      return streamer.displayName.toLowerCase().contains(query) ||
          (streamer.personaName?.toLowerCase().contains(query) ?? false) ||
          streamer.twitchLogin.toLowerCase().contains(query);
    }).toList(growable: false);
  }

  /// Carrega ou atualiza o overview de streamers da comunidade.
  Future<void> fetchOverview({bool force = false}) async {
    if (_isLoading || _isRefreshing) return;
    if (force && isOnCooldown) return;
    if (!force && _overview != null) return;

    final hasExisting = _overview != null;
    if (hasExisting) {
      _isRefreshing = true;
    } else {
      _isLoading = true;
    }
    _errorMessage = null;
    _safeNotify();

    try {
      final response = await ApiClient.get(
        ApiEndpoints.tsurusLiveOverview,
        requiresAuth: true,
      );
      _overview = TsurusLiveOverviewDto.fromJson(response);
      liveCountNotifier.value = _overview?.liveCount ?? 0;

      if (force) {
        _startRefreshCooldown();
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Não foi possível carregar os streamers da comunidade.';
    } finally {
      _isLoading = false;
      _isRefreshing = false;
      _safeNotify();
    }
  }

  void _startRefreshCooldown() {
    _cooldownTimer?.cancel();
    _cooldownRemaining = refreshCooldownSeconds;
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isDisposed) {
        timer.cancel();
        return;
      }
      if (_cooldownRemaining <= 1) {
        _cooldownRemaining = 0;
        timer.cancel();
      } else {
        _cooldownRemaining--;
      }
      _safeNotify();
    });
  }

  void setTab(TsurusLiveTab tab) {
    if (_activeTab == tab) return;
    _activeTab = tab;
    _safeNotify();
  }

  void onSearchChanged(String query) {
    final clean = query.trim();
    if (_searchQuery == clean) return;
    _searchQuery = clean;
    _safeNotify();
  }

  void clearSearch() {
    if (_searchQuery.isEmpty && searchController.text.isEmpty) return;
    _searchQuery = '';
    searchController.clear();
    _safeNotify();
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _cooldownTimer?.cancel();
    searchController.dispose();
    _overview = null;
    super.dispose();
  }
}
