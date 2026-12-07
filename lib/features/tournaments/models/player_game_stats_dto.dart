import '../../draft/models/draft_player_dto.dart';
import '../../draft/models/draft_team_dto.dart';

/// Par imutável de Item Neutro + Encantamento/Buff da Jungle para um Tier específico.
class NeutralTierEntry {
  final int tierNumber;
  final String? neutralItem;
  final String? jungleBuff;
  final bool isLatest;

  const NeutralTierEntry({
    required this.tierNumber,
    this.neutralItem,
    this.jungleBuff,
    this.isLatest = false,
  });

  bool get hasAny =>
      (neutralItem != null && neutralItem!.trim().isNotEmpty) ||
      (jungleBuff != null && jungleBuff!.trim().isNotEmpty);
}

/// DTO de estatísticas de um jogador no mapa (Tournaments.Contracts/Replay/PlayerMatchStatsDto).
class PlayerGameStatsDto {
  final String playerId;
  final String teamId;
  final int heroId;
  final String? heroName;
  final int kills;
  final int deaths;
  final int assists;
  final int netWorth;
  final int goldPerMinute;
  final int experiencePerMinute;
  final List<int> itemIds;
  final List<String> itemNames;
  final List<String> backpackNames;
  final String? neutralItem;
  final List<String>? _neutralItems;
  final String? jungleBuff;
  final List<String>? _jungleBuffs;
  final bool hasAghanimScepter;
  final bool hasAghanimShard;
  final int wardsPlaced;
  final int wardsDestroyed;
  final int towerDamage;
  final int heroDamage;
  final int heroHealing;
  final String? playerName;
  final String? steamName;

  List<String> get neutralItems => _neutralItems ?? const [];
  List<String> get jungleBuffs => _jungleBuffs ?? const [];

  const PlayerGameStatsDto({
    required this.playerId,
    required this.teamId,
    required this.heroId,
    this.heroName,
    this.kills = 0,
    this.deaths = 0,
    this.assists = 0,
    this.netWorth = 0,
    this.goldPerMinute = 0,
    this.experiencePerMinute = 0,
    this.itemIds = const [],
    this.itemNames = const [],
    this.backpackNames = const [],
    this.neutralItem,
    List<String>? neutralItems = const [],
    this.jungleBuff,
    List<String>? jungleBuffs = const [],
    this.hasAghanimScepter = false,
    this.hasAghanimShard = false,
    this.wardsPlaced = 0,
    this.wardsDestroyed = 0,
    this.towerDamage = 0,
    this.heroDamage = 0,
    this.heroHealing = 0,
    this.playerName,
    this.steamName,
  })  : _neutralItems = neutralItems,
        _jungleBuffs = jungleBuffs;

  factory PlayerGameStatsDto.fromJson(Map<String, dynamic> json) {
    return PlayerGameStatsDto(
      playerId: json['playerId']?.toString() ?? '',
      teamId: json['teamId']?.toString() ?? '',
      heroId: _readInt(json['heroId']),
      heroName: json['heroName']?.toString(),
      kills: _readInt(json['kills']),
      deaths: _readInt(json['deaths']),
      assists: _readInt(json['assists']),
      netWorth: _readInt(json['netWorth']),
      goldPerMinute: _readInt(json['goldPerMinute']),
      experiencePerMinute: _readInt(json['experiencePerMinute']),
      itemIds: _readIntList(json['itemIds']),
      itemNames: _readStringList(json['itemNames']),
      backpackNames: _readStringList(json['backpackNames']),
      neutralItem: json['neutralItem']?.toString(),
      neutralItems: _readStringList(json['neutralItems']),
      jungleBuff: json['jungleBuff']?.toString(),
      jungleBuffs: _readStringList(json['jungleBuffs']),
      hasAghanimScepter: json['hasAghanimScepter'] == true,
      hasAghanimShard: json['hasAghanimShard'] == true,
      wardsPlaced: _readInt(json['wardsPlaced']),
      wardsDestroyed: _readInt(json['wardsDestroyed']),
      towerDamage: _readInt(json['towerDamage']),
      heroDamage: _readInt(json['heroDamage']),
      heroHealing: _readInt(json['heroHealing']),
      playerName: json['playerName']?.toString(),
      steamName: json['steamName']?.toString(),
    );
  }

  static int _readInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static List<int> _readIntList(dynamic raw) {
    if (raw is! List) return const <int>[];
    return raw
        .map((e) => e is num ? e.toInt() : int.tryParse(e.toString()))
        .whereType<int>()
        .toList();
  }

  static List<String> _readStringList(dynamic raw) {
    if (raw is! List) return const <String>[];
    return raw.map((e) => e.toString()).toList();
  }

