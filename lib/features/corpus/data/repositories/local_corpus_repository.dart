import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:scrybr/core/utils/markdown_word_count.dart';
import 'package:scrybr/core/utils/slugify.dart';
import 'package:scrybr/features/corpus/domain/entities/corpus_entry.dart';
import 'package:scrybr/features/corpus/domain/repositories/corpus_repository.dart';
import 'package:scrybr/features/ingestion/domain/entities/conversion_result.dart';
import 'package:scrybr/features/ingestion/domain/entities/source_type.dart';
import 'package:scrybr/shared/services/preferences_service.dart';
import 'package:uuid/uuid.dart';

class LocalCorpusRepository implements CorpusRepository {
  LocalCorpusRepository(this._preferencesService);

  final PreferencesService _preferencesService;
  final _uuid = const Uuid();

  static const _indexFilename = "index.json";

  @override
  Future<String?> getCorpusFolder() => _preferencesService.getCorpusFolder();

  @override
  Future<void> setCorpusFolder(String folderPath) async {
    final dir = Directory(folderPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    await _preferencesService.setCorpusFolder(folderPath);
    final indexFile = File(p.join(folderPath, _indexFilename));
    if (!await indexFile.exists()) {
      await indexFile.writeAsString(jsonEncode({"entries": []}));
    }
  }

  @override
  Future<List<CorpusEntry>> listEntries() async {
    final folder = await getCorpusFolder();
    if (folder == null) return [];
    final indexFile = File(p.join(folder, _indexFilename));
    if (!await indexFile.exists()) return [];

    final raw = await indexFile.readAsString();
    if (raw.trim().isEmpty) return [];
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final entries =
        (decoded["entries"] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(_entryFromJson)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  @override
  Future<String> readMarkdown(CorpusEntry entry) async {
    final folder = await getCorpusFolder();
    if (folder == null) {
      throw StateError("Corpus folder is not configured.");
    }
    final file = File(p.join(folder, entry.filename));
    if (!await file.exists()) {
      throw StateError(
        "Saved markdown file does not exist for ${entry.filename}",
      );
    }
    return file.readAsString();
  }

  @override
  Future<CorpusEntry> saveConversion(ConversionResult result) async {
    final folder = await getCorpusFolder();
    if (folder == null) {
      throw StateError("Pick a corpus folder before saving.");
    }
    final existing = await listEntries();
    final slug = _dedupeSlug(slugify(result.title), existing);
    final entry = CorpusEntry(
      id: _uuid.v4(),
      slug: slug,
      title: result.title,
      sourceType: result.sourceType,
      source: result.source,
      originalFilename: result.originalFilename,
      createdAt: DateTime.now().toUtc(),
      wordCount: markdownWordCount(result.markdown),
    );

    final markdownFile = File(p.join(folder, entry.filename));
    await markdownFile.writeAsString(result.markdown);

    final updatedEntries = [entry, ...existing];
    final indexFile = File(p.join(folder, _indexFilename));
    await indexFile.writeAsString(
      const JsonEncoder.withIndent(
        "  ",
      ).convert({"entries": updatedEntries.map(_entryToJson).toList()}),
    );
    return entry;
  }

  String _dedupeSlug(String base, List<CorpusEntry> existing) {
    final used = existing.map((e) => e.slug).toSet();
    if (!used.contains(base)) return base;
    var counter = 2;
    while (used.contains("$base-$counter")) {
      counter++;
    }
    return "$base-$counter";
  }

  Map<String, dynamic> _entryToJson(CorpusEntry entry) {
    return {
      "id": entry.id,
      "slug": entry.slug,
      "title": entry.title,
      "sourceType": entry.sourceType.name,
      "source": entry.source,
      "originalFilename": entry.originalFilename,
      "createdAt": entry.createdAt.toIso8601String(),
      "wordCount": entry.wordCount,
    };
  }

  CorpusEntry _entryFromJson(Map<String, dynamic> json) {
    return CorpusEntry(
      id: json["id"] as String,
      slug: json["slug"] as String,
      title: json["title"] as String,
      sourceType: SourceType.values.firstWhere(
        (type) => type.name == json["sourceType"],
        orElse: () => SourceType.text,
      ),
      source: json["source"] as String? ?? "unknown",
      originalFilename: json["originalFilename"] as String?,
      createdAt: DateTime.parse(json["createdAt"] as String),
      wordCount: json["wordCount"] as int? ?? 0,
    );
  }
}
