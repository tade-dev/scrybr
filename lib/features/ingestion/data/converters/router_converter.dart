import 'package:scrybr/features/ingestion/domain/entities/conversion_input.dart';
import 'package:scrybr/features/ingestion/domain/entities/conversion_result.dart';
import 'package:scrybr/features/ingestion/domain/entities/source_type.dart';
import 'package:scrybr/features/ingestion/domain/repositories/converter.dart';

class RouterConverter implements Converter {
  RouterConverter({
    required this.textConverter,
    required this.fileConverter,
    required this.urlConverter,
  });

  final Converter textConverter;
  final Converter fileConverter;
  final Converter urlConverter;

  @override
  Future<ConversionResult> convert(ConversionInput input) {
    switch (input.sourceType) {
      case SourceType.text:
        return textConverter.convert(input);
      case SourceType.file:
        return fileConverter.convert(input);
      case SourceType.url:
        return urlConverter.convert(input);
    }
  }
}
