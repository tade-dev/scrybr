int markdownWordCount(String markdown) {
  final plainText = markdown
      .replaceAll(RegExp(r"(```[\s\S]*?```|`[^`]*`)"), " ")
      .replaceAll(RegExp(r"!\[[^\]]*\]\([^)]+\)"), " ")
      .replaceAll(RegExp(r"\[[^\]]*\]\([^)]+\)"), " ")
      .replaceAll(RegExp(r"[#>*_~\-]"), " ")
      .replaceAll(RegExp(r"\s+"), " ")
      .trim();

  if (plainText.isEmpty) return 0;
  return plainText.split(RegExp(r"\s+")).length;
}
