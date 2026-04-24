import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'menu_provider.dart';

class SeatSelectionState {
  final String? hallId;
  final String? hallName;
  final String? screenName;
  final String? seatLabel;

  const SeatSelectionState({
    this.hallId,
    this.hallName,
    this.screenName,
    this.seatLabel,
  });

  bool get isComplete =>
      hallId != null &&
      hallName != null &&
      screenName != null &&
      seatLabel != null &&
      seatLabel!.isNotEmpty;

  String get displayLabel {
    return '${hallName ?? 'Select hall'} • ${screenName ?? 'Select screen'} • ${seatLabel ?? 'Seat'}';
  }

  SeatSelectionState copyWith({
    String? hallId,
    String? hallName,
    String? screenName,
    String? seatLabel,
  }) {
    return SeatSelectionState(
      hallId: hallId ?? this.hallId,
      hallName: hallName ?? this.hallName,
      screenName: screenName ?? this.screenName,
      seatLabel: seatLabel ?? this.seatLabel,
    );
  }
}

class SeatSelectionNotifier extends StateNotifier<SeatSelectionState> {
  final Ref _ref;
  SeatSelectionNotifier(this._ref) : super(const SeatSelectionState());

  void updateSelection({
    required String hallId,
    required String hallName,
    required String screenName,
    required String seatLabel,
  }) {
    state = SeatSelectionState(
      hallId: hallId,
      hallName: hallName,
      screenName: screenName,
      seatLabel: seatLabel,
    );
    
    // Trigger menu refresh for the selected cinema (Tenant Identification)
    _ref.read(menuProvider.notifier).refreshMenu(hallId);
  }
}

final seatSelectionProvider =
    StateNotifierProvider<SeatSelectionNotifier, SeatSelectionState>((ref) {
  return SeatSelectionNotifier(ref);
});

