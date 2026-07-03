import 'package:equatable/equatable.dart';
import 'package:scrybr/features/ingestion/domain/entities/source_type.dart';

class ConversionInput extends Equatable {
  const ConversionInput._({
    required this.sourceType,
    this.rawText,
    this.filePath,
    this.url,
  });

  factory ConversionInput.text(String rawText) =>
      ConversionInput._(sourceType: SourceType.text, rawText: rawText);

  factory ConversionInput.file(String filePath) =>
      ConversionInput._(sourceType: SourceType.file, filePath: filePath);

  factory ConversionInput.url(String url) =>
      ConversionInput._(sourceType: SourceType.url, url: url);

  final SourceType sourceType;
  final String? rawText;
  final String? filePath;
  final String? url;

  @override
  List<Object?> get props => [sourceType, rawText, filePath, url];
}
