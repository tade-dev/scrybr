import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:scrybr/features/ingestion/data/converters/html_to_markdown_service.dart';
import 'package:scrybr/features/ingestion/domain/entities/conversion_input.dart';
import 'package:scrybr/features/ingestion/domain/entities/conversion_result.dart';
import 'package:scrybr/features/ingestion/domain/entities/source_type.dart';
import 'package:scrybr/features/ingestion/domain/repositories/converter.dart';

class UrlConverter implements Converter {
  UrlConverter({
    required HtmlToMarkdownService htmlService,
    http.Client? client,
  }) : _htmlService = htmlService,
       _client = client ?? http.Client();

  final HtmlToMarkdownService _htmlService;
  final http.Client _client;

  @override
  Future<ConversionResult> convert(ConversionInput input) async {
    final rawInput = input.url?.trim();
    if (rawInput == null || rawInput.isEmpty) {
      throw ArgumentError("Missing URL.");
    }
    final extracted = _extractUrlCandidate(rawInput);
    final normalizedUrl = _normalizeUrl(extracted);
    final uri = Uri.tryParse(normalizedUrl);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      throw ArgumentError(
        "Invalid URL. Paste a full link like https://example.com/article",
      );
    }

    try {
      final response = await _client
          .get(uri, headers: {"User-Agent": "Scrybr/0.1"})
          .timeout(const Duration(seconds: 20));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException("Failed to fetch URL (${response.statusCode}).");
      }

      final contentType = response.headers["content-type"] ?? "";
      final body = response.body;
      if (!contentType.contains("html") &&
          !body.toLowerCase().contains("<html")) {
        throw UnsupportedError("URL did not return an HTML page.");
      }

      final markdown = _htmlService.convert(body);
      final title = _htmlService.extractTitle(body);
      return ConversionResult(
        markdown: markdown,
        title: title == "Untitled" ? uri.host : title,
        sourceType: SourceType.url,
        source: normalizedUrl,
        originalFilename: null,
      );
    } on SocketException catch (error) {
      if ((error.message).toLowerCase().contains("operation not permitted")) {
        throw StateError(
          "Network is blocked by macOS app sandbox entitlements. "
          "Restart the app after enabling network client permission.",
        );
      }
      throw StateError("Network error while fetching URL: ${error.message}");
    } on TimeoutException {
      throw StateError("Timed out fetching URL.");
    } on http.ClientException catch (error) {
      throw StateError("Failed to fetch URL: ${error.message}");
    }
  }

  String _normalizeUrl(String raw) {
    final hasScheme = raw.startsWith("http://") || raw.startsWith("https://");
    return hasScheme ? raw : "https://$raw";
  }

  String _extractUrlCandidate(String raw) {
    final pattern = RegExp(
      r"(https?:\/\/[^\s]+|www\.[^\s]+)",
      caseSensitive: false,
    );
    final match = pattern.firstMatch(raw);
    if (match != null) {
      return match.group(0) ?? raw;
    }
    return raw;
  }
}
