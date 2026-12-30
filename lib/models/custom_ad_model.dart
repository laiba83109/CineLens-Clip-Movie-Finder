class CustomAdModel {
  final String name;
  final String adImage;
  final String tabImage;
  final String link;

  CustomAdModel({
    required this.name,
    required this.adImage,
    required this.tabImage,
    required this.link,
  });

  String? get appName {
    if (name.isEmpty) return null;
    // Firebase event names: alphanumeric and underscores only, no spaces
    return name.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_').toLowerCase();
  }

  factory CustomAdModel.fromJson(Map<String, dynamic> json) {
    return CustomAdModel(
      name: json['Name'] ?? '',
      adImage: json['Ad'] ?? '',
      tabImage: json['Tab'] ?? '',
      link: json['Link'] ?? '',
    );
  }
}
