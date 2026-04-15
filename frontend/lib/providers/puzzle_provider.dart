import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/puzzle.dart';
import '../services/api_service.dart';

class PuzzleState {
  final List<Puzzle> puzzles;
  final Puzzle? currentPuzzle;
  final bool isLoading;
  final String? error;

  const PuzzleState({
    this.puzzles = const [],
    this.currentPuzzle,
    this.isLoading = false,
    this.error,
  });

  PuzzleState copyWith({
    List<Puzzle>? puzzles,
    Puzzle? currentPuzzle,
    bool? isLoading,
    String? error,
  }) {
    return PuzzleState(
      puzzles: puzzles ?? this.puzzles,
      currentPuzzle: currentPuzzle ?? this.currentPuzzle,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class PuzzleNotifier extends StateNotifier<PuzzleState> {
  final ApiService _api;

  PuzzleNotifier(this._api) : super(const PuzzleState());

  Future<void> loadPuzzles({String? category, int? difficulty}) async {
    state = state.copyWith(isLoading: true);
    try {
      final puzzles = await _api.getPuzzles(
        category: category,
        difficulty: difficulty,
      );
      state = state.copyWith(
        puzzles: puzzles,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> startPuzzle(int puzzleId) async {
    try {
      await _api.startPuzzle(puzzleId);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<AnswerResult> submitAnswer({
    required int puzzleId,
    required String answer,
    String? context,
  }) async {
    try {
      return await _api.submitAnswer(
        puzzleId: puzzleId,
        answer: answer,
        context: context,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }

  Future<String> getHint(int puzzleId, int hintIndex) async {
    try {
      return await _api.getHint(puzzleId, hintIndex);
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }
}

final puzzleProvider = StateNotifierProvider<PuzzleNotifier, PuzzleState>((ref) {
  return PuzzleNotifier(ref.watch(apiServiceProvider));
});
