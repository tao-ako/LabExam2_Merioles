String? normalizeTaskTitle(String value) {
  final title = value.trim();
  return title.isEmpty ? null : title;
}
