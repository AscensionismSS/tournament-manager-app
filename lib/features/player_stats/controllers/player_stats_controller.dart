import 'package:flutter/material.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../tournaments/models/match_series_dto.dart';
import '../models/player_matches_dto.dart';
import '../models/player_profile_summary_dto.dart';
import '../models/player_stats_dto.dart';
import '../models/player_titles_dto.dart';

/// Controller responsável pelo estado, filtros e carregamento da tela de Perfil e Estatísticas do Jogador (SRP).
class PlayerStatsController extends ChangeNotifier {
  final String playerNick;

  PlayerStatsController({
    required this.playerNick,
    PlayerStatsTab initialTab = PlayerStatsTab.overview,
  }) : _activeTab = initialTab;

  bool _isDisposed = false;

  PlayerStatsTab _activeTab;
  PlayerStatsTab get activeTab => _activeTab;

  // Estado principal (/stats)
  PlayerStatsDto? _stats;
  PlayerStatsDto? get stats => _stats;

  bool _isLoadingStats = false;
  bool get isLoadingStats => _isLoadingStats;

  String? _statsError;
  String? get statsError => _statsError;

  bool _isNotFound = false;
  bool get isNotFound => _isNotFound;

  // Filtro global de torneio (header dropdown)
  String? _selectedTournamentId;
  String? get selectedTournamentId => _selectedTournamentId;

  // Estado de Títulos (/titles)
  PlayerTitlesDto? _titles;
  PlayerTitlesDto? get titles => _titles;

  bool _isLoadingTitles = false;
  bool get isLoadingTitles => _isLoadingTitles;

  String? _titlesError;
  String? get titlesError => _titlesError;

  // Estado de Histórico de Partidas (/matches)
  PlayerMatchesPageDto? _matchesPage;
  PlayerMatchesPageDto? get matchesPage => _matchesPage;

  bool _isLoadingMatches = false;
  bool get isLoadingMatches => _isLoadingMatches;

  String? _matchesError;
  String? get matchesError => _matchesError;

  // Filtros do histórico de partidas
  int? _selectedHeroId;
  int? get selectedHeroId => _selectedHeroId;

  String _selectedResult = 'all';
  String get selectedResult => _selectedResult;

  bool _includeWalkovers = false;
  bool get includeWalkovers => _includeWalkovers;

  bool _includeManual = false;
  bool get includeManual => _includeManual;

  int _currentPage = 1;
  int get currentPage => _currentPage;
  static const int pageSize = 5;
  int _matchesFetchSeq = 0;

  // Loading de abertura de modal de partida
  bool _isOpeningMatch = false;
  bool get isOpeningMatch => _isOpeningMatch;

  /// Perfil resumido carregado via /stats
  PlayerProfileSummaryDto? get profile => _stats?.profile;

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  /// Inicializa os dados da tela conforme a aba inicial
  Future<void> initialize() async {
    if (_activeTab == PlayerStatsTab.titles) {
      await fetchStats();
      if (!_isNotFound) {
        await fetchTitles();
      }
      return;
    }

    await Future.wait([
      fetchStats(),
      fetchMatches(),
    ]);
  }

  /// Alterna a aba ativa e carrega os dados sob demanda caso ainda não tenham sido buscados
  Future<void> setActiveTab(PlayerStatsTab tab) async {
    if (_activeTab == tab) return;
    _activeTab = tab;
    _safeNotify();

    if (_isNotFound) return;

    if (tab == PlayerStatsTab.titles && _titles == null && !_isLoadingTitles) {
      await fetchTitles();
    } else if (tab == PlayerStatsTab.overview &&
        _matchesPage == null &&
        !_isLoadingMatches) {
      await fetchMatches();
    }
  }

  /// Carrega /api/v1/players/{nick}/stats
  Future<void> fetchStats() async {
    _isLoadingStats = true;
    _statsError = null;
    _isNotFound = false;
    _safeNotify();

    try {
      final url = ApiEndpoints.playerStats(
        playerNick,
        tournamentId: _selectedTournamentId,
      );
      final json = await ApiClient.get(url);
      _stats = PlayerStatsDto.fromJson(json);
    } on ApiException catch (e) {
      if (e.statusCode == 404) {
        _isNotFound = true;
      } else {
        _statsError = e.message;
      }
    } catch (_) {
      _statsError = 'Não foi possível carregar as estatísticas do jogador.';
    } finally {
      _isLoadingStats = false;
      _safeNotify();
    }
  }

