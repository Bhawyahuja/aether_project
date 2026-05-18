import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:aether_project/raid_service.dart';

@immutable
class RaidState {
  const RaidState({
    this.joinedCount = 0,
    this.maxSlots = 15,
    this.isJoining = false,
    this.hasJoined = false,
    this.joinDenied = false,
  });

  final int joinedCount;
  final int maxSlots;
  final bool isJoining;
  final bool hasJoined;
  final bool joinDenied;

  int get remainingSlots {
    final int remaining = maxSlots - joinedCount;
    if (remaining <= 0) {
      return 0;
    }

    return remaining;
  }

  bool get isFull => remainingSlots == 0;

  RaidState copyWith({
    int? joinedCount,
    int? maxSlots,
    bool? isJoining,
    bool? hasJoined,
    bool? joinDenied,
  }) {
    return RaidState(
      joinedCount: joinedCount ?? this.joinedCount,
      maxSlots: maxSlots ?? this.maxSlots,
      isJoining: isJoining ?? this.isJoining,
      hasJoined: hasJoined ?? this.hasJoined,
      joinDenied: joinDenied ?? this.joinDenied,
    );
  }
}

class RaidCubit extends Cubit<RaidState> {
  RaidCubit({
    required RaidService raidService,
    required FirebaseFirestore firestore,
  })  : _raidService = raidService,
        _eventReference = firestore.collection('events').doc('dragon_raid'),
        super(const RaidState()) {
    final DocumentReference<Map<String, dynamic>> eventReference =
        _eventReference!;
    _subscription = eventReference.snapshots().listen(_onSnapshot);
  }

  RaidCubit.local()
      : _raidService = null,
        _eventReference = null,
        super(const RaidState());

  final RaidService? _raidService;
  final DocumentReference<Map<String, dynamic>>? _eventReference;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;

  Future<void> joinRaid({required String userId}) async {
    if (state.isJoining || state.hasJoined || state.isFull) {
      return;
    }

    if (_raidService == null) {
      emit(
        state.copyWith(
          joinedCount: state.joinedCount + 1,
          hasJoined: true,
          joinDenied: false,
        ),
      );
      return;
    }

    emit(state.copyWith(isJoining: true, joinDenied: false));

    final bool joined = await _raidService.joinRaid(userId: userId);
    if (joined) {
      emit(
        state.copyWith(
          isJoining: false,
          hasJoined: true,
          joinDenied: false,
        ),
      );
      return;
    }

    emit(state.copyWith(isJoining: false, joinDenied: true));
  }

  void _onSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final Map<String, dynamic>? data = snapshot.data();
    if (data == null) {
      return;
    }

    final int joinedCount = data['slots_filled'] as int? ?? state.joinedCount;
    final int maxSlots = data['max_slots'] as int? ?? state.maxSlots;

    emit(
      state.copyWith(
        joinedCount: joinedCount,
        maxSlots: maxSlots,
        joinDenied: state.joinDenied && joinedCount >= maxSlots,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
