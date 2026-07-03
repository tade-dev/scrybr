import 'package:equatable/equatable.dart';
import 'package:scrybr/features/ingestion/domain/entities/source_type.dart';

class ConversionResult extends Equatable {
  const ConversionResult({
    required this.markdown,
    required this.title,
    required this.sourceType,
    required this.source,
    this.originalFilename,
  });

  final String markdown;
  final String title;
  final SourceType sourceType;
  final String source;
  final String? originalFilename;

  @override
  List<Object?> get props => [
    markdown,
    title,
    sourceType,
    source,
    originalFilename,
  ];
}
