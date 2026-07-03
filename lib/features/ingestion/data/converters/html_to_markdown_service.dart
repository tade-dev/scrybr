import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:html2md/html2md.dart' as html2md;

class HtmlToMarkdownService {
  String convert(String htmlContent) {
    final document = html_parser.parse(htmlContent);
    _removeNoise(document);
    final main = _selectMainContent(document);
    return html2md.convert(main.outerHtml).trim();
  }

  String extractTitle(String htmlContent) {
    final document = html_parser.parse(htmlContent);
    final title = document.querySelector("title")?.text.trim() ?? "";
    return title.isNotEmpty ? title : "Untitled";
  }

  void _removeNoise(Document document) {
    const noiseSelectors = [
      "script",
      "style",
      "nav",
      "header",
      "footer",
      "aside",
      "noscript",
      "form",
      "svg",
      "canvas",
    ];
    for (final selector in noiseSelectors) {
      for (final node in document.querySelectorAll(selector)) {
        node.remove();
      }
    }
  }

  Element _selectMainContent(Document document) {
    final main = document.querySelector("main");
    if (main != null) return main;
    final article = document.querySelector("article");
    if (article != null) return article;
    return document.body ?? document.documentElement ?? Element.tag("div");
  }
}
