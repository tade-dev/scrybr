import 'package:equatable/equatable.dart';
import 'package:scrybr/features/corpus/domain/entities/corpus_entry.dart';

enum CorpusStatus { idle, loading, ready, failure }

class CorpusState extends Equatable {
  const CorpusState({
    this.corpusFolder,
    this.entries = const [],
    this.status = CorpusStatus.idle,
    this.errorMessage,
  });

  final String? corpusFolder;
  final List<CorpusEntry> entries;
  final CorpusStatus status;
  final String? errorMessage;

  CorpusState copyWith({
    String? corpusFolder,
    List<CorpusEntry>? entries,
    CorpusStatus? status,
    String? errorMessage,
    bool clearFolder = false,
    bool clearError = false,
  }) {
    return CorpusState(
      corpusFolder: clearFolder ? null : (corpusFolder ?? this.corpusFolder),
      entries: entries ?? this.entries,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [corpusFolder, entries, status, errorMessage];
}