  /// Carrega /api/v1/players/{nick}/titles
  Future<void> fetchTitles() async {
    _isLoadingTitles = true;
    _titlesError = null;
    _safeNotify();

    try {
      final url = ApiEndpoints.playerTitles(playerNick);
      final json = await ApiClient.get(url);
      _titles = PlayerTitlesDto.fromJson(json);
    } on ApiException catch (e) {
      if (e.statusCode == 404) {
        _isNotFound = true;
      } else {
        _titlesError = e.message;
      }
    } catch (_) {
      _titlesError = 'Não foi possível carregar os títulos do jogador.';
    } finally {
      _isLoadingTitles = false;
      _safeNotify();
    }
  }

  /// Carrega /api/v1/players/{nick}/matches com os filtros e paginação atuais
  Future<void> fetchMatches({int? page}) async {
    if (page != null) {
      _currentPage = page;
    }
    final seq = ++_matchesFetchSeq;
    _isLoadingMatches = true;
    _matchesError = null;
    _safeNotify();

    try {
      final url = ApiEndpoints.playerMatches(
        playerNick,
        tournamentId: _selectedTournamentId,
        heroId: _selectedHeroId,
        result: _selectedResult,
        includeWalkovers: _includeWalkovers,
        includeManual: _includeManual,
        page: _currentPage,
        pageSize: pageSize,
      );
      final json = await ApiClient.get(url);
      if (seq != _matchesFetchSeq) return;
      _matchesPage = PlayerMatchesPageDto.fromJson(json);
    } on ApiException catch (e) {
      if (seq != _matchesFetchSeq) return;
      if (e.statusCode == 404) {
        _isNotFound = true;
      } else {
        _matchesError = e.message;
      }
    } catch (_) {
      if (seq != _matchesFetchSeq) return;
      _matchesError = 'Não foi possível carregar o histórico de partidas.';
    } finally {
      if (seq == _matchesFetchSeq) {
        _isLoadingMatches = false;
        _safeNotify();
      }
    }
  }

  /// Altera o filtro global de torneio no cabeçalho e sincroniza /stats e /matches
  Future<void> setTournamentFilter(String? tournamentId) async {
    final normalized =
        (tournamentId == null || tournamentId.trim().isEmpty) ? null : tournamentId.trim();
    if (_selectedTournamentId == normalized) return;

    _selectedTournamentId = normalized;
    _currentPage = 1;

    await fetchStats();
    if (!_isNotFound && (_matchesPage != null || _activeTab == PlayerStatsTab.overview)) {
      await fetchMatches(page: 1);
    }
  }

  /// Filtra o histórico por herói específico
  Future<void> filterByHero(int? heroId, {bool switchToMatchesTab = false}) async {
    _selectedHeroId = (heroId != null && heroId > 0) ? heroId : null;
    _currentPage = 1;
    if (switchToMatchesTab) {
      _activeTab = PlayerStatsTab.overview;
    }
    _safeNotify();
    await fetchMatches(page: 1);
  }

  Future<void> setResultFilter(String result) async {
    if (_selectedResult == result) return;
    _selectedResult = result;
    _currentPage = 1;
    await fetchMatches(page: 1);
  }

  Future<void> setIncludeWalkovers(bool value) async {
    if (_includeWalkovers == value) return;
    _includeWalkovers = value;
    _currentPage = 1;
    await fetchMatches(page: 1);
  }

  Future<void> setIncludeManual(bool value) async {
    if (_includeManual == value) return;
    _includeManual = value;
    _currentPage = 1;
    await fetchMatches(page: 1);
  }

  Future<void> clearMatchFilters() async {
    _selectedTournamentId = null;
    _selectedHeroId = null;
    _selectedResult = 'all';
    _includeWalkovers = false;
    _includeManual = false;
    _currentPage = 1;
    await fetchStats();
    await fetchMatches(page: 1);
  }

  /// Busca os detalhes completos da série para abrir o GameDetailDialog focado no gameNumber
  Future<MatchSeriesDto?> fetchMatchSeries(String matchSeriesId) async {
    if (matchSeriesId.trim().isEmpty || _isOpeningMatch) return null;
    _isOpeningMatch = true;
    _safeNotify();

    try {
      final json = await ApiClient.get(ApiEndpoints.matchById(matchSeriesId));
      return MatchSeriesDto.fromJson(json);
    } catch (_) {
      return null;
    } finally {
      _isOpeningMatch = false;
      _safeNotify();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
