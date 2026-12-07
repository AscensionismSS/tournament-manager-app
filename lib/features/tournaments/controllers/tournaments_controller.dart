import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../models/tournament_status.dart';
import '../models/tournament_summary_dto.dart';

/// Controller oficial da tela de Torneios do Modo Jogador (SRP).
/// Gerencia listagem da API, busca textual debounced, abas com contadores e sub-filtro de fase em andamento.
class TournamentsController extends ChangeNotifier {
  final TextEditingController searchController = TextEditingController();

  List<TournamentSummaryDto> _tournaments = [];
  List<TournamentSummaryDto> _filteredTournaments = [];
  List<TournamentSummaryDto> _openTournaments = [];
  List<TournamentSummaryDto> _inProgressTournaments = [];
  List<TournamentSummaryDto> _finishedTournaments = [];
  Map<TournamentListTab, int> _tabCounts = const {
    TournamentListTab.all: 0,
    TournamentListTab.registrationOpen: 0,
    TournamentListTab.inProgress: 0,
    TournamentListTab.completed: 0,
  };

  List<TournamentSummaryDto> get tournaments => _tournaments;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  TournamentListTab _selectedTab = TournamentListTab.inProgress;
  TournamentListTab get selectedTab => _selectedTab;
  bool _hasUserSelectedTab = false;

  /// Sub-filtro de fase aplicado exclusivamente quando [selectedTab] == [TournamentListTab.inProgress].
  TournamentStatus? _selectedInProgressPhase;
  TournamentStatus? get selectedInProgressPhase => _selectedInProgressPhase;

  Timer? _debounceTimer;
  bool _isDisposed = false;
  int _fetchSeq = 0;

