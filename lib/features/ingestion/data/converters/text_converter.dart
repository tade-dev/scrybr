import 'package:scrybr/features/ingestion/domain/entities/conversion_input.dart';
import 'package:scrybr/features/ingestion/domain/entities/conversion_result.dart';
import 'package:scrybr/features/ingestion/domain/entities/source_type.dart';
import 'package:scrybr/features/ingestion/domain/repositories/converter.dart';

class TextConverter implements Converter {
  @override
  Future<ConversionResult> convert(ConversionInput input) async {
    final markdown = input.rawText?.trim() ?? "";
    final firstLine = markdown
        .split("\n")
        .map((line) => line.trim())
        .firstWhere((line) => line.isNotEmpty, orElse: () => "Untitled");

    return ConversionResult(
      markdown: markdown,
      title: firstLine.length > 80
          ? "${firstLine.substring(0, 80)}..."
          : firstLine,
      sourceType: SourceType.text,
      source: "pasted-text",
      originalFilename: null,
    );
  }
}
