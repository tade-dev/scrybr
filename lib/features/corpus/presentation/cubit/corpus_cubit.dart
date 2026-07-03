import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scrybr/features/corpus/domain/entities/corpus_entry.dart';
import 'package:scrybr/features/corpus/domain/repositories/corpus_repository.dart';
import 'package:scrybr/features/corpus/presentation/cubit/corpus_state.dart';
import 'package:scrybr/features/ingestion/domain/entities/conversion_result.dart';

class CorpusCubit extends Cubit<CorpusState> {
  CorpusCubit(this._corpusRepository) : super(const CorpusState());

  final CorpusRepository _corpusRepository;

  Future<void> initialize() async {
    emit(state.copyWith(status: CorpusStatus.loading, clearError: true));
    try {
      final folder = await _corpusRepository.getCorpusFolder();
      final entries = folder == null
          ? <CorpusEntry>[]
          : await _corpusRepository.listEntries();
      emit(
        state.copyWith(
          corpusFolder: folder,
          entries: entries,
          status: CorpusStatus.ready,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: CorpusStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> setCorpusFolder(String folderPath) async {
    emit(state.copyWith(status: CorpusStatus.loading, clearError: true));
    try {
      await _corpusRepository.setCorpusFolder(folderPath);
      final entries = await _corpusRepository.listEntries();
      emit(
        state.copyWith(
          corpusFolder: folderPath,
          entries: entries,
          status: CorpusStatus.ready,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: CorpusStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<CorpusEntry> saveConversion(ConversionResult result) async {
    emit(state.copyWith(status: CorpusStatus.loading, clearError: true));
    try {
      final saved = await _corpusRepository.saveConversion(result);
      final entries = await _corpusRepository.listEntries();
      emit(state.copyWith(entries: entries, status: CorpusStatus.ready));
      return saved;
    } catch (error) {
      emit(
        state.copyWith(
          status: CorpusStatus.failure,
          errorMessage: error.toString(),
        ),
      );
      rethrow;
    }
  }

  Future<String> readEntryMarkdown(CorpusEntry entry) {
    return _corpusRepository.readMarkdown(entry);
  }
}
