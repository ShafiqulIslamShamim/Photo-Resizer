class ExportResult {
  final bool success;
  final bool savedToPictures;
  final bool downloaded;

  const ExportResult({
    required this.success,
    this.savedToPictures = false,
    this.downloaded = false,
  });
}
