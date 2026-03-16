import 'package:flutter/material.dart';

class CyberHpBarBackgroundPainter extends CustomPainter {
  final Color color;
  final bool flip;

  CyberHpBarBackgroundPainter({required this.color, this.flip = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5;

    for (double i = -size.height; i < size.width + size.height; i += 4) {
      if (flip) {
        canvas.drawLine(
          Offset(size.width - i, 0),
          Offset(size.width - i - size.height, size.height),
          paint,
        );
      } else {
        canvas.drawLine(
          Offset(i, 0),
          Offset(i + size.height, size.height),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CyberHpBarBackgroundPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.flip != flip;
  }
}

class CyberHpBar extends StatefulWidget {
  final int currentHp;
  final int maxHp;
  final Color barColor;
  final bool isMonster;
  final bool isLowHp;
  final double width;
  final double height;

  const CyberHpBar({
    super.key,
    required this.currentHp,
    required this.maxHp,
    required this.barColor,
    this.isMonster = false,
    this.isLowHp = false,
    this.width = 120,
    this.height = 20,
  });

  @override
  State<CyberHpBar> createState() => _CyberHpBarState();
}

class _CyberHpBarState extends State<CyberHpBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _currentHpPercent = 1.0;

  @override
  void initState() {
    super.initState();
    _currentHpPercent = (widget.currentHp / widget.maxHp).clamp(0.0, 1.0);
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: _currentHpPercent,
      end: _currentHpPercent,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutExpo));
  }

  @override
  void didUpdateWidget(CyberHpBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentHp != widget.currentHp) {
      final newHpPercent = (widget.currentHp / widget.maxHp).clamp(0.0, 1.0);
      _animation = Tween<double>(
        begin: _currentHpPercent,
        end: newHpPercent,
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutExpo),
      );
      _controller.forward(from: 0);
      _currentHpPercent = newHpPercent;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('cyber_hp_bar_${widget.currentHp}_${widget.maxHp}'),
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: const Color(0xFF05060A),
        borderRadius:
            widget.isMonster
                ? const BorderRadius.only(
                  topRight: Radius.circular(4),
                  bottomLeft: Radius.circular(12),
                )
                : const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  bottomRight: Radius.circular(12),
                ),
        border: Border.all(
          color:
              widget.isLowHp
                  ? Color.lerp(Colors.red, Colors.transparent, 0.4)!
                  : Color.lerp(widget.barColor, Colors.transparent, 0.7)!,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color:
                Color.lerp(
                  widget.isLowHp ? Colors.red : widget.barColor,
                  Colors.transparent,
                  0.9,
                )!,
            blurRadius: 10,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius:
            widget.isMonster
                ? const BorderRadius.only(
                  topRight: Radius.circular(3),
                  bottomLeft: Radius.circular(10),
                )
                : const BorderRadius.only(
                  topLeft: Radius.circular(3),
                  bottomRight: Radius.circular(10),
                ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: CyberHpBarBackgroundPainter(
                  color: Color.lerp(widget.barColor, Colors.transparent, 0.92)!,
                  flip: widget.isMonster,
                ),
              ),
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 0.15,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    (widget.width / 12).toInt(),
                    (i) => Container(width: 1.5, color: Colors.black),
                  ),
                ),
              ),
            ),
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return FractionallySizedBox(
                  alignment:
                      widget.isMonster
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                  widthFactor: _animation.value,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin:
                            widget.isMonster
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                        end:
                            widget.isMonster
                                ? Alignment.centerLeft
                                : Alignment.centerRight,
                        colors: [
                          Color.lerp(widget.barColor, Colors.transparent, 0.6)!,
                          Color.lerp(widget.barColor, Colors.transparent, 0.3)!,
                          widget.barColor,
                        ],
                        stops: const [0.0, 0.8, 1.0],
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          width: 3,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: widget.barColor,
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                                BoxShadow(
                                  color:
                                      Color.lerp(
                                        Colors.white,
                                        Colors.transparent,
                                        0.2,
                                      )!,
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Positioned.fill(
              child: Center(
                child: Text(
                  '${widget.currentHp}/${widget.maxHp}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'SpireE',
                    fontFamilyFallback: const ['SpireC'],
                    shadows: [
                      Shadow(
                        color:
                            Color.lerp(Colors.black, Colors.transparent, 0.5)!,
                        blurRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CyberEnergyBar extends StatefulWidget {
  final int currentEnergy;
  final int maxEnergy;
  final double width;
  final double height;

  const CyberEnergyBar({
    super.key,
    required this.currentEnergy,
    required this.maxEnergy,
    this.width = 24,
    this.height = 300,
  });

  @override
  State<CyberEnergyBar> createState() => _CyberEnergyBarState();
}

class _CyberEnergyBarState extends State<CyberEnergyBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _currentEnergyPercent = 0.0;
  int _displayEnergy = 0;

  @override
  void initState() {
    super.initState();
    _currentEnergyPercent = (widget.currentEnergy / widget.maxEnergy).clamp(
      0.0,
      1.0,
    );
    _displayEnergy = widget.currentEnergy;
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: _currentEnergyPercent,
      end: _currentEnergyPercent,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutExpo));
  }

  @override
  void didUpdateWidget(CyberEnergyBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentEnergy != widget.currentEnergy) {
      final newEnergyPercent = (widget.currentEnergy / widget.maxEnergy).clamp(
        0.0,
        1.0,
      );
      _animation = Tween<double>(
        begin: _currentEnergyPercent,
        end: newEnergyPercent,
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutExpo),
      );
      _controller.forward(from: 0);
      _currentEnergyPercent = newEnergyPercent;
      _displayEnergy = widget.currentEnergy;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isFull = widget.currentEnergy >= widget.maxEnergy;
    final sciFiColor =
        isFull ? const Color(0xFF00FFFF) : const Color(0xFF00D4FF);
    final sciFiColor2 =
        isFull ? const Color(0xFFFF00FF) : const Color(0xFF0088FF);

    return Container(
      key: ValueKey('cyber_energy_${widget.currentEnergy}_${widget.maxEnergy}'),
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: const Color(0xFF05060A),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color:
              isFull
                  ? Color.lerp(
                    const Color(0xFF00FFFF),
                    Colors.transparent,
                    0.3,
                  )!
                  : Color.lerp(sciFiColor, Colors.transparent, 0.7)!,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Color.lerp(sciFiColor, Colors.transparent, 0.8)!,
            blurRadius: 15,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: widget.width,
                    height: widget.height * _animation.value.clamp(0.0, 1.0),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          const Color(0xFF0044AA),
                          sciFiColor2,
                          sciFiColor,
                        ],
                        stops: const [0.0, 0.6, 1.0],
                      ),
                      boxShadow:
                          isFull
                              ? [
                                BoxShadow(
                                  color: const Color(0xFF00FFFF),
                                  blurRadius: 25,
                                  spreadRadius: 5,
                                ),
                                BoxShadow(
                                  color: const Color(0xFFFF00FF),
                                  blurRadius: 15,
                                  spreadRadius: 3,
                                ),
                              ]
                              : [
                                BoxShadow(
                                  color: sciFiColor.withValues(alpha: 0.6),
                                  blurRadius: 15,
                                  spreadRadius: 2,
                                ),
                              ],
                    ),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        width: widget.width,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white,
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            Positioned.fill(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: RotatedBox(
                    quarterTurns: 3,
                    child: Text(
                      '$_displayEnergy/${widget.maxEnergy}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'SpireE',
                        fontFamilyFallback: const ['SpireC'],
                        shadows: [
                          Shadow(color: sciFiColor, blurRadius: 10),
                          Shadow(color: Colors.black, blurRadius: 2),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
