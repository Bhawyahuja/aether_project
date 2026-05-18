import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:aether_project/features/dashboard/view/aether_dashboard_screen.dart';
import 'package:aether_project/features/raid/cubit/raid_cubit.dart';

class AetherApp extends StatelessWidget {
  const AetherApp({
    required this.currentUserId,
    required this.worldBossTarget,
    super.key,
  });

  final String currentUserId;
  final DateTime worldBossTarget;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF4FA98D),
      brightness: Brightness.dark,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Project Aether',
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFF08111A),
        cardColor: const Color(0xFF0F1A24),
        useMaterial3: true,
        textTheme: Typography.whiteMountainView.apply(
          bodyColor: const Color(0xFFF2F7FB),
          displayColor: const Color(0xFFF2F7FB),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF121F2B),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFF243648)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFF243648)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: colorScheme.primary),
          ),
        ),
      ),
      home: BlocProvider<RaidCubit>(
        create: (BuildContext context) => RaidCubit.local(),
        child: AetherDashboardScreen(
          currentUserId: currentUserId,
          worldBossTarget: worldBossTarget,
        ),
      ),
    );
  }
}
