import 'package:flutter/material.dart';

enum CardType {
  increaseDamage,
  moreBalls,
  fasterBall,
  healPlayer,
  slowBall,
  shield,
  increasePlayerSpeed,
}

class CardData {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final CardType type;

  const CardData({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.type,
  });
}

class CardDataList {
  static const List<CardData> allCards = [
    CardData(
      id: 'increase_damage',
      name: '增强伤害',
      description: '增加下次扣血量',
      icon: Icons.flash_on,
      color: Colors.orange,
      type: CardType.increaseDamage,
    ),
    CardData(
      id: 'more_balls',
      name: '多重球',
      description: '分裂出更多球',
      icon: Icons.blur_on,
      color: Colors.purple,
      type: CardType.moreBalls,
    ),
    CardData(
      id: 'faster_ball',
      name: '极速',
      description: '球速大幅提升',
      icon: Icons.speed,
      color: Colors.red,
      type: CardType.fasterBall,
    ),
    CardData(
      id: 'heal_player',
      name: '生命恢复',
      description: '恢复20点生命值',
      icon: Icons.favorite,
      color: Colors.green,
      type: CardType.healPlayer,
    ),
    CardData(
      id: 'slow_ball',
      name: '时间减缓',
      description: '球速暂时变慢',
      icon: Icons.slow_motion_video,
      color: Colors.blue,
      type: CardType.slowBall,
    ),
    CardData(
      id: 'shield',
      name: '护盾',
      description: '抵挡一次伤害',
      icon: Icons.shield,
      color: Colors.cyan,
      type: CardType.shield,
    ),
    CardData(
      id: 'increase_player_speed',
      name: '加速',
      description: '提升移动速度',
      icon: Icons.directions_run,
      color: Colors.yellow,
      type: CardType.increasePlayerSpeed,
    ),
  ];

  static List<CardData> getRandomCards(int count) {
    final shuffled = List<CardData>.from(allCards)..shuffle();
    return shuffled.take(count).toList();
  }
}
