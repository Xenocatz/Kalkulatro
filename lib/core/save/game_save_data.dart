import '../game/bonus_objective.dart';
import '../game/calculator_profile.dart';
import '../game/game_status.dart';
import '../game/perk.dart';

class BonusObjectiveSaveData {
  const BonusObjectiveSaveData({
    required this.id,
    required this.title,
    required this.description,
    required this.rewardMoney,
    required this.type,
    required this.completed,
  });

  final String id;
  final String title;
  final String description;
  final int rewardMoney;
  final BonusObjectiveType type;
  final bool completed;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'rewardMoney': rewardMoney,
      'type': type.name,
      'completed': completed,
    };
  }

  factory BonusObjectiveSaveData.fromJson(Map<String, dynamic> json) {
    return BonusObjectiveSaveData(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      rewardMoney: json['rewardMoney'] as int,
      type: BonusObjectiveType.values.firstWhere(
        (value) => value.name == json['type'],
      ),
      completed: json['completed'] as bool? ?? false,
    );
  }

  BonusObjective toBonusObjective() {
    return BonusObjective(
      id: id,
      title: title,
      description: description,
      rewardMoney: rewardMoney,
      type: type,
      completed: completed,
    );
  }

  factory BonusObjectiveSaveData.fromBonusObjective(BonusObjective objective) {
    return BonusObjectiveSaveData(
      id: objective.id,
      title: objective.title,
      description: objective.description,
      rewardMoney: objective.rewardMoney,
      type: objective.type,
      completed: objective.completed,
    );
  }
}

class ShopItemSaveData {
  const ShopItemSaveData({
    required this.id,
    required this.perkId,
    required this.purchased,
  });

  final String id;
  final String perkId;
  final bool purchased;

  Map<String, dynamic> toJson() {
    return {'id': id, 'perkId': perkId, 'purchased': purchased};
  }

  factory ShopItemSaveData.fromJson(Map<String, dynamic> json) {
    return ShopItemSaveData(
      id: json['id'] as String,
      perkId: json['perkId'] as String,
      purchased: json['purchased'] as bool? ?? false,
    );
  }

  factory ShopItemSaveData.fromShopItem(ShopItem item) {
    return ShopItemSaveData(
      id: item.id,
      perkId: item.perk.id,
      purchased: item.purchased,
    );
  }
}

class GameSaveData {
  const GameSaveData({
    required this.id,
    required this.savedAt,
    required this.currentStage,
    required this.money,
    required this.currentLives,
    required this.maxLives,
    required this.selectedCalculator,
    required this.selectedDifficultyName,
    required this.ownedPerkIds,
    required this.shopRerollCost,
    required this.shopRerollCountThisShop,
    required this.firstShopRerollUsed,
    required this.target,
    required this.availableNumbers,
    required this.availableOperators,
    required this.activeBonusObjectives,
    required this.remainingTimeSeconds,
    required this.timeLimitSeconds,
    required this.gamePhase,
    required this.isBossStage,
    required this.clearedRounds,
    required this.shopInventory,
    required this.currentInputTokens,
    required this.bonusObjectives,
    required this.extraTimeLimitBonus,
    required this.twoDigitUsesPerRound,
    required this.remainingTwoDigitUsesThisRound,
    List<String> unlockedExtraOperatorIds = const [],
    List<String>? unlockedExtraOperators,
  }) : unlockedExtraOperatorIds =
           unlockedExtraOperators ?? unlockedExtraOperatorIds;

