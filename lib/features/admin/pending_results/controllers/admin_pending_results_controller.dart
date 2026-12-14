import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/shared_widgets/shared_widgets.dart';
import '../models/pending_replay_submission_dto.dart';

/// Controller administrativo para moderação de Replays enviados por Capitães (SRP).
class AdminPendingResultsController extends ChangeNotifier {
  static final ValueNotifier<int> pendingCountNotifier = ValueNotifier<int>(0);

  static const List<AppSelectOption<String>> statusFilterOptions = [
    AppSelectOption(
      value: 'Pending',
      label: 'Pendentes',
      icon: Icons.hourglass_top_rounded,
    ),
    AppSelectOption(
      value: 'Approved',
      label: 'Aprovados',
      icon: Icons.check_circle_outline_rounded,
    ),
    AppSelectOption(
      value: 'Rejected',
      label: 'Recusados',
      icon: Icons.cancel_outlined,
    ),
  ];

  /// Sincroniza silenciosamente a contagem de pendências para o badge da Sidebar Admin.
  static Future<void> syncPendingCount() async {
    try {
      final json = await ApiClient.get(
        ApiEndpoints.pendingReplaySubmissions(status: 'Pending'),
        requiresAuth: true,
      );
      final list = json['data'] as List<dynamic>? ?? const [];
      pendingCountNotifier.value = list.length;
    } catch (_) {
      // Falha silenciosa para não interromper o fluxo de shell/navegação.
    }
  }

  static void clearPendingCount() {
    pendingCountNotifier.value = 0;
  }

  final TextEditingController searchController = TextEditingController();

  String _selectedStatus = 'Pending';
  String get selectedStatus => _selectedStatus;

  List<PendingReplaySubmissionDto> _submissions = const [];
  List<PendingReplaySubmissionDto> get submissions => _submissions;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  String? _processingSubmissionId;
  String? get processingSubmissionId => _processingSubmissionId;

  bool _isDisposed = false;

  AdminPendingResultsController() {
    searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    if (_isDisposed) return;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.dispose();
  }

  bool get hasActiveFilters =>
      searchController.text.trim().isNotEmpty || _selectedStatus != 'Pending';

  List<PendingReplaySubmissionDto> get filteredSubmissions {
    final query = searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _submissions;
    return _submissions
        .where((item) => item.searchableText.contains(query))
        .toList();
  }

  Future<void> fetchSubmissions({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final json = await ApiClient.get(
        ApiEndpoints.pendingReplaySubmissions(status: _selectedStatus),
        requiresAuth: true,
      );
      final rawList = json['data'] as List<dynamic>? ?? const [];
      _submissions = rawList
          .whereType<Map<String, dynamic>>()
          .map(PendingReplaySubmissionDto.fromJson)
          .toList();
      _error = null;

      if (_selectedStatus == 'Pending') {
        pendingCountNotifier.value = _submissions.length;
      }
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Falha ao carregar pendências de resultado: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setStatusFilter(String? status) {
    final next = (status == null || status.trim().isEmpty) ? 'Pending' : status;
    if (_selectedStatus == next) return;
    _selectedStatus = next;
    fetchSubmissions();
  }

  void clearFilters() {
    searchController.clear();
    if (_selectedStatus != 'Pending') {
      _selectedStatus = 'Pending';
      fetchSubmissions();
    } else {
      notifyListeners();
    }
  }

  Future<String?> approveSubmission(String submissionId) async {
    _processingSubmissionId = submissionId;
    notifyListeners();

    try {
      await ApiClient.post(
        ApiEndpoints.approvePendingReplaySubmission(submissionId),
        requiresAuth: true,
      );
      await fetchSubmissions(silent: true);
      if (_selectedStatus != 'Pending') {
        await syncPendingCount();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return 'Erro ao aprovar resultado pendente: $e';
    } finally {
      _processingSubmissionId = null;
      notifyListeners();
    }
  }

  Future<String?> rejectSubmission(
    String submissionId, {
    String? reason,
  }) async {
    _processingSubmissionId = submissionId;
    notifyListeners();

    try {
      final cleanReason = reason?.trim();
      await ApiClient.post(
        ApiEndpoints.rejectPendingReplaySubmission(submissionId),
        body: (cleanReason != null && cleanReason.isNotEmpty)
            ? {'reason': cleanReason}
            : null,
        requiresAuth: true,
      );
      await fetchSubmissions(silent: true);
      if (_selectedStatus != 'Pending') {
        await syncPendingCount();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return 'Erro ao recusar resultado pendente: $e';
    } finally {
      _processingSubmissionId = null;
      notifyListeners();
    }
  }
}
