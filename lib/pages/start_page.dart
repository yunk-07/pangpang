import 'package:flutter/material.dart';
import 'character_select_page.dart';
import '../utils/page_transitions.dart';

class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(
      begin: 0.95,
      end: 1.05,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xff05060A), Color(0xff101722), Color(0xff0F1824)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Column(
                      children: [
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: theme.colorScheme.primary,
                              width: 4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    Color.lerp(
                                      theme.colorScheme.primary,
                                      Colors.transparent,
                                      0.7,
                                    )!,
                                blurRadius: 30,
                                spreadRadius: 8,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Icon(
                              Icons.sports_tennis,
                              size: 70,
                              color: const Color(0xFFE1E9FF),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                        Text(
                          "PONG PONG",
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFE1E9FF),
                            letterSpacing: 6,
                            fontFamily: 'SpireE',
                            fontFamilyFallback: const ['SpireC'],
                            shadows: [
                              Shadow(
                                color: theme.colorScheme.primary,
                                blurRadius: 30,
                              ),
                              Shadow(color: Colors.pinkAccent, blurRadius: 20),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 80),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    DoorPageRoute(page: const CharacterSelectPage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF101722),
                  foregroundColor: theme.colorScheme.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 80,
                    vertical: 20,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                  elevation: 8,
                ).copyWith(
                  overlayColor: WidgetStateProperty.resolveWith<Color?>((
                    Set<WidgetState> states,
                  ) {
                    if (states.contains(WidgetState.hovered)) {
                      return Color.lerp(
                        theme.colorScheme.primary,
                        Colors.transparent,
                        0.9,
                      )!;
                    }
                    return null;
                  }),
                ),
                child: Text(
                  "开始游戏",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                    fontFamily: 'SpireE',
                    fontFamilyFallback: const ['SpireC'],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
