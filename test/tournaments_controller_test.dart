import 'package:flutter_test/flutter_test.dart';
import 'package:tournament_creator_front/features/tournaments/controllers/tournaments_controller.dart';
import 'package:tournament_creator_front/features/tournaments/models/tournament_status.dart';
import 'package:tournament_creator_front/features/tournaments/models/tournament_summary_dto.dart';

TournamentSummaryDto _makeTournament({
  required String id,
  required String name,
  required TournamentStatus status,
  required DateTime createdAtUtc,
}) {
  return TournamentSummaryDto(
    id: id,
    name: name,
    status: status,
    teamCount: 8,
    formatType: 'DirectPlayoffs',
    playoffFormat: 'SingleElimination',
    createdAtUtc: createdAtUtc,
  );
}

void main() {
  group('TournamentsController — abas, ordenação e sub-filtro', () {
    test('abre por padrão na aba Em Andamento com recém-criado em Drafting em 1º lugar', () {
      final controller = TournamentsController();
      addTearDown(controller.dispose);

      controller.setTournamentsForTest([
        _makeTournament(
          id: 'old-playoffs',
          name: 'Copa Antiga Playoffs',
          status: TournamentStatus.playoffs,
          createdAtUtc: DateTime.utc(2026, 11, 20),
        ),
        _makeTournament(
          id: 'old-groups',
          name: 'Copa Grupos',
          status: TournamentStatus.groupStage,
          createdAtUtc: DateTime.utc(2026, 11, 25),
        ),
        _makeTournament(
          id: 'new-draft',
          name: 'Copa Nova Draft',
          status: TournamentStatus.drafting,
          createdAtUtc: DateTime.utc(2026, 12, 2),
        ),
        _makeTournament(
          id: 'done-recent',
          name: 'Copa Concluída Recente',
          status: TournamentStatus.completed,
          createdAtUtc: DateTime.utc(2026, 12, 1),
        ),
        _makeTournament(
          id: 'open-1',
          name: 'Copa Aberta',
          status: TournamentStatus.registrationOpen,
          createdAtUtc: DateTime.utc(2026, 11, 30),
        ),
      ]);

      expect(controller.selectedTab, TournamentListTab.inProgress);
      expect(
        controller.filteredTournaments.map((t) => t.id).toList(),
        ['new-draft', 'old-groups', 'old-playoffs'],
      );
      expect(controller.countForTab(TournamentListTab.inProgress), 3);
      expect(controller.countForTab(TournamentListTab.registrationOpen), 1);
      expect(controller.countForTab(TournamentListTab.completed), 1);
      expect(controller.countForTab(TournamentListTab.all), 5);
    });

    test('fallback inteligente: sem Em Andamento seleciona Inscrições Abertas; sem abertas seleciona Concluídos', () {
      final ctrlOpen = TournamentsController();
      addTearDown(ctrlOpen.dispose);
      ctrlOpen.setTournamentsForTest([
        _makeTournament(
          id: 'open-1',
          name: 'Copa Aberta',
          status: TournamentStatus.registrationOpen,
          createdAtUtc: DateTime.utc(2026, 12, 1),
        ),
        _makeTournament(
          id: 'done-1',
          name: 'Copa Concluída',
          status: TournamentStatus.completed,
          createdAtUtc: DateTime.utc(2026, 11, 29),
        ),
      ]);
      expect(ctrlOpen.selectedTab, TournamentListTab.registrationOpen);

      final ctrlCompleted = TournamentsController();
      addTearDown(ctrlCompleted.dispose);
      ctrlCompleted.setTournamentsForTest([
        _makeTournament(
          id: 'done-1',
          name: 'Copa Concluída',
          status: TournamentStatus.completed,
          createdAtUtc: DateTime.utc(2026, 11, 29),
        ),
      ]);
      expect(ctrlCompleted.selectedTab, TournamentListTab.completed);
    });

    test('aba Todos ordena Em Andamento -> Inscrições Abertas -> Concluídos (mais recente primeiro por grupo)', () {
      final controller = TournamentsController();
      addTearDown(controller.dispose);

      controller.setTournamentsForTest([
        _makeTournament(
          id: 'done-newer',
          name: 'Concluído Novo',
          status: TournamentStatus.completed,
          createdAtUtc: DateTime.utc(2026, 12, 2),
        ),
        _makeTournament(
          id: 'open-1',
          name: 'Aberta 1',
          status: TournamentStatus.registrationOpen,
          createdAtUtc: DateTime.utc(2026, 11, 28),
        ),
        _makeTournament(
          id: 'draft-1',
          name: 'Draft 1',
          status: TournamentStatus.drafting,
          createdAtUtc: DateTime.utc(2026, 11, 27),
        ),
        _makeTournament(
          id: 'playoffs-newer',
          name: 'Playoffs Novo',
          status: TournamentStatus.playoffs,
          createdAtUtc: DateTime.utc(2026, 12, 1),
        ),
      ]);

      controller.setTab(TournamentListTab.all);
      expect(
        controller.filteredTournaments.map((t) => t.id).toList(),
        ['playoffs-newer', 'draft-1', 'open-1', 'done-newer'],
      );
    });

    test('sub-filtro de fase filtra na aba Em Andamento e limpa automaticamente ao trocar de aba', () {
      final controller = TournamentsController();
      addTearDown(controller.dispose);

      controller.setTournamentsForTest([
        _makeTournament(
          id: 'draft-1',
          name: 'Copa Draft',
          status: TournamentStatus.drafting,
          createdAtUtc: DateTime.utc(2026, 12, 2),
        ),
        _makeTournament(
          id: 'groups-1',
          name: 'Copa Grupos',
          status: TournamentStatus.groupStage,
          createdAtUtc: DateTime.utc(2026, 12, 1),
        ),
        _makeTournament(
          id: 'playoffs-1',
          name: 'Copa Playoffs',
          status: TournamentStatus.playoffs,
          createdAtUtc: DateTime.utc(2026, 11, 30),
        ),
        _makeTournament(
          id: 'done-1',
          name: 'Copa Concluída',
          status: TournamentStatus.completed,
          createdAtUtc: DateTime.utc(2026, 11, 29),
        ),
      ]);

      controller.setInProgressPhaseFilter(TournamentStatus.drafting);
      expect(controller.filteredTournaments.map((t) => t.id).toList(), ['draft-1']);

      controller.setInProgressPhaseFilter(TournamentStatus.groupStage);
      expect(controller.filteredTournaments.map((t) => t.id).toList(), ['groups-1']);

      controller.setTab(TournamentListTab.completed);
      expect(controller.selectedInProgressPhase, isNull);
      expect(controller.filteredTournaments.map((t) => t.id).toList(), ['done-1']);
    });

    test('contadores por aba refletem busca textual atual', () {
      final controller = TournamentsController();
      addTearDown(controller.dispose);

      controller.setTournamentsForTest([
        _makeTournament(
          id: 'tsurus-draft',
          name: 'Tsurus Cup Draft',
          status: TournamentStatus.drafting,
          createdAtUtc: DateTime.utc(2026, 12, 2),
        ),
        _makeTournament(
          id: 'other-playoffs',
          name: 'Liga Alpha',
          status: TournamentStatus.playoffs,
          createdAtUtc: DateTime.utc(2026, 12, 1),
        ),
        _makeTournament(
          id: 'tsurus-done',
          name: 'Tsurus Cup 1',
          status: TournamentStatus.completed,
          createdAtUtc: DateTime.utc(2026, 11, 20),
        ),
      ]);

      controller.searchController.text = 'Tsurus';
      controller.onSearchSubmitted('Tsurus');

      expect(controller.countForTab(TournamentListTab.inProgress), 1);
      expect(controller.countForTab(TournamentListTab.registrationOpen), 0);
      expect(controller.countForTab(TournamentListTab.completed), 1);
      expect(controller.countForTab(TournamentListTab.all), 2);
    });
  });
}
