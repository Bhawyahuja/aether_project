import 'dart:async';

import 'package:flutter/material.dart';

class CountdownSection extends StatelessWidget {
  const CountdownSection({required this.targetTime, super.key});

  final DateTime targetTime;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'World Boss Countdown',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          'The shard clock ticks every 100ms, but only this timer subtree repaints.',
          style: textTheme.bodySmall?.copyWith(color: Colors.white70),
        ),
        const SizedBox(height: 16),
        _WorldBossCountdown(targetTime: targetTime),
      ],
    );
  }
}

class _WorldBossCountdown extends StatefulWidget {
  const _WorldBossCountdown({required this.targetTime});

  final DateTime targetTime;

  @override
  State<_WorldBossCountdown> createState() => _WorldBossCountdownState();
}

class _WorldBossCountdownState extends State<_WorldBossCountdown> {
  late final ValueNotifier<Duration> _remainingNotifier;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _remainingNotifier = ValueNotifier<Duration>(_remainingDuration());
    _ticker = Timer.periodic(const Duration(milliseconds: 100), _handleTick);
  }

  Duration _remainingDuration() {
    final Duration remaining = widget.targetTime.difference(DateTime.now());
    if (remaining.isNegative) {
      return Duration.zero;
    }

    return remaining;
  }

  void _handleTick(Timer timer) {
    final Duration nextValue = _remainingDuration();
    _remainingNotifier.value = nextValue;
    if (nextValue == Duration.zero) {
      timer.cancel();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _remainingNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    // @AETHER: The 100ms ticker writes into a local ValueNotifier so only the
    // countdown digits repaint, instead of the entire dashboard rebuilding at
    // animation frequency.
    return RepaintBoundary(
      child: ValueListenableBuilder<Duration>(
        valueListenable: _remainingNotifier,
        builder: (BuildContext context, Duration remaining, Widget? child) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                _formatDuration(remaining),
                style: textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              child!,
            ],
          );
        },
        child: Text(
          'Target: ${_formatTarget(widget.targetTime)}',
          style: textTheme.bodySmall?.copyWith(color: Colors.white60),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final int hours = duration.inHours;
    final int minutes = duration.inMinutes.remainder(60);
    final int seconds = duration.inSeconds.remainder(60);
    final int tenths = duration.inMilliseconds.remainder(1000) ~/ 100;

    return '${_twoDigits(hours)}:${_twoDigits(minutes)}:${_twoDigits(seconds)}.$tenths';
  }

  String _formatTarget(DateTime timestamp) {
    final int hours = timestamp.hour;
    final int minutes = timestamp.minute;
    final int day = timestamp.day;

    return '${_twoDigits(hours)}:${_twoDigits(minutes)} shard time • Day $day';
  }

  String _twoDigits(int value) {
    return value.toString().padLeft(2, '0');
  }
}
