import 'package:equatable/equatable.dart';
import 'package:scrybr/features/ingestion/domain/entities/conversion_result.dart';

enum IngestionStatus { idle, converting, success, failure }

class IngestionState extends Equatable {
  const IngestionState({
    this.rawText = "",
    this.result,
    this.status = IngestionStatus.idle,
    this.errorMessage,
  });

  final String rawText;
  final ConversionResult? result;
  final IngestionStatus status;
  final String? errorMessage;

  bool get canSave => result != null && result!.markdown.trim().isNotEmpty;

  IngestionState copyWith({
    String? rawText,
    ConversionResult? result,
    IngestionStatus? status,
    String? errorMessage,
    bool clearResult = false,
    bool clearError = false,
  }) {
    return IngestionState(
      rawText: rawText ?? this.rawText,
      result: clearResult ? null : (result ?? this.result),
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [rawText, result, status, errorMessage];
}
