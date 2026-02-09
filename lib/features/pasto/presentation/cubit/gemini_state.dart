part of 'gemini_cubit.dart';

class GeminiState extends Equatable {
  const GeminiState({
    this.enabled = false,
    this.loading = false,
    this.lastResponse,
    this.error,
  });

  final bool enabled;
  final bool loading;
  final String? lastResponse;
  final String? error;

  GeminiState copyWith({
    bool? enabled,
    bool? loading,
    String? lastResponse,
    String? error,
  }) {
    return GeminiState(
      enabled: enabled ?? this.enabled,
      loading: loading ?? this.loading,
      lastResponse: lastResponse ?? this.lastResponse,
      error: error,
    );
  }

  @override
  List<Object?> get props => [enabled, loading, lastResponse, error];
}
