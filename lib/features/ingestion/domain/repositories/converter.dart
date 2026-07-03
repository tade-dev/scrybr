import 'package:scrybr/features/ingestion/domain/entities/conversion_input.dart';
import 'package:scrybr/features/ingestion/domain/entities/conversion_result.dart';

abstract class Converter {
  Future<ConversionResult> convert(ConversionInput input);
}
