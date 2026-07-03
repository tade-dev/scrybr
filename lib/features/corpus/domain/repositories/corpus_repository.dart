import 'package:scrybr/features/corpus/domain/entities/corpus_entry.dart';
import 'package:scrybr/features/ingestion/domain/entities/conversion_result.dart';

abstract class CorpusRepository {
  Future<String?> getCorpusFolder();
  Future<void> setCorpusFolder(String folderPath);
  Future<List<CorpusEntry>> listEntries();
  Future<String> readMarkdown(CorpusEntry entry);
  Future<CorpusEntry> saveConversion(ConversionResult result);
}
