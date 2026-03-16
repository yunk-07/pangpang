import 'package:flutter/material.dart';

class DoorPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  final Duration duration;

  DoorPageRoute({
    required this.page,
    this.duration = const Duration(milliseconds: 600),
  }) : super(
         pageBuilder: (context, animation, secondaryAnimation) => page,
         transitionDuration: duration,
         reverseTransitionDuration: duration,
         opaque: false,
         barrierColor: Colors.transparent,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           return DoorTransition(animation: animation, child: child);
         },
       );
}

class DoorTransition extends StatelessWidget {
  final Animation<double> animation;
  final Widget child;

  const DoorTransition({
    super.key,
    required this.animation,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final value = animation.value;

        double leftDoorWidth;
        double rightDoorWidth;
        double childOpacity;

        if (value <= 0.5) {
          final progress = value / 0.5;
          final easedProgress = Curves.easeInOut.transform(progress);
          leftDoorWidth = screenWidth * 0.5 * easedProgress;
          rightDoorWidth = screenWidth * 0.5 * easedProgress;
          childOpacity = 0.0;
        } else {
          final progress = (value - 0.5) / 0.5;
          final easedProgress = Curves.easeInOut.transform(progress);
          leftDoorWidth = screenWidth * 0.5 * (1 - easedProgress);
          rightDoorWidth = screenWidth * 0.5 * (1 - easedProgress);
          childOpacity = easedProgress;
        }

        return Stack(
          children: [
            Opacity(opacity: childOpacity, child: child),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: leftDoorWidth,
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        const Color(0xFF0A0A0A),
                        const Color(0xFF1A1A2E),
                        const Color(0xFF16213E),
                        const Color(0xFF0A0A0A),
                      ],
                      stops: const [0.0, 0.3, 0.7, 1.0],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00FFFF).withValues(alpha: 0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                    border: Border(
                      right: BorderSide(
                        color: const Color(0xFF00FFFF).withValues(alpha: 0.8),
                        width: 2,
                      ),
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
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                const Color(0xFF00FFFF).withValues(alpha: 0.0),
                                const Color(0xFF00FFFF).withValues(alpha: 0.8),
                                const Color(0xFF00FFFF).withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: rightDoorWidth,
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                      colors: [
                        const Color(0xFF0A0A0A),
                        const Color(0xFF1A1A2E),
                        const Color(0xFF16213E),
                        const Color(0xFF0A0A0A),
                      ],
                      stops: const [0.0, 0.3, 0.7, 1.0],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00FFFF).withValues(alpha: 0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                    border: Border(
                      left: BorderSide(
                        color: const Color(0xFF00FFFF).withValues(alpha: 0.8),
                        width: 2,
                      ),
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: 3,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                const Color(0xFF00FFFF).withValues(alpha: 0.0),
                                const Color(0xFF00FFFF).withValues(alpha: 0.8),
                                const Color(0xFF00FFFF).withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (leftDoorWidth > 10 && leftDoorWidth < screenWidth * 0.5 - 10)
              Positioned(
                left: leftDoorWidth - 15,
                top: 0,
                bottom: 0,
                width: 30,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF00FFFF).withValues(alpha: 0.0),
                          const Color(0xFF00FFFF).withValues(alpha: 0.6),
                          const Color(0xFF00FFFF).withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (rightDoorWidth > 10 && rightDoorWidth < screenWidth * 0.5 - 10)
              Positioned(
                right: rightDoorWidth - 15,
                top: 0,
                bottom: 0,
                width: 30,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF00FFFF).withValues(alpha: 0.0),
                          const Color(0xFF00FFFF).withValues(alpha: 0.6),
                          const Color(0xFF00FFFF).withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
