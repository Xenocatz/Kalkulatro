import 'package:flutter/material.dart';

enum PerkType {
  ruleBreaker,
  greedyBilly,
  doubleJeopardy,
  healingHands,
  enlightenedSight,
  lifeInsurance,
  theTwin,
  injuryTime,
  healthyDiet,
  holyShield,
  theManipulator,
  reTarget,
}

class Perk {
  const Perk({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.type,
    required this.icon,
    this.svgAssetPath,
    this.rarity,
    this.isOneTimeUse = false,
    this.isConsumed = false,
  });

  final String id;
  final String name;
  final String description;
  final int price;
  final PerkType type;
  final IconData icon;
  final String? svgAssetPath;
  final String? rarity;
  final bool isOneTimeUse;
  final bool isConsumed;

  Perk copyWith({
    String? id,
    String? name,
    String? description,
    int? price,
    PerkType? type,
    IconData? icon,
    String? svgAssetPath,
    String? rarity,
    bool? isOneTimeUse,
    bool? isConsumed,
  }) {
    return Perk(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      svgAssetPath: svgAssetPath ?? this.svgAssetPath,
      rarity: rarity ?? this.rarity,
      isOneTimeUse: isOneTimeUse ?? this.isOneTimeUse,
      isConsumed: isConsumed ?? this.isConsumed,
    );
  }
}

class ShopItem {
  const ShopItem({
    required this.id,
    required this.perk,
    required this.purchased,
  });

  final String id;
  final Perk perk;
  final bool purchased;

  ShopItem copyWith({bool? purchased}) {
    return ShopItem(id: id, perk: perk, purchased: purchased ?? this.purchased);
  }
}
