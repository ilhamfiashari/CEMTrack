import '../../domain/entities/trip_detail_entity.dart';

class TripDetailState {
  final bool isLoading;
  final TripDetailEntity? detail;
  final String? errorMessage;

  const TripDetailState({
    this.isLoading = false,
    this.detail,
    this.errorMessage,
  });

  TripDetailState copyWith({
    bool? isLoading,
    TripDetailEntity? detail,
    String? errorMessage,
  }) {
    return TripDetailState(
      isLoading: isLoading ?? this.isLoading,
      detail: detail ?? this.detail,
      errorMessage: errorMessage,
    );
  }
}
