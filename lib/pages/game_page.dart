import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:vibration/vibration.dart';
import '../data/card_data.dart';
import '../data/character_data.dart';
import '../data/cyber_hp_bar_painter.dart';
import '../utils/page_transitions.dart';
import 'end_page.dart';

class Particle {
  double x;
  double y;
  double vx;
  double vy;
  double life;

  Particle(this.x, this.y)
    : vx = (Random().nextDouble() - 0.5) * 8,
      vy = (Random().nextDouble() - 0.5) * 8,
      life = 1;

  void update() {
    x += vx;
    y += vy;
    life -= 0.03;
  }
}

class HitEffect {
  double x;
  double y;
  double radius;
  double life;

  HitEffect(this.x, this.y) : radius = 10, life = 1.0;

  void update() {
    radius += 8;
    life -= 0.08;
  }
}

class FloatText {
  double x;
  double y;
  String text;
  Color color;
  double life;
  double vy;

  FloatText(this.x, this.y, this.text, this.color) : life = 1.0, vy = -2.0;

  void update() {
    y += vy;
    life -= 0.016;
  }
}

class Ball {
  double x;
  double y;
  double vx;
  double vy;
  bool active;
  bool hasExtraDamage;

  Ball({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    this.active = true,
    this.hasExtraDamage = false,
  });
}

class Trail {
  double x;
  double y;
  double life;
  bool isFireTrail;

  Trail(this.x, this.y, {this.isFireTrail = false}) : life = 1;

  void update() {
    life -= 0.05;
  }
}

class GamePage extends StatefulWidget {
  final CharacterData character;

