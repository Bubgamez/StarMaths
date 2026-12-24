import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'features/galaxy/galaxy_screen.dart';

void main() {
  runApp(const ProviderScope(child: StarRescueApp()));
}

class StarRescueApp extends StatelessWidget {
  const StarRescueApp({super.key, this.showIntroOnStart = true});

  final bool showIntroOnStart;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Star Rescue',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3B2A8C),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0E1433),
      ),
      home: GalaxyScreen(showIntroOnStart: showIntroOnStart),
    );
  }
}
