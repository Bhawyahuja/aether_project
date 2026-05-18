import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:aether_project/core/widgets/aether_section_card.dart';
import 'package:aether_project/features/raid/cubit/raid_cubit.dart';

class RaidSection extends StatelessWidget {
  const RaidSection({required this.userId, super.key});

  final String userId;

  @override
  Widget build(BuildContext context) {
    return AetherSectionCard(
      child: BlocBuilder<RaidCubit, RaidState>(
        builder: (BuildContext context, RaidState state) {
          final ThemeData theme = Theme.of(context);
          final bool canJoin =
              !state.hasJoined && !state.isJoining && !state.isFull;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Geo-Raid Sign-up',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _raidStatusMessage(state),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _MetricTile(
                      label: 'Joined',
                      value: '${state.joinedCount}/${state.maxSlots}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricTile(
                      label: 'Remaining',
                      value: '${state.remainingSlots}',
                    ),
                  ),
                ],
              ),
              if (state.joinedCount > 0) ...<Widget>[
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    minHeight: 12,
                    value: state.maxSlots == 0
                        ? 0
                        : state.joinedCount / state.maxSlots,
                    backgroundColor: const Color(0xFF172533),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF59C3A5),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: state.hasJoined
                    ? FilledButton.icon(
                        onPressed: () {},
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF1E6D58),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.verified_rounded),
                        label: const Text('Raid Slot Confirmed'),
                      )
                    : FilledButton(
                        onPressed: canJoin
                            ? () => context
                                .read<RaidCubit>()
                                .joinRaid(userId: userId)
                            : null,
                        style: FilledButton.styleFrom(
                          disabledBackgroundColor: const Color(0xFF334350),
                          disabledForegroundColor: Colors.white70,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(_buttonLabel(state)),
                      ),
              ),
              const SizedBox(height: 10),
              Text(
                'Duplicate joins are blocked locally and rechecked by RaidService so the same user ID cannot consume another slot.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white54,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _buttonLabel(RaidState state) {
    if (state.isJoining) {
      return 'Joining...';
    }

    if (state.isFull) {
      return 'Raid Full';
    }

    return 'Join Raid';
  }

  String _raidStatusMessage(RaidState state) {
    if (state.hasJoined) {
      return 'Slot confirmed for $userId. Hold position until the boss spawns.';
    }

    if (state.isJoining) {
      return 'Claiming one of the remaining slots...';
    }

    if (state.isFull || state.joinDenied) {
      return 'Raid entry is unavailable. The service rejects both full-cap requests and duplicate user claims without consuming extra capacity.';
    }

    return 'Exactly 15 players can enter. The UI stays simple; the concurrency guarantee lives in the verified join service.';
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF121F2B),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF223445)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: textTheme.bodySmall?.copyWith(color: Colors.white60),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