  const GamePage({super.key, required this.character});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage>
    with SingleTickerProviderStateMixin {
  late Ticker ticker;

  final random = Random();

  List<Ball> balls = [];
  double paddleX = 0;
  double aiX = 0;

  static const double maxPaddleWidth = 120;
  static const double minPaddleWidth = 40;
  static const int defaultHealth = 100;
  double get paddleWidth =>
      minPaddleWidth +
      (playerHealth / defaultHealth) * (maxPaddleWidth - minPaddleWidth);
  double get aiPaddleWidth =>
      minPaddleWidth +
      (enemyHealth / defaultHealth) * (maxPaddleWidth - minPaddleWidth);

  int playerHealth = 100;
  int enemyHealth = 100;
  int energy = 0;
  int maxEnergyValue = 100;

  double stamina = 100;
  double maxStaminaValue = 100;
  double basePlayerSpeed = 100;
  double staminaRecoveryRateValue = 0.167;
  double staminaRecoveryDelayValue = 60;
  double staminaCostPerMoveValue = 0.5;
  double speedMultiplier = 1.0;
  bool isMoving = false;
  int lastMoveTime = 0;
  double targetPaddleX = 0;
  int staminaRecoveryStartTime = 0;

  bool started = false;

  Size size = Size.zero;

  List<Particle> particles = [];
  List<Trail> trails = [];
  List<HitEffect> hitEffects = [];
  List<FloatText> floatTexts = [];

  double uiPulse = 0;
  int energyTick = 0;

  bool playerHit = false;
  bool enemyHit = false;
  int lastHitTime = 0;
  bool isPaused = false;
  List<CardData> availableCards = [];
  int extraBalls = 0;
  double ballSpeedMultiplier = 1.0;
  bool hasShield = false;

  @override
  void initState() {
    super.initState();

    ticker = createTicker((_) {
      updateGame();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) {
          startGame();
        }
      });
    });
  }

  void startGame() {
    size = MediaQuery.of(context).size;

    paddleX = size.width / 2 - paddleWidth / 2;
    targetPaddleX = paddleX;
    aiX = size.width / 2 - aiPaddleWidth / 2;

    resetBall();

    playerHealth = widget.character.maxHealth;
    enemyHealth = widget.character.maxHealth;
    energy = 0;
    maxEnergyValue = widget.character.maxEnergy;
    stamina = widget.character.maxStamina;
    maxStaminaValue = widget.character.maxStamina;
    basePlayerSpeed = widget.character.moveSpeed;
    staminaRecoveryRateValue = widget.character.staminaRecoveryRate;
    staminaRecoveryDelayValue = 60;
    staminaCostPerMoveValue = widget.character.staminaCostPerMove;

    started = true;

    ticker.start();
  }

  void resetBall() {
    balls.clear();
    balls.add(
      Ball(
        x: size.width / 2,
        y: size.height / 2,
        vx: (random.nextBool() ? 5 : -5) * ballSpeedMultiplier,
        vy: 6 * ballSpeedMultiplier,
      ),
    );

    for (int i = 0; i < extraBalls; i++) {
      final angleOffset = (random.nextDouble() - 0.5) * 0.5;
      final speed = ballSpeedMultiplier;
      final baseAngle = (random.nextBool() ? -1 : 1) * (6 * speed);
      final vx =
          (5 + random.nextDouble() * 3) * (random.nextBool() ? 1 : -1) * speed;
      final vy = (baseAngle + angleOffset * 10).clamp(-12.0, 12.0);
      balls.add(Ball(x: size.width / 2, y: size.height / 2, vx: vx, vy: vy));
    }
  }

  void vibrate(int ms) async {
    if (await Vibration.hasVibrator()) {
      Vibration.vibrate(duration: ms);
    }
  }

  void showCardSelection() {
    isPaused = true;
    ticker.stop();
    availableCards = CardDataList.getRandomCards(3);
    setState(() {});
  }

  void applyCardEffect(CardData card) {
    switch (card.type) {
      case CardType.increaseDamage:
        for (var ball in balls) {
          ball.hasExtraDamage = true;
        }
        break;
      case CardType.moreBalls:
        extraBalls += 1;
        _addExtraBall();
        break;
      case CardType.fasterBall:
        ballSpeedMultiplier *= 1.3;
        _applySpeedToBalls();
        break;
      case CardType.healPlayer:
        playerHealth = (playerHealth + 20).clamp(0, 100);
        break;
      case CardType.slowBall:
        ballSpeedMultiplier *= 0.7;
        _applySpeedToBalls();
        break;
      case CardType.shield:
        hasShield = true;
        break;
      case CardType.increasePlayerSpeed:
        speedMultiplier += 0.3;
        break;
    }

    energy = 0;
    isPaused = false;
    ticker.start();
    setState(() {});
  }

  void _addExtraBall() {
    if (balls.isEmpty) return;
    final firstBall = balls.first;
    final angleOffset = (random.nextDouble() - 0.5) * 0.5;
    final speed = ballSpeedMultiplier;
    final baseAngle = (random.nextBool() ? -1 : 1) * (6 * speed);
    final vx =
        (5 + random.nextDouble() * 3) * (random.nextBool() ? 1 : -1) * speed;
    final vy = (baseAngle + angleOffset * 10).clamp(-12.0, 12.0);
    balls.add(
      Ball(
        x: firstBall.x,
        y: firstBall.y,
        vx: vx,
        vy: vy,
        hasExtraDamage: firstBall.hasExtraDamage,
      ),
    );
  }

  void _applySpeedToBalls() {
    for (var ball in balls) {
      if (ball.vx > 0) {
        ball.vx = ball.vx.abs() * ballSpeedMultiplier;
      } else {
        ball.vx = -ball.vx.abs() * ballSpeedMultiplier;
      }
      if (ball.vy > 0) {
        ball.vy = ball.vy.abs() * ballSpeedMultiplier;
      } else {
        ball.vy = -ball.vy.abs() * ballSpeedMultiplier;
      }
    }
  }

  Widget cardSelectionOverlay() {
    if (!isPaused || availableCards.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      color: Color.lerp(Colors.black, Colors.transparent, 0.2)!,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              '选择卡牌',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                shadows: [Shadow(color: Colors.cyan, blurRadius: 20)],
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children:
                  availableCards.map((card) {
                    return GestureDetector(
                      onTap: () => applyCardEffect(card),
                      child: Container(
                        width: 100,
                        height: 140,
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(color: card.color, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  Color.lerp(
                                    card.color,
                                    Colors.transparent,
                                    0.5,
                                  )!,
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(card.icon, color: card.color, size: 40),
                            const SizedBox(height: 10),
                            Text(
                              card.name,
                              style: TextStyle(
                                color: card.color,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              card.description,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void spawnParticles(double x, double y, Color color) {
    for (int i = 0; i < 20; i++) {
      particles.add(Particle(x, y));
    }
  }

  void spawnHitEffect(double x, double y) {
    hitEffects.add(HitEffect(x, y));
  }

  void spawnFloatText(double x, double y, String text, Color color) {
    floatTexts.add(FloatText(x, y, text, color));
  }

  void updateGame() {
    if (!started) return;

    uiPulse += 0.05;

    int hitCheckTime = DateTime.now().millisecondsSinceEpoch;
    if (hitCheckTime - lastHitTime > 200) {
      playerHit = false;
      enemyHit = false;
    }

    energyTick++;
    if (energyTick >= 60) {
      energyTick = 0;
      energy += 1;
      if (energy >= maxEnergyValue) {
        energy = maxEnergyValue;
        showCardSelection();
      }
    }

    int currentTime = DateTime.now().millisecondsSinceEpoch;
    if (currentTime - lastMoveTime > 200) {
      isMoving = false;
    }

    if (!isMoving && currentTime - lastMoveTime > staminaRecoveryDelayValue) {
      stamina += staminaRecoveryRateValue;
    }
    stamina = stamina.clamp(0, maxStaminaValue);

    updatePaddlePosition();

    for (var ball in balls) {
      if (!ball.active) continue;

      ball.x += ball.vx;
      ball.y += ball.vy;

      trails.add(Trail(ball.x, ball.y, isFireTrail: ball.hasExtraDamage));

      if (ball.x <= 0 || ball.x >= size.width - 20) {
        ball.vx *= -1;
        spawnParticles(ball.x, ball.y, Colors.cyanAccent);
        vibrate(10);
      }

      double aiPaddleTop = 80;
      double aiPaddleBottom = aiPaddleTop + 18;
      if (ball.y <= aiPaddleBottom &&
          ball.y >= aiPaddleTop - 10 &&
          ball.x >= aiX - 10 &&
          ball.x <= aiX + aiPaddleWidth + 10 &&
          ball.vy < 0) {
        double hit = (ball.x - aiX) / aiPaddleWidth - 0.5;
        ball.vx = hit * 12;
        ball.vy = ball.vy.abs();
        spawnParticles(ball.x, ball.y, Colors.cyanAccent);
        spawnFloatText(ball.x, ball.y - 20, '挡到了!', const Color(0xFF00FFFF));
        vibrate(15);
      }

      double playerPaddleTop = size.height - 18 - 60;
      double playerPaddleBottom = size.height - 60;
      if (ball.y >= playerPaddleTop - 10 &&
          ball.y <= playerPaddleBottom + 10 &&
          ball.x >= paddleX - 10 &&
          ball.x <= paddleX + paddleWidth + 10 &&
          ball.vy > 0) {
        double hit = (ball.x - paddleX) / paddleWidth - 0.5;
        ball.vx = hit * 12;
        ball.vy = -ball.vy.abs();
        spawnParticles(ball.x, ball.y, Colors.pinkAccent);
        spawnFloatText(ball.x, ball.y + 20, '+10', const Color(0xFFFF00FF));
        energy += 10;
        if (energy >= maxEnergyValue) {
          energy = maxEnergyValue;
          showCardSelection();
        }
        vibrate(20);
      }

      if (ball.y > size.height) {
        ball.active = false;
        if (hasShield) {
          hasShield = false;
          spawnHitEffect(ball.x, size.height - 50);
          spawnFloatText(
            ball.x,
            size.height - 80,
            '护盾',
            const Color(0xFF00FFFF),
          );
          vibrate(30);
          energy += 10;
        } else {
          int damage = 10;
          if (ball.hasExtraDamage) {
            damage += 5;
            ball.hasExtraDamage = false;
          }
          playerHealth -= damage;
          playerHit = true;
          lastHitTime = DateTime.now().millisecondsSinceEpoch;
          spawnHitEffect(ball.x, size.height - 50);
          spawnFloatText(ball.x, size.height - 80, '-$damage', Colors.red);
          vibrate(50);
          energy += 10;
        }
        if (energy >= maxEnergyValue) {
          energy = maxEnergyValue;
          showCardSelection();
        }
      }

      if (ball.y < 0) {
        int damage = 10;
        if (ball.hasExtraDamage) {
          damage += 5;
          ball.hasExtraDamage = false;
        }
        enemyHealth -= damage;
        enemyHit = true;
        lastHitTime = DateTime.now().millisecondsSinceEpoch;
        spawnHitEffect(ball.x, 80);
        spawnFloatText(ball.x, 100, '-$damage', Colors.orange);
        energy += 20;
        if (energy >= maxEnergyValue) {
          energy = maxEnergyValue;
          showCardSelection();
        }
        vibrate(50);

        if (enemyHealth <= 0) {
          ticker.stop();
          vibrate(100);
          Navigator.push(context, DoorPageRoute(page: const EndPage()));
          started = false;
        } else {
          ball.active = false;
        }
      }
    }

    balls.removeWhere((b) => !b.active);
    if (balls.isEmpty) {
      resetBall();
    }

    if (trails.length > 25) {
      trails.removeAt(0);
    }

    double target = balls.isNotEmpty ? balls.first.x : size.width / 2;
    aiX += (target - aiX - aiPaddleWidth / 2) * 0.07;
    aiX = aiX.clamp(0, size.width - aiPaddleWidth);

    particles.removeWhere((p) => p.life <= 0);
    for (var p in particles) {
      p.update();
    }

    trails.removeWhere((t) => t.life <= 0);
    for (var t in trails) {
      t.update();
    }

    hitEffects.removeWhere((h) => h.life <= 0);
    for (var h in hitEffects) {
      h.update();
    }

    floatTexts.removeWhere((t) => t.life <= 0);
    for (var t in floatTexts) {
      t.update();
    }

    if (playerHealth <= 0) {
      ticker.stop();
      vibrate(100);
      Navigator.push(context, DoorPageRoute(page: const EndPage()));
      started = false;
    }

    setState(() {});
  }

  void movePaddleTo(double x) {
    targetPaddleX = x - paddleWidth / 2;
    targetPaddleX = targetPaddleX.clamp(0, size.width - paddleWidth);
    isMoving = true;
    lastMoveTime = DateTime.now().millisecondsSinceEpoch;
  }

  double getCurrentPlayerSpeed() {
    double staminaRatio = maxStaminaValue > 0 ? stamina / maxStaminaValue : 1.0;

    double speedPercent;
    if (staminaRatio >= 0.8) {
      speedPercent = 1.0;
    } else if (staminaRatio >= 0.5) {
      speedPercent = 0.8;
    } else if (staminaRatio >= 0.3) {
      speedPercent = 0.6;
    } else if (staminaRatio >= 0.1) {
      speedPercent = 0.3;
    } else {
      speedPercent = 0.1;
    }

    return basePlayerSpeed * speedMultiplier * speedPercent;
  }

  void updatePaddlePosition() {
    double currentSpeed = getCurrentPlayerSpeed();
    double prevPaddleX = paddleX;
    double diff = targetPaddleX - paddleX;
    double staminaRatio = maxStaminaValue > 0 ? stamina / maxStaminaValue : 1.0;

    if (diff.abs() > 1) {
      if (staminaRatio >= 0.8) {
        paddleX = targetPaddleX;
      } else {
        paddleX += diff.sign * currentSpeed * 0.016;
      }

      double actualMoveDistance = (paddleX - prevPaddleX).abs();
      if (actualMoveDistance > 1 && stamina > 0) {
        stamina -= actualMoveDistance * staminaCostPerMoveValue / 10;
        stamina = stamina.clamp(0, maxStaminaValue);
      }

      isMoving = true;
      lastMoveTime = DateTime.now().millisecondsSinceEpoch;
    }
    paddleX = paddleX.clamp(0, size.width - paddleWidth);
  }

  Widget neonBar(Color color, bool isHit) {
    double glow = (sin(uiPulse) + 1) / 2;
    double hitGlow = isHit ? 1.5 : 1.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      width: paddleWidth,
      height: 18,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        color: isHit ? Colors.white : color,
        boxShadow: [
          BoxShadow(
            color:
                Color.lerp(
                  color,
                  Colors.transparent,
                  0.3 - glow * 0.3 * hitGlow,
                )!,
            blurRadius: (20 + glow * 20) * hitGlow,
            spreadRadius: 2 * hitGlow,
          ),
        ],
      ),
    );
  }

  Widget energyBar() {
    return Positioned(
      right: 20,
      top: size.height / 2 - 150,
      child: RepaintBoundary(
        child: CyberEnergyBar(
          currentEnergy: energy,
          maxEnergy: maxEnergyValue,
          width: 20,
          height: 300,
        ),
      ),
    );
  }

  Widget staminaBar() {
    return Positioned(
      left: 20,
      top: size.height - 70,
      child: RepaintBoundary(
        child: CyberHpBar(
          currentHp: stamina.toInt(),
          maxHp: maxStaminaValue.toInt(),
          barColor: Colors.green,
          isMonster: false,
          isLowHp: stamina < 20,
          width: 180,
          height: 12,
        ),
      ),
    );
  }

  Widget healthBar(int health, Color color, bool isPlayer) {
    final isHit = isPlayer ? playerHit : enemyHit;
    final isLowHp = health <= 30;

    return AnimatedContainer(
      key: ValueKey(
        'health_bar_${isPlayer ? "player" : "enemy"}_${health}_$isHit',
      ),
      duration: const Duration(milliseconds: 200),
      width: isPlayer ? null : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children:
            isPlayer
                ? [
                  CyberHpBar(
                    currentHp: health,
                    maxHp: 100,
                    barColor: color,
                    isMonster: !isPlayer,
                    isLowHp: isLowHp,
                    width: 180,
                    height: 20,
                  ),
                ]
                : [
                  CyberHpBar(
                    currentHp: health,
                    maxHp: 100,
                    barColor: color,
                    isMonster: !isPlayer,
                    isLowHp: isLowHp,
                    width: 180,
                    height: 20,
                  ),
                ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onPanUpdate: (d) => movePaddleTo(d.localPosition.dx),
        onPanEnd: (d) => targetPaddleX = paddleX,
        child: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xff0f0c29),
                    Color(0xff302b63),
                    Color(0xff24243e),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

            CustomPaint(size: size, painter: ScanlinePainter(uiPulse)),

            ...hitEffects.map((h) {
              return Positioned(
                left: h.x - h.radius,
                top: h.y - h.radius,
                child: Opacity(
                  opacity: h.life.clamp(0.0, 1.0),
                  child: Container(
                    width: h.radius * 2,
                    height: h.radius * 2,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color:
                              Color.lerp(
                                Colors.white,
                                Colors.transparent,
                                1.0 - h.life.clamp(0.0, 1.0),
                              )!,
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            ...floatTexts.map((t) {
              return Positioned(
                left: t.x - 15,
                top: t.y,
                child: Opacity(
                  opacity: t.life.clamp(0.0, 1.0),
                  child: Text(
                    t.text,
                    style: TextStyle(
                      color: t.color,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(color: t.color, blurRadius: 10),
                        const Shadow(color: Colors.black, blurRadius: 2),
                      ],
                    ),
                  ),
                ),
              );
            }),

            ...trails.map((t) {
              final trailColor =
                  t.isFireTrail
                      ? Color.lerp(Colors.orange, Colors.red, t.life)!
                      : Colors.cyanAccent;
              return Positioned(
                left: t.x,
                top: t.y,
                child: Opacity(
                  opacity: t.life.clamp(0.0, 1.0),
                  child: Container(
                    width: t.isFireTrail ? 16 : 12,
                    height: t.isFireTrail ? 16 : 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color.lerp(trailColor, Colors.transparent, 0.2)!,
                      boxShadow: [
                        BoxShadow(
                          color:
                              t.isFireTrail
                                  ? Color.lerp(
                                    Colors.orange,
                                    Colors.transparent,
                                    1.0 - t.life.clamp(0.0, 1.0),
                                  )!
                                  : Color.lerp(
                                    Colors.cyanAccent,
                                    Colors.transparent,
                                    1.0 - t.life.clamp(0.0, 1.0),
                                  )!,
                          blurRadius: t.isFireTrail ? 15 : 10,
                          spreadRadius: t.isFireTrail ? 4 : 2,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            ...particles.map((p) {
              return Positioned(
                left: p.x,
                top: p.y,
                child: Opacity(
                  opacity: p.life.clamp(0.0, 1.0),
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color:
                          Color.lerp(
                            Colors.pinkAccent,
                            Colors.transparent,
                            0.2,
                          )!,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color:
                              Color.lerp(
                                Colors.pinkAccent,
                                Colors.transparent,
                                1.0 - p.life.clamp(0.0, 1.0),
                              )!,
                          blurRadius: 5,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            ...balls.map((ball) {
              if (!ball.active) return const SizedBox.shrink();
              return Positioned(
                left: ball.x,
                top: ball.y,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.cyan,
                        blurRadius: 25,
                        spreadRadius: 6,
                      ),
                      BoxShadow(
                        color:
                            Color.lerp(
                              Colors.pinkAccent,
                              Colors.transparent,
                              0.5,
                            )!,
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              );
            }),

            Positioned(
              bottom: 60,
              left: paddleX,
              child: neonBar(Colors.pinkAccent, playerHit),
            ),

            if (hasShield)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.cyan.withValues(alpha: 0.4),
                      width: 3,
                    ),
                    borderRadius: BorderRadius.circular(7),
                    color: Colors.cyan.withValues(alpha: 0.05),
                  ),
                  child: CustomPaint(painter: ShieldGridPainter()),
                ),
              ),

            Positioned(
              top: 80,
              left: aiX,
              child: neonBar(Colors.cyanAccent, enemyHit),
            ),

            Positioned(
              top: 40,
              left: 20,
              child: RepaintBoundary(
                child: healthBar(playerHealth, Colors.pinkAccent, true),
              ),
            ),

            Positioned(
              top: 40,
              right: 20,
              child: RepaintBoundary(
                child: healthBar(enemyHealth, Colors.cyanAccent, false),
              ),
            ),

            energyBar(),

            staminaBar(),

            cardSelectionOverlay(),
          ],
        ),
      ),
    );
  }
}

class ShieldGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.cyan.withValues(alpha: 0.2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5;

    const spacing = 15.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    final cornerPaint =
        Paint()
          ..color = Colors.cyan.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;
    canvas.drawRect(
      Rect.fromLTWH(2, 2, size.width - 4, size.height - 4),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ScanlinePainter extends CustomPainter {
  final double t;

  ScanlinePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()..color = Color.lerp(Colors.white, Colors.transparent, 0.96)!;

    for (double y = (t * 10) % 20; y < size.height; y += 20) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
