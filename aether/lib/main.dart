import 'package:flutter/widgets.dart';

import 'package:aether_project/aether_app.dart';

const String _currentUserId = 'scout_07';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    AetherApp(
      currentUserId: _currentUserId,
      worldBossTarget: DateTime.now().add(
        const Duration(hours: 2, minutes: 13, seconds: 48),
      ),
    ),
  );
}
