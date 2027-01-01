import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/game_view.dart';
import 'src/sound.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // the game fills the whole screen, without the clock and the battery
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  LicenseRegistry.addLicense(() async* {
    for (final (name, file) in const [
      (['Baloo 2'], 'Baloo2-OFL.txt'),
      (['Nunito'], 'Nunito-OFL.txt'),
      (['DejaVu Sans (subset)'], 'DejaVu-LICENSE.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks(
        name,
        await rootBundle.loadString('assets/fonts/$file'),
      );
    }
  });
  final store = await SharedPreferences.getInstance();
  final sound = Sound(await VoiceIndex.load());
  unawaited(sound.open());
  runApp(StarRescueApp(store: store, sound: sound));
}

class StarRescueApp extends StatelessWidget {
  const StarRescueApp({super.key, required this.store, this.sound});

  final SharedPreferences store;

  final Sound? sound;

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'Star Rescue',
      color: const Color(0xFF0E1433),
      debugShowCheckedModeBanner: false,
      locale: const Locale('sv'),
      supportedLocales: const [Locale('sv')],
      builder: (context, _) => GameView(store: store, sound: sound),
    );
  }
}
