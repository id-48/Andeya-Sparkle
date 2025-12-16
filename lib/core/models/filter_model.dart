class FilterModel {
  final String id;
  final String title;
  final String description;
  final String imagePath;
  final double progress;
  final bool hasWarning;
  final List<String>? features;
  final String? bannerText;
  final String? indicatorLevel; // New field for API indicator level

  FilterModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.progress,
    this.hasWarning = false,
    this.features,
    this.bannerText,
    this.indicatorLevel,
  });
}
