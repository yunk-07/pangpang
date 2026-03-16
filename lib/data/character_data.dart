import 'package:flutter/material.dart';

class CharacterData {
  final String id;
  final String name;
  final String description;
  final int maxHealth;
  final double moveSpeed;
  final double damage;
  final double maxStamina;
  final double staminaRecoveryRate;
  final double staminaCostPerMove;
  final int maxEnergy;
  final double energyRecoveryRate;
  final Color primaryColor;
  final Color secondaryColor;
  final IconData icon;

  const CharacterData({
    required this.id,
    required this.name,
    required this.description,
    required this.maxHealth,
    required this.moveSpeed,
    required this.damage,
    required this.maxStamina,
    required this.staminaRecoveryRate,
    required this.staminaCostPerMove,
    required this.maxEnergy,
    required this.energyRecoveryRate,
    required this.primaryColor,
    required this.secondaryColor,
    required this.icon,
  });
}

const List<CharacterData> characters = [
  CharacterData(
    id: 'warrior',
    name: '战士',
    description: '均衡型角色，各项能力平均',
    maxHealth: 100,
    moveSpeed: 300, // 默认移动速度
    damage: 10,
    maxStamina: 100,
    staminaRecoveryRate: 0.167,
    staminaCostPerMove: 0.5,
    maxEnergy: 100,
    energyRecoveryRate: 1.0,
    primaryColor: Color(0xFF87CEEB),
    secondaryColor: Color(0xFFB0E0E6),
    icon: Icons.shield,
  ),
  CharacterData(
    id: 'assassin',
    name: '刺客',
    description: '移动速度快，伤害高，但生命值较低',
    maxHealth: 80,
    moveSpeed: 300,
    damage: 15,
    maxStamina: 80,
    staminaRecoveryRate: 0.2,
    staminaCostPerMove: 0.3,
    maxEnergy: 80,
    energyRecoveryRate: 1.2,
    primaryColor: Color(0xFFDDA0DD),
    secondaryColor: Color(0xFFE6E6FA),
    icon: Icons.flash_on,
  ),
  CharacterData(
    id: 'tank',
    name: '坦克',
    description: '生命值高，防御能力强，移动较慢',
    maxHealth: 150,
    moveSpeed: 300,
    damage: 8,
    maxStamina: 120,
    staminaRecoveryRate: 0.25,
    staminaCostPerMove: 0.8,
    maxEnergy: 120,
    energyRecoveryRate: 0.8,
    primaryColor: Color(0xFF98FB98),
    secondaryColor: Color(0xFFAFEEEE),
    icon: Icons.security,
  ),
  CharacterData(
    id: 'mage',
    name: '法师',
    description: '能量恢复快，擅长使用技能',
    maxHealth: 90,
    moveSpeed: 300,
    damage: 12,
    maxStamina: 90,
    staminaRecoveryRate: 0.15,
    staminaCostPerMove: 0.6,
    maxEnergy: 70,
    energyRecoveryRate: 1.5,
    primaryColor: Color(0xFFFFD700),
    secondaryColor: Color(0xFFFFF8DC),
    icon: Icons.auto_awesome,
  ),
];

CharacterData getCharacterById(String id) {
  return characters.firstWhere(
    (c) => c.id == id,
    orElse: () => characters.first,
  );
}