  TournamentsController() {
    searchController.addListener(_onSearchChanged);
  }

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _debounceTimer?.cancel();
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    _tournaments = [];
    _filteredTournaments = [];
    _openTournaments = [];
    _inProgressTournaments = [];
    _finishedTournaments = [];
    super.dispose();
  }

  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 250), () {
      _rebuildFilteredLists();
      notifyListeners();
    });
  }

  void onSearchSubmitted(String _) {
    _debounceTimer?.cancel();
    _rebuildFilteredLists();
    notifyListeners();
  }

  bool get hasActiveFilters =>
      searchController.text.trim().isNotEmpty || _selectedInProgressPhase != null;

  /// Lista de torneios da aba ativa (pré-computada O(1)).
  List<TournamentSummaryDto> get filteredTournaments => _filteredTournaments;

  /// Torneios com inscrições abertas (ordenados do mais recente para o mais antigo).
  List<TournamentSummaryDto> get openRegistrationTournaments => _openTournaments;

  /// Torneios em andamento: Draft, Fase de Grupos e Playoffs (mais recente primeiro).
  List<TournamentSummaryDto> get inProgressTournaments => _inProgressTournaments;

  /// Torneios concluídos ou cancelados (mais recente primeiro).
  List<TournamentSummaryDto> get finishedTournaments => _finishedTournaments;

  /// Contador pré-computado de torneios por aba considerando a busca textual atual.
  int countForTab(TournamentListTab tab) => _tabCounts[tab] ?? 0;

  void _rebuildFilteredLists() {
    final query = searchController.text.trim().toLowerCase();

    final matchingQuery = _tournaments.where((t) {
      if (query.isEmpty) return true;
      return t.name.toLowerCase().contains(query) ||
          t.formatLabel.toLowerCase().contains(query) ||
          t.playoffFormatLabel.toLowerCase().contains(query) ||
          t.status.label.toLowerCase().contains(query) ||
          t.registrationStatusLabel.toLowerCase().contains(query) ||
          (t.championName?.toLowerCase().contains(query) ?? false);
    }).toList();

    final open = <TournamentSummaryDto>[];
    final inProgress = <TournamentSummaryDto>[];
    final finished = <TournamentSummaryDto>[];

    for (final t in matchingQuery) {
      if (t.status.isRegistrationOpen) {
        open.add(t);
      } else if (t.status.isInProgress) {
        inProgress.add(t);
      } else if (t.status.isFinished) {
        finished.add(t);
      }
    }

    int byNewestFirst(TournamentSummaryDto a, TournamentSummaryDto b) =>
        b.createdAtUtc.compareTo(a.createdAtUtc);

    open.sort(byNewestFirst);
    inProgress.sort(byNewestFirst);
    finished.sort(byNewestFirst);

    _openTournaments = open;
    _inProgressTournaments = inProgress;
    _finishedTournaments = finished;

    _tabCounts = {
      TournamentListTab.inProgress: inProgress.length,
      TournamentListTab.registrationOpen: open.length,
      TournamentListTab.completed: finished.length,
      TournamentListTab.all: open.length + inProgress.length + finished.length,
    };

    switch (_selectedTab) {
      case TournamentListTab.all:
        _filteredTournaments = [...inProgress, ...open, ...finished];
        break;
      case TournamentListTab.registrationOpen:
        _filteredTournaments = open;
        break;
      case TournamentListTab.inProgress:
        _filteredTournaments = _selectedInProgressPhase == null
            ? inProgress
            : inProgress
                .where((t) => t.status == _selectedInProgressPhase)
                .toList();
        break;
      case TournamentListTab.completed:
        _filteredTournaments = finished;
        break;
    }
  }

  void _applySmartDefaultTabIfNeeded() {
    if (_hasUserSelectedTab || _selectedTab != TournamentListTab.inProgress) {
      return;
    }
    if (_inProgressTournaments.isEmpty) {
      if (_openTournaments.isNotEmpty) {
        _selectedTab = TournamentListTab.registrationOpen;
      } else if (_finishedTournaments.isNotEmpty) {
        _selectedTab = TournamentListTab.completed;
      }
      _rebuildFilteredLists();
    }
  }

  /// Carrega todos os campeonatos da arena via GET /api/v1/tournaments em uma única chamada.
  Future<void> fetchTournaments() async {
    final int seq = ++_fetchSeq;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final url = ApiEndpoints.tournaments();
      final responseJson = await ApiClient.get(url, requiresAuth: true);
      if (_isDisposed || seq != _fetchSeq) return;

      final rawData = responseJson['data'] ?? responseJson['items'] ?? responseJson;
      final List<dynamic> listData = rawData is List ? rawData : <dynamic>[];

      _tournaments = listData
          .map((item) => TournamentSummaryDto.fromJson(item as Map<String, dynamic>))
          .where((t) => t.status != TournamentStatus.draft)
          .toList();
      _rebuildFilteredLists();
      _applySmartDefaultTabIfNeeded();
    } on ApiException catch (e) {
      if (_isDisposed || seq != _fetchSeq) return;
      _errorMessage = e.message;
    } catch (_) {
      if (_isDisposed || seq != _fetchSeq) return;
      _errorMessage = 'Não foi possível carregar os campeonatos da arena.';
    } finally {
      if (!_isDisposed && seq == _fetchSeq) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Alterna a aba ativa. Limpa o sub-filtro de fase ao sair da aba "Em Andamento".
  void setTab(TournamentListTab tab) {
    _hasUserSelectedTab = true;
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    if (tab != TournamentListTab.inProgress) {
      _selectedInProgressPhase = null;
    }
    _rebuildFilteredLists();
    notifyListeners();
  }

  /// Define o sub-filtro de fase na aba "Em Andamento" (Draft, Grupos, Playoffs ou Todas).
  void setInProgressPhaseFilter(TournamentStatus? phase) {
    if (_selectedInProgressPhase == phase) return;
    _selectedInProgressPhase = phase;
    _rebuildFilteredLists();
    notifyListeners();
  }

  /// Limpa a busca textual e o sub-filtro de fase mantendo a aba atual.
  void clearFilters() {
    searchController.clear();
    _selectedInProgressPhase = null;
    _rebuildFilteredLists();
    notifyListeners();
  }

  /// Limpa filtros e volta para a aba "Todos".
  void resetToAll() {
    _hasUserSelectedTab = true;
    searchController.clear();
    _selectedInProgressPhase = null;
    _selectedTab = TournamentListTab.all;
    _rebuildFilteredLists();
    notifyListeners();
  }

  @visibleForTesting
  void setTournamentsForTest(List<TournamentSummaryDto> items) {
    _tournaments = items.where((t) => t.status != TournamentStatus.draft).toList();
    _rebuildFilteredLists();
    _applySmartDefaultTabIfNeeded();
    notifyListeners();
  }
}
