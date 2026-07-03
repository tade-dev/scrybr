import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scrybr/features/corpus/domain/entities/corpus_entry.dart';
import 'package:scrybr/features/ingestion/domain/entities/conversion_input.dart';
import 'package:scrybr/features/ingestion/domain/entities/conversion_result.dart';
import 'package:scrybr/features/ingestion/domain/repositories/converter.dart';
import 'package:scrybr/features/ingestion/presentation/cubit/ingestion_state.dart';

class IngestionCubit extends Cubit<IngestionState> {
  IngestionCubit(this._converter) : super(const IngestionState());

  final Converter _converter;

  void updateRawText(String value) {
    emit(state.copyWith(rawText: value, clearError: true));
  }

  Future<void> convertRawText() async {
    await _convert(ConversionInput.text(state.rawText));
  }

  Future<void> convertFile(String filePath) async {
    await _convert(ConversionInput.file(filePath));
  }

  Future<void> convertUrl(String url) async {
    await _convert(ConversionInput.url(url));
  }

  Future<void> _convert(ConversionInput input) async {
    emit(state.copyWith(status: IngestionStatus.converting, clearError: true));
    try {
      final result = await _converter.convert(input);
      emit(
        state.copyWith(
          status: IngestionStatus.success,
          result: result,
          rawText: result.markdown,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: IngestionStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void loadSavedEntry(CorpusEntry entry, String markdown) {
    final result = ConversionResult(
      markdown: markdown,
      title: entry.title,
      sourceType: entry.sourceType,
      source: entry.source,
      originalFilename: entry.originalFilename,
    );
    emit(
      state.copyWith(
        result: result,
        rawText: markdown,
        status: IngestionStatus.success,
        clearError: true,
      ),
    );
  }

  void setError(String message) {
    emit(
      state.copyWith(status: IngestionStatus.failure, errorMessage: message),
    );
  }

  void reset() {
    emit(const IngestionState());
  }
}