  final String id;
  final DateTime savedAt;
  final int currentStage;
  final int money;
  final int currentLives;
  final int maxLives;
  final CalculatorType selectedCalculator;
  final String selectedDifficultyName;
  final List<String> ownedPerkIds;
  final int shopRerollCost;
  final int shopRerollCountThisShop;
  final bool firstShopRerollUsed;
  final int target;
  final List<int> availableNumbers;
  final List<String> availableOperators;
  final List<BonusObjectiveSaveData> activeBonusObjectives;
  final int remainingTimeSeconds;
  final int timeLimitSeconds;
  final GamePhase gamePhase;
  final bool isBossStage;
  final int clearedRounds;
  final List<ShopItemSaveData> shopInventory;
  final List<String> currentInputTokens;
  final List<String> bonusObjectives;
  final int extraTimeLimitBonus;
  final int twoDigitUsesPerRound;
  final int remainingTwoDigitUsesThisRound;
  final List<String> unlockedExtraOperatorIds;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'savedAt': savedAt.toIso8601String(),
      'currentStage': currentStage,
      'money': money,
      'currentLives': currentLives,
      'maxLives': maxLives,
      'selectedCalculator': selectedCalculator.name,
      'selectedDifficultyName': selectedDifficultyName,
      'ownedPerkIds': ownedPerkIds,
      'shopRerollCost': shopRerollCost,
      'shopRerollCountThisShop': shopRerollCountThisShop,
      'firstShopRerollUsed': firstShopRerollUsed,
      'target': target,
      'availableNumbers': availableNumbers,
      'availableOperators': availableOperators,
      'activeBonusObjectives': activeBonusObjectives
          .map((objective) => objective.toJson())
          .toList(growable: false),
      'remainingTimeSeconds': remainingTimeSeconds,
      'timeLimitSeconds': timeLimitSeconds,
      'gamePhase': gamePhase.name,
      'isBossStage': isBossStage,
      'clearedRounds': clearedRounds,
      'shopInventory': shopInventory
          .map((item) => item.toJson())
          .toList(growable: false),
      'currentInputTokens': currentInputTokens,
      'bonusObjectives': bonusObjectives,
      'extraTimeLimitBonus': extraTimeLimitBonus,
      'twoDigitUsesPerRound': twoDigitUsesPerRound,
      'remainingTwoDigitUsesThisRound': remainingTwoDigitUsesThisRound,
      'unlockedExtraOperatorIds': unlockedExtraOperatorIds,
    };
  }

  factory GameSaveData.fromJson(Map<String, dynamic> json) {
    return GameSaveData(
      id: json['id'] as String,
      savedAt: DateTime.parse(json['savedAt'] as String),
      currentStage: json['currentStage'] as int,
      money: json['money'] as int,
      currentLives: json['currentLives'] as int,
      maxLives: json['maxLives'] as int,
      selectedCalculator: CalculatorType.values.firstWhere(
        (value) => value.name == json['selectedCalculator'],
      ),
      selectedDifficultyName:
          json['selectedDifficultyName'] as String? ?? 'Rookie',
      ownedPerkIds: (json['ownedPerkIds'] as List<dynamic>)
          .map((item) => item as String)
          .toList(growable: false),
      shopRerollCost: json['shopRerollCost'] as int? ?? 2,
      shopRerollCountThisShop: json['shopRerollCountThisShop'] as int? ?? 0,
      firstShopRerollUsed: json['firstShopRerollUsed'] as bool? ?? false,
      target: json['target'] as int,
      availableNumbers: (json['availableNumbers'] as List<dynamic>)
          .map((item) => item as int)
          .toList(growable: false),
      availableOperators: (json['availableOperators'] as List<dynamic>)
          .map((item) => item as String)
          .toList(growable: false),
      activeBonusObjectives: (json['activeBonusObjectives'] as List<dynamic>)
          .map(
            (item) =>
                BonusObjectiveSaveData.fromJson(item as Map<String, dynamic>),
          )
          .toList(growable: false),
      remainingTimeSeconds: json['remainingTimeSeconds'] as int,
      timeLimitSeconds: json['timeLimitSeconds'] as int,
      gamePhase: GamePhase.values.firstWhere(
        (value) => value.name == json['gamePhase'],
      ),
      isBossStage: json['isBossStage'] as bool? ?? false,
      clearedRounds: json['clearedRounds'] as int? ?? 0,
      shopInventory: (json['shopInventory'] as List<dynamic>? ?? const [])
          .map(
            (item) => ShopItemSaveData.fromJson(item as Map<String, dynamic>),
          )
          .toList(growable: false),
      currentInputTokens:
          (json['currentInputTokens'] as List<dynamic>? ?? const [])
              .map((item) => item as String)
              .toList(growable: false),
      bonusObjectives: (json['bonusObjectives'] as List<dynamic>? ?? const [])
          .map((item) => item as String)
          .toList(growable: false),
      extraTimeLimitBonus: json['extraTimeLimitBonus'] as int? ?? 0,
      twoDigitUsesPerRound: json['twoDigitUsesPerRound'] as int? ?? 0,
      remainingTwoDigitUsesThisRound:
          json['remainingTwoDigitUsesThisRound'] as int? ?? 0,
      unlockedExtraOperatorIds:
          (json['unlockedExtraOperatorIds'] as List<dynamic>? ??
                  json['unlockedExtraOperators'] as List<dynamic>? ??
                  const [])
              .map((item) => item as String)
              .toList(growable: false),
    );
  }
}
