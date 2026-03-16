import 'package:flutter/material.dart';
import 'data/game_state.dart';
import 'pages/start_page.dart';

void main() {
  runApp(const CyberPong());
}

class CyberPong extends StatelessWidget {
  const CyberPong({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: GameState.darkTheme(),
      home: const StartPage(),
    );
  }
}
