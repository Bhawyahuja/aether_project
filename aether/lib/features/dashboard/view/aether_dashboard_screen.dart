import 'package:flutter/material.dart';

import 'package:aether_project/core/widgets/aether_section_card.dart';
import 'package:aether_project/features/chat/view/chat_section.dart';
import 'package:aether_project/features/countdown/view/world_boss_countdown.dart';
import 'package:aether_project/features/raid/view/raid_section.dart';

class AetherDashboardScreen extends StatelessWidget {
  const AetherDashboardScreen({
    required this.currentUserId,
    required this.worldBossTarget,
    super.key,
  });

  final String currentUserId;
  final DateTime worldBossTarget;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool useWideLayout = constraints.maxWidth >= 920;
            final double horizontalPadding = useWideLayout ? 28 : 14;

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    20,
                    horizontalPadding,
                    24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const _DashboardHeader(),
                      const SizedBox(height: 20),
                      if (useWideLayout)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: AetherSectionCard(
                                child: CountdownSection(
                                  targetTime: worldBossTarget,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: RaidSection(userId: currentUserId),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: <Widget>[
                            AetherSectionCard(
                              child: CountdownSection(
                                targetTime: worldBossTarget,
                              ),
                            ),
                            const SizedBox(height: 14),
                            RaidSection(userId: currentUserId),
                          ],
                        ),
                      const SizedBox(height: 14),
                      const AetherSectionCard(
                        padding: EdgeInsets.fromLTRB(20, 18, 20, 22),
                        child: ChatSection(),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader();

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Aether Event Dashboard',
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'A minimal single-screen control surface for a live world event: high-frequency pulse, concurrency-safe raid entry, and bounded engagement chat.',
          style: textTheme.bodyMedium?.copyWith(color: Colors.white70),
        ),
        const SizedBox(height: 12),
        const Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            _StatusChip(label: 'Shard', value: 'Global-01'),
            _StatusChip(label: 'Raid Cap', value: '15 Slots'),
            _StatusChip(label: 'Chat Window', value: 'Bounded'),
          ],
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF0E1821),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF203240)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: RichText(
          text: TextSpan(
            style: Theme.of(context).textTheme.bodyMedium,
            children: <InlineSpan>[
              TextSpan(
                text: '$label: ',
                style: const TextStyle(
                  color: Colors.white60,
                  fontWeight: FontWeight.w500,
                ),
              ),
              TextSpan(
                text: value,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
