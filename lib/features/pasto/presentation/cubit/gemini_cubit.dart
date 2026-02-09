import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/ai/gemini_service.dart';

part 'gemini_state.dart';

class GeminiCubit extends Cubit<GeminiState> {
  GeminiCubit(this._service) : super(const GeminiState());

  final GeminiService _service;

  void toggleEnabled(bool value) {
    emit(state.copyWith(enabled: value, error: null));
  }

  Future<void> sendPrompt(String prompt) async {
    if (!state.enabled) {
      emit(state.copyWith(error: 'IA desactivada'));
      return;
    }
    if (!_service.isConfigured) {
      emit(state.copyWith(error: 'Configura GEMINI_API_KEY en .env'));
      return;
    }
    emit(state.copyWith(loading: true, error: null));
    try {
      final response = await _service.sendPrompt(prompt);
      emit(state.copyWith(loading: false, lastResponse: response));
    } catch (error) {
      emit(state.copyWith(loading: false, error: error.toString()));
    }
  }
}