  String get kdaFormatted => '$kills / $deaths / $assists';

  /// Retorna o Net Worth formatado sem sufixo (ex: 16.380 ou 25.545)
  String get formattedNetWorth => _formatIntWithDots(netWorth);

  /// Dano a heróis formatado com separador de milhar
  String get formattedHeroDamage => _formatIntWithDots(heroDamage);

  /// Dano a torres formatado com separador de milhar
  String get formattedTowerDamage => _formatIntWithDots(towerDamage);

  /// Cura formatada com separador de milhar
  String get formattedHeroHealing => _formatIntWithDots(heroHealing);

  static String _formatIntWithDots(int value) {
    if (value <= 0) return '0';
    final str = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }

  double get kdaRatio => deaths == 0 ? (kills + assists).toDouble() : (kills + assists) / deaths;

  /// Retorna o item neutro ativo mais recente (com fallback para a lista histórica)
  String? get effectiveNeutralItem =>
      (neutralItem != null && neutralItem!.isNotEmpty)
          ? neutralItem
          : (neutralItems.isNotEmpty ? neutralItems.last : null);

  /// Retorna o encantamento/buff de jungle ativo mais recente (com fallback para a lista histórica)
  String? get effectiveJungleBuff =>
      (jungleBuff != null && jungleBuff!.isNotEmpty)
          ? jungleBuff
          : (jungleBuffs.isNotEmpty ? jungleBuffs.last : null);

  /// Sequência cronológica completa dos 4 Tiers da Jungle (Item Neutro + Buff casados por Tier).
  /// Exibe sempre os 4 slots canônicos (ou 5 se chegar ao Tier 5), mantendo consistência com os 6 slots do inventário e 3 da mochila.
  List<NeutralTierEntry> get neutralTierProgression {
    final List<String> neutrals = neutralItems.isNotEmpty
        ? neutralItems
        : (effectiveNeutralItem != null ? [effectiveNeutralItem!] : const []);
    final List<String> buffs = jungleBuffs.isNotEmpty
        ? jungleBuffs
        : (effectiveJungleBuff != null ? [effectiveJungleBuff!] : const []);

    final int dataCount =
        neutrals.length > buffs.length ? neutrals.length : buffs.length;
    final int totalSlots = dataCount > 4 ? dataCount : 4;

    return List.generate(totalSlots, (idx) {
      final String? nItem = idx < neutrals.length ? neutrals[idx] : null;
      final String? jBuff = idx < buffs.length ? buffs[idx] : null;
      return NeutralTierEntry(
        tierNumber: idx + 1,
        neutralItem: nItem,
        jungleBuff: jBuff,
        isLatest: dataCount > 0 && idx == dataCount - 1,
      );
    });
  }

  /// Resolve o nome de exibição do jogador conforme o modo ativo (Torneio vs Steam)
  String resolveDisplayName({
    List<DraftTeamDto>? draftTeams,
    required String? teamId,
    required int playerIndex,
    required bool useSteamName,
  }) {
    DraftPlayerDto? draftPlayer;
    if (draftTeams != null && draftTeams.isNotEmpty) {
      for (final team in draftTeams) {
        for (final starter in team.starters) {
          if (starter.id == playerId) {
            draftPlayer = starter;
            break;
          }
        }
        if (draftPlayer != null) break;
        for (final reserve in team.reserves) {
          if (reserve.id == playerId) {
            draftPlayer = reserve;
            break;
          }
        }
        if (draftPlayer != null) break;
      }

      if (draftPlayer == null && teamId != null) {
        for (final t in draftTeams) {
          if (t.id == teamId) {
            if (playerIndex >= 0 && playerIndex < t.starters.length) {
              draftPlayer = t.starters[playerIndex];
            } else {
              final rIdx = playerIndex - t.starters.length;
              if (rIdx >= 0 && rIdx < t.reserves.length) {
                draftPlayer = t.reserves[rIdx];
              }
            }
            break;
          }
        }
      }
    }

    if (useSteamName) {
      if (steamName != null && steamName!.trim().isNotEmpty) {
        return steamName!;
      }
      if (draftPlayer != null && draftPlayer.name.trim().isNotEmpty) {
        return draftPlayer.name;
      }
      if (playerName != null && playerName!.trim().isNotEmpty) {
        return playerName!;
      }
      return 'Jogador ${playerIndex + 1}';
    }

    if (playerName != null && playerName!.trim().isNotEmpty) {
      return playerName!;
    }
    if (draftPlayer != null && draftPlayer.name.trim().isNotEmpty) {
      return draftPlayer.name;
    }
    return 'Jogador ${playerIndex + 1}';
  }
}

