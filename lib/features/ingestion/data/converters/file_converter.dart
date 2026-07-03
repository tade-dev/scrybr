import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:scrybr/features/ingestion/data/converters/html_to_markdown_service.dart';
import 'package:scrybr/features/ingestion/domain/entities/conversion_input.dart';
import 'package:scrybr/features/ingestion/domain/entities/conversion_result.dart';
import 'package:scrybr/features/ingestion/domain/entities/source_type.dart';
import 'package:scrybr/features/ingestion/domain/repositories/converter.dart';

class FileConverter implements Converter {
  FileConverter({required HtmlToMarkdownService htmlService})
    : _htmlService = htmlService;

  final HtmlToMarkdownService _htmlService;

  @override
  Future<ConversionResult> convert(ConversionInput input) async {
    final filePath = input.filePath;
    if (filePath == null || filePath.trim().isEmpty) {
      throw ArgumentError("Missing file path for file conversion.");
    }
    final file = File(filePath);
    if (!await file.exists()) {
      throw StateError("File does not exist: $filePath");
    }

    final ext = p.extension(filePath).toLowerCase();
    final filename = p.basename(filePath);
    final content = await file.readAsString();

    switch (ext) {
      case ".md":
      case ".txt":
        return ConversionResult(
          markdown: content,
          title: _titleFromFilename(filePath),
          sourceType: SourceType.file,
          source: filePath,
          originalFilename: filename,
        );
      case ".html":
      case ".htm":
        final markdown = _htmlService.convert(content);
        final htmlTitle = _htmlService.extractTitle(content);
        return ConversionResult(
          markdown: markdown,
          title: htmlTitle == "Untitled"
              ? _titleFromFilename(filePath)
              : htmlTitle,
          sourceType: SourceType.file,
          source: filePath,
          originalFilename: filename,
        );
      default:
        throw UnsupportedError(
          "Unsupported file type: $ext. Supported: .md, .txt, .html, .htm",
        );
    }
  }

  String _titleFromFilename(String filePath) {
    final stem = p.basenameWithoutExtension(filePath).trim();
    return stem.isEmpty ? "Untitled" : stem;
  }
}
