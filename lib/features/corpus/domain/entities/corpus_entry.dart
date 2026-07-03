import 'package:equatable/equatable.dart';
import 'package:scrybr/features/ingestion/domain/entities/source_type.dart';

class CorpusEntry extends Equatable {
  const CorpusEntry({
    required this.id,
    required this.slug,
    required this.title,
    required this.sourceType,
    required this.source,
    required this.originalFilename,
    required this.createdAt,
    required this.wordCount,
  });

  final String id;
  final String slug;
  final String title;
  final SourceType sourceType;
  final String source;
  final String? originalFilename;
  final DateTime createdAt;
  final int wordCount;

  String get filename => "$slug.md";

  @override
  List<Object?> get props => [
    id,
    slug,
    title,
    sourceType,
    source,
    originalFilename,
    createdAt,
    wordCount,
  ];
}
