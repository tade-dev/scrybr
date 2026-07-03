String slugify(String input) {
  final lower = input.toLowerCase().trim();
  final cleaned = lower
      .replaceAll(RegExp(r"[^\w\s-]"), "")
      .replaceAll(RegExp(r"[\s_]+"), "-")
      .replaceAll(RegExp(r"-+"), "-")
      .replaceAll(RegExp(r"(^-|-$)"), "");
  return cleaned.isEmpty ? "entry" : cleaned;
}
